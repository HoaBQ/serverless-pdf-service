# Test Payloads & Benchmark (`tests/`)

Chứa dữ liệu kiểm thử và script đo đạc hiệu năng:
- `sample_invoice.json`, `sample_certificate.json`, `sample_report.json`: Dữ liệu JSON mẫu có dấu tiếng Việt đầy đủ cho 3 template.
- Script benchmark *(Tuần 4)*: Đo Cold Start, Warm Start, thời gian render (`render_time_ms`) và kích thước PDF (`file_size_bytes`) theo các mức Lambda Memory.
