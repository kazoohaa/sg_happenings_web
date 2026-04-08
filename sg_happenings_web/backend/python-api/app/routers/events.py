from collections import defaultdict
from datetime import datetime
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.database import get_db
from app.datetime_util import isoformat_utc_z
from app.event_ids import next_evt_event_id
from app.media_storage_cleanup import try_delete_managed_stored_url
from app.models import Event, EventCategory, EventMedia, User, Category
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


def _order_category_ids(primary: str | None, category_ids: list[str]) -> list[str]:
    """Primary category first (matches events.categoryID), then remaining, deduped."""
    seen: set[str] = set()
    out: list[str] = []
    for x in category_ids:
        if x and x not in seen:
            seen.add(x)
            out.append(x)
    if not out and primary:
        return [primary]
    if primary and primary in out:
        return [primary] + [x for x in out if x != primary]
    return out


def _merged_category_ids(req: EventCreate | EventReplace) -> list[str]:
    """Single category_id (legacy) plus category_ids; dedupe; primary = first in result."""
    out: list[str] = []
    seen: set[str] = set()
    single = (getattr(req, "category_id", None) or "").strip()
    if single:
        seen.add(single)
        out.append(single)
    for x in getattr(req, "category_ids", None) or []:
        s = (x or "").strip()
        if s and s not in seen:
            seen.add(s)
            out.append(s)
    if not out:
        raise HTTPException(status_code=400, detail="At least one category is required")
    return out


def _validate_category_ids_exist(db: Session, category_ids: list[str]) -> None:
    for cid in category_ids:
        if not db.query(Category).filter(Category.categoryID == cid).first():
            raise HTTPException(status_code=404, detail=f"Category not found: {cid}")


def _sync_event_categories(db: Session, event_id: str, category_ids: list[str]) -> None:
    db.query(EventCategory).filter(EventCategory.eventID == event_id).delete(synchronize_session=False)
    for cid in category_ids:
        db.add(EventCategory(eventID=event_id, categoryID=cid))


