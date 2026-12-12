"""Unit tests for src.handler (S3 and renderer are mocked; no AWS needed)."""

from __future__ import annotations

import json
import os
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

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
        with patch.object(handler, "render_pdf", return_value=FAKE_RESULT), \
             patch.object(handler, "upload_pdf") as up, \
             patch.object(handler, "generate_presigned_url", return_value="https://s3/x"):
            res = handler.lambda_handler(_event({"template": "invoice", "data": {"a": "Việt Nam"}}))
        body = json.loads(res["body"])
        self.assertEqual(res["statusCode"], 200)
        self.assertEqual(body["url"], "https://s3/x")
        self.assertTrue(body["key"].startswith("pdfs/invoice/"))
        up.assert_called_once()

    def test_missing_fields(self):
        res = handler.lambda_handler(_event({"template": "invoice"}))
        self.assertEqual(res["statusCode"], 400)

    def test_invalid_json(self):
        res = handler.lambda_handler({"body": "{not json"})
        self.assertEqual(res["statusCode"], 400)

    def test_unknown_template(self):
        res = handler.lambda_handler(_event({"template": "hack", "data": {}}))
        self.assertEqual(res["statusCode"], 400)

    def test_s3_failure(self):
        with patch.object(handler, "render_pdf", return_value=FAKE_RESULT), \
             patch.object(handler, "upload_pdf", side_effect=RuntimeError("boom")):
            res = handler.lambda_handler(_event({"template": "invoice", "data": {}}))
        self.assertEqual(res["statusCode"], 500)


if __name__ == "__main__":
    unittest.main()
