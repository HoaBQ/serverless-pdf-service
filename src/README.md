# Source Code (`src/`)

Chứa mã nguồn lõi của dịch vụ AWS Lambda Container Image:
- `templates/`: Tối thiểu 3 mẫu HTML/Jinja2 (`invoice.html`, `certificate.html`, `report.html`) hỗ trợ đầy đủ tiếng Việt UTF-8.
- `renderer/`: Module render HTML + JSON sang PDF (WeasyPrint / Headless Chromium) và đo thời gian xử lý.
- `storage/`: Module upload file PDF lên Amazon S3 (private) và tạo Presigned URL.
- `handler.py` *(Tuần 2)*: Entry point cho AWS Lambda xử lý request từ API Gateway.
