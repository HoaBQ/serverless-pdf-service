# Test Payloads & Benchmark (`tests/`)

Chứa dữ liệu kiểm thử, unit test và script đo đạc hiệu năng:
- `sample_invoice.json`, `sample_certificate.json`, `sample_report.json`: Dữ liệu JSON mẫu có dấu tiếng Việt đầy đủ cho 3 template.
- `test_local_render.py`: Kiểm thử render PDF tiếng Việt cục bộ cho 3 mẫu tài liệu, xuất file vào `tests/output/`.
- `test_handler.py`: Unit test `src/handler.py` bằng `unittest` (mock `render_pdf` và S3, không cần AWS credentials).
- `test_handler_local.py`: Kiểm thử handler tích hợp (render PDF thật trong bộ nhớ cho 3 template + mock S3 upload/presign).
- Benchmark trên AWS *(Tuần 3)*: Chạy qua `infra/week3_benchmark.ps1` (4 mức memory × 3 lần với `sample_certificate.json`); kết quả và phân tích lưu tại `docs/evidence/week3/05-benchmark/`.
