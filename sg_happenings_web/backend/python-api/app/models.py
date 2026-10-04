from sqlalchemy import Column, String, Integer, Float, ForeignKey, Text, DateTime
from sqlalchemy.orm import relationship
from datetime import datetime

from app.database import Base


class User(Base):
    __tablename__ = "users"

    userID = Column(String, primary_key=True, index=True)  # "ID-01"
    username = Column(String, nullable=False, unique=True)
    name = Column(String, nullable=False)
    email = Column(String, unique=True, index=True, nullable=False)
    role = Column(String, nullable=False, default="User")
    created_on = Column(DateTime, default=datetime.utcnow)
    status = Column(String, nullable=False, default="Active")
    password_hash = Column(String, nullable=False)

    events = relationship("Event", back_populates="event_poster")
    applications = relationship("EventPosterApplication", foreign_keys="EventPosterApplication.userID", back_populates="user")
    reviewed_applications = relationship("EventPosterApplication", foreign_keys="EventPosterApplication.reviewed_by", back_populates="reviewer")
    submitted_event_applications = relationship(
        "EventApplication",
        foreign_keys="EventApplication.eventPosterID",
        back_populates="poster",
    )
    reviewed_event_applications = relationship(
        "EventApplication",
        foreign_keys="EventApplication.reviewed_by",
        back_populates="reviewer",
    )


class Category(Base):
    __tablename__ = "categories"

    categoryID = Column(String, primary_key=True, index=True)
    name = Column(String, nullable=False, unique=True)
    description = Column(Text, nullable=True)
    created_by = Column(String, ForeignKey("users.userID"), nullable=True)
    created_on = Column(DateTime, default=datetime.utcnow)

    events = relationship("Event", back_populates="category")
    creator = relationship("User")
    event_applications = relationship("EventApplication", back_populates="category")


class EventCategory(Base):
    """Many-to-many link between events and categories (order: primary = events.categoryID first)."""

    __tablename__ = "event_category"

    eventID = Column(String, ForeignKey("events.eventID", ondelete="CASCADE"), primary_key=True)
    categoryID = Column(String, ForeignKey("categories.categoryID"), primary_key=True)

    event = relationship("Event", back_populates="event_category_links")


class Event(Base):
    __tablename__ = "events"

    eventID = Column(String, primary_key=True, index=True)
    eventPosterID = Column(String, ForeignKey("users.userID"), nullable=False)
    categoryID = Column(String, ForeignKey("categories.categoryID"), nullable=False)

    title = Column(String, nullable=False)
    description = Column(Text, nullable=True)
    location = Column(String, nullable=False)
    postal_code = Column(String, nullable=True)

    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)

    start_datetime = Column(DateTime, nullable=False)
    end_datetime = Column(DateTime, nullable=False)

    capacity = Column(Integer, nullable=False)
    status = Column(String, nullable=False, default="Published")

    created_on = Column(DateTime, default=datetime.utcnow)
    updated_on = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    event_poster = relationship("User", back_populates="events")
    category = relationship("Category", back_populates="events")
    event_category_links = relationship(
        "EventCategory",
        back_populates="event",
        cascade="all, delete-orphan",
    )
    event_media = relationship("EventMedia", back_populates="event", cascade="all, delete-orphan")


class EventPosterApplication(Base):
    __tablename__ = "event_poster_applications"

    eventPosterApplicationID = Column(String, primary_key=True, index=True)
    userID = Column(String, ForeignKey("users.userID"), nullable=False)

    organization = Column(String, nullable=True)
    website = Column(String, nullable=True)
    description = Column(Text, nullable=True)

    created_on = Column(DateTime, default=datetime.utcnow)
    reviewed_on = Column(DateTime, nullable=True)
    reviewed_by = Column(String, ForeignKey("users.userID"), nullable=True)
    status = Column(String, nullable=False, default="Pending")

    user = relationship("User", foreign_keys=[userID], back_populates="applications")
    reviewer = relationship("User", foreign_keys=[reviewed_by], back_populates="reviewed_applications")


class EventMedia(Base):
    __tablename__ = "event_media"

    eventMediaID = Column(String, primary_key=True, index=True)
    eventID = Column(String, ForeignKey("events.eventID"), nullable=False)
    mediaURL = Column(String, nullable=False)

    event = relationship("Event", back_populates="event_media")

class EventApplication(Base):
    __tablename__ = "event_applications"

    eventApplicationID = Column(String, primary_key=True, index=True)
    eventPosterID = Column(String, ForeignKey("users.userID"), nullable=False)
    categoryID = Column(String, ForeignKey("categories.categoryID"), nullable=False)

    title = Column(String, nullable=False)
    description = Column(Text, nullable=False)
    location = Column(String, nullable=False)
    postal_code = Column(String, nullable=True)
    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)

    start_datetime = Column(DateTime, nullable=False)
    end_datetime = Column(DateTime, nullable=False)
    capacity = Column(Integer, nullable=True)

    reviewed_status = Column(String, nullable=False, default="Pending")
    admin_remarks = Column(Text, nullable=True)

    reviewed_by = Column(String, ForeignKey("users.userID"), nullable=True)
    reviewed_on = Column(DateTime, nullable=True)

    created_on = Column(DateTime, default=datetime.utcnow, nullable=False)
    updated_on = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow, nullable=False)

    # Relationships
    poster = relationship("User", foreign_keys=[eventPosterID], back_populates="submitted_event_applications")
    reviewer = relationship("User", foreign_keys=[reviewed_by], back_populates="reviewed_event_applications")
    category = relationship("Category", back_populates="event_applications")
    media = relationship("EventApplicationMedia", back_populates="event_application", cascade="all, delete-orphan")

class EventApplicationMedia(Base):
    __tablename__ = "event_application_media"

    eventApplicationMediaID = Column(String, primary_key=True, index=True)
    eventApplicationID = Column(String, ForeignKey("event_applications.eventApplicationID"), nullable=False)
    mediaURL = Column(String, nullable=False)

    event_application = relationship("EventApplication", back_populates="media")