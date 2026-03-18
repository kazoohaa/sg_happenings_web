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


class Category(Base):
    __tablename__ = "categories"

    categoryID = Column(String, primary_key=True, index=True)
    name = Column(String, nullable=False, unique=True)
    description = Column(Text, nullable=True)
    created_by = Column(String, ForeignKey("users.userID"), nullable=True)
    created_on = Column(DateTime, default=datetime.utcnow)

    events = relationship("Event", back_populates="category")
    creator = relationship("User")


class Event(Base):
    __tablename__ = "events"

    eventID = Column(String, primary_key=True, index=True)
    eventPosterID = Column(String, ForeignKey("users.userID"), nullable=False)
    categoryID = Column(String, ForeignKey("categories.categoryID"), nullable=False)

    title = Column(String, nullable=False)
    description = Column(Text, nullable=True)
    location = Column(String, nullable=False)

    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)

    start_time = Column(DateTime, nullable=False)
    end_time = Column(DateTime, nullable=False)

    capacity = Column(Integer, nullable=False)
    status = Column(String, nullable=False, default="Pending")

    created_on = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    event_poster = relationship("User", back_populates="events")
    category = relationship("Category", back_populates="events")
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
    mediaType = Column(String, nullable=False)
    mediaURL = Column(String, nullable=False)

    event = relationship("Event", back_populates="event_media")