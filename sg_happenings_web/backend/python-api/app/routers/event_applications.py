"""Event applications (submitted events pending admin review)."""

from collections import defaultdict
from datetime import datetime
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.database import get_db
from app.datetime_util import isoformat_utc_z
from app.models import Category, Event, EventApplication, EventApplicationMedia, EventCategory, User
from app.schemas import EventApplicationCreate, EventApplicationReplace, EventApplicationReview

router = APIRouter(prefix="/event-applications", tags=["event-applications"])


def _next_event_id(db: Session) -> str:
    return f"EVT-{db.query(Event).count() + 1:03d}"


def _next_event_application_id(db: Session) -> str:
    """Primary key for ``event_applications`` — same ``ID-XX`` pattern as users/categories."""
    return f"ID-{db.query(EventApplication).count() + 1:02d}"


def _is_pending(app_row: EventApplication) -> bool:
    return (app_row.reviewed_status or "").lower().strip() == "pending"


def _sync_event_application_media(db: Session, application_id: str, urls: list[str]) -> None:
    db.query(EventApplicationMedia).filter(
        EventApplicationMedia.eventApplicationID == application_id
    ).delete(synchronize_session=False)
    i = 0
    for raw in urls or []:
        u = (raw or "").strip()
        if not u:
            continue
        i += 1
        mid = f"{application_id}-M-{i:02d}"
        db.add(
            EventApplicationMedia(
                eventApplicationMediaID=mid,
                eventApplicationID=application_id,
                mediaURL=u,
            )
        )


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
        start_dt = isoformat_utc_z(app_row.start_datetime)
        end_dt = isoformat_utc_z(app_row.end_datetime)

        rid = (app_row.reviewed_by or "").strip()
        reviewer_name = reviewer_names.get(rid, "") if rid else ""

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
                "postal_code": app_row.postal_code,
                "start_datetime": start_dt,
                "end_datetime": end_dt,
                "capacity": app_row.capacity,
                "reviewed_status": reviewed,
                "created_on": created_on,
                "reviewed_on": reviewed_on,
                "reviewed_by": rid,
                "reviewer_name": reviewer_name,
                "admin_remarks": app_row.admin_remarks or "",
                "media_urls": media_map.get(app_row.eventApplicationID, []),
            }
        )

    return {
        "event_applications": out,
        "pending_count": int(pending_count or 0),
    }


@router.post("")
def create_event_application(req: EventApplicationCreate, db: Session = Depends(get_db)):
    """
    Insert ``event_applications`` and related ``event_application_media`` rows.
    New applications start with ``reviewed_status`` **Pending**.
    """
    poster_id = req.event_poster_id.strip()
    poster = db.query(User).filter(User.userID == poster_id).first()
    if not poster:
        raise HTTPException(status_code=404, detail="Event poster (user) not found")

    category_id = req.category_id.strip()
    category = db.query(Category).filter(Category.categoryID == category_id).first()
    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    if req.end_datetime <= req.start_datetime:
        raise HTTPException(status_code=400, detail="End time must be after start time")

    lat = req.latitude
    lng = req.longitude

    now = datetime.utcnow()
    new_id = _next_event_application_id(db)

    app_row = EventApplication(
        eventApplicationID=new_id,
        eventPosterID=poster_id,
        categoryID=category_id,
        title=req.title.strip(),
        description=req.description.strip() if req.description else "",
        location=req.location.strip(),
        postal_code=(req.postal_code or "").strip() or None,
        latitude=lat,
        longitude=lng,
        start_datetime=req.start_datetime,
        end_datetime=req.end_datetime,
        capacity=req.capacity,
        reviewed_status="Pending",
        admin_remarks=None,
        reviewed_by=None,
        reviewed_on=None,
        created_on=now,
        updated_on=now,
    )
    db.add(app_row)
    db.flush()

    i = 0
    for raw in req.media_urls or []:
        u = (raw or "").strip()
        if not u:
            continue
        i += 1
        mid = f"{new_id}-M-{i:02d}"
        db.add(
            EventApplicationMedia(
                eventApplicationMediaID=mid,
                eventApplicationID=new_id,
                mediaURL=u,
            )
        )

    db.commit()
    db.refresh(app_row)

    media_out = [
        m.mediaURL
        for m in (
            db.query(EventApplicationMedia)
            .filter(EventApplicationMedia.eventApplicationID == new_id)
            .order_by(EventApplicationMedia.eventApplicationMediaID.asc())
            .all()
        )
    ]

    return {
        "application_id": app_row.eventApplicationID,
        "event_poster_id": app_row.eventPosterID,
        "category_id": app_row.categoryID,
        "title": app_row.title,
        "description": app_row.description or "",
        "location": app_row.location,
        "postal_code": app_row.postal_code,
        "latitude": app_row.latitude,
        "longitude": app_row.longitude,
        "start_datetime": isoformat_utc_z(app_row.start_datetime),
        "end_datetime": isoformat_utc_z(app_row.end_datetime),
        "capacity": app_row.capacity,
        "reviewed_status": (app_row.reviewed_status or "").lower(),
        "media_urls": media_out,
    }


