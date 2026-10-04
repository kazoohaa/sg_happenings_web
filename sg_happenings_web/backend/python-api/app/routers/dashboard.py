"""Aggregated counts for the admin dashboard."""

from sqlalchemy import func
from sqlalchemy.orm import Session

from fastapi import APIRouter, Depends

from app.database import get_db
from app.models import Category, Event, EventApplication, EventPosterApplication

router = APIRouter(prefix="/dashboard", tags=["dashboard"])


@router.get("/stats")
def dashboard_stats(db: Session = Depends(get_db)):
    """
    Row counts for dashboard cards:
    - notifications: total rows in ``event_applications`` (no separate notifications table)
    - events: rows in ``events``
    - categories: rows in ``categories``
    - event_approvals: ``event_applications`` with reviewed_status pending
    - pending_event_poster_approvals: ``event_poster_applications`` with status pending
    """
    notifications = db.query(func.count(EventApplication.eventApplicationID)).scalar()
    event_approvals = (
        db.query(func.count(EventApplication.eventApplicationID))
        .filter(func.lower(EventApplication.reviewed_status) == "pending")
        .scalar()
    )
    events = db.query(func.count(Event.eventID)).scalar()
    categories = db.query(func.count(Category.categoryID)).scalar()
    pending_event_poster_approvals = (
        db.query(func.count(EventPosterApplication.eventPosterApplicationID))
        .filter(func.lower(EventPosterApplication.status) == "pending")
        .scalar()
    )

    return {
        "notifications": int(notifications or 0),
        "events": int(events or 0),
        "categories": int(categories or 0),
        "event_approvals": int(event_approvals or 0),
        "pending_event_poster_approvals": int(pending_event_poster_approvals or 0),
    }
