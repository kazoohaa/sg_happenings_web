import uuid
from pathlib import Path

from fastapi import APIRouter, File, HTTPException, Request, UploadFile

from app import s3_event_media
from app.upload_paths import UPLOAD_EVENT_MEDIA_DIR

router = APIRouter(prefix="/uploads", tags=["uploads"])

# ~50 MB — adjust if needed
_MAX_BYTES = 50 * 1024 * 1024

# Primary: content-type; fallback: filename extension
_ALLOWED_CT = {
    "image/jpeg": ".jpg",
    "image/png": ".png",
    "image/gif": ".gif",
    "image/webp": ".webp",
    "video/mp4": ".mp4",
    "video/webm": ".webm",
    "video/quicktime": ".mov",
}

_EXT_FALLBACK = {
    ".jpg": ".jpg",
    ".jpeg": ".jpg",
    ".png": ".png",
    ".gif": ".gif",
    ".webp": ".webp",
    ".mp4": ".mp4",
    ".webm": ".webm",
    ".mov": ".mov",
}

_SUFFIX_TO_CONTENT_TYPE = {
    ".jpg": "image/jpeg",
    ".png": "image/png",
    ".gif": "image/gif",
    ".webp": "image/webp",
    ".mp4": "video/mp4",
    ".webm": "video/webm",
    ".mov": "video/quicktime",
}


def _suffix_for_upload(filename: str | None, content_type: str | None) -> str:
    ct = (content_type or "").split(";")[0].strip().lower()
    if ct in _ALLOWED_CT:
        return _ALLOWED_CT[ct]
    name = (filename or "").lower()
    for ext, normalized in _EXT_FALLBACK.items():
        if name.endswith(ext):
            return normalized
    raise HTTPException(
        status_code=400,
        detail="Unsupported file type. Use images (JPEG, PNG, GIF, WebP) or video (MP4, WebM, MOV).",
    )


@router.post("/event-media")
async def upload_event_media(request: Request, file: UploadFile = File(...)):
    """
    Accept a single image or video file.
    If S3_BUCKET is set: upload to S3 and return the public object URL.
    Otherwise: store under /static/event_media/ and return that URL.
    The Flutter app stores this URL in event_media.mediaURL.
    """
    raw = await file.read()
    if len(raw) > _MAX_BYTES:
        raise HTTPException(status_code=400, detail="File too large (max 50 MB).")
    if len(raw) == 0:
        raise HTTPException(status_code=400, detail="Empty file.")

    ext = _suffix_for_upload(file.filename, file.content_type)
    stored = f"{uuid.uuid4().hex}{ext}"
    content_type = _SUFFIX_TO_CONTENT_TYPE.get(ext, "application/octet-stream")

    if s3_event_media.s3_uploads_enabled():
        url = s3_event_media.upload_event_media_file(
            data=raw,
            filename=stored,
            content_type=content_type,
        )
        return {"url": url}

    path: Path = UPLOAD_EVENT_MEDIA_DIR / stored
    path.write_bytes(raw)
    base = str(request.base_url).rstrip("/")
    url = f"{base}/static/event_media/{stored}"
    return {"url": url}
