from collections import defaultdict
from datetime import datetime
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.database import get_db
from app.datetime_util import isoformat_utc_z
from app.media_storage_cleanup import try_delete_managed_stored_url
from app.models import Event, EventMedia, User, Category
from app.schemas import EventCreate, EventReplace, EventStatusUpdate

router = APIRouter(prefix="/events", tags=["events"])

_ALLOWED_EVENT_STATUSES = frozenset({"published", "cancelled", "completed"})


def _effective_event_status_display(stored: Optional[str], end_dt: Optional[datetime]) -> str:
    """
    Status shown to clients: past events read as completed unless cancelled.
    Stored 'completed' is always respected.
    """
    s = (stored or "").lower().strip()
    if s == "cancelled":
        return "cancelled"
    if s == "completed":
        return "completed"
    if end_dt is not None and end_dt < datetime.utcnow():
        return "completed"
    return s if s else "published"


def _normalize_event_status(raw: Optional[str], *, default: Optional[str] = "published") -> str:
    """Validate and store as Title case (Published, Cancelled, Completed)."""
    s = (raw or "").strip()
    if not s:
        if default is None:
            raise HTTPException(
                status_code=400,
                detail="status must be one of: published, cancelled, completed",
            )
        s = default
    n = s.lower()
    if n not in _ALLOWED_EVENT_STATUSES:
        raise HTTPException(
            status_code=400,
            detail="status must be one of: published, cancelled, completed",
        )
    return n.capitalize()


def _media_urls_for_event(db: Session, event_id: str) -> list[str]:
    rows = (
        db.query(EventMedia)
        .filter(EventMedia.eventID == event_id)
        .order_by(EventMedia.eventMediaID.asc())
        .all()
    )
    return [m.mediaURL for m in rows]


def _replace_event_media(db: Session, event_id: str, urls: list[str]) -> None:
    old_urls = _media_urls_for_event(db, event_id)
    new_set = {(raw or "").strip() for raw in (urls or []) if (raw or "").strip()}
    for u in old_urls:
        s = (u or "").strip()
        if s and s not in new_set:
            try_delete_managed_stored_url(s)

    db.query(EventMedia).filter(EventMedia.eventID == event_id).delete(synchronize_session=False)
    i = 0
    for raw in urls or []:
        u = (raw or "").strip()
        if not u:
            continue
        i += 1
        mid = f"{event_id}-M-{i:02d}"
        db.add(EventMedia(eventMediaID=mid, eventID=event_id, mediaURL=u))


@router.get("")
def list_events(db: Session = Depends(get_db)):
    """List all events with poster name and category name resolved."""
    rows = (
        db.query(Event, User, Category)
        .join(User, Event.eventPosterID == User.userID)
        .join(Category, Event.categoryID == Category.categoryID)
        .order_by(Event.eventID.asc())
        .all()
    )

    eids = [e.eventID for e, _, _ in rows]
    media_map: dict[str, list[str]] = defaultdict(list)
    if eids:
        for m in (
            db.query(EventMedia)
            .filter(EventMedia.eventID.in_(eids))
            .order_by(EventMedia.eventMediaID.asc())
            .all()
        ):
            media_map[m.eventID].append(m.mediaURL)

    out = []
    for e, poster, category in rows:
        status = _effective_event_status_display(e.status, e.end_datetime)
        start_time = isoformat_utc_z(e.start_datetime)
        end_time = isoformat_utc_z(e.end_datetime)
        created_at = isoformat_utc_z(e.created_on)
        updated_at = isoformat_utc_z(e.updated_on)

        out.append(
            {
                "event_id": e.eventID,
                "event_poster_id": e.eventPosterID,
                "category_id": e.categoryID,
                "title": e.title,
                "description": e.description,
                "location": e.location,
                "latitude": e.latitude,
                "longitude": e.longitude,
                "start_time": start_time,
                "end_time": end_time,
                "capacity": e.capacity,
                "status": status,
                "event_poster_name": poster.name if poster else "",
                "category_name": category.name if category else "",
                # Keep these keys for UI compatibility.
                "created_at": created_at,
                "updated_at": updated_at,
                "media_urls": media_map.get(e.eventID, []),
            }
        )

    return {"events": out}


