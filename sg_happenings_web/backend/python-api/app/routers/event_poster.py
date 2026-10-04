"""
Mobile / event-poster scoped routes (prefix ``/event-poster``).

Requires ``Authorization: Bearer <JWT>``; all data is limited to the logged-in user's
``userID`` as ``event_poster_id`` / ``Event.eventPosterID`` / ``EventApplication.eventPosterID``.
"""

from collections import defaultdict

from fastapi import APIRouter, Depends
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.database import get_db
from app.datetime_util import isoformat_utc_z
from app.deps import get_current_user
from app.models import (
    Category,
    Event,
    EventApplication,
    EventApplicationMedia,
    EventCategory,
    EventMedia,
    User,
)
from app.routers.events import _effective_event_status_display, _order_category_ids

router = APIRouter(prefix="/event-poster", tags=["event-poster"])


def _serialize_my_events(db: Session, poster_id: str) -> list[dict]:
    rows = (
        db.query(Event, User)
        .join(User, Event.eventPosterID == User.userID)
        .filter(Event.eventPosterID == poster_id)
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
    return out


def _serialize_pending_events_for_poster(db: Session, poster_id: str) -> list[dict]:
    """
    Pending **event submissions** (``event_applications`` with ``reviewed_status`` Pending),
    shaped like :func:`_serialize_my_events` so clients can use one list UI.

    Not yet in ``events`` — ``event_id`` is null; use ``application_id``.
    """
    rows = (
        db.query(EventApplication, User, Category)
        .join(User, EventApplication.eventPosterID == User.userID)
        .join(Category, EventApplication.categoryID == Category.categoryID)
        .filter(EventApplication.eventPosterID == poster_id)
        .filter(func.lower(func.trim(EventApplication.reviewed_status)) == "pending")
        .order_by(EventApplication.created_on.asc())
        .all()
    )
    app_ids = [app_row.eventApplicationID for app_row, _, _ in rows]
    media_map: dict[str, list[str]] = defaultdict(list)
    if app_ids:
        for m in (
            db.query(EventApplicationMedia)
            .filter(EventApplicationMedia.eventApplicationID.in_(app_ids))
            .order_by(EventApplicationMedia.eventApplicationMediaID.asc())
            .all()
        ):
            media_map[m.eventApplicationID].append(m.mediaURL)

    out = []
    for app_row, poster, category in rows:
        cid = app_row.categoryID
        cname = category.name or ""
        start_time = isoformat_utc_z(app_row.start_datetime)
        end_time = isoformat_utc_z(app_row.end_datetime)
        created_at = isoformat_utc_z(app_row.created_on)
        updated_at = isoformat_utc_z(app_row.updated_on)

        out.append(
            {
                "event_id": None,
                "application_id": app_row.eventApplicationID,
                "event_poster_id": app_row.eventPosterID,
                "category_id": cid,
                "category_ids": [cid],
                "category_names": [cname],
                "title": app_row.title,
                "description": app_row.description,
                "location": app_row.location,
                "postal_code": app_row.postal_code,
                "latitude": app_row.latitude,
                "longitude": app_row.longitude,
                "start_time": start_time,
                "end_time": end_time,
                "capacity": app_row.capacity,
                "status": "pending",
                "reviewed_status": "pending",
                "event_poster_name": poster.name if poster else "",
                "category_name": cname,
                "created_at": created_at,
                "updated_at": updated_at,
                "media_urls": media_map.get(app_row.eventApplicationID, []),
            }
        )
    return out


def _serialize_reviewed_applications_as_events_for_poster(db: Session, poster_id: str) -> list[dict]:
    """Approved / rejected submissions, same shape as pending (``GET /event-poster/events``)."""
    rows = (
        db.query(EventApplication, User, Category)
        .join(User, EventApplication.eventPosterID == User.userID)
        .join(Category, EventApplication.categoryID == Category.categoryID)
        .filter(EventApplication.eventPosterID == poster_id)
        .filter(
            func.lower(func.trim(EventApplication.reviewed_status)).in_(["approved", "rejected"])
        )
        .order_by(EventApplication.reviewed_on.desc().nullslast())
        .all()
    )
    app_ids = [app_row.eventApplicationID for app_row, _, _ in rows]
    media_map: dict[str, list[str]] = defaultdict(list)
    if app_ids:
        for m in (
            db.query(EventApplicationMedia)
            .filter(EventApplicationMedia.eventApplicationID.in_(app_ids))
            .order_by(EventApplicationMedia.eventApplicationMediaID.asc())
            .all()
        ):
            media_map[m.eventApplicationID].append(m.mediaURL)

    reviewer_ids = {
        (app_row.reviewed_by or "").strip()
        for app_row, _, _ in rows
        if (app_row.reviewed_by or "").strip()
    }
    reviewer_names: dict[str, str] = {}
    if reviewer_ids:
        for ru in db.query(User).filter(User.userID.in_(reviewer_ids)).all():
            reviewer_names[ru.userID] = ru.name or ""

    out = []
    for app_row, poster, category in rows:
        reviewed = (app_row.reviewed_status or "").lower()
        cid = app_row.categoryID
        cname = category.name or ""
        rid = (app_row.reviewed_by or "").strip()
        reviewer_name = reviewer_names.get(rid, "") if rid else ""

        out.append(
            {
                "event_id": None,
                "application_id": app_row.eventApplicationID,
                "event_poster_id": app_row.eventPosterID,
                "category_id": cid,
                "category_ids": [cid],
                "category_names": [cname],
                "title": app_row.title,
                "description": app_row.description,
                "location": app_row.location,
                "postal_code": app_row.postal_code,
                "latitude": app_row.latitude,
                "longitude": app_row.longitude,
                "start_time": isoformat_utc_z(app_row.start_datetime),
                "end_time": isoformat_utc_z(app_row.end_datetime),
                "capacity": app_row.capacity,
                "status": reviewed,
                "reviewed_status": reviewed,
                "event_poster_name": poster.name if poster else "",
                "category_name": cname,
                "created_at": isoformat_utc_z(app_row.created_on),
                "updated_at": isoformat_utc_z(app_row.updated_on),
                "media_urls": media_map.get(app_row.eventApplicationID, []),
                "reviewed_on": isoformat_utc_z(app_row.reviewed_on),
                "reviewed_by": rid,
                "reviewer_name": reviewer_name,
                "admin_remarks": app_row.admin_remarks or "",
            }
        )
    return out


@router.get("/events")
def get_event_poster_events(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Published (and other) ``events`` rows where ``eventPosterID`` is the logged-in user."""
    return {"events": _serialize_my_events(db, current_user.userID)}


@router.get("/submissions/pending")
def get_event_poster_submissions_pending(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Pending event submissions (``event_applications.reviewed_status`` = Pending), same JSON
    shape as ``GET /event-poster/events`` (``status`` is ``pending``; ``event_id`` is null).
    """
    return {"events": _serialize_pending_events_for_poster(db, current_user.userID)}


@router.get("/submissions/history")
def get_event_poster_submissions_history(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    All ``event_applications`` for this poster with ``reviewed_status`` **Approved** or **Rejected**
    (trimmed, case-insensitive). Newest ``reviewed_on`` first. Same item shape as other submission endpoints.
    """
    return {
        "event_applications": _serialize_reviewed_applications_as_events_for_poster(
            db, current_user.userID
        ),
    }
