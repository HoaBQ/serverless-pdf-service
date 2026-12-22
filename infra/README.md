# Infrastructure as Code & Automation (`infra/`)

Thư mục chứa cấu hình hạ tầng, container và script tự động hóa theo đúng ràng buộc **AWS Learner Lab** (`us-east-1`, chỉ dùng `LabRole`, Reserved Concurrency ≤ 10, gắn đủ Tags `Project`/`Owner`/`Environment`):

- `week1_setup.sh`: Script AWS CLI dựng nền tảng Tuần 1 (kiểm tra `LabRole`, tạo S3 Bucket private `pdf-gen-output-24110213` + Lifecycle 3 ngày + prefix `pdfs/`, tạo ECR Repository `pdf-gen-lambda` + Lifecycle 5 images + Tags).
- `Dockerfile`: Đóng gói Lambda Container Image trên nền `public.ecr.aws/lambda/python:3.12` (Amazon Linux 2023), cài `pango`, `cairo`, `gdk-pixbuf2`, `fontconfig`, `harfbuzz`, đặt `XDG_CACHE_HOME=/tmp`, nhúng font tiếng Việt từ `fonts/` và mã nguồn từ `src/`.
- `template.yaml`: Template AWS SAM / CloudFormation triển khai đồng bộ S3, CloudWatch Log Group (retention 7 ngày), HTTP API Gateway (Throttling `Rate=5`, `Burst=10`) và AWS Lambda Container Image (`LabRole`, `ReservedConcurrentExecutions: 5`), sẵn sàng tái sử dụng cho Phase 2–3.
- `week2_deploy.ps1`: Script PowerShell Tuần 2 (Windows): build image `linux/amd64` (`--provenance=false`) → push ECR → `sam validate/deploy` → gọi API thật → tải PDF bằng chứng vào `docs/evidence/week2/06-sam/`.

## Tham số hóa tên bucket theo MSSV

Tên bucket S3 là duy nhất toàn cầu nên script nhận tên bucket qua tham số:

```bash
BUCKET_NAME=pdf-gen-output-<MSSV> bash infra/week1_setup.sh      # CloudShell, us-east-1
```
```powershell
.\infra\week2_deploy.ps1 -Bucket pdf-gen-output-<MSSV>          # Windows, Docker Desktop đang chạy
```

`template.yaml` mặc định **dùng lại bucket** đã tạo ở Tuần 1 (`CreateOutputBucket=false`); đặt `true` để stack tự tạo bucket. Nếu Learner Lab báo lỗi `UnreservedConcurrentExecution` thì deploy với `-ReservedConcurrency 0` (không reserve).

## Deploy và smoke test (Tuần 3)

```powershell
.\infra\week3_deploy.ps1          # validate → build → push ECR → sam deploy → smoke test
.\infra\week3_deploy.ps1 -Clean   # xóa stack rồi deploy lại từ đầu (URL API đổi)
.\infra\week3_smoke_test.ps1      # chỉ smoke test (3 template + 2 ca lỗi)
```

## Dọn tài nguyên

**Cuối mỗi phiên**

1. Kiểm tra `git status`, không commit presigned URL hay credentials.
2. Tắt container local nếu còn: `docker rm -f pdf-rie`.
3. Xem chi phí (Billing / Learner Lab budget), chụp lại nếu trong phiên có tạo hoặc xóa tài nguyên.
4. Bấm **End Lab**. Không cần xóa stack giữa các phiên; PDF trong `pdfs/` tự hết hạn sau 3 ngày.

**Cuối đồ án (sau khi đã nộp và demo, không khôi phục được)**

```powershell
aws cloudformation delete-stack --stack-name pdf-gen-service --region us-east-1
aws cloudformation wait stack-delete-complete --stack-name pdf-gen-service --region us-east-1
aws s3 rm s3://pdf-gen-output-24110300 --recursive
aws s3 rb s3://pdf-gen-output-24110300
aws ecr delete-repository --repository-name pdf-gen-lambda --force --region us-east-1
```

Bucket và ECR không thuộc stack nên phải xóa riêng. Stack `aws-sam-cli-managed-default` và bucket của nó do SAM tạo, kiểm tra và xóa trên Console nếu không còn dùng.
