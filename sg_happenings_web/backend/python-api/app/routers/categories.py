from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.schemas import CategoryCreate, CategoryReplace
from app.database import get_db
from app.models import Category, Event, EventCategory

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


@router.put("/{category_id}")
def update_category(category_id: str, req: CategoryReplace, db: Session = Depends(get_db)):
    category = db.query(Category).filter(Category.categoryID == category_id).first()
    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    name_normalized = req.name.strip()
    other = (
        db.query(Category)
        .filter(
            Category.categoryID != category_id,
            func.lower(Category.name) == name_normalized.lower(),
        )
        .first()
    )
    if other:
        raise HTTPException(status_code=400, detail="Another category already uses this name")

    category.name = name_normalized
    category.description = (req.description.strip() or None)

    db.commit()
    db.refresh(category)

    created_on = category.created_on.strftime("%d %B") if category.created_on else None
    return {
        "category": {
            "id": category.categoryID,
            "name": category.name,
            "description": category.description,
            "created_by": category.created_by or "System",
            "created_on": created_on,
        }
    }


@router.delete("/{category_id}")
def delete_category(category_id: str, db: Session = Depends(get_db)):
    """Delete a category if no events reference it."""
    category = db.query(Category).filter(Category.categoryID == category_id).first()
    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    eids_primary = {r[0] for r in db.query(Event.eventID).filter(Event.categoryID == category_id).all()}
    eids_linked = {r[0] for r in db.query(EventCategory.eventID).filter(EventCategory.categoryID == category_id).all()}
    n_events = len(eids_primary | eids_linked)
    if n_events:
        raise HTTPException(
            status_code=409,
            detail=f"Cannot delete category: {n_events} event(s) use this category. Reassign or delete those events first.",
        )

    db.delete(category)
    db.commit()
    return {"ok": True}
