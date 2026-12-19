"""AWS Lambda entry point: JSON + template name -> PDF on S3 -> presigned URL."""

from __future__ import annotations

import base64
import binascii
import json
import logging
import os
import uuid
from datetime import datetime, timezone
from typing import Any

from src.renderer import ALLOWED_TEMPLATES, TemplateNotFoundError, render_pdf
from src.storage import generate_presigned_url, upload_pdf
from src.storage.s3_storage import DEFAULT_PRESIGNED_TTL

logger = logging.getLogger(__name__)
logger.setLevel(logging.INFO)


def _response(status: int, body: dict[str, Any]) -> dict[str, Any]:
    """Build an API Gateway HTTP API Lambda proxy response."""
    return {
        "statusCode": status,
        "headers": {"Content-Type": "application/json; charset=utf-8"},
        "isBase64Encoded": False,
        "body": json.dumps(body, ensure_ascii=False),
    }


def _parse_payload(event: dict[str, Any]) -> dict[str, Any]:
    """Accept an API Gateway HTTP API proxy event or a direct invoke dict."""
    if not isinstance(event, dict):
        raise ValueError("Event must be a JSON object.")

    if "body" not in event:
        return event

    raw: Any = event.get("body")
    if raw is None or raw == "":
        raise ValueError("Request body is required.")

    if event.get("isBase64Encoded") is True:
        if not isinstance(raw, str):
            raise ValueError("Base64 request body must be a string.")
        try:
            raw = base64.b64decode(raw, validate=True).decode("utf-8")
        except (binascii.Error, UnicodeDecodeError) as exc:
            raise ValueError("Request body is not valid base64 UTF-8.") from exc

    if isinstance(raw, str):
        payload = json.loads(raw)
    else:
        payload = raw

    if not isinstance(payload, dict):
        raise ValueError("Request body must be a JSON object.")
    return payload


def _get_presigned_ttl() -> int:
    raw = os.environ.get("PRESIGNED_TTL")
    if raw is None or not raw.strip():
        return DEFAULT_PRESIGNED_TTL
    try:
        ttl = int(raw)
        return ttl if ttl > 0 else DEFAULT_PRESIGNED_TTL
    except ValueError:
        return DEFAULT_PRESIGNED_TTL


def lambda_handler(event: dict[str, Any], context: Any = None) -> dict[str, Any]:
    """Validate payload, render PDF via WeasyPrint, upload to S3, and return presigned URL."""
    request_id = getattr(context, "aws_request_id", None)

    try:
        payload = _parse_payload(event)
    except (ValueError, UnicodeDecodeError) as exc:
        return _response(400, {"error": f"Invalid request body: {exc}"})

    raw_template = payload.get("template") if "template" in payload else payload.get("template_name")
    data = payload.get("data")

    if not isinstance(raw_template, str) or not raw_template.strip() or not isinstance(data, dict):
        return _response(
            400,
            {
                "error": "Both 'template' (or 'template_name') string and 'data' JSON object are required.",
                "allowed_templates": list(ALLOWED_TEMPLATES),
            },
        )

    template = raw_template.strip()

    bucket = os.environ.get("BUCKET_NAME")
    if not bucket:
        logger.error("BUCKET_NAME environment variable is not set")
        return _response(500, {"error": "Server misconfiguration."})

    try:
        result = render_pdf(template, data)
    except (TemplateNotFoundError, ValueError) as exc:
        return _response(400, {"error": str(exc)})
    except Exception:
        logger.exception("PDF rendering failed")
        return _response(500, {"error": "PDF rendering failed."})

    now = datetime.now(timezone.utc)
    key = f"pdfs/{template}/{now:%Y%m%d-%H%M%S}-{uuid.uuid4().hex[:8]}.pdf"
    ttl = _get_presigned_ttl()

    try:
        upload_pdf(bucket, key, result["pdf_bytes"])
        url = generate_presigned_url(bucket, key, expires_in=ttl)
    except Exception:
        logger.exception("S3 upload / presign failed")
        return _response(500, {"error": "Could not store PDF."})

    logger.info(
        json.dumps(
            {
                "event": "pdf_generated",
                "request_id": request_id,
                "template": template,
                "s3_key": key,
                "render_time_ms": result["render_time_ms"],
                "file_size_bytes": result["file_size_bytes"],
                "sha256": result["sha256"],
            },
            ensure_ascii=False,
        )
    )
    return _response(
        200,
        {
            "status": "success",
            "template": template,
            "bucket": bucket,
            "key": key,
            "s3_key": key,
            "url": url,
            "presigned_url": url,
            "expires_in": ttl,
            "render_time_ms": result["render_time_ms"],
            "file_size_bytes": result["file_size_bytes"],
            "sha256": result["sha256"],
        },
    )
