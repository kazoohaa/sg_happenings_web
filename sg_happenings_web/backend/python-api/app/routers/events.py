from fastapi import APIRouter
from app.data import EVENTS, USERS, CATEGORIES

router = APIRouter(prefix="/events", tags=["events"])


def _user_by_id(user_id: str) -> dict | None:
    for u in USERS:
        if u.get("id") == user_id:
            return u
    return None


def _category_by_id(category_id: str) -> dict | None:
    for c in CATEGORIES:
        if c.get("id") == category_id:
            return c
    return None


@router.get("")
def list_events():
    """List all events with poster name and category name resolved."""
    events = []
    for e in EVENTS:
        event = dict(e)
        poster_id = event.get("event_poster_id") or ""
        category_id = event.get("category_id") or ""
        poster = _user_by_id(poster_id)
        category = _category_by_id(category_id)
        event["event_poster_name"] = (poster.get("name") or "") if poster else ""
        event["category_name"] = (category.get("name") or "") if category else ""
        events.append(event)
    return {"events": events}
