# Infrastructure as Code & Automation (`infra/`)

Thư mục chứa cấu hình hạ tầng, container và script tự động hóa theo đúng ràng buộc **AWS Learner Lab** (`us-east-1`, chỉ dùng `LabRole`, Reserved Concurrency ≤ 10, gắn đủ Tags `Project`/`Owner`/`Environment`):

- `week1_setup.sh`: Script AWS CLI dựng nền tảng Tuần 1 (kiểm tra `LabRole`, tạo S3 Bucket private `pdf-gen-output-24110213` + Lifecycle 3 ngày + prefix `pdfs/`, tạo ECR Repository `pdf-gen-lambda` + Lifecycle 5 images + Tags).
- `Dockerfile`: Đóng gói Lambda Container Image trên nền `public.ecr.aws/lambda/python:3.12` (Amazon Linux 2023), cài `pango`, `cairo`, `gdk-pixbuf2`, `fontconfig`, `harfbuzz`, đặt `XDG_CACHE_HOME=/tmp`, nhúng font tiếng Việt từ `fonts/` và mã nguồn từ `src/`.
- `template.yaml`: Template AWS SAM / CloudFormation triển khai đồng bộ S3, CloudWatch Log Group (retention 7 ngày), HTTP API Gateway (Throttling `Rate=5`, `Burst=10`) và AWS Lambda Container Image (`LabRole`, `ReservedConcurrentExecutions: 5`), sẵn sàng tái sử dụng cho Phase 2–3.
