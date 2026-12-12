"""AWS Lambda entry point: JSON + template name -> PDF on S3 -> presigned URL."""

from __future__ import annotations

import base64
import json
import logging
import os
import uuid
from datetime import datetime, timezone
from typing import Any

from src.renderer import ALLOWED_TEMPLATES, TemplateNotFoundError, render_pdf
from src.storage import generate_presigned_url, upload_pdf

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def _response(status: int, body: dict[str, Any]) -> dict[str, Any]:
    return {
        "statusCode": status,
        "headers": {"Content-Type": "application/json; charset=utf-8"},
        "body": json.dumps(body, ensure_ascii=False),
    }


def _parse_payload(event: dict[str, Any]) -> dict[str, Any]:
    """Accept an API Gateway HTTP API event (body string) or a direct invoke dict."""
    if "body" not in event:
        return event
    raw = event["body"] or ""
    if event.get("isBase64Encoded"):
        raw = base64.b64decode(raw).decode("utf-8")
    payload = json.loads(raw)
    if not isinstance(payload, dict):
        raise ValueError("Request body must be a JSON object.")
    return payload


def lambda_handler(event: dict[str, Any], context: Any = None) -> dict[str, Any]:
    try:
        payload = _parse_payload(event)
    except (ValueError, UnicodeDecodeError) as exc:  # JSONDecodeError is a ValueError
        return _response(400, {"error": f"Invalid request body: {exc}"})

    template = payload.get("template")
    data = payload.get("data")
    if not template or data is None:
        return _response(
            400,
            {"error": "Both 'template' and 'data' are required.", "allowed_templates": list(ALLOWED_TEMPLATES)},
        )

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
    try:
        upload_pdf(bucket, key, result["pdf_bytes"])
        url = generate_presigned_url(bucket, key)
    except Exception:
        logger.exception("S3 upload / presign failed")
        return _response(500, {"error": "Could not store PDF."})

    logger.info(
        "Generated %s key=%s time_ms=%s size=%s",
        template, key, result["render_time_ms"], result["file_size_bytes"],
    )
    return _response(
        200,
        {
            "template": template,
            "bucket": bucket,
            "key": key,
            "url": url,
            "render_time_ms": result["render_time_ms"],
            "file_size_bytes": result["file_size_bytes"],
            "sha256": result["sha256"],
        },
    )
