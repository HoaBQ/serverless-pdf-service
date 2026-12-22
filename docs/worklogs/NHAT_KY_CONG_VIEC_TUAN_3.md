# NHẬT KÝ CÔNG VIỆC TUẦN 3 (WORKLOG — WEEK 3)

### Học phần: Điện toán đám mây · Đợt 2 — HK1 (2026–2027)
### Đề tài: Serverless PDF Generation Service
### Thời gian: 18/12/2026 – 24/12/2026
### Môi trường: AWS Learner Lab · `us-east-1`

## Tổng hợp giờ làm

| Thành viên | MSSV | Giờ yêu cầu | Giờ thực tế |
|---|---:|---:|---:|
| Bùi Quang Hòa (trưởng nhóm) | `24110213` | ≥ 8.0h | 4.5h (tính đến `19/12`) |
| Võ Thành Phát | `24110300` | ≥ 8.0h | 8h (tính đến `23:30 22/12`) |

## Nhật ký theo ngày

### Thứ Bảy 19/12/2026 — Bùi Quang Hòa (`24110213`) — 4.5 giờ

- Khung giờ: `09:00–13:30` (4.5 giờ — gộp cả hai đầu việc bảo mật `03-security` và CloudWatch monitoring `02-cloudwatch` vào buổi sáng `19/12`, kế thừa bản kế hoạch `KE_HOACH_CHI_TIET_TUAN_3.md` commit `b21503d`).
- `09:00–10:15`: rà soát lại `KE_HOACH_CHI_TIET_TUAN_3.md` và kiến trúc hiện tại trên nhánh `main`, xác định thiếu định dạng JSON structured log và `request_id` trong `src/handler.py`, chuẩn bị danh mục kiểm tra 6 hạng mục bảo mật và kịch bản đo Cold/Warm Start thật trên AWS.
- `10:15–11:45`: nâng cấp `src/handler.py` xuất JSON structured log (`event`, `request_id`, `template`, `s3_key`, `render_time_ms`, `file_size_bytes`, `sha256`), cập nhật unit test `tests/test_handler.py`; viết `infra/week3_audit_and_cw.ps1` và bổ sung nhánh AWS CLI fallback trong `infra/week2_deploy.ps1` cho máy không cài SAM CLI.
- `11:45–13:05`: bật Docker Desktop và AWS Learner Lab (`453958680615`, `us-east-1`), build và push container image `:v1.1` lên ECR, cập nhật hàm Lambda `PDFGenService-Generator` và chạy `infra/week3_audit_and_cw.ps1`:
  - Bảo mật (6/6 hạng mục đạt): `LabRole`, S3 Block Public Access = `true` (không bucket policy public), `PRESIGNED_TTL=600`, HTTP API `pdf-gen-service` stage `prod` throttle `5/10`, `ReservedConcurrentExecutions=5`, 7 ARN gắn đủ 3 tag chuẩn.
  - CloudWatch (`:v1.1`, `1024 MB`): xác nhận JSON structured log có `request_id`, Log Group retention `7` ngày, 1 Cold Start (`Init Duration 3701.66 ms`, `Duration 1790.41 ms`, `Max Memory Used 140 MB`) + 4 Warm Start (`Duration 650.68–750.05 ms`, `Max Memory Used 145–148 MB`), `Errors = 0`, `Throttles = 0`.
- `13:05–13:30`: chụp 6 ảnh AWS Console (`03-security/` và `02-cloudwatch/`), tắt phiên Learner Lab (`End Lab`), sắp xếp bằng chứng và cập nhật `docs/evidence/week3/`, kế hoạch và worklog Tuần 3.
- Commit hash: bổ sung ở lần cập nhật kế tiếp (`b21503d` cho file kế hoạch Tuần 3).

### Thứ Ba 22/12/2026 — Võ Thành Phát (`24110300`) — 8 giờ

- Khung giờ: `11:00–16:00` (5 giờ) và `20h30–23:30` (3 giờ).
- `11:00–12:00`: viết `infra/week3_smoke_test.ps1` (3 template + 2 ca lỗi, kiểm tra TTL, kích thước, SHA-256, che presigned URL) và `infra/week3_deploy.ps1`; sửa `infra/week2_deploy.ps1` (AI-assisted).
- `12:00–13:15`: chạy smoke test E2E qua API Gateway, 5/5 pass (`01-e2e/`); chạy `week3_deploy.ps1 -Clean` (xóa stack, build và push image `v1.2`, deploy lại từ đầu), smoke test sau deploy 5/5 pass; chụp ảnh stack trên CloudFormation (`04-iac/`).
- `13:15–16:00`: rà soát chéo `02-cloudwatch/` và `03-security/` (ghi nhận mục TTL trong báo cáo bảo mật cần sửa); bổ sung ghi chú dọn tài nguyên trong `infra/README.md`; hoàn thiện evidence và worklog tuần 3; rà `git status`, `.gitignore`, kiểm tra không có credentials hay presigned URL; commit và push nhánh `feat/week3-e2e-iac` (AI-assisted).
- Commit hash: `08d00a1cfe0c56ceee8ca7c8ec4fe2064bd7b74a`.
- Buổi tối `20:30–23:30`, 3 giờ:
  - `20:30–22:25`: chuyển presigned URL sang ký SigV4, thêm unit test; siết điều kiện TTL trong smoke test và audit; viết `infra/week3_throttle_test.ps1` (AI-assisted).
  - `22:25–22:50`: deploy image `v1.3`, smoke test 5/5; chạy lại audit 6 hạng mục, đo cold/warm; thử throttle 60 và 300 request (không có 429).
  - `22:50–23:25`: cập nhật README evidence `01`–`04`, lọc log deploy, commit và push, rà soát worklog và kế hoạch (AI-assisted).
- Commit hash buổi tối: `cf5695c976139f9dbc2ebbd64f77eaf2dfbe1f6b`, `284985f8b9b738d47cdce7e7033a68eaa320b589`.

### Các ngày còn lại

Bổ sung ngày, khung giờ, thời lượng thực tế, đầu việc, commit hash và bằng chứng sau mỗi buổi. Không điền giờ dự kiến như giờ đã làm.