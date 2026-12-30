# Infrastructure as Code & Automation (`infra/`)

Thư mục chứa cấu hình hạ tầng, container và script tự động hóa theo đúng ràng buộc **AWS Learner Lab** (`us-east-1`, chỉ dùng `LabRole`, Reserved Concurrency ≤ 10, gắn đủ Tags `Project`/`Owner`/`Environment`):

- `week1_setup.sh`: Script AWS CLI dựng nền tảng (kiểm tra `LabRole`, tạo S3 Bucket private mặc định `pdf-gen-output-24110300` + Lifecycle 3 ngày + prefix `pdfs/`, tạo ECR Repository `pdf-gen-lambda` + Lifecycle 5 images + Tags).
- `Dockerfile`: Đóng gói Lambda Container Image trên nền `public.ecr.aws/lambda/python:3.12` (Amazon Linux 2023), cài `pango`, `cairo`, `gdk-pixbuf2`, `fontconfig`, `harfbuzz`, đặt `XDG_CACHE_HOME=/tmp`, nhúng font tiếng Việt từ `fonts/` và mã nguồn từ `src/`.
- `template.yaml`: Template AWS SAM / CloudFormation triển khai đồng bộ S3, CloudWatch Log Group (retention 7 ngày), HTTP API Gateway (Throttling `Rate=5`, `Burst=10`) và AWS Lambda Container Image (`LabRole`, `ReservedConcurrentExecutions: 5`), sẵn sàng tái sử dụng cho Phase 2–3.
- `week2_rie_test.ps1`: Kiểm thử Lambda Runtime Interface Emulator (RIE) cục bộ cổng `9000` (6 ca: 4×`200`, 2×`400`).
- `week2_deploy.ps1`: Script PowerShell Tuần 2 (Windows): build image `linux/amd64` (`--provenance=false`) → push ECR → `sam validate/deploy` (có nhánh fallback AWS CLI) → gọi API thật → tải PDF bằng chứng vào `docs/evidence/week2/06-sam/`.
- `week3_smoke_test.ps1`: Smoke test E2E 5 ca qua endpoint API Gateway thật (3 template + 2 ca lỗi), kiểm tra `X-Amz-Expires=600`, đối chiếu kích thước và SHA-256, che presigned URL khi lưu JSON.
- `week3_audit_and_cw.ps1`: Audit 6 hạng mục bảo mật và lấy log/metrics Cold–Warm Start từ CloudWatch.
- `week3_deploy.ps1`: Quy trình deploy một lệnh (`sam validate` → build → push ECR → `sam deploy` → smoke test); cờ `-Clean` xóa stack cũ rồi tạo lại từ đầu.
- `week3_throttle_test.ps1`: Gửi tải đồng thời 60/300 request vào stage `prod` để kiểm thử hành vi API throttling.
- `week3_benchmark.ps1`: Benchmark 4 mức memory (`512`/`1024`/`1536`/`2048 MB`) × 3 lần trên AWS, lưu CSV và tự trả về `1024 MB`.
- `week4_cleanup.ps1`: Dọn sạch 100% tài nguyên đồ án (stack `pdf-gen-service`, bucket `pdf-gen-output-24110300`, ECR `pdf-gen-lambda`, stack/bucket `aws-sam-cli-managed-default`) và ghi log xác minh.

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

Chạy script tự động dọn sạch 100% tài nguyên từ thư mục gốc repo (PowerShell đã đăng nhập AWS CLI):

```powershell
.\infra\week4_cleanup.ps1
```

Script tự kiểm tra danh tính AWS, yêu cầu gõ `DELETE` xác nhận (bỏ qua bằng `-Force`), rồi lần lượt xóa: stack `pdf-gen-service`, bucket `pdf-gen-output-24110300` (kể cả versions/delete markers nếu có), ECR repository `pdf-gen-lambda`, stack và `SourceBucket` của `aws-sam-cli-managed-default`, đồng thời tắt container local `pdf-rie` và xuất log xác minh vào `docs/evidence/week4/cleanup/cleanup_verify.txt`. Sau đó chụp màn hình xác nhận và bấm **End Lab**.
