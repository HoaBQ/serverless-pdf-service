# NHẬT KÝ CÔNG VIỆC TUẦN 2 (WORKLOG — WEEK 2)

### Học phần: Điện toán đám mây · Đợt 2 — HK1 (2026–2027)
### Đề tài: Serverless PDF Generation Service
### Thời gian: 12/12/2026 – 17/12/2026
### Môi trường: AWS Learner Lab · `us-east-1`

## Tổng hợp giờ làm

| Thành viên | MSSV | Giờ yêu cầu | Giờ thực tế |
|---|---:|---:|---:|
| Bùi Quang Hòa (trưởng nhóm) | `24110213` | ≥ 8.0h | 8.5h (3.0 + 1.5 + 2.0 + 2.0) — Đạt |
| Võ Thành Phát | `24110300` | ≥ 8.0h | 9.5h (2.0 + 3.5 + 4.0) — Đạt |

## Phân công thực tế

- **Võ Thành Phát (`24110300`):** storage/S3 và khung handler, PR #2 (12/12); kiểm thử RIE, chuẩn bị môi trường AWS CLI/SAM/Docker (15/12 chiều); push ECR, deploy SAM, kiểm tra API/tag/PDF AWS và evidence 05–06 (15/12 tối).
- **Bùi Quang Hòa (`24110213`):** nghiên cứu và gia cố handler, test local (13/12); test storage và build container local (14/12); rà soát độc lập `05-07` và đồng bộ bucket thật (16/12 sáng `05:00–07:00`); viết Báo cáo Tuần 2 `.md/.docx/.pdf` (16/12 sáng `08:00–10:00`).
- Tổng giờ nhóm đến `16/12/2026`: **18.0 giờ** (`8.5h + 9.5h`, cả hai thành viên đều đạt yêu cầu ≥ 8.0h/tuần).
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
- Commit hash: `afa06d80e9b6e660cc67ded8a2aae35ca73213c4`.

### Thứ Hai 14/12/2026 — Bùi Quang Hòa (`24110213`) — 1.5 giờ

- Khung giờ: `19:30–21:00` (1.5 giờ; SV đã xác nhận).
- Bổ sung `tests/test_storage.py` với 4 unit test mock S3 cho upload PDF và TTL presigned URL; người dùng chạy test và xác nhận kết quả `Ran 4 tests` / `OK`.
- Build container local bằng Docker Desktop với tag `pdf-gen-lambda:week2`; bằng chứng ảnh cho thấy build hoàn tất trên `linux/amd64`, image ID `44d66c1781b2`, disk usage `950 MB`, content size `239 MB`.
- Rà soát kết quả, phân loại ảnh evidence và cập nhật worklog/evidence README.
- Bằng chứng: `docs/evidence/week2/02-storage/` và `docs/evidence/week2/03-container/`.
- Phạm vi: test storage dùng mock, Docker build local; chưa phải ECR push, RIE invocation hay deploy AWS.
- Commit hash: `63bbbba12202c5599ae5efdcae74cb2424c88ae3`.

### Thứ Ba 15/12/2026 — Võ Thành Phát (`24110300`) — buổi chiều — 3.5 giờ

- Khung giờ: `12:30–16:00` (3.5 giờ; SV đã xác nhận).
- ~`13:30`: chạy `infra/week1_setup.sh` trên AWS Learner Lab (account `453958680615`, CloudShell, `06:32 UTC`), kiểm tra tag S3/ECR, Block Public Access và 3 prefix `pdfs/`.
- Cài AWS CLI, SAM CLI, WSL và Docker Desktop trên máy cá nhân.
- `14:49–14:51`: chạy `infra/week2_rie_test.ps1 -Build` (build 79 s); 6/6 request đúng kỳ vọng (4×200, 2×400); cold start 2445 ms, warm 739 ms.
- Kiểm tra 4 PDF RIE: 1 trang A4, font Be Vietnam Pro nhúng, dấu tiếng Việt đúng.
- Bằng chứng: `docs/evidence/week2/04-rie/`.
- Phạm vi: RIE chạy cục bộ, chưa chứng minh Lambda/API Gateway thật.
- Commit hash: `5cd7ffd50ea7378e686120a359beb64f5ac0070b`.

### Thứ Ba 15/12/2026 — Võ Thành Phát (`24110300`) — buổi tối — 4.0 giờ

