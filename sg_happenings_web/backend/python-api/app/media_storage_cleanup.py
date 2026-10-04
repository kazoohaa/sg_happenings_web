"""
Best-effort deletion of files we uploaded (S3 or local static) when events/media rows go away.

External URLs (e.g. pasted links) are never touched. Failures are logged only.
"""

from __future__ import annotations

import logging
import os
import re
from urllib.parse import unquote, urlparse

import boto3
from botocore.exceptions import BotoCoreError, ClientError
from dotenv import load_dotenv

from app.upload_paths import UPLOAD_EVENT_MEDIA_DIR

load_dotenv()

log = logging.getLogger(__name__)

# Matches objects created by uploads router: uuid4().hex + extension
_SAFE_OBJECT_TAIL_RE = re.compile(r"^[a-f0-9]{32}\.[a-z0-9]{2,5}$", re.I)


def _event_media_prefix() -> str:
    return (os.getenv("S3_EVENT_MEDIA_PREFIX") or "event_media").strip().strip("/")


def _s3_bucket() -> str:
    return os.getenv("S3_BUCKET", "").strip()


def _s3_region() -> str:
    return (
        os.getenv("AWS_REGION")
        or os.getenv("AWS_DEFAULT_REGION")
        or "ap-southeast-1"
    ).strip()


def _key_under_prefix_is_safe(key: str) -> bool:
    prefix = _event_media_prefix()
    if not prefix or not key.startswith(prefix + "/"):
        return False
    tail = key[len(prefix) + 1 :]
    return bool(_SAFE_OBJECT_TAIL_RE.match(tail))


def _managed_s3_key(url: str) -> str | None:
    """Return S3 object key if this URL targets our bucket and managed prefix."""
    bucket = _s3_bucket()
    if not bucket:
        return None

    parsed = urlparse(url.strip())
    path = unquote(parsed.path.lstrip("/"))
    if not path or not _key_under_prefix_is_safe(path):
        return None

    custom = os.getenv("S3_PUBLIC_BASE_URL", "").strip().rstrip("/")
    if custom:
        u = url.strip()
        if not u.lower().startswith(custom.lower() + "/"):
            return None
        return path

    host = parsed.netloc.lower()
    b = bucket.lower()
    if host == f"{b}.s3.amazonaws.com":
        return path
    if host.startswith(f"{b}.s3.") and host.endswith(".amazonaws.com"):
        return path
    return None


def _managed_local_name(url: str) -> str | None:
    marker = "/static/event_media/"
    if marker not in url:
        return None
    part = url.split(marker, 1)[1].split("?")[0].strip()
    if "/" in part or not part:
        return None
    part = unquote(part)
    if not _SAFE_OBJECT_TAIL_RE.match(part):
        return None
    return part


def try_delete_managed_stored_url(url: str) -> None:
    """Delete backing file for URLs from this app's upload flow only. Never raises."""
    url = (url or "").strip()
    if not url:
        return

    key = _managed_s3_key(url)
    bucket = _s3_bucket()
    if key and bucket:
        try:
            client = boto3.client("s3", region_name=_s3_region())
            client.delete_object(Bucket=bucket, Key=key)
        except (ClientError, BotoCoreError) as e:
            log.warning("S3 delete failed key=%s: %s", key, e)
        return

    name = _managed_local_name(url)
    if not name:
        return
    path = UPLOAD_EVENT_MEDIA_DIR / name
    try:
        base = UPLOAD_EVENT_MEDIA_DIR.resolve()
        resolved = path.resolve()
        if resolved.parent == base and path.is_file():
            path.unlink()
    except OSError as e:
        log.warning("Local media delete failed %s: %s", name, e)
