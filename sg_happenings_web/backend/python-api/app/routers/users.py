from fastapi import APIRouter, Depends, HTTPException
from passlib.context import CryptContext
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.schemas import UserCreate
from app.database import get_db
from app.models import User

router = APIRouter(prefix="/users", tags=["users"])

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")


def _user_out(u: User):
    return {
        "id": u.userID,
        "name": u.name,
        "email": u.email,
        "role": u.role,
        "created_on": u.created_on.strftime("%d %B") if u.created_on else None,
        "status": u.status,
    }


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
    db.commit()
    db.refresh(user)

    return {"user": _user_out(user)}