- Khung giờ: `19:00–23:00` (4.0 giờ).
- `19:38`: build và push image `v1.0` lên ECR (digest `653ea8b5...4c7a`); `sam deploy` lỗi thiếu `--image-repository`, đã sửa `infra/week2_deploy.ps1`. Stack `pdf-gen-service` `CREATE_COMPLETE` lúc `19:40`, gọi API thật thành công.
- Kiểm tra tag bằng Resource Groups Tagging API: Owner của Lambda, log group, API bị mất dấu `_`; truyền `OwnerTag=24110213_24110300` vào `--parameter-overrides` và deploy lại.
- `21:11`: build lại không cache, push bị timeout mạng; chạy lại, push thành công lúc `21:37`, tag `v1.0` trỏ digest `798c1de2...8a9f`. Chạy `aws lambda update-function-code` để Lambda dùng digest mới, `CodeSha256` khớp ECR.
- Gọi API 3 lần (`render_time_ms` 844–879, 77666 bytes, cùng sha256); kiểm tra PDF AWS: dấu tiếng Việt đúng, font nhúng, 1 trang A4.
- Chụp 7 ảnh Console, viết README `05-ecr` và `06-sam`.
- Bằng chứng: `docs/evidence/week2/05-ecr/`, `docs/evidence/week2/06-sam/`.
- Commit hash: `b968990de150bd382b5d89643a0a5ea71a3db83a`.

### Thứ Tư 16/12/2026 — Bùi Quang Hòa (`24110213`) — buổi sáng — 2.0 giờ

- Khung giờ: `05:00–07:00` (2.0 giờ).
- Rà soát độc lập evidence mốc `05-ecr`, `06-sam` và `07-billing` do SV2 thực hiện buổi tối 15/12: đối chiếu README với ảnh Console (tag/digest/pushed date), cấu hình Lambda (1024 MB, 30 s, `LabRole`, concurrency 5), 3 lần gọi API (879.2 / 844.57 / 878.84 ms, 77666 bytes, cùng sha256), tags chuẩn và billing `$0.00`.
- Ghi kết quả rà soát vào mục "Rà soát độc lập" trong README từng mốc và tổng hợp tại `docs/evidence/week2/README.md`.
- Chỉnh bucket name `pdf-gen-output-24110300` cho các file cấu hình/docs còn giữ tên cũ (`infra/template.yaml`, `infra/week1_setup.sh`, `tests/test_handler_local.py`) cho khớp với bucket thật trên account Learner Lab `453958680615`; bảng naming tuần 1 trong `docs/standards/QUY_CHUAN_TAGGING.md` giữ nguyên làm tham chiếu lịch sử, có dòng ghi chú cập nhật.
- Bằng chứng: mục "Rà soát độc lập (mục 16/12)" trong `docs/evidence/week2/05-ecr/README.md`, `06-sam/README.md`, `07-billing/README.md`.
- Commit hash: `b85ad1ee4256157ca1131289f62527ea1df22d0f`.

### Thứ Tư 16/12/2026 — Bùi Quang Hòa (`24110213`) — viết báo cáo Tuần 2 — 2.0 giờ

- Khung giờ: `08:00–10:00` (2.0 giờ).
- Tổng hợp dữ kiện thực tế Tuần 2 từ mã nguồn (`src/handler.py`, `src/storage/`, `infra/`, `tests/`), bảng commit hash, log RIE (`04-rie/`), thông số triển khai ECR/SAM (`05-ecr/`, `06-sam/`) và chi phí Billing (`07-billing/`).
- Soạn hoàn chỉnh `docs/reports/week2/Bao_Cao_Tuan_2_PDF_Generation_Service.{md,docx,pdf}` kèm 13 ảnh minh chứng chụp từ AWS Console và kiểm thử cục bộ; rà soát chuẩn font `Times New Roman`, giãn dòng `1.5`, căn lề, bullet list chuẩn Word và cập nhật worklog Tuần 2.
- Sản phẩm: `docs/reports/week2/Bao_Cao_Tuan_2_PDF_Generation_Service.{md,docx,pdf}`, `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_2.md`.
- Commit hash: bổ sung sau khi commit báo cáo Tuần 2.

### Các ngày còn lại

Bổ sung ngày, khung giờ, thời lượng thực tế, đầu việc, commit hash và bằng chứng sau mỗi buổi. Không điền giờ dự kiến như giờ đã làm.


