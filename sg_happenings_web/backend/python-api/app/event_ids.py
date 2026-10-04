"""Stable human-readable primary keys for ``events`` (``EVT-NNN``)."""

from __future__ import annotations

from sqlalchemy.orm import Session

from app.models import Event


def next_evt_event_id(db: Session) -> str:
    """
    Next ``EVT-NNN`` id.

    ``count() + 1`` is unsafe: deleted rows or non-contiguous IDs can suggest an id that
    already exists (e.g. six rows but ``EVT-007`` is taken).
    """
    max_n = 0
    for (eid,) in db.query(Event.eventID).all():
        e = (eid or "").strip()
        if len(e) < 5 or e[:4].upper() != "EVT-":
            continue
        suf = e[4:].strip()
        try:
            max_n = max(max_n, int(suf))
        except ValueError:
            continue

    n = max_n + 1
    while True:
        candidate = f"EVT-{n:03d}"
        exists = db.query(Event).filter(Event.eventID == candidate).first()
        if not exists:
            return candidate
        n += 1
