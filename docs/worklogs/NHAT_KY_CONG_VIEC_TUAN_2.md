# NHẬT KÝ CÔNG VIỆC TUẦN 2 (WORKLOG — WEEK 2)

### Học phần: Điện toán đám mây · Đợt 2 — HK1 (2026–2027)
### Đề tài: Serverless PDF Generation Service
### Thời gian: 12/12/2026 – 17/12/2026
### Môi trường dự kiến: AWS Learner Lab · `us-east-1`

## Tổng hợp giờ làm

| Thành viên | MSSV | Giờ yêu cầu | Giờ thực tế |
|---|---:|---:|---:|
| Bùi Quang Hòa (trưởng nhóm) | `24110213` | ≥ 8.0h | Chưa tổng kết |
| Võ Thành Phát | `24110300` | ≥ 8.0h | Chưa tổng kết |

## Nhật ký theo ngày

### Thứ Bảy 12/12/2026 — Võ Thành Phát (`24110300`) — 2.0 giờ

- Khung giờ: `20:30–22:30` (2.0 giờ; khớp mốc tạo commit `22:06` và merge PR #2 lúc `22:07`).
- Khởi tạo module `src/storage/` (`__init__.py`, `s3_storage.py` với `upload_pdf` và `generate_presigned_url` dùng `boto3`, `DEFAULT_PRESIGNED_TTL = 600`).
- Viết khung `src/handler.py` nhận payload JSON, render PDF, upload vào prefix `pdfs/` trên S3 và trả presigned URL kèm metrics.
- Viết `tests/test_handler.py` (5 unit test mock S3 & renderer), tạo nhánh và merge PR #2 (`ba8f6e3`) lúc `22:07`.
- Commit / PR: `8c5787f5eed05927ec8d03033908a4809a617bda` (merge PR #2 `ba8f6e33d57d86db3e7df58c054125746dcd7bcb`).

### Chủ Nhật 13/12/2026 — Bùi Quang Hòa (`24110213`) — 3.0 giờ

- Khung giờ: `10:00–13:00` (3.0 giờ).
- `10:00–10:30`: nghiên cứu luồng API Gateway → Lambda, Lambda container/RIE và S3 presigned URL; ghi quyết định cùng 5 nguồn tài liệu chính thức AWS.
- `10:30–11:45`: đối chiếu và hợp nhất với PR #2 (`8c5787f`), gia cố `src/handler.py` (hỗ trợ cả `template` và `template_name`, validate base64/dict, `isBase64Encoded`, trả kèm `s3_key`/`presigned_url`/`expires_in`, ẩn chi tiết lỗi 500) và fix tìm MSYS2 DLL cho `tests/test_handler.py` trên Windows.
- `11:45–12:30`: xây dựng và chạy `tests/test_handler_local.py` (render PDF thật cho 3 template tiếng Việt + mock S3) và `tests/test_handler.py`.
- `12:30–13:00`: rà soát evidence và cập nhật hồ sơ Tuần 2.
- Tài liệu nghiên cứu: `docs/research/week2/2026-12-13-handler-design.md`.
- Mã và script kiểm tra: `src/handler.py`, `tests/test_handler.py`, `tests/test_handler_local.py`.
- Bằng chứng: `docs/evidence/week2/01-handler/`.
- Commit hash: bổ sung sau commit gộp cuối ngày.

### Thứ Hai 14/12/2026 — Bùi Quang Hòa (`24110213`) — ước tính 1.5 giờ

- **Thời lượng 1.5 giờ là ước tính theo các việc và trao đổi trong phiên; cần xác nhận/chỉnh theo thời gian thực tế trước khi nộp worklog.**
- Bổ sung `tests/test_storage.py` với 4 unit test mock S3 cho upload PDF và TTL presigned URL; người dùng chạy test và xác nhận kết quả `Ran 4 tests` / `OK`.
- Build container local bằng Docker Desktop với tag `pdf-gen-lambda:week2`; bằng chứng ảnh cho thấy build hoàn tất trên `linux/amd64`, image ID `44d66c1781b2`, disk usage `950 MB`, content size `239 MB`.
- Rà soát kết quả, phân loại ảnh evidence và cập nhật worklog/evidence README.
- Bằng chứng: `docs/evidence/week2/02-storage/` và `docs/evidence/week2/03-container/`.
- Phạm vi: test storage dùng mock, Docker build local; chưa phải ECR push, RIE invocation hay deploy AWS.
- Commit hash: bổ sung sau commit gộp cuối ngày.

### Thứ Ba 15/12/2026 — Võ Thành Phát (`24110300`) — buổi chiều

- Khung giờ: `12:30–16:00` (3.5 giờ; SV đã xác nhận).
- ~`13:30`: chạy `infra/week1_setup.sh` trên AWS Learner Lab (account `453958680615`, CloudShell, `06:32 UTC`), kiểm tra tag S3/ECR, Block Public Access và 3 prefix `pdfs/`.
- Cài AWS CLI, SAM CLI, WSL và Docker Desktop trên máy cá nhân.
- `14:49–14:51`: chạy `infra/week2_rie_test.ps1 -Build` (build 79 s); 6/6 request đúng kỳ vọng (4×200, 2×400); cold start 2445 ms, warm 739 ms.
- Kiểm tra 4 PDF RIE: 1 trang A4, font Be Vietnam Pro nhúng, dấu tiếng Việt đúng.
- Bằng chứng: `docs/evidence/week2/04-rie/`.
- Phạm vi: RIE chạy cục bộ, chưa chứng minh Lambda/API Gateway thật.
- Commit hash: bổ sung sau commit.

### Các ngày còn lại

Bổ sung ngày, khung giờ, thời lượng thực tế, đầu việc, commit hash và bằng chứng sau mỗi buổi. Không điền giờ dự kiến như giờ đã làm.
