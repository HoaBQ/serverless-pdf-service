"""Local verification script for Week 1: render 3 Vietnamese templates to PDF."""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path

# Vietnamese output breaks on Windows consoles with legacy codepages (cp1252/cp437)
if sys.stdout.encoding and sys.stdout.encoding.lower() != "utf-8":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")

# Support WeasyPrint native Pango/Cairo DLLs from MSYS2 UCRT64 on Windows
if os.name == "nt" and "WEASYPRINT_DLL_DIRECTORIES" not in os.environ:
    for drive in ("C", "D"):
        msys2_ucrt_bin = Path(rf"{drive}:\msys64\ucrt64\bin")
        if msys2_ucrt_bin.is_dir() and any(msys2_ucrt_bin.glob("*.dll")):
            os.environ["WEASYPRINT_DLL_DIRECTORIES"] = str(msys2_ucrt_bin)
            break

PROJECT_ROOT = Path(__file__).resolve().parent.parent
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from src.renderer import render_pdf

TESTS_DIR = PROJECT_ROOT / "tests"
OUTPUT_DIR = TESTS_DIR / "output"
SAMPLE_FILES = (
    "sample_invoice.json",
    "sample_certificate.json",
    "sample_report.json",
)


def main() -> int:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    print("=== KIỂM THỬ RENDER PDF TIẾNG VIỆT CỤC BỘ (TUẦN 1) ===")

    for filename in SAMPLE_FILES:
        payload_path = TESTS_DIR / filename
        payload = json.loads(payload_path.read_text(encoding="utf-8"))
        template_name = payload["template"]
        data = payload["data"]

        result = render_pdf(template_name, data)
        pdf_bytes = result["pdf_bytes"]
        assert pdf_bytes.startswith(b"%PDF-"), f"Invalid PDF output for {template_name}"

        out_pdf = OUTPUT_DIR / f"test_{template_name}.pdf"
        out_pdf.write_bytes(pdf_bytes)

        print(
            f"[OK] {template_name:<12} | "
            f"time: {result['render_time_ms']:>7.2f} ms | "
            f"size: {result['file_size_bytes']:>6} bytes ({result['file_size_bytes']/1024:.1f} KB) | "
            f"sha256: {result['sha256'][:16]}... -> {out_pdf.name}"
        )

    print(f"Đã xuất 3 file PDF kiểm thử tại: {OUTPUT_DIR}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
