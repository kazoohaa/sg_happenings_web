from fastapi import APIRouter
from app.data import NOTIFICATIONS

router = APIRouter(prefix="/notifications", tags=["notifications"])


@router.get("")
def list_notifications():
    """List all notifications."""
    return {"notifications": NOTIFICATIONS}
