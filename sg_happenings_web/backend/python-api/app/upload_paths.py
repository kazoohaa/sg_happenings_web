"""On-disk paths for user uploads (served under /static/...)."""

from pathlib import Path

# python-api/uploads/event_media
UPLOAD_EVENT_MEDIA_DIR = Path(__file__).resolve().parent.parent / "uploads" / "event_media"
