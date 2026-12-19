"""Unit tests for src.handler (S3 and renderer are mocked; no AWS needed)."""

from __future__ import annotations

import base64
import json
import logging
import os
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

# Support WeasyPrint native Pango/Cairo DLLs from MSYS2 UCRT64 on Windows
if os.name == "nt" and "WEASYPRINT_DLL_DIRECTORIES" not in os.environ:
    for drive in ("C", "D"):
        dll_dir = Path(f"{drive}:/msys64/ucrt64/bin")
        if dll_dir.is_dir() and any(dll_dir.glob("*.dll")):
            os.environ["WEASYPRINT_DLL_DIRECTORIES"] = str(dll_dir)
            break

PROJECT_ROOT = Path(__file__).resolve().parent.parent
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

os.environ.setdefault("BUCKET_NAME", "test-bucket")

from src import handler  # noqa: E402

FAKE_RESULT = {
    "template": "invoice",
    "pdf_bytes": b"%PDF-fake",
    "render_time_ms": 12.3,
    "file_size_bytes": 9,
    "sha256": "abc",
}


def _event(body):
    return {"body": json.dumps(body, ensure_ascii=False)}


class HandlerTests(unittest.TestCase):
    def test_success(self):
        ctx = type("Ctx", (), {"aws_request_id": "req-123"})()
        with patch.object(handler, "render_pdf", return_value=FAKE_RESULT), \
             patch.object(handler, "upload_pdf") as up, \
             patch.object(handler, "generate_presigned_url", return_value="https://s3/x"), \
             self.assertLogs(handler.logger, level="INFO") as logs:
            res = handler.lambda_handler(_event({"template": "invoice", "data": {"a": "Việt Nam"}}), ctx)
        body = json.loads(res["body"])
        self.assertEqual(res["statusCode"], 200)
        self.assertEqual(body["status"], "success")
        self.assertEqual(body["url"], "https://s3/x")
        self.assertEqual(body["presigned_url"], "https://s3/x")
        self.assertTrue(body["key"].startswith("pdfs/invoice/"))
        self.assertEqual(body["s3_key"], body["key"])
        self.assertEqual(body["expires_in"], 600)
        up.assert_called_once()
        log_payload = json.loads(logs.records[-1].getMessage())
        self.assertEqual(log_payload["request_id"], "req-123")
        self.assertEqual(log_payload["template"], "invoice")
        self.assertEqual(log_payload["render_time_ms"], 12.3)
        self.assertEqual(log_payload["file_size_bytes"], 9)
        self.assertEqual(log_payload["sha256"], "abc")

    def test_template_name_alias_and_base64(self):
        raw_json = json.dumps({"template_name": "certificate", "data": {"name": "Hòa"}})
        encoded = base64.b64encode(raw_json.encode("utf-8")).decode("ascii")
        cert_result = {**FAKE_RESULT, "template": "certificate"}
        with patch.object(handler, "render_pdf", return_value=cert_result), \
             patch.object(handler, "upload_pdf"), \
             patch.object(handler, "generate_presigned_url", return_value="https://s3/cert"):
            res = handler.lambda_handler({"body": encoded, "isBase64Encoded": True})
        body = json.loads(res["body"])
        self.assertEqual(res["statusCode"], 200)
        self.assertEqual(body["template"], "certificate")
        self.assertTrue(body["s3_key"].startswith("pdfs/certificate/"))

    def test_missing_or_invalid_fields(self):
        self.assertEqual(handler.lambda_handler(_event({"template": "invoice"}))["statusCode"], 400)
        self.assertEqual(handler.lambda_handler(_event({"template": "invoice", "data": []}))["statusCode"], 400)
        self.assertEqual(handler.lambda_handler({"body": ""})["statusCode"], 400)

    def test_invalid_json_and_base64(self):
        self.assertEqual(handler.lambda_handler({"body": "{not json"})["statusCode"], 400)
        self.assertEqual(
            handler.lambda_handler({"body": "not-valid-base64!!!", "isBase64Encoded": True})["statusCode"],
            400,
        )

    def test_unknown_template(self):
        res = handler.lambda_handler(_event({"template": "hack", "data": {}}))
        self.assertEqual(res["statusCode"], 400)

    def test_s3_failure_hides_internal_error(self):
        with patch.object(handler, "render_pdf", return_value=FAKE_RESULT), \
             patch.object(handler, "upload_pdf", side_effect=RuntimeError("secret-internal-detail")), \
             patch.object(handler.logger, "exception"):
            res = handler.lambda_handler(_event({"template": "invoice", "data": {}}))
        self.assertEqual(res["statusCode"], 500)
        self.assertNotIn("secret-internal-detail", res["body"])


if __name__ == "__main__":
    unittest.main()
