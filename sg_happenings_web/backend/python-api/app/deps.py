"""Shared FastAPI dependencies (auth, DB helpers)."""

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jose import JWTError, jwt
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.config import ALGORITHM, SECRET_KEY
from app.database import get_db
from app.models import User

security = HTTPBearer()


def _normalize_jwt_token(raw: str) -> str:
    """Strip accidental ``Bearer `` prefix (e.g. Swagger adds it; user pastes ``Bearer eyJ...``)."""
    s = (raw or "").strip()
    while s.lower().startswith("bearer "):
        s = s[7:].strip()
    return s


def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db),
) -> User:
    """
    Resolve the logged-in user from ``Authorization: Bearer <JWT>``.
    Token ``sub`` claim must match ``users.username`` (same as login).
    """
    token = _normalize_jwt_token(credentials.credentials)
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    except JWTError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Could not validate credentials",
            headers={"WWW-Authenticate": "Bearer"},
        )
    username = payload.get("sub")
    if not username or not isinstance(username, str):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid token payload",
            headers={"WWW-Authenticate": "Bearer"},
        )
    user = (
        db.query(User)
        .filter(func.lower(User.username) == username.lower().strip())
        .first()
    )
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User not found",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return user
