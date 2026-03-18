from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import Event, User, Category

router = APIRouter(prefix="/events", tags=["events"])

@router.get("")
def list_events(db: Session = Depends(get_db)):
    """List all events with poster name and category name resolved."""
    rows = (
        db.query(Event, User, Category)
        .join(User, Event.eventPosterID == User.userID)
        .join(Category, Event.categoryID == Category.categoryID)
        .order_by(Event.start_time.asc())
        .all()
    )

    out = []
    for e, poster, category in rows:
        status = (e.status or "").lower()
        start_time = e.start_time.isoformat() if e.start_time else None
        end_time = e.end_time.isoformat() if e.end_time else None
        created_at = e.created_on.isoformat() if e.created_on else None
        updated_at = e.updated_at.isoformat() if e.updated_at else None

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