@router.put("/{application_id}")
def replace_pending_event_application(
    application_id: str,
    req: EventApplicationReplace,
    db: Session = Depends(get_db),
):
    """
    Replace fields on a **pending** application only. Replaces ``event_application_media`` from ``media_urls``.
    """
    aid = application_id.strip()
    app_row = db.query(EventApplication).filter(EventApplication.eventApplicationID == aid).first()
    if not app_row:
        raise HTTPException(status_code=404, detail="Event application not found")
    if not _is_pending(app_row):
        raise HTTPException(status_code=400, detail="Only pending applications can be edited")

    poster_id = req.event_poster_id.strip()
    poster = db.query(User).filter(User.userID == poster_id).first()
    if not poster:
        raise HTTPException(status_code=404, detail="Event poster (user) not found")

    category_id = req.category_id.strip()
    category = db.query(Category).filter(Category.categoryID == category_id).first()
    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    if req.end_datetime <= req.start_datetime:
        raise HTTPException(status_code=400, detail="End time must be after start time")

    now = datetime.utcnow()
    app_row.eventPosterID = poster_id
    app_row.categoryID = category_id
    app_row.title = req.title.strip()
    app_row.description = req.description.strip() if req.description else ""
    app_row.location = req.location.strip()
    app_row.postal_code = (req.postal_code or "").strip() or None
    lat = req.latitude
    lng = req.longitude
    app_row.latitude = lat
    app_row.longitude = lng
    app_row.start_datetime = req.start_datetime
    app_row.end_datetime = req.end_datetime
    app_row.capacity = req.capacity
    app_row.updated_on = now

    _sync_event_application_media(db, aid, req.media_urls or [])
    db.commit()
    db.refresh(app_row)

    media_out = [
        m.mediaURL
        for m in (
            db.query(EventApplicationMedia)
            .filter(EventApplicationMedia.eventApplicationID == aid)
            .order_by(EventApplicationMedia.eventApplicationMediaID.asc())
            .all()
        )
    ]

    return {
        "application_id": app_row.eventApplicationID,
        "event_poster_id": app_row.eventPosterID,
        "category_id": app_row.categoryID,
        "title": app_row.title,
        "description": app_row.description or "",
        "location": app_row.location,
        "postal_code": app_row.postal_code,
        "latitude": app_row.latitude,
        "longitude": app_row.longitude,
        "start_datetime": isoformat_utc_z(app_row.start_datetime),
        "end_datetime": isoformat_utc_z(app_row.end_datetime),
        "capacity": app_row.capacity,
        "reviewed_status": (app_row.reviewed_status or "").lower(),
        "media_urls": media_out,
    }


