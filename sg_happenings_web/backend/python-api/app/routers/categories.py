from fastapi import APIRouter
from app.schemas import CategoryCreate
from app.data import CATEGORIES

router = APIRouter(prefix="/categories", tags=["categories"])


@router.get("")
def list_categories():
    """List all categories."""
    return {"categories": CATEGORIES}


@router.post("")
def create_category(req: CategoryCreate):
    """Create a new category."""
    new_id = f"ID-{len(CATEGORIES) + 1:02d}"
    new_cat = {
        "id": new_id,
        "name": req.name,
        "description": req.description,
        "created_by": "System",
        "created_on": "Now",
    }
    CATEGORIES.append(new_cat)
    return {"category": new_cat}
