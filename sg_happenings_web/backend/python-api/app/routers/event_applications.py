"""Event applications (submitted events pending admin review)."""

from typing import Optional

from fastapi import APIRouter, Depends, Query
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import Category, EventApplication, User

router = APIRouter(prefix="/event-applications", tags=["event-applications"])


@router.get("")
def list_event_applications(
    reviewed_status: Optional[str] = Query(
        None,
        description="Filter by reviewed_status (e.g. pending, approved, rejected). Omit for all.",
    ),
    history_only: bool = Query(
        False,
        description="If true, only approved and rejected applications (newest reviewed first).",
    ),
    db: Session = Depends(get_db),
):
    """
    List rows from ``event_applications`` with poster name and category name.
    """
    q = (
        db.query(EventApplication, User, Category)
        .join(User, EventApplication.eventPosterID == User.userID)
        .join(Category, EventApplication.categoryID == Category.categoryID)
    )
    if history_only:
        q = q.filter(
            func.lower(EventApplication.reviewed_status).in_(["approved", "rejected"])
        )
    elif reviewed_status and reviewed_status.strip():
        q = q.filter(func.lower(EventApplication.reviewed_status) == reviewed_status.strip().lower())

    if history_only:
        rows = q.order_by(EventApplication.reviewed_on.desc().nullslast()).all()
    else:
        rows = q.order_by(EventApplication.created_on.asc()).all()

    pending_count = (
        db.query(func.count(EventApplication.eventApplicationID))
        .filter(func.lower(EventApplication.reviewed_status) == "pending")
        .scalar()
    )

    out = []
    for app_row, poster, category in rows:
        reviewed = (app_row.reviewed_status or "").lower()
        created_on = app_row.created_on.strftime("%d %B") if app_row.created_on else None
        reviewed_on = app_row.reviewed_on.strftime("%d %B") if app_row.reviewed_on else None
        start_dt = app_row.start_datetime.isoformat() if app_row.start_datetime else None
        end_dt = app_row.end_datetime.isoformat() if app_row.end_datetime else None

        out.append(
            {
                "id": app_row.eventApplicationID,
                "event_poster_id": app_row.eventPosterID,
                "event_poster_name": poster.name,
                "category_id": app_row.categoryID,
                "category_name": category.name,
                "title": app_row.title,
                "description": app_row.description or "",
                "location": app_row.location,
                "start_datetime": start_dt,
                "end_datetime": end_dt,
                "capacity": app_row.capacity,
                "reviewed_status": reviewed,
                "created_on": created_on,
                "reviewed_on": reviewed_on,
            }
        )

    return {
        "event_applications": out,
        "pending_count": int(pending_count or 0),
    }
