# Ghi chú nghiên cứu và quyết định kỹ thuật — 13/12/2026

## Mục tiêu
Chuẩn hóa và hoàn thiện Lambda handler (`src/handler.py`) kết nối đầy đủ `src/renderer` và `src/storage` (đã triển khai nền ở PR #2 `ba8f6e3` / `8c5787f`) cho API `POST /generate-pdf`, đảm bảo chạy ổn định trên Lambda container, RIE và Windows local test.

## Luồng xử lý tích hợp
Client → API Gateway HTTP API → Lambda container (`src.handler.lambda_handler`) → parse và validate JSON/base64 → `renderer.render_pdf` → `storage.upload_pdf` → `storage.generate_presigned_url` → JSON response & CloudWatch Logs.

## Request contract
```json
{ "template": "invoice", "data": {} }
```
- Hỗ trợ key chính `"template"` (khớp bộ fixture Tuần 1 `tests/sample_*.json` và PR #2) **đồng thời** chấp nhận alias `"template_name"` để tương thích với đặc tả API.
- Giá trị template chỉ nhận `invoice`, `certificate` hoặc `report`. `data` bắt buộc là JSON object (`dict`).
- Handler hỗ trợ cả direct invocation (Lambda Console / RIE) lẫn API Gateway HTTP API Proxy Integration (`body` dạng chuỗi JSON hoặc `isBase64Encoded=true` được kiểm tra base64 chặt chẽ với `validate=True`).

## Response thành công (HTTP 200)
```json
{
  "status": "success",
  "template": "invoice",
  "bucket": "pdf-gen-output-24110213",
  "key": "pdfs/invoice/20261213-053000-a1b2c3d4.pdf",
  "s3_key": "pdfs/invoice/20261213-053000-a1b2c3d4.pdf",
  "url": "<short-lived-presigned-url>",
  "presigned_url": "<short-lived-presigned-url>",
  "expires_in": 600,
  "render_time_ms": 123.45,
  "file_size_bytes": 12345,
  "sha256": "<hex-digest>"
}
```
- Trả đồng thời `key`/`s3_key` và `url`/`presigned_url` cùng `expires_in` để giữ tương thích ngược với PR #2 (`test_handler.py`) và đầy đủ schema theo đặc tả kiến trúc Tuần 1–2.
- PDF bytes chỉ truyền nội bộ từ `renderer` sang `storage`, không đưa vào JSON response.

## Quy ước lỗi
- Event không hợp lệ / body rỗng / JSON lỗi / base64 sai / thiếu hoặc sai kiểu `template` (`template_name`), `data`: **HTTP 400**.
- Template không nằm trong `ALLOWED_TEMPLATES`: **HTTP 400**.
- Thiếu `BUCKET_NAME`, lỗi renderer hoặc lỗi S3: **HTTP 500** với thông báo chung, không lộ traceback hay thông tin nhạy cảm; chi tiết ghi qua `logger.exception` lên CloudWatch Logs.

## Quyết định container, Windows local test và AWS
- Entry point: `src.handler.lambda_handler`.
- Chỉ dùng `/tmp` cho dữ liệu tạm vì filesystem Lambda còn lại read-only (`XDG_CACHE_HOME=/tmp` trong `infra/Dockerfile`).
- Trên Windows local (`tests/test_handler.py`, `tests/test_handler_local.py`), tự động dò `MSYS2 ucrt64/bin` gán vào `WEASYPRINT_DLL_DIRECTORIES` để nạp `libgobject-2.0-0` trước khi import `weasyprint`.
- RIE local dùng endpoint `/2015-03-31/functions/function/invocations`; RIE không thay thế kiểm tra IAM/S3/API Gateway thật.
- Region mặc định `us-east-1`; dùng `LabRole` có sẵn; bucket `pdf-gen-output-24110213`; biến môi trường `BUCKET_NAME` và `PRESIGNED_TTL=600`.
- Mọi tài nguyên mới có tags `Project=PDFGenService`, `Owner=24110213_24110300`, `Environment=Development`.

## Tài liệu tham khảo

- [Lambda container images](https://docs.aws.amazon.com/lambda/latest/dg/images-create.html)
- [Lambda Runtime Interface Emulator](https://github.com/aws/aws-lambda-runtime-interface-emulator)
- [HTTP API integration với Lambda](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-develop-integrations-lambda.html)
- [Chia sẻ object bằng presigned URL](https://docs.aws.amazon.com/AmazonS3/latest/userguide/ShareObjectPreSignedURL.html)
- [AWS SAM deploy command](https://docs.aws.amazon.com/serverless-application-model/latest/developerguide/sam-cli-command-reference-sam-deploy.html)

Ngày nghiên cứu: 13/12/2026  
Người thực hiện: Bùi Quang Hòa (`24110213`)
