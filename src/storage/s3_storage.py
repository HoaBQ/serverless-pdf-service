"""Upload generated PDFs to a private S3 bucket and create presigned URLs."""

from __future__ import annotations

import os
from typing import Any

import boto3
from botocore.config import Config

DEFAULT_PRESIGNED_TTL = 600  # seconds, khớp PRESIGNED_TTL trong template.yaml

_s3_client: Any = None


def _get_client() -> Any:
    """Create the boto3 client lazily so it is reused across warm Lambda invocations."""
    global _s3_client
    if _s3_client is None:
        _s3_client = boto3.client("s3", config=Config(signature_version="s3v4"))
    return _s3_client


def upload_pdf(bucket: str, key: str, pdf_bytes: bytes) -> None:
    """Put PDF bytes into a private S3 object."""
    _get_client().put_object(
        Bucket=bucket,
        Key=key,
        Body=pdf_bytes,
        ContentType="application/pdf",
    )


def generate_presigned_url(bucket: str, key: str, expires_in: int | None = None) -> str:
    """Return a time-limited GET URL for a private S3 object."""
    ttl = expires_in or int(os.environ.get("PRESIGNED_TTL", DEFAULT_PRESIGNED_TTL))
    return _get_client().generate_presigned_url(
        "get_object",
        Params={"Bucket": bucket, "Key": key},
        ExpiresIn=ttl,
    )