@router.post("")
def create_event(req: EventCreate, db: Session = Depends(get_db)):
    """Create a new event."""
    poster = db.query(User).filter(User.userID == req.event_poster_id.strip()).first()
    if not poster:
        raise HTTPException(status_code=404, detail="Event poster (user) not found")

    category = db.query(Category).filter(Category.categoryID == req.category_id.strip()).first()
    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    if req.end_time <= req.start_time:
        raise HTTPException(status_code=400, detail="End time must be after start time")

    new_id = f"EVT-{db.query(Event).count() + 1:03d}"

    event = Event(
        eventID=new_id,
        eventPosterID=req.event_poster_id.strip(),
        categoryID=req.category_id.strip(),
        title=req.title.strip(),
        description=req.description.strip() if req.description else None,
        location=req.location.strip(),
        latitude=req.latitude,
        longitude=req.longitude,
        start_datetime=req.start_time,
        end_datetime=req.end_time,
        capacity=req.capacity,
        status=_normalize_event_status(req.status, default="published"),
    )
    db.add(event)
    db.flush()
    _replace_event_media(db, event.eventID, req.media_urls)
    db.commit()
    db.refresh(event)

    return {
        "event": {
            "event_id": event.eventID,
            "event_poster_id": event.eventPosterID,
            "category_id": event.categoryID,
            "title": event.title,
            "description": event.description,
            "location": event.location,
            "latitude": event.latitude,
            "longitude": event.longitude,
            "start_time": isoformat_utc_z(event.start_datetime),
            "end_time": isoformat_utc_z(event.end_datetime),
            "capacity": event.capacity,
            "status": _effective_event_status_display(event.status, event.end_datetime),
            "media_urls": _media_urls_for_event(db, event.eventID),
        }
    }


@router.get("/{event_id}")
def get_event(event_id: str, db: Session = Depends(get_db)):
    event = db.query(Event).filter(Event.eventID == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    return {
        "event": {
            "event_id": event.eventID,
            "event_poster_id": event.eventPosterID,
            "category_id": event.categoryID,
            "title": event.title,
            "description": event.description,
            "location": event.location,
            "latitude": event.latitude,
            "longitude": event.longitude,
            "start_time": isoformat_utc_z(event.start_datetime),
            "end_time": isoformat_utc_z(event.end_datetime),
            "capacity": event.capacity,
            "status": _effective_event_status_display(event.status, event.end_datetime),
            "created_at": isoformat_utc_z(event.created_on),
            "updated_at": isoformat_utc_z(event.updated_on),
            "media_urls": _media_urls_for_event(db, event.eventID),
        }
    }


@router.put("/{event_id}")
def replace_event(event_id: str, req: EventReplace, db: Session = Depends(get_db)):
    event = db.query(Event).filter(Event.eventID == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    poster = db.query(User).filter(User.userID == req.event_poster_id.strip()).first()
    if not poster:
        raise HTTPException(status_code=404, detail="Event poster (user) not found")

    category = db.query(Category).filter(Category.categoryID == req.category_id.strip()).first()
    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    if req.end_time <= req.start_time:
        raise HTTPException(status_code=400, detail="End time must be after start time")

    event.eventPosterID = req.event_poster_id.strip()
    event.categoryID = req.category_id.strip()
    event.title = req.title.strip()
    event.description = req.description.strip() if req.description else None
    event.location = req.location.strip()
    event.latitude = req.latitude
    event.longitude = req.longitude
    event.start_datetime = req.start_time
    event.end_datetime = req.end_time
    event.capacity = req.capacity
    event.status = _normalize_event_status(req.status, default="published")

    _replace_event_media(db, event.eventID, req.media_urls)
    db.commit()
    db.refresh(event)

    return {
        "event": {
            "event_id": event.eventID,
            "event_poster_id": event.eventPosterID,
            "category_id": event.categoryID,
            "title": event.title,
            "description": event.description,
            "location": event.location,
            "latitude": event.latitude,
            "longitude": event.longitude,
            "start_time": isoformat_utc_z(event.start_datetime),
            "end_time": isoformat_utc_z(event.end_datetime),
            "capacity": event.capacity,
            "status": _effective_event_status_display(event.status, event.end_datetime),
            "created_at": isoformat_utc_z(event.created_on),
            "updated_at": isoformat_utc_z(event.updated_on),
            "media_urls": _media_urls_for_event(db, event.eventID),
        }
    }


@router.delete("/{event_id}")
def delete_event(event_id: str, db: Session = Depends(get_db)):
    event = db.query(Event).filter(Event.eventID == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    for u in _media_urls_for_event(db, event_id):
        try_delete_managed_stored_url((u or "").strip())

    db.delete(event)
    db.commit()
    return {"ok": True, "deleted_event_id": event_id}


@router.patch("/{event_id}/status")
def update_event_status(event_id: str, req: EventStatusUpdate, db: Session = Depends(get_db)):
    event = db.query(Event).filter(Event.eventID == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    status = (req.status or "").strip()
    if not status:
        raise HTTPException(status_code=400, detail="Status is required")

    event.status = _normalize_event_status(req.status, default=None)
    db.commit()
    db.refresh(event)
    return {
        "ok": True,
        "event_id": event.eventID,
        "status": _effective_event_status_display(event.status, event.end_datetime),
    }