def _ordered_category_ids_for_list(db: Session, event: Event) -> list[str]:
    rows = db.query(EventCategory.categoryID).filter(EventCategory.eventID == event.eventID).all()
    raw = [r[0] for r in rows]
    if not raw and event.categoryID:
        raw = [event.categoryID]
    return _order_category_ids(event.categoryID, raw)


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
    """List all events with poster name and category names (supports multiple categories)."""
    rows = (
        db.query(Event, User)
        .join(User, Event.eventPosterID == User.userID)
        .order_by(Event.eventID.asc())
        .all()
    )

    eids = [e.eventID for e, _ in rows]
    media_map: dict[str, list[str]] = defaultdict(list)
    if eids:
        for m in (
            db.query(EventMedia)
            .filter(EventMedia.eventID.in_(eids))
            .order_by(EventMedia.eventMediaID.asc())
            .all()
        ):
            media_map[m.eventID].append(m.mediaURL)

    cat_by_event: dict[str, list[str]] = defaultdict(list)
    if eids:
        for ec in db.query(EventCategory).filter(EventCategory.eventID.in_(eids)).all():
            cat_by_event[ec.eventID].append(ec.categoryID)

    all_cat_ids: set[str] = set()
    for e, _ in rows:
        for cid in cat_by_event.get(e.eventID, []) or ([e.categoryID] if e.categoryID else []):
            all_cat_ids.add(cid)

    cat_name: dict[str, str] = {}
    if all_cat_ids:
        for c in db.query(Category).filter(Category.categoryID.in_(all_cat_ids)).all():
            cat_name[c.categoryID] = c.name or ""

    out = []
    for e, poster in rows:
        raw = cat_by_event.get(e.eventID, [])
        if not raw and e.categoryID:
            raw = [e.categoryID]
        cids = _order_category_ids(e.categoryID, raw)
        cnames = [cat_name.get(cid, "") for cid in cids]
        status = _effective_event_status_display(e.status, e.end_datetime)
        start_time = isoformat_utc_z(e.start_datetime)
        end_time = isoformat_utc_z(e.end_datetime)
        created_at = isoformat_utc_z(e.created_on)
        updated_at = isoformat_utc_z(e.updated_on)

        out.append(
            {
                "event_id": e.eventID,
                "event_poster_id": e.eventPosterID,
                "category_id": cids[0] if cids else e.categoryID,
                "category_ids": cids,
                "category_names": cnames,
                "title": e.title,
                "description": e.description,
                "location": e.location,
                "postal_code": e.postal_code,
                "latitude": e.latitude,
                "longitude": e.longitude,
                "start_time": start_time,
                "end_time": end_time,
                "capacity": e.capacity,
                "status": status,
                "event_poster_name": poster.name if poster else "",
                "category_name": ", ".join(n for n in cnames if n) or "",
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

    cat_ids = _merged_category_ids(req)
    _validate_category_ids_exist(db, cat_ids)

    if req.end_time <= req.start_time:
        raise HTTPException(status_code=400, detail="End time must be after start time")

    new_id = next_evt_event_id(db)

    lat = req.latitude
    lng = req.longitude

    event = Event(
        eventID=new_id,
        eventPosterID=req.event_poster_id.strip(),
        categoryID=cat_ids[0],
        title=req.title.strip(),
        description=req.description.strip() if req.description else None,
        location=req.location.strip(),
        postal_code=(req.postal_code or "").strip() or None,
        latitude=lat,
        longitude=lng,
        start_datetime=req.start_time,
        end_datetime=req.end_time,
        capacity=req.capacity,
        status=_normalize_event_status(req.status, default="published"),
    )
    db.add(event)
    db.flush()
    _sync_event_categories(db, event.eventID, cat_ids)
    _replace_event_media(db, event.eventID, req.media_urls)
    db.commit()
    db.refresh(event)

    cids = _ordered_category_ids_for_list(db, event)
    cnames = []
    for cid in cids:
        cat = db.query(Category).filter(Category.categoryID == cid).first()
        cnames.append(cat.name if cat else "")

    return {
        "event": {
            "event_id": event.eventID,
            "event_poster_id": event.eventPosterID,
            "category_id": event.categoryID,
            "category_ids": cids,
            "category_names": cnames,
            "title": event.title,
            "description": event.description,
            "location": event.location,
            "postal_code": event.postal_code,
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

    cids = _ordered_category_ids_for_list(db, event)
    cnames = []
    for cid in cids:
        c = db.query(Category).filter(Category.categoryID == cid).first()
        cnames.append(c.name if c else "")

    return {
        "event": {
            "event_id": event.eventID,
            "event_poster_id": event.eventPosterID,
            "category_id": event.categoryID,
            "category_ids": cids,
            "category_names": cnames,
            "title": event.title,
            "description": event.description,
            "location": event.location,
            "postal_code": event.postal_code,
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

    cat_ids = _merged_category_ids(req)
    _validate_category_ids_exist(db, cat_ids)

    if req.end_time <= req.start_time:
        raise HTTPException(status_code=400, detail="End time must be after start time")

    event.eventPosterID = req.event_poster_id.strip()
    event.categoryID = cat_ids[0]
    event.title = req.title.strip()
    event.description = req.description.strip() if req.description else None
    event.location = req.location.strip()
    event.postal_code = (req.postal_code or "").strip() or None
    lat = req.latitude
    lng = req.longitude
    event.latitude = lat
    event.longitude = lng
    event.start_datetime = req.start_time
    event.end_datetime = req.end_time
    event.capacity = req.capacity
    event.status = _normalize_event_status(req.status, default="published")

    _sync_event_categories(db, event.eventID, cat_ids)
    _replace_event_media(db, event.eventID, req.media_urls)
    db.commit()
    db.refresh(event)

    cids = _ordered_category_ids_for_list(db, event)
    cnames = []
    for cid in cids:
        cat = db.query(Category).filter(Category.categoryID == cid).first()
        cnames.append(cat.name if cat else "")

    return {
        "event": {
            "event_id": event.eventID,
            "event_poster_id": event.eventPosterID,
            "category_id": event.categoryID,
            "category_ids": cids,
            "category_names": cnames,
            "title": event.title,
            "description": event.description,
            "location": event.location,
            "postal_code": event.postal_code,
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
