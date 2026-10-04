from fastapi import APIRouter, Depends, HTTPException
from passlib.context import CryptContext
from sqlalchemy import func
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.schemas import UserCreate, UserReplace
from app.database import get_db
from app.deps import get_current_user
from app.models import User, Event, Category, EventPosterApplication
from app.user_response import user_public_dict

router = APIRouter(prefix="/users", tags=["users"])

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")


def _user_out(u: User):
    return user_public_dict(u)


@router.get("/me")
def read_users_me(current_user: User = Depends(get_current_user)):
    """Current user from JWT (``Authorization: Bearer <token>``)."""
    return _user_out(current_user)


@router.get("")
def list_users(db: Session = Depends(get_db)):
    """List all users (without password)."""
    users = db.query(User).order_by(User.userID.asc()).all()
    return {"users": [_user_out(u) for u in users]}


@router.post("")
def create_user(req: UserCreate, db: Session = Depends(get_db)):
    """Create a new user."""
    email_normalized = req.email.lower().strip()
    username_normalized = req.username.lower().strip()

    existing_email = db.query(User).filter(func.lower(User.email) == email_normalized).first()
    if existing_email:
        raise HTTPException(status_code=400, detail="Email already registered")

    existing_username = db.query(User).filter(func.lower(User.username) == username_normalized).first()
    if existing_username:
        raise HTTPException(status_code=400, detail="Username already registered")

    new_id = f"ID-{db.query(User).count() + 1:02d}"
    password_hash = pwd_context.hash(req.password)

    user = User(
        userID=new_id,
        username=req.username.strip(),
        name=req.name.strip(),
        email=req.email.strip(),
        role=req.role,
        status="Active",
        password_hash=password_hash,
    )
    db.add(user)
    try:
        db.commit()
        db.refresh(user)
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail="Username or email is already registered",
        )

    return {"user": _user_out(user)}


@router.put("/{user_id}")
def update_user(user_id: str, req: UserReplace, db: Session = Depends(get_db)):
    """Replace user profile fields; set password only when a non-empty value is sent."""
    user = db.query(User).filter(User.userID == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    username_normalized = req.username.lower().strip()
    email_normalized = req.email.lower().strip()

    other = db.query(User).filter(User.userID != user_id, func.lower(User.username) == username_normalized).first()
    if other:
        raise HTTPException(status_code=400, detail="Username already taken")

    other_email = db.query(User).filter(User.userID != user_id, func.lower(User.email) == email_normalized).first()
    if other_email:
        raise HTTPException(status_code=400, detail="Email already registered")

    user.username = req.username.strip()
    user.name = req.name.strip()
    user.email = req.email.strip()
    user.role = req.role.strip()
    user.status = req.status.strip()
    if req.password.strip():
        user.password_hash = pwd_context.hash(req.password)

    try:
        db.commit()
        db.refresh(user)
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail="Username or email is already registered",
        )
    return {"user": _user_out(user)}


@router.delete("/{user_id}")
def delete_user(user_id: str, db: Session = Depends(get_db)):
    """Delete a user if they are not blocking FKs (events they post, applications they filed)."""
    user = db.query(User).filter(User.userID == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    event_count = db.query(Event).filter(Event.eventPosterID == user_id).count()
    if event_count:
        raise HTTPException(
            status_code=409,
            detail=f"Cannot delete user: they are listed as poster for {event_count} event(s). Reassign or delete those events first.",
        )

    app_count = db.query(EventPosterApplication).filter(EventPosterApplication.userID == user_id).count()
    if app_count:
        raise HTTPException(
            status_code=409,
            detail="Cannot delete user: they have event poster application(s). Remove or reassign those first.",
        )

    db.query(EventPosterApplication).filter(EventPosterApplication.reviewed_by == user_id).update(
        {EventPosterApplication.reviewed_by: None},
        synchronize_session=False,
    )
    db.query(Category).filter(Category.created_by == user_id).update(
        {Category.created_by: None},
        synchronize_session=False,
    )

    db.delete(user)
    db.commit()
    return {"ok": True}
