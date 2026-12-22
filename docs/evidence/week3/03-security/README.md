# 03 - Báo cáo kiểm tra bảo mật (19/12/2026 — gộp hạng mục 18/12)

- Người thực hiện: Bùi Quang Hòa (`24110213`) | Account: `453958680615` | Region: `us-east-1`
- Thời điểm kiểm tra CLI: `2026-12-19 13:19:46 +07:00`
- Log kiểm tra CLI: `security_check_output.txt` (sinh từ `infra/week3_audit_and_cw.ps1`)

## Kết quả kiểm tra 6 hạng mục

| STT | Hạng mục | Tiêu chí kiểm tra | Kết quả thực tế |
| :---: | :--- | :--- | :--- |
| 1 | Quyền IAM | Chỉ dùng `LabRole` có sẵn, không tạo IAM User/Role mới | **Đạt** — `arn:aws:iam::453958680615:role/LabRole` |
| 2 | S3 Private & Public Access | `Block all public access` = `true` cả 4 cờ, không policy public | **Đạt** — `BlockPublicAcls`, `IgnorePublicAcls`, `BlockPublicPolicy`, `RestrictPublicBuckets` đều `true`; `No bucket policy attached` |
| 3 | Presigned URL TTL | `PRESIGNED_TTL=600` (10 phút), URL chứa `X-Amz-Expires=600` | **Đạt** — env `PRESIGNED_TTL = 600`; 4/4 lần gọi kiểm tra URL có `X-Amz-Expires=600` |
| 4 | API Gateway Throttling | HTTP API `pdf-gen-service` stage `prod`: `Rate = 5`, `Burst = 10` | **Đạt** — `ThrottlingRateLimit: 5.0`, `ThrottlingBurstLimit: 10` |
| 5 | Lambda Concurrency | `ReservedConcurrentExecutions = 5` (`<= 10`) | **Đạt** — `ReservedConcurrentExecutions: 5` (Memory `1024 MB`, Timeout `30 s`) |
| 6 | Tagging | Đủ `Project=PDFGenService`, `Owner=24110213_24110300`, `Environment=Development` | **Đạt** — Resource Groups Tagging API trả đủ 7 ARN (`LogGroup`, `CloudFormation Stack`, `PdfHttpApi`, `PdfHttpApiprodStage`, `ECR`, `Lambda`, `S3 Bucket`); Console Tag Editor bị giới hạn quyền trên Learner Lab nên xác minh qua Stack Tags + CLI |

## Ảnh đã lưu trong thư mục

- `s3_block_public_access.png`: tab Permissions của `pdf-gen-output-24110300` xác nhận Block all public access = On và Bucket policy trống.
- `apigw_prod_throttling.png`: HTTP API `pdf-gen-service` stage `prod` thấy `Rate limit = 5`, `Burst limit = 10`.
- `tagging_resources.png`: CloudFormation Stack `pdf-gen-service` tab Stack info thấy đủ 3 tag chuẩn.

## Rà soát chéo — Võ Thành Phát (24110300)

- Khớp với log CLI và ảnh: `LabRole`, Block Public Access, không có bucket policy, throttle 5/10, concurrency 5, tag trên 7 ARN.
- Cần sửa: hạng mục 3 ghi URL có `X-Amz-Expires=600`, nhưng log không chứng minh được. Script dùng `-or expires_in`, và boto3 ở `us-east-1` mặc định ký SigV2 (`Expires=<epoch>`), đã thử cục bộ bằng boto3 1.45.6. TTL 600s vẫn có ở env `PRESIGNED_TTL`; kiểm tra lại URL thật bằng `week3_smoke_test.ps1`.