@router.delete("/{application_id}")
def delete_pending_event_application(application_id: str, db: Session = Depends(get_db)):
    """Delete a **pending** application and its media rows."""
    aid = application_id.strip()
    app_row = db.query(EventApplication).filter(EventApplication.eventApplicationID == aid).first()
    if not app_row:
        raise HTTPException(status_code=404, detail="Event application not found")
    if not _is_pending(app_row):
        raise HTTPException(status_code=400, detail="Only pending applications can be deleted")

    db.delete(app_row)
    db.commit()
    return {"ok": True, "application_id": aid}


@router.patch("/{application_id}/review")
def review_event_application(
    application_id: str,
    req: EventApplicationReview,
    db: Session = Depends(get_db),
):
    """
    Approve or reject a pending event application.
    **Approved:** creates an ``events`` row with status **Published** (same poster, category, times, etc.).
    """
    app_row = (
        db.query(EventApplication)
        .filter(EventApplication.eventApplicationID == application_id.strip())
        .first()
    )
    if not app_row:
        raise HTTPException(status_code=404, detail="Event application not found")

    current = (app_row.reviewed_status or "").lower().strip()
    if current != "pending":
        raise HTTPException(status_code=400, detail="Application has already been reviewed")

    decision = (req.decision or "").lower().strip()
    if decision not in ("approved", "rejected"):
        raise HTTPException(status_code=400, detail="decision must be 'approved' or 'rejected'")

    reviewer_id = (req.reviewed_by or "").strip()
    reviewer = db.query(User).filter(User.userID == reviewer_id).first()
    if not reviewer:
        raise HTTPException(status_code=404, detail="Reviewer user not found")

    if decision == "rejected":
        remarks = (req.admin_remarks or "").strip()
        if not remarks:
            raise HTTPException(
                status_code=400,
                detail="admin_remarks is required when rejecting an application",
            )

    now = datetime.utcnow()

    if decision == "rejected":
        app_row.reviewed_status = "Rejected"
        app_row.reviewed_on = now
        app_row.reviewed_by = reviewer_id
        app_row.admin_remarks = (req.admin_remarks or "").strip()
        db.commit()
        db.refresh(app_row)
        return {
            "ok": True,
            "application_id": app_row.eventApplicationID,
            "reviewed_status": "rejected",
            "event_id": None,
        }

    # approved — validate poster & category still exist
    poster = db.query(User).filter(User.userID == app_row.eventPosterID).first()
    if not poster:
        raise HTTPException(status_code=404, detail="Event poster (user) not found")
    category = db.query(Category).filter(Category.categoryID == app_row.categoryID).first()
    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    if app_row.end_datetime <= app_row.start_datetime:
        raise HTTPException(status_code=400, detail="End time must be after start time")

    cap = app_row.capacity
    if cap is None or cap < 1:
        cap = 50

    lat = app_row.latitude
    lng = app_row.longitude

    new_id = _next_event_id(db)
    event = Event(
        eventID=new_id,
        eventPosterID=app_row.eventPosterID,
        categoryID=app_row.categoryID,
        title=app_row.title.strip(),
        description=app_row.description.strip() if app_row.description else None,
        location=app_row.location.strip(),
        postal_code=(app_row.postal_code or "").strip() or None,
        latitude=lat,
        longitude=lng,
        start_datetime=app_row.start_datetime,
        end_datetime=app_row.end_datetime,
        capacity=int(cap),
        status="Published",
    )
    db.add(event)
    db.flush()
    db.add(EventCategory(eventID=event.eventID, categoryID=app_row.categoryID))

    app_row.reviewed_status = "Approved"
    app_row.reviewed_on = now
    app_row.reviewed_by = reviewer_id
    app_row.admin_remarks = None

    db.commit()
    db.refresh(app_row)
    db.refresh(event)

    return {
        "ok": True,
        "application_id": app_row.eventApplicationID,
        "reviewed_status": "approved",
        "event_id": event.eventID,
    }
