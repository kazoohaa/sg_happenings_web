from datetime import datetime

from pydantic import BaseModel, Field


class LoginRequest(BaseModel):
    username: str
    password: str


class RegisterRequest(BaseModel):
    name: str
    email: str
    password: str
    role: str = "User"


class CategoryCreate(BaseModel):
    name: str
    description: str


class UserCreate(BaseModel):
    username: str
    name: str
    email: str
    password: str
    role: str = "User"


class UserReplace(BaseModel):
    """Full user update from admin UI; empty password keeps the current hash."""

    username: str
    name: str
    email: str
    role: str
    status: str
    password: str = ""


class CategoryReplace(BaseModel):
    name: str
    description: str


class EventCreate(BaseModel):
    event_poster_id: str
    category_id: str = ""
    category_ids: list[str] = Field(default_factory=list)
    title: str
    description: str | None = None
    location: str
    postal_code: str | None = None
    latitude: float | None = None
    longitude: float | None = None
    start_time: datetime
    end_time: datetime
    capacity: int = Field(gt=0)
    status: str = "Published"
    media_urls: list[str] = Field(default_factory=list)


class EventReplace(BaseModel):
    """Full event update from admin UI."""

    event_poster_id: str
    category_id: str = ""
    category_ids: list[str] = Field(default_factory=list)
    title: str
    description: str | None = None
    location: str
    postal_code: str | None = None
    latitude: float | None = None
    longitude: float | None = None
    start_time: datetime
    end_time: datetime
    capacity: int = Field(gt=0)
    status: str = "Published"
    media_urls: list[str] = Field(default_factory=list)


class EventStatusUpdate(BaseModel):
    status: str


class EventPosterStatusUpdate(BaseModel):
    """Approve or reject an event poster application (admin)."""

    status: str  # "approved" | "rejected"
    reviewed_by: str = Field(..., min_length=1, description="Admin user id (users.userID)")


class EventPosterApplicationCreate(BaseModel):
    """Create an event poster application (mobile/user)."""

    organization: str | None = None
    website: str | None = None
    description: str | None = None


class EventApplicationReview(BaseModel):
    """Approve or reject an event application (admin). Approving creates a published event."""

    decision: str  # "approved" | "rejected"
    reviewed_by: str = Field(..., min_length=1, description="Admin user id (users.userID)")
    admin_remarks: str | None = None  # required body text when decision is rejected (validated in router)


class EventApplicationCreate(BaseModel):
    """Create a pending event application with optional media URLs."""

    event_poster_id: str = Field(..., min_length=1, description="users.userID of the poster")
    category_id: str = Field(..., min_length=1)
    title: str = Field(..., min_length=1)
    description: str = ""
    location: str = Field(..., min_length=1)
    postal_code: str | None = None
    latitude: float | None = None
    longitude: float | None = None
    start_datetime: datetime
    end_datetime: datetime
    capacity: int | None = Field(default=None, gt=0)
    media_urls: list[str] = Field(default_factory=list)


class EventApplicationReplace(BaseModel):
    """Replace a **pending** event application (same fields as create)."""

    event_poster_id: str = Field(..., min_length=1)
    category_id: str = Field(..., min_length=1)
    title: str = Field(..., min_length=1)
    description: str = ""
    location: str = Field(..., min_length=1)
    postal_code: str | None = None
    latitude: float | None = None
    longitude: float | None = None
    start_datetime: datetime
    end_datetime: datetime
    capacity: int | None = Field(default=None, gt=0)
    media_urls: list[str] = Field(default_factory=list)
