from fastapi import APIRouter
from app.data import EVENT_POSTER_APPLICATIONS

router = APIRouter(prefix="/event-posters", tags=["event-posters"])


@router.get("")
def list_event_posters():
    """List event poster applications. Includes pending_count for dashboard."""
    pending = [a for a in EVENT_POSTER_APPLICATIONS if a.get("status") == "pending"]
    return {
        "event_posters": EVENT_POSTER_APPLICATIONS,
        "pending_count": len(pending),
    }
