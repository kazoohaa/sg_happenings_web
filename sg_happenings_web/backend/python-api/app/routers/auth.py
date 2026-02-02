from datetime import datetime, timedelta
from fastapi import APIRouter, HTTPException
from jose import JWTError, jwt
from passlib.context import CryptContext

from app.config import SECRET_KEY, ALGORITHM, ACCESS_TOKEN_EXPIRE_MINUTES
from app.schemas import LoginRequest, RegisterRequest
from app.data import USERS

router = APIRouter(prefix="/auth", tags=["auth"])
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")


def _create_token(data: dict) -> str:
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)


@router.post("/login")
def login(req: LoginRequest):
    """Login with email and password. Returns token and user info."""
    email_lower = req.email.lower().strip()
    for user in USERS:
        if user["email"].lower() == email_lower:
            # For demo: accept any password. In production, verify with pwd_context.verify()
            user_out = {
                "id": user["id"],
                "name": user["name"],
                "email": user["email"],
                "role": user["role"],
                "created_on": user["created_on"],
                "status": user["status"],
            }
            token = _create_token({"sub": user["email"], "role": user["role"]})
            return {"token": token, "user": user_out}
    raise HTTPException(status_code=401, detail="Invalid email or password")


@router.post("/register")
def register(req: RegisterRequest):
    """Register a new user."""
    email_lower = req.email.lower().strip()
    for user in USERS:
        if user["email"].lower() == email_lower:
            raise HTTPException(status_code=400, detail="Email already registered")
    # In-memory: we don't persist. Return success with mock user.
    new_id = f"ID-{len(USERS) + 1:02d}"
    user_out = {
        "id": new_id,
        "name": req.name,
        "email": req.email,
        "role": req.role,
        "created_on": datetime.now().strftime("%d %B"),
        "status": "Active",
    }
    token = _create_token({"sub": req.email, "role": req.role})
    return {"token": token, "user": user_out}
