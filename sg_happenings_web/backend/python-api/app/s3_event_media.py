"""
Upload event images/videos to S3 when S3_BUCKET is set.

Credentials: standard AWS chain (env AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY,
~/.aws/credentials, or IAM role on the host).

Bucket must allow public GetObject if you use the default HTTPS URL in the app
(without presigned URLs). Prefer a bucket policy or CloudFront + S3_PUBLIC_BASE_URL.
"""

from __future__ import annotations

import os

import boto3
from botocore.exceptions import BotoCoreError, ClientError
from dotenv import load_dotenv
from fastapi import HTTPException

load_dotenv()


def s3_uploads_enabled() -> bool:
    return bool(os.getenv("S3_BUCKET", "").strip())


def _public_object_url(bucket: str, region: str, key: str) -> str:
    """HTTPS URL for the object (bucket should be readable as needed by your clients)."""
    custom = os.getenv("S3_PUBLIC_BASE_URL", "").strip().rstrip("/")
    if custom:
        return f"{custom}/{key}"
    if region == "us-east-1":
        return f"https://{bucket}.s3.amazonaws.com/{key}"
    return f"https://{bucket}.s3.{region}.amazonaws.com/{key}"


def upload_event_media_file(*, data: bytes, filename: str, content_type: str) -> str:
    bucket = os.getenv("S3_BUCKET", "").strip()
    if not bucket:
        raise HTTPException(status_code=500, detail="S3_BUCKET is not configured.")

    region = (
        os.getenv("AWS_REGION")
        or os.getenv("AWS_DEFAULT_REGION")
        or "ap-southeast-1"
    ).strip()

    prefix = (os.getenv("S3_EVENT_MEDIA_PREFIX") or "event_media").strip().strip("/")
    key = f"{prefix}/{filename}" if prefix else filename

    try:
        client = boto3.client("s3", region_name=region)
        client.put_object(
            Bucket=bucket,
            Key=key,
            Body=data,
            ContentType=content_type,
        )
    except (ClientError, BotoCoreError) as e:
        raise HTTPException(
            status_code=502,
            detail=f"S3 upload failed: {e}",
        ) from e

    return _public_object_url(bucket, region, key)
