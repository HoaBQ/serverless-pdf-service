"""Run screenshot-friendly local checks for the integrated Lambda handler.

Run from the repository root with: python tests/test_handler_local.py
Renders real Vietnamese PDFs in memory (mocking only S3 upload/presign).
"""
from __future__ import annotations

import base64
import json
import logging
import os
import sys
from io import StringIO
from pathlib import Path
from typing import Any
from unittest.mock import patch

PROJECT_ROOT = Path(__file__).resolve().parents[1]
if sys.stdout.encoding and sys.stdout.encoding.lower() != "utf-8":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")

# Find MSYS2 UCRT64 on either supported drive, matching test_local_render.py.
if os.name == "nt" and "WEASYPRINT_DLL_DIRECTORIES" not in os.environ:
    for drive in ("C", "D"):
        dll_dir = Path(f"{drive}:/msys64/ucrt64/bin")
        if dll_dir.is_dir() and any(dll_dir.glob("*.dll")):
            os.environ["WEASYPRINT_DLL_DIRECTORIES"] = str(dll_dir)
            break

if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

os.environ.setdefault("BUCKET_NAME", "pdf-gen-output-24110213")
os.environ.setdefault("PRESIGNED_TTL", "600")

from src import handler  # noqa: E402


def _body(payload: Any) -> dict[str, Any]:
    return {"body": json.dumps(payload, ensure_ascii=False)}


def main() -> int:
    samples = []
    for filename in ("sample_invoice.json", "sample_certificate.json", "sample_report.json"):
        sample = json.loads((PROJECT_ROOT / "tests" / filename).read_text(encoding="utf-8"))
        samples.append((sample["template"], sample))

    encoded = base64.b64encode(
        json.dumps({"template_name": samples[0][0], "data": samples[0][1]["data"]}, ensure_ascii=False).encode("utf-8")
    ).decode("ascii")

    cases = [
        (f"PDF {name} hợp lệ (key template)", _body(sample), 200)
        for name, sample in samples
    ] + [
        ("Body JSON lỗi", {"body": "{bad json"}, 400),
        ("Thiếu template / template_name", _body({"data": {}}), 400),
        ("data sai kiểu", _body({"template": "invoice", "data": []}), 400),
        ("Template không hỗ trợ", _body({"template": "unknown", "data": {}}), 400),
        ("Body base64 + alias template_name", {"body": encoded, "isBase64Encoded": True}, 200),
    ]

    print("=" * 88)
    print(" KIỂM TRA LAMBDA HANDLER TÍCH HỢP | Tuần 2 | 13/12/2026")
    print(" Chạy: python tests/test_handler_local.py (Render thật + Mock S3)")
    print("=" * 88)

    failures = 0
    uploaded_keys: list[str] = []

    def fake_upload(bucket: str, key: str, pdf_bytes: bytes) -> None:
        assert bucket == os.environ["BUCKET_NAME"]
        assert pdf_bytes.startswith(b"%PDF-")
        uploaded_keys.append(key)

    with patch.object(handler, "upload_pdf", side_effect=fake_upload), \
         patch.object(handler, "generate_presigned_url", side_effect=lambda b, k, expires_in=600: f"https://{b}.s3.amazonaws.com/{k}?mock=1"):
        for label, event, expected_status in cases:
            try:
                response = handler.lambda_handler(event, None)
                status = response["statusCode"]
                body = json.loads(response["body"] or "{}")
                passed = status == expected_status
                if expected_status == 200 and passed:
                    passed = (
                        body.get("file_size_bytes", 0) > 0
                        and bool(body.get("sha256"))
                        and str(body.get("s3_key", "")).startswith("pdfs/")
                        and bool(body.get("presigned_url"))
                    )
                marker = "PASS" if passed else "FAIL"
                print(f"[{marker}] {label:<38} expected={expected_status} actual={status}")
                if not passed:
                    print(f"       response={json.dumps(body, ensure_ascii=False)}")
                    failures += 1
            except Exception as exc:
                print(f"[ERROR] {label:<37} {type(exc).__name__}: {exc}")
                failures += 1

    # Verify 500 error hides internal exception details while logging them
    captured_logs = StringIO()
    log_handler = logging.StreamHandler(captured_logs)
    orig_propagate = handler.logger.propagate
    handler.logger.propagate = False
    handler.logger.addHandler(log_handler)
    try:
        with patch.object(handler, "render_pdf", side_effect=RuntimeError("synthetic-renderer-failure")):
            response = handler.lambda_handler(_body(samples[0][1]), None)
        body = json.loads(response["body"] or "{}")
        logged = captured_logs.getvalue()
        passed = (
            response["statusCode"] == 500
            and body.get("error") == "PDF rendering failed."
            and "synthetic-renderer-failure" not in response["body"]
            and "synthetic-renderer-failure" in logged
        )
        marker = "PASS" if passed else "FAIL"
        print(f"[{marker}] {'Renderer error logged and hidden':<38} expected=500 actual={response['statusCode']}")
        if not passed:
            failures += 1
    finally:
        handler.logger.removeHandler(log_handler)
        handler.logger.propagate = orig_propagate
        log_handler.close()

    print("-" * 88)
    if failures:
        print(f"KẾT QUẢ: {failures} mục cần xử lý.")
        return 1
    print("KẾT QUẢ: TẤT CẢ ĐỀU PASS. Chụp ảnh màn hình này lưu tại docs/evidence/week2/01-handler/handler_local_checks.png")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
