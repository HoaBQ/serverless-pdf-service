# BÁO CÁO TỔNG KẾT ĐỒ ÁN — TUẦN 4

**ĐỀ TÀI:** DỊCH VỤ TẠO TỆP PDF TỰ ĐỘNG BẰNG AWS LAMBDA CONTAINER IMAGE  
*(A PDF Generation Service (invoices, certificates) with Lambda Container Images)*

| Hạng mục | Thông tin chi tiết |
| :--- | :--- |
| **Học phần** | Điện toán đám mây (Cloud Computing) — Đợt 2, HK1 (2026 - 2027) |
| **Giảng viên hướng dẫn** | TS. Huỳnh Xuân Phụng |
| **Nhóm đề tài** | Serverless |
| **Sinh viên thực hiện 1** | Bùi Quang Hòa — MSSV: `24110213` (Trưởng nhóm) |
| **Sinh viên thực hiện 2** | Võ Thành Phát — MSSV: `24110300` (Thành viên) |
| **Thời gian thực hiện** | 4 tuần (`04/12/2026` – `31/12/2026`, tổng hợp đến ngày `29/12/2026`) |
| **Môi trường triển khai** | AWS Learner Lab \| Account: `453958680615` \| Region: `us-east-1` \| IAM: `LabRole` |
| **GitHub Repository** | https://github.com/HoaBQ/serverless-pdf-service |
| **Video demo (≤ 10 phút)** | https://drive.google.com/drive/folders/1x8diwWt5KXfNpIXSqkpqS2yJBk9Bbvu-?usp=sharing |

---

## 1. TỔNG QUAN ĐỀ TÀI VÀ RÀNG BUỘC LEARNER LAB

### 1.1. Mục tiêu và phạm vi Phase 1
Đề tài xây dựng dịch vụ sinh tệp PDF tự động từ dữ liệu JSON và mẫu HTML trên nền tảng AWS Serverless (Phase 1 trong lộ trình 4 tuần môn học). Thay vì duy trì máy chủ chạy liên tục, nhóm đóng gói thư viện **WeasyPrint** cùng bộ font tiếng Việt **Be Vietnam Pro** vào **AWS Lambda Container Image** lưu trên **Amazon ECR**. Yêu cầu đi qua **Amazon API Gateway (HTTP API)**, Lambda tạo tệp PDF lưu vào **Amazon S3 private**, rồi trả về **Presigned URL (SigV4)** hết hạn sau `600 s` kèm các thông số đo lường (`render_time_ms`, `file_size_bytes`, `sha256`).

Các yêu cầu đầu ra của đề tài đã hoàn thành trong 4 tuần:
- Một container image đóng gói WeasyPrint và font tiếng Việt đẩy lên Amazon ECR (`pdf-gen-lambda`, các tag `v1.0` đến `v1.3`).
- Một hàm AWS Lambda (`PDFGenService-Generator`) nhận JSON + tên template, xuất PDF lên S3 private và trả về Presigned URL.
- Ba mẫu HTML/Jinja2 hỗ trợ đầy đủ dấu tiếng Việt: `invoice` (A4 dọc), `certificate` (A4 ngang) và `report` (A4 dọc).
- Đo đạc thực tế thời gian render, Cold/Warm Start, kích thước tệp PDF và benchmark 4 mức memory trên AWS (`512`, `1024`, `1536`, `2048 MB`).
- Tuân thủ nghiêm ngặt ràng buộc AWS Learner Lab: chỉ dùng Region `us-east-1`, vai trò có sẵn `LabRole`, `ReservedConcurrentExecutions = 5` (≤ 10), API throttling `5 req/s` / burst `10`, không khởi tạo EC2/EBS và gắn đủ 3 tag `Project=PDFGenService`, `Owner=24110213_24110300`, `Environment=Development`.

### 1.2. Đối chiếu tiến độ 4 tuần

| Tuần | Thời gian | Trọng tâm | Trạng thái |
| :---: | :---: | :--- | :--- |
| Tuần 1 | `04/12 – 10/12` | Chọn WeasyPrint, vẽ kiến trúc, dựng nền tảng S3/ECR/`LabRole`, viết renderer + 3 template tiếng Việt và test local. | Đã hoàn thành (`docs/reports/week1/`) |
| Tuần 2 | `12/12 – 17/12` | Viết Lambda handler + S3 storage, test unit/local, build Docker `linux/amd64`, test RIE, push ECR `v1.0`, deploy SAM lần đầu. | Đã hoàn thành (`docs/reports/week2/`) |
| Tuần 3 | `18/12 – 24/12` | Smoke test E2E 5/5, CloudWatch JSON structured logs, audit bảo mật 6 mục, chuyển SigV4, deploy một lệnh (`-Clean`), benchmark 4 mức memory, Billing và kịch bản demo. | Đã hoàn thành (`docs/reports/week3/`) |
| Tuần 4 | `25/12 – 31/12` | Cập nhật sơ đồ kiến trúc, hoàn thiện báo cáo tổng 4 tuần, quay video demo ≤ 10 phút; chụp Billing cuối đợt (`$0.03` MTD), dọn sạch 100% tài nguyên AWS và `End Lab`. | Đã hoàn thành kỹ thuật & dọn sạch tài nguyên (`docs/evidence/week4/`) |

---

## 2. KIẾN TRÚC HỆ THỐNG VÀ CẤU TRÚC MÃ NGUỒN

### 2.1. Kiến trúc triển khai và lựa chọn công nghệ
Luồng xử lý đi theo thứ tự: Client gửi `POST /generate-pdf` → **API Gateway HTTP API** (`prod`, rate `5 req/s`, burst `10`) → **AWS Lambda** (`PDFGenService-Generator`, `PackageType: Image`, `1024 MB`, timeout `30 s`, `LabRole`, concurrency `5`) → **WeasyPrint + Jinja2** render từ whitelist 3 template → ghi tệp nhị phân vào **Amazon S3 private** (`pdf-gen-output-24110300`, bật đủ 4 cờ Block Public Access, lifecycle xóa sau `3` ngày) → ký **Presigned URL SigV4** (`X-Amz-Expires=600`) trả về JSON kèm metrics; toàn bộ log thực thi ghi dạng JSON về **CloudWatch Logs** (`/aws/lambda/PDFGenService-Generator`, retention `7` ngày).

