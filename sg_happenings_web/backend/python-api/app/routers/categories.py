from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.schemas import CategoryCreate
from app.database import get_db
from app.models import Category

router = APIRouter(prefix="/categories", tags=["categories"])


@router.get("")
def list_categories(db: Session = Depends(get_db)):
    """List all categories."""
    categories = db.query(Category).order_by(Category.created_on.asc()).all()
    out = []
    for c in categories:
        created_on = c.created_on.strftime("%d %B") if c.created_on else None
        out.append(
            {
                "id": c.categoryID,
                "name": c.name,
                "description": c.description,
                "created_by": c.created_by or "System",
                "created_on": created_on,
            }
        )
    return {"categories": out}


@router.post("")
def create_category(req: CategoryCreate, db: Session = Depends(get_db)):
    """Create a new category."""
    name_normalized = req.name.strip()
    existing = db.query(Category).filter(func.lower(Category.name) == name_normalized.lower()).first()
    if existing:
        raise HTTPException(status_code=400, detail="Category already exists")

    new_id = f"ID-{db.query(Category).count() + 1:02d}"

    category = Category(
        categoryID=new_id,
        name=name_normalized,
        description=req.description,
        # Avoid FK issues: created_by expects a valid users.userID.
        created_by=None,
    )
    db.add(category)
    db.commit()
    db.refresh(category)

    created_on = category.created_on.strftime("%d %B") if category.created_on else None
    return {
        "category": {
            "id": category.categoryID,
            "name": category.name,
            "description": category.description,
            "created_by": "System",
            "created_on": created_on,
        }
    }
