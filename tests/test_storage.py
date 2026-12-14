"""Unit tests for S3 storage helpers; no AWS credentials or network required."""
from __future__ import annotations

import os
import sys
import unittest
from pathlib import Path
from unittest.mock import Mock, patch

PROJECT_ROOT = Path(__file__).resolve().parent.parent
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from src.storage import s3_storage  # noqa: E402


class S3StorageTests(unittest.TestCase):
    def setUp(self) -> None:
        self.client = Mock()
        self.client.generate_presigned_url.return_value = "https://example.test/presigned"
        self.client_patch = patch.object(s3_storage, "_s3_client", self.client)
        self.client_patch.start()
        self.addCleanup(self.client_patch.stop)

    def test_upload_pdf_puts_pdf_bytes_with_content_type(self) -> None:
        s3_storage.upload_pdf("private-bucket", "pdfs/invoice/invoice.pdf", b"%PDF-test")

        self.client.put_object.assert_called_once_with(
            Bucket="private-bucket",
            Key="pdfs/invoice/invoice.pdf",
            Body=b"%PDF-test",
            ContentType="application/pdf",
        )

    def test_presigned_url_uses_explicit_ttl(self) -> None:
        result = s3_storage.generate_presigned_url(
            "private-bucket", "pdfs/report/report.pdf", expires_in=120
        )

        self.assertEqual(result, "https://example.test/presigned")
        self.client.generate_presigned_url.assert_called_once_with(
            "get_object",
            Params={"Bucket": "private-bucket", "Key": "pdfs/report/report.pdf"},
            ExpiresIn=120,
        )

    def test_presigned_url_uses_environment_ttl(self) -> None:
        with patch.dict(os.environ, {"PRESIGNED_TTL": "300"}):
            s3_storage.generate_presigned_url("private-bucket", "pdfs/certificate/cert.pdf")

        self.client.generate_presigned_url.assert_called_once_with(
            "get_object",
            Params={"Bucket": "private-bucket", "Key": "pdfs/certificate/cert.pdf"},
            ExpiresIn=300,
        )

    def test_presigned_url_uses_default_ttl_when_environment_unset(self) -> None:
        with patch.dict(os.environ):
            os.environ.pop("PRESIGNED_TTL", None)
            s3_storage.generate_presigned_url("private-bucket", "pdfs/invoice/invoice.pdf")

        self.client.generate_presigned_url.assert_called_once_with(
            "get_object",
            Params={"Bucket": "private-bucket", "Key": "pdfs/invoice/invoice.pdf"},
            ExpiresIn=s3_storage.DEFAULT_PRESIGNED_TTL,
        )


if __name__ == "__main__":
    unittest.main()
