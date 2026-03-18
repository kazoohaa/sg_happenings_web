from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import EventPosterApplication, User

router = APIRouter(prefix="/event-posters", tags=["event-posters"])


@router.get("")
def list_event_posters(db: Session = Depends(get_db)):
    """List event poster applications. Includes pending_count for dashboard."""
    rows = (
        db.query(EventPosterApplication, User)
        .join(User, EventPosterApplication.userID == User.userID)
        .order_by(EventPosterApplication.created_on.asc())
        .all()
    )

    out = []
    pending_count = 0
    for app_row, user in rows:
        status = (app_row.status or "").lower()
        created_on = app_row.created_on.strftime("%d %B") if app_row.created_on else None
        if status == "pending":
            pending_count += 1

        out.append(
            {
                "id": app_row.eventPosterApplicationID,
                "user_id": app_row.userID,
                "name": user.name,
                "email": user.email,
                "organization": app_row.organization,
                "created_on": created_on,
                "status": status,
            }
        )
    return {
        "event_posters": out,
        "pending_count": pending_count,
    }
