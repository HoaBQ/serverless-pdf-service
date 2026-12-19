# NHẬT KÝ CÔNG VIỆC TUẦN 3 (WORKLOG — WEEK 3)

### Học phần: Điện toán đám mây · Đợt 2 — HK1 (2026–2027)
### Đề tài: Serverless PDF Generation Service
### Thời gian: 18/12/2026 – 24/12/2026
### Môi trường: AWS Learner Lab · `us-east-1`

## Tổng hợp giờ làm

| Thành viên | MSSV | Giờ yêu cầu | Giờ thực tế |
|---|---:|---:|---:|
| Bùi Quang Hòa (trưởng nhóm) | `24110213` | ≥ 8.0h | 4.5h (tạm tính đến `19/12`, chờ cập nhật các buổi `20/12–24/12`) |
| Võ Thành Phát | `24110300` | ≥ 8.0h | Chưa tổng kết |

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

### Các ngày còn lại

Bổ sung ngày, khung giờ, thời lượng thực tế, đầu việc, commit hash và bằng chứng sau mỗi buổi. Không điền giờ dự kiến như giờ đã làm.
