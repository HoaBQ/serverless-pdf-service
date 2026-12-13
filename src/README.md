# Source Code (`src/`)

Chứa mã nguồn lõi của dịch vụ AWS Lambda Container Image:
- `templates/`: 3 mẫu HTML/Jinja2 (`invoice.html`, `certificate.html`, `report.html`) và thư mục `assets/` hỗ trợ đầy đủ tiếng Việt UTF-8.
- `renderer/`: Module render HTML + JSON sang PDF (`WeasyPrint` + `Jinja2`) và đo thời gian/kích thước xử lý.
- `storage/`: Module upload file PDF lên Amazon S3 (private) và tạo Presigned URL (`boto3`).
- `handler.py`: Entry point `lambda_handler` cho AWS Lambda xử lý request API Gateway / RIE (hỗ trợ `template` và `template_name`), render PDF, upload S3 và trả metadata + presigned URL.
