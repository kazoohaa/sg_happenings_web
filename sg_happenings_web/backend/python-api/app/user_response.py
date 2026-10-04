"""Consistent public JSON for ``User`` (``users.userID`` for FKs like ``event_poster_id``)."""

from app.models import User


def user_public_dict(u: User) -> dict:
    """Same primary key string everywhere: ``ID-04`` etc."""
    uid = u.userID
    return {
        "id": uid,
        "user_id": uid,
        "userID": uid,
        "userId": uid,
        "username": u.username,
        "name": u.name,
        "email": u.email,
        "role": u.role,
        "created_on": u.created_on.strftime("%d %B") if u.created_on else None,
        "status": u.status,
    }
