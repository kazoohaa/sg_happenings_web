from typing import Optional

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import Event, User, Category
from app.schemas import EventCreate, EventReplace, EventStatusUpdate

router = APIRouter(prefix="/events", tags=["events"])

_ALLOWED_EVENT_STATUSES = frozenset({"published", "cancelled", "completed"})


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

@router.get("")
def list_events(db: Session = Depends(get_db)):
    """List all events with poster name and category name resolved."""
    rows = (
        db.query(Event, User, Category)
        .join(User, Event.eventPosterID == User.userID)
        .join(Category, Event.categoryID == Category.categoryID)
        .order_by(Event.start_datetime.asc())
        .all()
    )

    out = []
    for e, poster, category in rows:
        status = (e.status or "").lower()
        start_time = e.start_datetime.isoformat() if e.start_datetime else None
        end_time = e.end_datetime.isoformat() if e.end_datetime else None
        created_at = e.created_on.isoformat() if e.created_on else None
        updated_at = e.updated_on.isoformat() if e.updated_on else None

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
            "start_time": event.start_datetime.isoformat() if event.start_datetime else None,
            "end_time": event.end_datetime.isoformat() if event.end_datetime else None,
            "capacity": event.capacity,
            "status": (event.status or "").lower(),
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
            "start_time": event.start_datetime.isoformat() if event.start_datetime else None,
            "end_time": event.end_datetime.isoformat() if event.end_datetime else None,
            "capacity": event.capacity,
            "status": (event.status or "").lower(),
            "created_at": event.created_on.isoformat() if event.created_on else None,
            "updated_at": event.updated_on.isoformat() if event.updated_on else None,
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
            "start_time": event.start_datetime.isoformat() if event.start_datetime else None,
            "end_time": event.end_datetime.isoformat() if event.end_datetime else None,
            "capacity": event.capacity,
            "status": (event.status or "").lower(),
            "created_at": event.created_on.isoformat() if event.created_on else None,
            "updated_at": event.updated_on.isoformat() if event.updated_on else None,
        }
    }


@router.delete("/{event_id}")
def delete_event(event_id: str, db: Session = Depends(get_db)):
    event = db.query(Event).filter(Event.eventID == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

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
    return {"ok": True, "event_id": event.eventID, "status": (event.status or "").lower()}
