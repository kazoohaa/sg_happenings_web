from fastapi import APIRouter
from app.data import EVENTS

router = APIRouter(prefix="/events", tags=["events"])


@router.get("")
def list_events():
    """List all events."""
    return {"events": EVENTS}
