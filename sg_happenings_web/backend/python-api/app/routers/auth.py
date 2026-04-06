from datetime import datetime, timedelta
from fastapi import APIRouter, Depends, HTTPException
from jose import jwt
from passlib.context import CryptContext
from passlib.exc import UnknownHashError
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.config import SECRET_KEY, ALGORITHM, ACCESS_TOKEN_EXPIRE_MINUTES
from app.schemas import LoginRequest, RegisterRequest
from app.database import get_db
from app.models import User

router = APIRouter(prefix="/auth", tags=["auth"])
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")


def _create_token(data: dict) -> str:
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)


@router.post("/login")
def login(req: LoginRequest, db: Session = Depends(get_db)):
    """Login with username and password. Returns token and user info."""
    username_lower = req.username.lower().strip()

    user = db.query(User).filter(func.lower(User.username) == username_lower).first()
    if not user:
        raise HTTPException(status_code=401, detail="Invalid username or password")

    try:
        ok = pwd_context.verify(req.password, user.password_hash)
    except UnknownHashError:
        ok = False
    if not ok:
        raise HTTPException(status_code=401, detail="Invalid username or password")

    created_on = user.created_on.strftime("%d %B") if user.created_on else None
    user_out = {
        "id": user.userID,
        "name": user.name,
        "email": user.email,
        "role": user.role,
        "created_on": created_on,
        "status": user.status,
    }
    token = _create_token({"sub": user.username, "role": user.role})
    return {"token": token, "user": user_out}


@router.post("/register")
def register(req: RegisterRequest, db: Session = Depends(get_db)):
    """Register a new user."""
    email_lower = req.email.lower().strip()
    username_lower = req.name.lower().strip()

    existing = db.query(User).filter(func.lower(User.email) == email_lower).first()
    if existing:
        raise HTTPException(status_code=400, detail="Email already registered")

    existing_username = db.query(User).filter(func.lower(User.username) == username_lower).first()
    if existing_username:
        raise HTTPException(status_code=400, detail="Username already registered")

    # Create a stable-ish ID like the in-memory demo data.
    new_id = f"ID-{db.query(User).count() + 1:02d}"
    password_hash = pwd_context.hash(req.password)

    user = User(
        userID=new_id,
        username=req.name.strip(),
        name=req.name.strip(),
        email=req.email.strip(),
        role=req.role,
        password_hash=password_hash,
    )
    db.add(user)
    db.commit()
    db.refresh(user)

    created_on = user.created_on.strftime("%d %B") if user.created_on else None
    user_out = {
        "id": user.userID,
        "name": user.name,
        "email": user.email,
        "role": user.role,
        "created_on": created_on,
        "status": user.status,
    }
    token = _create_token({"sub": user.username, "role": user.role})
    return {"token": token, "user": user_out}