Về lý do chọn WeasyPrint thay cho Headless Chromium: image sau đóng gói gọn hơn nhiều (~`239 MB` content size trên ECR), cold start ngắn hơn và hỗ trợ tốt CSS `@page` cho khổ in A4 dọc/ngang.

![Hình 1: Sơ đồ kiến trúc tổng thể hệ thống Serverless PDF Generation Service](../../architecture/architecture_diagram_week1.png)  
> **Hình 1:** Sơ đồ kiến trúc hệ thống (đã cập nhật tên bucket thực tế `pdf-gen-output-24110300` tại PR #8 ngày `27/12/2026`).

### 2.2. Cấu trúc repository và các mốc commit chính

```text
serverless-pdf-service/
├── fonts/                              # Bộ font Be Vietnam Pro (4 kiểu: Regular/Bold/Italic/BoldItalic)
├── src/
│   ├── handler.py                      # Điểm vào Lambda: validate JSON/base64, JSON structured log
│   ├── renderer/pdf_renderer.py        # Whitelist 3 template, autoescape, url_fetcher chặn SSRF/LFI
│   ├── storage/s3_storage.py           # upload_pdf & generate_presigned_url (SigV4, TTL 600s)
│   └── templates/                      # invoice.html, certificate.html, report.html
├── infra/
│   ├── Dockerfile                      # Base public.ecr.aws/lambda/python:3.12 + Pango/Cairo + font VN
│   ├── template.yaml                   # SAM / CloudFormation IaC (Lambda, HTTP API, LogGroup, S3 tùy chọn)
│   ├── week1_setup.sh                  # Dựng nền S3/ECR + tag + lifecycle trên CloudShell
│   ├── week2_rie_test.ps1              # Build & chạy thử Lambda RIE cổng 9000 (6 ca)
│   ├── week2_deploy.ps1                # Build/push ECR + SAM deploy (có fallback AWS CLI)
│   ├── week3_deploy.ps1                # Deploy một lệnh (-Clean xóa stack & dựng lại từ đầu)
│   ├── week3_smoke_test.ps1            # Kiểm thử E2E 5 ca qua API Gateway thật (che URL)
│   ├── week3_audit_and_cw.ps1          # Audit 6 mục bảo mật & lấy log/metrics CloudWatch
│   ├── week3_throttle_test.ps1         # Gửi tải 60/300 request thử hành vi throttling
│   └── week3_benchmark.ps1             # Benchmark 4 mức memory x 3 lần trên AWS
├── tests/                              # Payload mẫu JSON & unit/integration test cục bộ
└── docs/                               # architecture, plans, standards, worklogs, evidence, reports
```

| Tuần | Mốc / PR | Ngày | Nội dung chính | Commit / Merge Hash |
| :---: | :---: | :---: | :--- | :--- |
| W1 | Khởi tạo & PR #1 | `09–10/12` | Kiến trúc, `template.yaml`, `week1_setup.sh`, 3 template + font + renderer + test local | [`7344b46`](https://github.com/HoaBQ/serverless-pdf-service/commit/7344b46), [`dcf9a19`](https://github.com/HoaBQ/serverless-pdf-service/commit/dcf9a19), [`b6dc833`](https://github.com/HoaBQ/serverless-pdf-service/commit/b6dc833), [`65ed22b`](https://github.com/HoaBQ/serverless-pdf-service/commit/65ed22b) |
| W2 | PR #2 & Handler/Storage | `12–14/12` | Khung handler + S3 storage, gia cố `handler.py`, test local `9/9`, test storage `4/4`, build Docker local | [`8c5787f`](https://github.com/HoaBQ/serverless-pdf-service/commit/8c5787f), [`afa06d8`](https://github.com/HoaBQ/serverless-pdf-service/commit/afa06d8), [`63bbbba`](https://github.com/HoaBQ/serverless-pdf-service/commit/63bbbba) |
| W2 | PR #3, PR #4 & Báo cáo W2 | `15–16/12` | RIE `6/6`, push ECR `v1.0`, deploy SAM `pdf-gen-service`, Billing `$0.00`, rà soát độc lập và Báo cáo Tuần 2 | [`5cd7ffd`](https://github.com/HoaBQ/serverless-pdf-service/commit/5cd7ffd), [`b968990`](https://github.com/HoaBQ/serverless-pdf-service/commit/b968990), [`b85ad1e`](https://github.com/HoaBQ/serverless-pdf-service/commit/b85ad1e), [`244e6e1`](https://github.com/HoaBQ/serverless-pdf-service/commit/244e6e1) |
| W3 | CloudWatch & Bảo mật | `18–19/12` | Kế hoạch Tuần 3, JSON structured log, deploy `:v1.1`, audit 6/6, đo Cold/Warm Start + 6 ảnh Console | [`b21503d`](https://github.com/HoaBQ/serverless-pdf-service/commit/b21503d), [`c6143e2`](https://github.com/HoaBQ/serverless-pdf-service/commit/c6143e2) |
| W3 | PR #5 & PR #7 | `22/12` | Smoke test `5/5`, `week3_deploy.ps1 -Clean` (`v1.2`), chuyển SigV4 (`v1.3`), thử throttle, script benchmark | [`08d00a1`](https://github.com/HoaBQ/serverless-pdf-service/commit/08d00a1) / [`b619db0`](https://github.com/HoaBQ/serverless-pdf-service/commit/b619db0), [`cf5695c`](https://github.com/HoaBQ/serverless-pdf-service/commit/cf5695c) / [`02251ca`](https://github.com/HoaBQ/serverless-pdf-service/commit/02251ca), [`36339cb`](https://github.com/HoaBQ/serverless-pdf-service/commit/36339cb) |
| W3 | Benchmark & Báo cáo W3 | `23/12` | Benchmark 12/12, Billing `$0.01` MTD, kịch bản video demo, Báo cáo Tuần 3 & worklog đủ `8.0h/SV` | [`65e5ba1`](https://github.com/HoaBQ/serverless-pdf-service/commit/65e5ba1) |
| W4 | Kế hoạch W4 & PR #8 | `24–27/12` | Hoàn thiện kế hoạch Tuần 4 và sửa tên bucket trên sơ đồ kiến trúc sang `pdf-gen-output-24110300` | [`cf01cc2`](https://github.com/HoaBQ/serverless-pdf-service/commit/cf01cc2), [`e75f893`](https://github.com/HoaBQ/serverless-pdf-service/commit/e75f893) / [`6d026d0`](https://github.com/HoaBQ/serverless-pdf-service/commit/6d026d0) |
| W4 | Video demo, Billing cuối & Dọn sạch | `28–29/12` | Quay video demo ≤ 10 phút, chụp Billing `$0.03`, chạy `week4_cleanup.ps1` dọn sạch 100% tài nguyên, viết Báo cáo tổng 4 tuần | `docs/evidence/week4/`, `docs/reports/week4/` |

---

## 3. KẾT QUẢ TRIỂN KHAI KỸ THUẬT QUA 4 TUẦN

### 3.1. Renderer tiếng Việt, Handler và Kiểm thử cục bộ / RIE
- **3 mẫu HTML tiếng Việt (`src/templates/`):** dùng font `Be Vietnam Pro` khai báo `@font-face`, dữ liệu mẫu chứa dấu tiếng Việt phức tạp (`Đắk Lắk`, `Nguyễn Thị Ánh Tuyết`, `Hệ quản trị Cơ sở dữ liệu Phân tán`). Render cục bộ trên Windows (Tuần 1): `invoice` `504.03 ms` (`22.094 B`), `certificate` `561.97 ms` (`78.504 B`), `report` `489.30 ms` (`23.459 B`); mỗi tệp đúng 1 trang A4.
- **Bảo vệ tầng ứng dụng (`src/renderer/pdf_renderer.py`, `src/handler.py`):** chỉ cho phép 3 template trong whitelist, bật Jinja2 `autoescape` chống XSS, giới hạn `url_fetcher` chỉ đọc trong `fonts/` và `assets/` chống SSRF/LFI. Handler kiểm tra chặt payload JSON/Base64, ẩn chi tiết stack trace khi trả HTTP `500` và ghi log lỗi về CloudWatch.
- **Kiểm thử cục bộ (Tuần 2):** `tests/test_handler.py` (`6/6` OK), `tests/test_storage.py` (`4/4` OK), `tests/test_handler_local.py` (`9/9 PASS` render PDF thật + mock S3).
- **Lambda RIE cổng `9000` (`infra/week2_rie_test.ps1 -Build`):** `6/6` ca đúng kỳ vọng (`invoice_cold` `2445 ms`, `invoice_warm` `739 ms`, `certificate` `1315 ms`, `report` `708 ms`, 2 ca lỗi HTTP `400`).

![Hình 2: Kết quả kiểm tra Lambda handler tích hợp cục bộ 9/9 PASS](../../evidence/week2/01-handler/handler_local_checks.png)  
> **Hình 2:** Kiểm thử tích hợp `tests/test_handler_local.py` (render PDF thật cho 3 template tiếng Việt + mock S3, `9/9 PASS`).

### 3.2. Triển khai ECR, SAM IaC và Kiểm thử E2E trên AWS thật
- **Amazon ECR & SAM:** Image build với `--platform linux/amd64 --provenance=false` (`~239 MB`) đẩy lên `pdf-gen-lambda` (`v1.0` ngày `15/12`, `v1.1` ngày `19/12`, `v1.2` và `v1.3` ngày `22/12`). Script `infra/week3_deploy.ps1 -Clean` chứng minh quy trình dựng lại từ sạch: xóa stack cũ (`b87d31a0-...`), push `v1.2` (`sha256:61d3bb07...9062`), tạo lại 5 tài nguyên `CREATE_COMPLETE` với API mới (`https://4bf2g6eo9f.execute-api.us-east-1.amazonaws.com/prod/generate-pdf`). Sau đó nâng tại chỗ lên `v1.3` (`sha256:469145c6...9129`) để bật ký SigV4.
- **Smoke test E2E (`infra/week3_smoke_test.ps1`, `22/12`, `v1.3`):** `5/5` pass qua API Gateway thật, đối chiếu kích thước và SHA-256 của PDF tải về từ Presigned URL SigV4 (`X-Amz-Expires=600`), che URL trước khi lưu JSON bằng chứng:

| Ca kiểm thử | Kỳ vọng | Thực tế | `WallMs` (client) | `RenderMs` | Dung lượng |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `invoice` | 200 | 200 | 3760 ms | 630.18 ms | 22.119 B |
| `certificate` | 200 | 200 | 1736 ms | 843.50 ms | 77.666 B |
| `report` | 200 | 200 | 948 ms | 458.72 ms | 23.488 B |
| `err_bad_template` (`template = "nope"`) | 400 | 400 | 537 ms | — | — |
| `err_missing_data` (thiếu khóa `data`) | 400 | 400 | 577 ms | — | — |

![Hình 3: Repository pdf-gen-lambda trên Amazon ECR](../../evidence/week2/05-ecr/ecr_image_v1_0.png)  
> **Hình 3:** Amazon ECR repository `pdf-gen-lambda` (`us-east-1`, bật `scanOnPush` và lifecycle giữ 5 image gần nhất).

![Hình 4: CloudFormation stack pdf-gen-service sau khi deploy lại từ sạch](../../evidence/week3/04-iac/stack_after_deploy.png)  
> **Hình 4:** Stack `pdf-gen-service` ở trạng thái `CREATE_COMPLETE` sau khi chạy `infra/week3_deploy.ps1 -Clean` ngày `22/12/2026`.

![Hình 5: Cấu hình bộ nhớ và timeout của hàm Lambda PDFGenService-Generator](../../evidence/week2/06-sam/lambda_config_general.png)  
> **Hình 5:** Cấu hình Lambda `1024 MB`, `Timeout 30 s` trên tài khoản `453958680615` (`us-east-1`).

![Hình 6: Cấu hình Reserved Concurrency = 5 trên AWS Lambda](../../evidence/week2/06-sam/lambda_config_concurrency.png)  
> **Hình 6:** Giới hạn đồng thời `Reserved concurrency = 5` (tuân thủ yêu cầu ≤ 10 của đề bài).

### 3.3. Bảo mật 6 hạng mục và Giám sát CloudWatch
- **Bảo mật (`03-security/`, kiểm tra lại `22/12` trên `:v1.3`):** đạt cả 6 mục cấu hình gồm `LabRole` có sẵn, S3 bật đủ 4 cờ Block Public Access (không có bucket policy public), Presigned URL ký **SigV4** với `X-Amz-Expires=600`, API Gateway stage `prod` cấu hình rate `5 req/s` / burst `10`, Lambda `ReservedConcurrentExecutions = 5`, và 7 ARN gắn đủ 3 tag chuẩn.
- **Lưu ý thử tải throttling:** khi chạy `infra/week3_throttle_test.ps1` gửi đồng thời `60` và `300` payload lỗi vào stage `prod`, toàn bộ request đều trả HTTP `400`, chưa quan sát được mã `429` (`0 response 429`). Hạn chế này được nêu rõ ở mục 9.
- **CloudWatch (`02-cloudwatch/`):** Log Group `/aws/lambda/PDFGenService-Generator` có retention `7` ngày; mỗi lần render thành công ghi một dòng JSON gồm `event`, `request_id`, `template`, `s3_key`, `render_time_ms`, `file_size_bytes` và `sha256`. Đo thực tế ngày `19/12` (`:v1.1`, `certificate`): Cold Start `Init Duration 3701.66 ms` / `Duration 1790.41 ms` (`140 MB`), 4 Warm Start `650.68–750.05 ms` (`145–148 MB`). Đo lại ngày `22/12` (`:v1.3`): Cold `invoice` (`Init 1532.50 ms`, `Duration 1072.60 ms`), Cold `certificate` (`Init 1145.90 ms`, `Duration 1234.34 ms`), Warm `certificate` `619.42–911.57 ms`, Warm `report` `512.18 ms`.

![Hình 7: Bucket S3 pdf-gen-output-24110300 bật Block all public access](../../evidence/week3/03-security/s3_block_public_access.png)  
> **Hình 7:** Cấu hình private (đủ 4 cờ Block Public Access) trên bucket S3 `pdf-gen-output-24110300` (ảnh chụp ngày `19/12`).

![Hình 8: Throttling trên API Gateway HTTP API stage prod](../../evidence/week3/03-security/apigw_prod_throttling.png)  
> **Hình 8:** Cấu hình `Rate limit: 5`, `Burst limit: 10` tại stage `prod` của API Gateway `pdf-gen-service` (ảnh chụp ngày `19/12`).

![Hình 9: Tags chuẩn trên CloudFormation Stack pdf-gen-service](../../evidence/week3/03-security/tagging_resources.png)  
> **Hình 9:** Ba tag `Project`, `Owner`, `Environment` hiển thị trong mục Stack info của CloudFormation (ảnh chụp ngày `19/12`).

![Hình 10: CloudWatch JSON structured log và dòng REPORT Cold Start](../../evidence/week3/02-cloudwatch/cw_structured_and_report.png)  
> **Hình 10:** Log JSON kèm `request_id` và thông số Cold Start `Init Duration: 3701.66 ms` trên CloudWatch Logs (`19/12`, `:v1.1`).

---

## 4. BENCHMARK HIỆU NĂNG (MEMORY) VÀ CHI PHÍ (BILLING)

### 4.1. Benchmark 4 mức memory trên AWS (`infra/week3_benchmark.ps1`, `23/12/2026`)
Mỗi mức memory (`512`, `1024`, `1536`, `2048 MB`) được gọi trực tiếp 3 lần bằng `tests/sample_certificate.json` (`12/12` trả HTTP `200`), sau đó script tự khôi phục cấu hình về `1024 MB`. Vì mỗi lần đổi memory khiến Lambda dựng lại container mới, `Run = 1` là Cold Start và `Run = 2, 3` là Warm Start:

| Memory (MB) | `InitMs` (Run 1) | Cold `Duration` (ms) | Warm `Duration` TB (ms) | Warm `Render` TB (ms) | Warm `Billed` TB (ms) | Warm `GB-s` TB | Tổng `GB-s` (3 lần) | `MaxUsedMB` |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `512` | 1057.23 | 2569.41 | 1406.62 | 1352.91 | 1407.5 | 0.7037 | 3.2210 | 147 MB |
| **`1024`** | 1651.23 | 1244.58 | **666.82** | **625.60** | 667.5 | **0.6675** | 4.2310 | 147 MB |
| `1536` | 1078.85 | 857.20 | 475.39 | 435.64 | 476.0 | 0.7140 | 4.3335 | 147 MB |
| `2048` | 1136.14 | 761.68 | 399.26 | 356.42 | 400.0 | 0.8000 | 5.3960 | 147 MB |

- Cả 4 mức đều chỉ tiêu thụ tối đa `147 MB` RAM, nhưng tốc độ tăng mạnh khi tăng memory vì AWS Lambda cấp vCPU tỷ lệ thuận với RAM (WeasyPrint chịu tải CPU khi dàn trang HTML và font tiếng Việt).
- **Cấu hình chốt cuối cùng: `1024 MB`.** Chi phí Warm thấp nhất (`0.6675 GB-s/req`) và nhanh gấp **`2.11×`** so với `512 MB`. Lên `1536 MB` giảm thêm `28.7%` thời gian Warm nhưng chi phí Warm tăng khoảng `7.0%`; lên `2048 MB` chỉ giảm thêm `16%` so với `1536 MB` trong khi chi phí tăng `19.9%` so với `1024 MB`.

![Hình 11: Kết quả chạy benchmark 12 phép đo trên 4 mức memory](../../evidence/week3/05-benchmark/benchmark_terminal.png)  
> **Hình 11:** Bảng output từ `infra/week3_benchmark.ps1` ngày `23/12/2026` (cấu hình ban đầu `Memory 1024 MB`, `Timeout 30 s`).

![Hình 12: Biểu đồ CloudWatch metrics Lambda sau 12 lần benchmark](../../evidence/week3/05-benchmark/lambda_benchmark_metrics.png)  
> **Hình 12:** Tab Monitor sau benchmark (`Invocations: 12`, `Duration min 379 / avg 1,354 / max 3,627 ms`, `Errors: 0`, `Throttles: 0`).

### 4.2. Tổng hợp chi phí (Billing) qua 4 tuần
| Thời điểm | Nguồn kiểm tra | Ngân sách / Chi phí ghi nhận | Ghi chú |
| :---: | :--- | :--- | :--- |
| Tuần 1 (`08–10/12`) | Account `9554-3910-5676` (`docs/evidence/week1/billing_cost.png`) | `$0.00` | Mới tạo nền S3/ECR, chưa phát sinh tải |
| Tuần 2 (`15/12`) | Learner Lab & Cost Explorer (`docs/evidence/week2/07-billing/`) | `Used $0 of $50` / `$0.00` (12/12–15/12) | Có độ trễ cập nhật dữ liệu Billing |
| Tuần 3 (`23/12`) | Learner Lab & Billing Console (`docs/evidence/week3/07-billing/`) | `Used $0 of $50` / `$0.01` MTD (dự báo `$0.02`) | Phát sinh nhỏ từ ECR & CloudWatch |
| Tuần 4 (`29/12`) | Billing and Cost Management (`docs/evidence/week4/final_billing_cost.png`) | **`$0.03` MTD** (dự báo `$0.03`, tháng trước `$0.00`) | Chụp ngay trước khi dọn sạch 100% tài nguyên |

![Hình 13: Ngân sách AWS Academy Learner Lab ngày 23/12/2026](../../evidence/week3/07-billing/learner_lab_cost.png)  
> **Hình 13:** Trang Learner Lab ngày `23/12/2026` (`Used $0 of $50`, đã đóng khung `AWS CLI` để không lộ khóa truy cập).

![Hình 14: Billing and Cost Management ngày 23/12/2026](../../evidence/week3/07-billing/billing_cost.png)  
> **Hình 14:** Chi phí tài khoản `4539-5868-0615` ngày `23/12/2026`: `$0.01` MTD, dự báo cả tháng `$0.02`.

![Hình 15: Billing cuối đợt ngày 29/12/2026 ($0.03 MTD)](../../evidence/week4/final_billing_cost.png)  
> **Hình 15:** Billing and Cost Management cuối đợt (`29/12/2026 12:20:14`, Account `4539-5868-0615`): `$0.03` MTD, dự báo `$0.03`, tháng trước `$0.00`.

---

## 5. VIDEO TRÌNH DIỄN (DEMO ≤ 10 PHÚT)

- **Đường dẫn Google Drive:** https://drive.google.com/drive/folders/1x8diwWt5KXfNpIXSqkpqS2yJBk9Bbvu-?usp=sharing
- Kịch bản trình diễn được nhóm xây dựng tại `docs/plans/KE_HOACH_CHI_TIET_TUAN_4.md` (thời lượng mục tiêu `9:30`, dưới trần `10:00`), gồm 7 phân đoạn:

| Mốc dự kiến | Phân đoạn | Nội dung trình bày theo kịch bản |
| :---: | :--- | :--- |
| `0:00 – 0:50` | 1. Mở đầu | Giới thiệu nhóm, MSSV, mục tiêu Phase 1 và 3 template tiếng Việt. |
| `0:50 – 2:10` | 2. Kiến trúc & IaC | Sơ đồ kiến trúc (Hình 1) và tham số chính trong `infra/template.yaml`. |
| `2:10 – 3:10` | 3. Hạ tầng AWS | Lướt CloudFormation `pdf-gen-service`, Tags, ECR `v1.3`, Lambda `1024 MB`, API throttling `5/10`. |
| `3:10 – 5:45` | 4. Gọi API thật | Chạy `week3_smoke_test.ps1` vào `$env:TEMP\demo_e2e` (`5/5 pass`), mở 3 PDF tiếng Việt và 2 ca lỗi `400`. |
| `5:45 – 7:05` | 5. Bảo mật & CloudWatch | S3 Block Public Access, lifecycle `3` ngày, JSON structured log có `request_id` và metrics. |
| `7:05 – 8:30` | 6. Benchmark & Chi phí | Bảng 4 mức memory (`1024 MB` tối ưu chi phí warm) và Billing `$0.01` MTD. |
| `8:30 – 9:30` | 7. Hạn chế & hướng mở rộng | Ghi nhận hạn chế test throttle, giới thiệu Phase 2–3 và kết thúc. |

*(Lưu ý kiểm chứng: đường dẫn Google Drive trên do sinh viên cung cấp; khi soạn báo cáo này chưa truy cập trực tiếp tệp video bên trong thư mục Drive để xác minh thời lượng và âm thanh.)*

---

## 6. HƯỚNG DẪN KIỂM CHỨNG ĐỘC LẬP

Để giảng viên hoặc người đánh giá có thể **tự tái lập và kiểm chứng toàn bộ số liệu** mà không phải tin riêng vào ảnh chụp màn hình cũ, repository được tổ chức theo 4 mức kiểm chứng độc lập từ nhẹ đến đầy đủ:

### 6.1. Mức 1 — Kiểm tra mã nguồn & Unit/Integration Test cục bộ (không cần AWS)
Yêu cầu Python 3.12 (trên Windows cài MSYS2 cho DLL WeasyPrint; Linux/macOS cài Pango/Cairo). Chạy từ thư mục gốc repo:

```powershell
git clone https://github.com/HoaBQ/serverless-pdf-service.git
cd serverless-pdf-service
python -m unittest tests/test_handler.py tests/test_storage.py -v
python tests/test_handler_local.py
```

Kết quả mong đợi: `test_handler.py` (`6/6 OK`), `test_storage.py` (`4/4 OK`, xác nhận ký `s3v4` và TTL `600 s`), `test_handler_local.py` (`9/9 PASS`, sinh PDF thật trong bộ nhớ cho cả 3 template tiếng Việt và mock S3).

### 6.2. Mức 2 — Kiểm tra Container Image & Lambda RIE cục bộ (Docker)
Chỉ cần Docker Desktop đang chạy (thêm credentials Learner Lab tạm thời nếu muốn thử upload lên S3 thật):

```powershell
.\infra\week2_rie_test.ps1 -Build
```

Script tự dựng image `linux/amd64` từ `infra/Dockerfile`, chạy Lambda Runtime Interface Emulator tại cổng `9000` và gọi 6 ca (`4×200`, `2×400`).

### 6.3. Mức 3 — Triển khai & Kiểm chứng độc lập từ đầu trên AWS Learner Lab khác
Yêu cầu Docker Desktop, AWS CLI, SAM CLI và phiên AWS Learner Lab (`us-east-1`, quyền `LabRole`). Vì tên S3 bucket là duy nhất toàn cầu, người kiểm chứng truyền một tên bucket riêng qua tham số:

```bash
# Bước 1: Chạy trên CloudShell (us-east-1) để dựng S3 private + ECR + lifecycle + tag
BUCKET_NAME=pdf-gen-output-<MSSV-hoac-ten-rieng> bash infra/week1_setup.sh
```

```powershell
# Bước 2: Trên máy local (PowerShell đã nạp AWS_ACCESS_KEY_ID/SECRET/SESSION_TOKEN)
.\infra\week3_deploy.ps1 -Bucket pdf-gen-output-<MSSV-hoac-ten-rieng> -Tag verify1
# Bước 3: Kiểm tra lại 6 mục bảo mật + lấy log/metrics CloudWatch
.\infra\week3_audit_and_cw.ps1
# Bước 4: Tái lập benchmark 4 mức memory x 3 lần
.\infra\week3_benchmark.ps1 -OutDir "$env:TEMP\verify_bench"
# Bước 5 (tùy chọn): Thử tải API throttling
.\infra\week3_throttle_test.ps1 -Count 60
```

### 6.4. Bảng tiêu chí đối chiếu đầu ra mong đợi
| Hạng mục | Đầu ra mong đợi khi chạy lại độc lập | Nguồn đối chứng trong repo |
| :--- | :--- | :--- |
| Smoke test E2E | `5/5 pass`: 3 template HTTP `200`, 2 ca lỗi HTTP `400`, URL chứa `X-Amz-Expires=600` (SigV4), khớp kích thước & SHA-256 | `docs/evidence/week3/01-e2e/smoke_summary.txt` |
| Dữ liệu PDF mẫu | `certificate` đúng `77.666 B`, `invoice` `22.119 B`, `report` `23.488 B` (khi cùng phiên bản WeasyPrint/font trong Docker image) | `docs/evidence/week3/01-e2e/*.pdf` |
| Audit bảo mật | `LabRole`, 4 cờ S3 Block Public Access = `true`, concurrency `5`, throttling `5/10`, 7 ARN đủ 3 tag chuẩn | `docs/evidence/week3/03-security/security_check_output.txt` |
| CloudWatch Logs | Retention `7` ngày; log JSON có `event`, `request_id`, `template`, `s3_key`, `render_time_ms`, `file_size_bytes`, `sha256` | `docs/evidence/week3/02-cloudwatch/cw_report_summary_v1_3.txt` |
| Benchmark Memory | `MaxUsedMB ≈ 147 MB` ở cả 4 mức; thời gian render giảm mạnh từ `512` → `1024 MB`, chi phí Warm tối ưu quanh `1024 MB` | `docs/evidence/week3/05-benchmark/benchmark.csv` |
| Lịch sử Git | Toàn bộ thay đổi đối chiếu qua `git log --stat` và các PR #1–#8 trên nhánh `main` | https://github.com/HoaBQ/serverless-pdf-service/commits/main |

---

## 7. QUY TRÌNH DỌN SẠCH 100% TÀI NGUYÊN VÀ KẾT THÚC LAB

Sau khi hoàn tất quay video demo và chụp ảnh Billing cuối đợt, nhóm chạy trực tiếp script tự động `infra/week4_cleanup.ps1` để xóa sạch 100% tài nguyên (không khôi phục được) thay vì gõ tay từng lệnh AWS CLI:

```powershell
.\infra\week4_cleanup.ps1
```

Script thực hiện tự động 6 bước:
- Kiểm tra danh tính AWS (`aws sts get-caller-identity`) và yêu cầu gõ `DELETE` để xác nhận xóa (có cờ `-Force` nếu cần chạy không tương tác).
- Xóa stack chính `pdf-gen-service` và chờ `stack-delete-complete`.
- Làm rỗng (kể cả `Versions` / `DeleteMarkers` nếu có) rồi xóa bucket S3 `pdf-gen-output-24110300`.
- Xóa ECR repository `pdf-gen-lambda` cùng toàn bộ image `v1.0..v1.3`.
- Tự dò `SourceBucket` của `aws-sam-cli-managed-default`, xóa sạch object/versions/delete-markers, xóa bucket rồi xóa stack SAM, đồng thời tắt container local `pdf-rie`.
- Kiểm kê lại `Stacks`, `S3 Buckets`, `ECR Repos`, `Lambda Functions`, in ra màn hình và lưu log UTF-8 vào `docs/evidence/week4/cleanup/cleanup_verify.txt`.

Sau khi script hoàn tất, xóa thư mục tạm demo nếu còn (`Remove-Item "$env:TEMP\demo_e2e" -Recurse -Force`), giữ nguyên 5 hàm hệ thống mặc định của Learner Lab (`MainMonitoringFunction`, `RedshiftEventSubscription`, `ModLabRole`, `RoleCreationFunction`, `RedshiftOverwatch`) và bấm **End Lab**.

**Kết quả xác nhận dọn sạch tài nguyên thực tế (`29/12/2026 12:31:02 +07:00`, `infra/week4_cleanup.ps1`):**
- Đã xóa sạch `pdf-gen-service`, bucket `pdf-gen-output-24110300`, ECR repo `pdf-gen-lambda`, cùng toàn bộ `4` version/delete-marker trong bucket `aws-sam-cli-managed-default-samclisourcebucket-dmjm6effrchd` và stack `aws-sam-cli-managed-default`.
- Kiểm kê sau xóa (`docs/evidence/week4/cleanup/cleanup_verify.txt`): **Stacks** chỉ còn `c240753a6036346l19148807t1w453958680615` (stack gốc của AWS Academy Learner Lab); **S3 Buckets** = `(none)`; **ECR Repos** = `(none)`; **Lambda Functions** chỉ còn 5 hàm hệ thống mặc định (`MainMonitoringFunction`, `RedshiftEventSubscription`, `ModLabRole`, `RoleCreationFunction`, `RedshiftOverwatch`).

![Hình 16: Kết quả chạy infra/week4_cleanup.ps1 xác nhận đã dọn sạch 100% tài nguyên](../../evidence/week4/cleanup/cleanup_terminal.png)  
> **Hình 16:** Cửa sổ PowerShell sau khi chạy `infra/week4_cleanup.ps1` (`29/12/2026 12:31:35`): không còn S3 bucket, ECR repo, stack hay hàm Lambda nào của nhóm.

---

## 8. TỔNG HỢP NHẬT KÝ CÔNG VIỆC 4 TUẦN

| Tuần | Thời gian | Bùi Quang Hòa (`24110213`) | Võ Thành Phát (`24110300`) | Tổng nhóm | Tài liệu Worklog |
| :---: | :---: | :---: | :---: | :---: | :--- |
| Tuần 1 | `04/12 – 10/12` | 8.5 giờ | 8.5 giờ | 17.0 giờ | `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_1.md` |
| Tuần 2 | `12/12 – 17/12` | 8.5 giờ | 9.5 giờ | 18.0 giờ | `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_2.md` |
| Tuần 3 | `18/12 – 24/12` | 8.0 giờ | 8.0 giờ | 16.0 giờ | `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_3.md` |
| Tuần 4 | `25/12 – 31/12` | 8.0 giờ *(28/12: 4.5h; 29/12: 3.5h)* | 8.0 giờ *(26/12: 2.5h; 27/12: 2.5h; 28/12: 3.0h)* | 16.0 giờ | `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_4.md` |
| **Tổng (4 tuần)** | — | **33.0 giờ** | **34.0 giờ** | **67.0 giờ** | *(đạt ≥ 8.0 giờ/SV/tuần)* |

---

## 9. HẠN CHẾ, BÀI HỌC KINH NGHIỆM VÀ HƯỚNG PHÁT TRIỂN

### 9.1. Hạn chế còn tồn tại
- **Hành vi throttling chưa quan sát được ở runtime:** thử gửi `60` và `300` request đồng thời vào API Gateway stage `prod` đều trả về `400` thay vì `429`, dù cấu hình đúng `5 req/s` và burst `10`.
- **Cỡ mẫu Cold Start nhỏ:** các lần đo `:v1.1` và `:v1.3` chỉ có `1` mẫu Cold Start mỗi template, chưa đủ để so sánh chênh lệch giữa hai phiên bản image.
- **Thời điểm ảnh minh chứng không đồng nhất hoàn toàn:** 3 ảnh trong `03-security/` và `02-cloudwatch/` chụp ngày `19/12` trên stack cũ; các thay đổi `:v1.3` / SigV4 ngày `22/12` được chứng minh qua log CLI.

### 9.2. Bài học rút ra khi triển khai trên AWS Learner Lab
- Build Docker trên Windows bằng Docker Desktop phải truyền `--platform linux/amd64 --provenance=false` để tránh lỗi manifest khiến Lambda từ chối image.
- Khi đẩy lại cùng một tag ECR (như `:v1.0`), CloudFormation không tự cập nhật hàm Lambda nếu không trỏ digest mới hoặc đổi tag (`v1.1` → `v1.3`).
- Không dùng giá trị tag chứa dấu gạch dưới trực tiếp qua CLI mà thiếu tham số tường minh (`OwnerTag=24110213_24110300`), tránh PowerShell nuốt mất ký tự.
- Luôn đóng khung `AWS Details` / `AWS CLI` trước khi chụp ảnh Learner Lab để không lộ `aws_access_key_id`, `aws_secret_access_key` hay `aws_session_token`.

### 9.3. Định hướng mở rộng đề tài lớn (Phase 2–3 và nghiên cứu)
Từ nền tảng Phase 1 (`infra/template.yaml`, `sha256` trả sẵn trong JSON và CloudWatch structured log), hệ thống có thể phát triển thành **Hệ thống phát hành tài liệu điện tử xác thực**:
- **Phase 2:** tích hợp chữ ký số PDF (digital PDF signatures) và mã QR dẫn tới endpoint xác minh tính toàn vẹn.
- **Phase 3:** bổ sung hàng đợi Amazon SQS + Lambda worker để phát hành chứng chỉ hàng loạt cho toàn khóa học mà vẫn giữ giới hạn `ReservedConcurrentExecutions <= 10`.
- **Hướng nghiên cứu (chống giả mạo bằng hash/ledger):** đặt câu hỏi so sánh chi phí và độ trễ xác thực giữa 3 cách lưu vết mã băm `SHA-256` trên AWS Learner Lab gồm **S3 Object Lock (WORM)**, **DynamoDB Hash Chain** (`sha256` + `prev_hash`, phù hợp nhất trên Learner Lab vì độ trễ thấp và nằm trong Free Tier/On-Demand) và dịch vụ ledger quản lý sẵn.

---

## 10. KHAI BÁO SỬ DỤNG CÔNG CỤ LLM/AI

| Hạng mục công việc | Công cụ AI | Nội dung AI hỗ trợ | Sinh viên kiểm tra, thực thi và điều chỉnh |
| :--- | :---: | :--- | :--- |
| Nghiên cứu & Thiết kế (Tuần 1) | Claude (`Sonnet 5.5`) | So sánh WeasyPrint vs Headless Chromium, đề xuất luồng API Gateway → Lambda Container → S3 Presigned URL và bản nháp tài liệu kiến trúc/tagging. | Chốt chọn WeasyPrint, cập nhật sơ đồ kiến trúc (sửa tên bucket `pdf-gen-output-24110300` tại PR #8), trực tiếp dựng S3/ECR trên AWS Console kèm gắn tag và chụp minh chứng. |
| Template, Renderer & Handler (Tuần 1–2) | Claude (`Sonnet 5.5`) | Sinh khung `pdf_renderer.py`, 3 mẫu HTML tiếng Việt, `handler.py`, `s3_storage.py`, `Dockerfile`, `template.yaml` và các bộ test (`test_local_render.py`, `test_handler_local.py`, `test_storage.py`). | Sửa đường dẫn `file://` và tự dò MSYS2 DLL trên Windows; bổ sung đủ 4 kiểu font Bold/Italic; chỉnh mẫu `certificate` và `report`; thiết kế dữ liệu mẫu; tự chạy test, RIE, push ECR và `sam deploy`. |
| E2E, Bảo mật, Giám sát & Benchmark (Tuần 3) | Claude (`Sonnet 5.6`) | Nâng cấp JSON structured log trong `src/handler.py`, viết khung các script PowerShell trong `infra/` (`week3_*.ps1`), nhánh fallback AWS CLI trong `week2_deploy.ps1`, chuyển ký SigV4. | Bật Learner Lab, cấu hình AWS CLI, chạy deploy (`:v1.1`, `:v1.2 -Clean`, `:v1.3`), smoke test `5/5`, audit 6/6, thử tải throttle `60/300` req, benchmark 12 phép đo; xử lý lỗi môi trường, chụp ảnh Console và chụp lại `learner_lab_cost.png` ẩn khóa truy cập. |
| Dọn dẹp, Tài liệu & Báo cáo (Tuần 1–4) | Claude (`Sonnet 5.5 / 5.6`) | Viết khung `infra/week4_cleanup.ps1`, soạn nháp các README evidence, worklog, kịch bản demo và báo cáo định kỳ (`.md`, `.docx`, `.pdf`). | Tự quay/cắt dựng và đăng video demo ≤ 10 phút lên Google Drive; chụp Billing cuối đợt (`$0.03`), chạy `infra/week4_cleanup.ps1` dọn sạch 100% tài nguyên (gồm bucket SAM có versioning) và bấm `End Lab`; kiểm duyệt, chỉnh định dạng báo cáo, đánh số trang và commit/push. |

Cam kết của nhóm sinh viên: Toàn bộ hệ thống đã được triển khai, cấu hình, kiểm thử và dọn dẹp thực tế trên tài khoản AWS Academy Learner Lab cá nhân (`4539-5868-0615`, `us-east-1`). Cả hai sinh viên đều hiểu rõ mã nguồn, thông số cấu hình và sẵn sàng giải trình trước giảng viên hướng dẫn.

---

## 11. TÀI LIỆU THAM KHẢO

[1] Huỳnh Xuân Phụng, *Đề cương môn học Điện toán đám mây (CLCO332779)*, Khoa Công nghệ Thông tin, Trường Đại học Công nghệ Kỹ thuật TP.HCM, HK1 năm học 2026–2027.  
[2] Amazon Web Services, *Creating Lambda container images*, AWS Lambda Developer Guide. https://docs.aws.amazon.com/lambda/latest/dg/images-create.html  
[3] Amazon Web Services, *AWS Lambda Runtime Interface Emulator (RIE)*, GitHub. https://github.com/aws/aws-lambda-runtime-interface-emulator  
[4] Amazon Web Services, *Working with AWS Lambda proxy integrations for HTTP APIs*, Amazon API Gateway Developer Guide. https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-develop-integrations-lambda.html  
[5] Amazon Web Services, *Sharing objects with presigned URLs*, Amazon S3 User Guide. https://docs.aws.amazon.com/AmazonS3/latest/userguide/ShareObjectPreSignedURL.html  
[6] Amazon Web Services, *AWS SAM CLI command reference: sam deploy*, AWS Serverless Application Model Developer Guide. https://docs.aws.amazon.com/serverless-application-model/latest/developerguide/sam-cli-command-reference-sam-deploy.html  
[7] AWS SDK for Python (Boto3) Documentation, *Amazon S3 Service Reference*. https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/s3.html  
[8] CourtBouillon, *WeasyPrint Documentation — HTML/CSS to PDF rendering engine*. https://doc.courtbouillon.org/weasyprint/stable/  
[9] Google Fonts / BetterGUI, *Be Vietnam Pro font family (SIL Open Font License 1.1)*. https://fonts.google.com/specimen/Be+Vietnam+Pro
