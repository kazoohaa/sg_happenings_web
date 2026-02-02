from fastapi import APIRouter
from app.schemas import UserCreate
from app.data import USERS

router = APIRouter(prefix="/users", tags=["users"])


def _user_out(u):
    return {
        "id": u["id"],
        "name": u["name"],
        "email": u["email"],
        "role": u["role"],
        "created_on": u["created_on"],
        "status": u["status"],
    }


@router.get("")
def list_users():
    """List all users (without password)."""
    return {"users": [_user_out(u) for u in USERS]}


@router.post("")
def create_user(req: UserCreate):
    """Create a new user."""
    email_lower = req.email.lower().strip()
    for u in USERS:
        if u["email"].lower() == email_lower:
            from fastapi import HTTPException
            raise HTTPException(status_code=400, detail="Email already registered")
    new_id = f"ID-{len(USERS) + 1:02d}"
    new_user = {
        "id": new_id,
        "name": req.name,
        "email": req.email,
        "role": req.role,
        "created_on": "Now",
        "status": "Active",
        "password_hash": "",
    }
    USERS.append(new_user)
    return {"user": _user_out(new_user)}
