# Bằng chứng handler tích hợp — 13/12/2026

Chạy kiểm tra từ thư mục gốc repo:
- `python tests/test_handler.py` (unit tests với `render_pdf` & S3 mocked)
- `python tests/test_handler_local.py` (render PDF thật cho 3 template trong bộ nhớ, chỉ mock S3 upload/presign)

## Ảnh minh chứng

- `handler_local_checks.png` (chụp `13/12/2026 13:00`): ảnh terminal thấy lệnh chạy `python tests/test_handler_local.py` (Render thật + Mock S3) và toàn bộ 9/9 kết quả `[PASS]`.
- Bổ sung commit hash ở lần cập nhật hồ sơ kế tiếp.

## Phạm vi kiểm tra

- Cả ba mẫu `invoice`, `certificate` và `report` (cả key `template` lẫn alias `template_name`) render thành PDF thật, trả HTTP 200 kèm `s3_key`/`key`, `presigned_url`/`url`, `expires_in`, `render_time_ms`, `file_size_bytes`, `sha256`.
- JSON sai, body rỗng, thiếu `template`/`template_name`, `data` sai kiểu, base64 lỗi và template không hỗ trợ trả HTTP 400.
- Body JSON mã hóa base64 hợp lệ được parse và xử lý thành công.
- Lỗi renderer mô phỏng trả HTTP 500 chung; chi tiết lỗi chỉ có trong log, không lộ ra response.

Kiểm tra chạy renderer local và mock S3; chưa kiểm tra upload S3 thật, RIE, ECR hoặc API Gateway thật.
