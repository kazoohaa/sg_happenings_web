from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.database import get_db
from app.deps import get_current_user
from app.models import EventPosterApplication, User
from app.schemas import EventPosterApplicationCreate, EventPosterStatusUpdate

router = APIRouter(prefix="/event-posters", tags=["event-posters"])

_ROLE_EVENT_POSTER = "Event Poster"
_ROLE_USER = "User"
_ROLE_ADMIN = "Admin"


def _next_event_poster_application_id(db: Session) -> str:
    """
    Primary key for ``event_poster_applications``.
    Uses a stable readable format and avoids collisions if rows were deleted.
    """
    n = int(db.query(EventPosterApplication).count() or 0) + 1
    while True:
        candidate = f"EPA-{n:03d}"
        exists = (
            db.query(EventPosterApplication)
            .filter(EventPosterApplication.eventPosterApplicationID == candidate)
            .first()
        )
        if not exists:
            return candidate
        n += 1


def _apply_user_role_for_poster_decision(user: User, decision: str) -> None:
    """On approve → Event Poster; on reject → User. Admins are unchanged."""
    if user.role == _ROLE_ADMIN:
        return
    if decision == "approved":
        user.role = _ROLE_EVENT_POSTER
    else:
        user.role = _ROLE_USER


@router.get("")
def list_event_posters(db: Session = Depends(get_db)):
    """List event poster applications. Includes pending_count for dashboard."""
    rows = (
        db.query(EventPosterApplication, User)
        .join(User, EventPosterApplication.userID == User.userID)
        .order_by(EventPosterApplication.created_on.asc())
        .all()
    )

    reviewer_ids = {
        (app_row.reviewed_by or "").strip()
        for app_row, _ in rows
        if (app_row.reviewed_by or "").strip()
    }
    reviewer_names: dict[str, str] = {}
    if reviewer_ids:
        for ru in db.query(User).filter(User.userID.in_(reviewer_ids)).all():
            reviewer_names[ru.userID] = ru.name or ""

    out = []
    pending_count = 0
    for app_row, user in rows:
        status = (app_row.status or "").lower()
        created_on = app_row.created_on.strftime("%d %B") if app_row.created_on else None
        if status == "pending":
            pending_count += 1

        rid = (app_row.reviewed_by or "").strip()
        reviewed_on = app_row.reviewed_on.strftime("%d %B") if app_row.reviewed_on else ""
        reviewer_name = reviewer_names.get(rid, "") if rid else ""

        out.append(
            {
                "id": app_row.eventPosterApplicationID,
                "user_id": app_row.userID,
                "name": user.name,
                "email": user.email,
                "organization": app_row.organization,
                "website": app_row.website,
                "description": app_row.description,
                "created_on": created_on,
                "status": status,
                "reviewed_on": reviewed_on,
                "reviewed_by": rid,
                "reviewer_name": reviewer_name,
            }
        )
    return {
        "event_posters": out,
        "pending_count": pending_count,
    }


@router.post("")
def create_event_poster_application(
    req: EventPosterApplicationCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Create an ``event_poster_applications`` row for the logged-in user.
    Rejects if a pending application already exists for this user.
    """
    uid = (current_user.userID or "").strip()
    if not uid:
        raise HTTPException(status_code=401, detail="Unauthorized")

    existing_pending = (
        db.query(EventPosterApplication)
        .filter(EventPosterApplication.userID == uid)
        .filter(EventPosterApplication.status.ilike("pending"))
        .first()
    )
    if existing_pending:
        raise HTTPException(status_code=409, detail="You already have a pending event poster application")

    now = datetime.utcnow()
    app_row = EventPosterApplication(
        eventPosterApplicationID=_next_event_poster_application_id(db),
        userID=uid,
        organization=(req.organization or "").strip() or None,
        website=(req.website or "").strip() or None,
        description=(req.description or "").strip() or None,
        created_on=now,
        reviewed_on=None,
        reviewed_by=None,
        status="Pending",
    )
    db.add(app_row)
    db.commit()
    db.refresh(app_row)

    user = db.query(User).filter(User.userID == uid).first()
    return {"event_poster": _serialize_application(app_row, user or current_user, db)}


def _serialize_application(app_row: EventPosterApplication, user: User, db: Session) -> dict:
    status = (app_row.status or "").lower()
    created_on = app_row.created_on.strftime("%d %B") if app_row.created_on else None
    reviewed_on = app_row.reviewed_on.strftime("%d %B") if app_row.reviewed_on else ""
    reviewed_by_id = (app_row.reviewed_by or "").strip()
    reviewer_name = ""
    if reviewed_by_id:
        ru = db.query(User).filter(User.userID == reviewed_by_id).first()
        reviewer_name = ru.name if ru else ""
    return {
        "id": app_row.eventPosterApplicationID,
        "user_id": app_row.userID,
        "name": user.name,
        "email": user.email,
        "organization": app_row.organization,
        "website": app_row.website,
        "description": app_row.description,
        "created_on": created_on,
        "status": status,
        "user_role": user.role,
        "reviewed_on": reviewed_on,
        "reviewed_by": reviewed_by_id,
        "reviewer_name": reviewer_name,
    }


@router.patch("/{application_id}")
def update_event_poster_status(
    application_id: str,
    req: EventPosterStatusUpdate,
    db: Session = Depends(get_db),
):
    """
    Approve or reject a pending application.
    - Approved: applicant's role becomes Event Poster (unless Admin).
    - Rejected: applicant's role stays User (unless Admin).
    """
    app_row = (
        db.query(EventPosterApplication)
        .filter(EventPosterApplication.eventPosterApplicationID == application_id)
        .first()
    )
    if not app_row:
        raise HTTPException(status_code=404, detail="Application not found")

    current = (app_row.status or "").lower().strip()
    if current != "pending":
        raise HTTPException(
            status_code=400,
            detail="Only pending applications can be approved or rejected",
        )

    decision = (req.status or "").lower().strip()
    if decision not in ("approved", "rejected"):
        raise HTTPException(status_code=400, detail="status must be 'approved' or 'rejected'")

    reviewer_id = (req.reviewed_by or "").strip()
    reviewer = db.query(User).filter(User.userID == reviewer_id).first()
    if not reviewer:
        raise HTTPException(status_code=404, detail="Reviewer user not found")

    applicant = db.query(User).filter(User.userID == app_row.userID).first()
    if not applicant:
        raise HTTPException(status_code=404, detail="Applicant user not found")

    app_row.status = "Approved" if decision == "approved" else "Rejected"
    app_row.reviewed_on = datetime.utcnow()
    app_row.reviewed_by = reviewer_id

    _apply_user_role_for_poster_decision(applicant, decision)

    db.commit()
    db.refresh(app_row)
    db.refresh(applicant)

    return {
        "event_poster": _serialize_application(app_row, applicant, db),
    }
