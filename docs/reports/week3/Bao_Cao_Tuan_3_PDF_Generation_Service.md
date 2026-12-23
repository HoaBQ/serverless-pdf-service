# BÁO CÁO TIẾN ĐỘ THỰC HIỆN TUẦN 3

**ĐỀ TÀI:** DỊCH VỤ TẠO TỆP PDF TỰ ĐỘNG BẰNG AWS LAMBDA CONTAINER IMAGE  
*(A PDF Generation Service (invoices, certificates) with Lambda Container Images)*

| Hạng mục | Thông tin chi tiết |
| :--- | :--- |
| **Học phần** | Điện toán đám mây (Cloud Computing) — Đợt 2, HK1 (2026 - 2027) |
| **Giảng viên hướng dẫn** | TS. Huỳnh Xuân Phụng |
| **Nhóm đề tài** | Serverless |
| **Sinh viên thực hiện 1** | Bùi Quang Hòa — MSSV: `24110213` (Trưởng nhóm) |
| **Sinh viên thực hiện 2** | Võ Thành Phát — MSSV: `24110300` (Thành viên) |
| **Thời gian Tuần 3** | `18/12/2026` – `24/12/2026` *(cập nhật đến ngày `23/12/2026`)* |
| **Môi trường triển khai** | AWS Learner Lab \| Account: `453958680615` \| Region: `us-east-1` \| IAM: `LabRole` |
| **GitHub Repository** | https://github.com/HoaBQ/serverless-pdf-service |

---

## 1. MỤC TIÊU TUẦN 3 VÀ RÀNG BUỘC LEARNER LAB

### 1.1. Mục tiêu triển khai
Sau khi hoàn tất luồng chạy cơ bản ở Tuần 2 (`pdf-gen-service`, image `v1.0` trên ECR, bucket `pdf-gen-output-24110300`), Tuần 3 tập trung vào tích hợp kiểm thử hồi quy, bảo mật, giám sát CloudWatch, tự động hóa IaC và đo benchmark bộ nhớ cho Tuần 4. Các đầu việc đã đặt ra gồm:
- Viết script smoke test tự động gọi endpoint thật `POST /generate-pdf` cho đủ 3 template (`invoice`, `certificate`, `report`) và 2 ca payload lỗi.
- Bổ sung JSON structured logging trong `src/handler.py`, kiểm tra retention 7 ngày, đo Cold/Warm Start thật trên AWS (không dùng số liệu RIE).
- Rà soát 6 hạng mục bảo mật (quyền `LabRole`, S3 Block Public Access, Presigned URL ký SigV4 TTL `600 s`, API throttling `5/10`, Reserved Concurrency `5`, tags đủ 3 khóa chuẩn).
- Đóng gói quy trình deploy một lệnh chạy lại từ stack sạch (`sam validate` → build → push ECR → `sam deploy` → smoke test).
- Đo benchmark memory ở 4 mức `512`, `1024`, `1536`, `2048 MB` (3 lần/mức) trên AWS, chụp Billing cuối tuần và soạn kịch bản video demo ≤ 10 phút.

### 1.2. Tuân thủ ràng buộc AWS Learner Lab
- Chỉ chạy tại Region `us-east-1` trên tài khoản `453958680615`.
- Giữ nguyên vai trò `LabRole` có sẵn; không tạo IAM User hoặc IAM Role mới.
- Không khởi tạo EC2 hoặc EBS; toàn bộ thành phần chạy theo mô hình Serverless.
- Giữ giới hạn tải: `ReservedConcurrentExecutions = 5` (≤ 10), HTTP API stage `prod` throttling `5 req/s`, burst `10`, Log Group retention `7` ngày.
- Gắn đủ 3 tag chuẩn `Project=PDFGenService`, `Owner=24110213_24110300`, `Environment=Development` cho 7 ARN trong stack.

---

## 2. LIÊN KẾT GITHUB VÀ MÃ NGUỒN TRIỂN KHAI TUẦN 3

- Repository GitHub: https://github.com/HoaBQ/serverless-pdf-service (nhánh `main`).
- Các tệp mã nguồn, script kiểm thử và tài liệu được bổ sung hoặc chỉnh sửa trong Tuần 3:

```text
serverless-pdf-service/
├── src/
│   ├── handler.py                      # JSON structured log kèm request_id, render_time_ms, sha256
│   └── storage/s3_storage.py           # Ký presigned URL theo chuẩn SigV4 (X-Amz-Expires=600)
├── infra/
│   ├── week2_deploy.ps1                # Thêm nhánh fallback AWS CLI khi máy chưa cài SAM CLI
│   ├── week3_audit_and_cw.ps1          # Rà soát 6 hạng mục bảo mật và lấy log/metrics CloudWatch
│   ├── week3_smoke_test.ps1            # Smoke test 5 ca qua API Gateway thật, che URL khi lưu log
│   ├── week3_deploy.ps1                # Deploy một lệnh (-Clean để xóa stack và dựng lại từ đầu)
│   ├── week3_throttle_test.ps1         # Gửi tải 60/300 request thử hành vi API throttling
│   └── week3_benchmark.ps1             # Benchmark 4 mức memory (512/1024/1536/2048 MB) x 3 lần
├── tests/
│   ├── test_handler.py                 # Kiểm tra structured log JSON
│   └── test_storage.py                 # Kiểm tra cấu hình chữ ký SigV4
└── docs/
    ├── plans/KE_HOACH_CHI_TIET_TUAN_3.md
    ├── plans/KE_HOACH_CHI_TIET_TUAN_4.md   # Kịch bản video demo <= 10 phút
    ├── worklogs/NHAT_KY_CONG_VIEC_TUAN_3.md
    ├── reports/week3/                      # Báo cáo Tuần 3 (.md, .docx, .pdf)
    ├── reports/week4/KHUNG_BAO_CAO_TONG.md
    └── evidence/week3/                     # 01-e2e .. 05-benchmark, 07-billing
```

**Bảng tổng hợp commit và bằng chứng trên nhánh `main`:**

| Mốc | Ngày | Hạng mục & File chính | Commit Hash | Bằng chứng trong repo |
| :---: | :---: | :--- | :--- | :--- |
| Kế hoạch | `18/12` | Soạn kế hoạch chi tiết Tuần 3 | [`b21503d`](https://github.com/HoaBQ/serverless-pdf-service/commit/b21503deec5a3161128f338ba5f2df1e414de8bd) | `docs/plans/KE_HOACH_CHI_TIET_TUAN_3.md` |
| `02-cloudwatch`, `03-security` | `19/12` | JSON structured log, deploy `:v1.1`, audit 6 mục, đo Cold/Warm Start và 6 ảnh Console | [`c6143e2`](https://github.com/HoaBQ/serverless-pdf-service/commit/c6143e2b22a75630a2dc73b2e36e9e56fc361a9b) | `02-cloudwatch/` (3 ảnh + PDF `:v1.1`), `03-security/` (3 ảnh) |
| `01-e2e`, `04-iac` (PR #5) | `22/12` | Smoke test E2E 5/5, `week3_deploy.ps1 -Clean` dựng lại `v1.2` từ stack sạch | [`08d00a1`](https://github.com/HoaBQ/serverless-pdf-service/commit/08d00a1cfe0c56ceee8ca7c8ec4fe2064bd7b74a) / [`b619db0`](https://github.com/HoaBQ/serverless-pdf-service/commit/b619db06f1dcc4c13d812aba5472bd4ea7d482b3) | `01-e2e/`, `04-iac/` (2 ảnh stack + log deploy) |
| SigV4, `v1.3`, throttle (PR #7) | `22/12` | Chuyển SigV4, deploy `v1.3`, chạy lại audit 6 mục, đo lại `:v1.3`, thử throttle 60/300 req | [`cf5695c`](https://github.com/HoaBQ/serverless-pdf-service/commit/cf5695c976139f9dbc2ebbd64f77eaf2dfbe1f6b) / [`02251ca`](https://github.com/HoaBQ/serverless-pdf-service/commit/02251ca4b15df789cc9d2e2c2a13cfd76c3399c1) | `02-cloudwatch/cw_report_summary_v1_3.txt`, `03-security/throttle_test.txt`, `04-iac/v1.3/` |
| Script benchmark & nháp Tuần 4 | `22/12` | `week3_benchmark.ps1`, khung báo cáo tổng và nháp kế hoạch Tuần 4 | [`36339cb`](https://github.com/HoaBQ/serverless-pdf-service/commit/36339cbe42072276311f0fc9ef54daa0f72b9413) / [`05f927d`](https://github.com/HoaBQ/serverless-pdf-service/commit/05f927d7e3eff46c4595289d7f9caf59dcee428a) | `infra/week3_benchmark.ps1`, `docs/reports/week4/` |
| `05-benchmark`, `07-billing`, Báo cáo W3 | `23/12` | Chạy benchmark 12 phép đo, chụp Billing, soạn kịch bản demo & Báo cáo Tuần 3 | Bổ sung ở lần commit kế tiếp | `05-benchmark/`, `07-billing/`, `docs/reports/week3/` |

---

## 3. KIỂM THỬ TÍCH HỢP E2E VÀ DEPLOY MỘT LỆNH (IAC)

### 3.1. Smoke test tự động qua API Gateway thật (`01-e2e/`)
Script `infra/week3_smoke_test.ps1` tự đọc `ApiEndpoint` từ CloudFormation stack `pdf-gen-service` và gửi tuần tự 5 request POST (3 template hợp lệ và 2 payload lỗi). Với mỗi ca trả về HTTP `200`, script kiểm tra tham số `X-Amz-Expires=600` theo chuẩn SigV4, tải tệp PDF về đối chiếu kích thước và mã băm SHA-256, rồi thay presigned URL bằng `<redacted>` trước khi lưu JSON phản hồi vào repo.

Kết quả chạy lúc `22:34:34 +07:00` ngày `22/12/2026` trên image `v1.3` (API `4bf2g6eo9f`):

| Ca kiểm thử | Kỳ vọng | Thực tế | `WallMs` (client) | `RenderMs` | Kích thước PDF |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `invoice` | 200 | 200 | 3760 ms | 630.18 ms | 22.119 B |
| `certificate` | 200 | 200 | 1736 ms | 843.50 ms | 77.666 B |
| `report` | 200 | 200 | 948 ms | 458.72 ms | 23.488 B |
| `err_bad_template` (`template = "nope"`) | 400 | 400 | 537 ms | — | — |
| `err_missing_data` (thiếu khóa `data`) | 400 | 400 | 577 ms | — | — |

Toàn bộ **5/5 ca đạt**. Giá trị `WallMs` đo ở phía máy client (gồm cả độ trễ mạng và khởi động cold start của `invoice`), không dùng thay cho `Duration` trên CloudWatch.

### 3.2. Quy trình deploy một lệnh từ stack sạch (`04-iac/`)
Script `infra/week3_deploy.ps1` gộp các bước `sam validate` → build Docker image `linux/amd64` → push ECR → `sam deploy` → gọi `week3_smoke_test.ps1`. Ở chế độ `-Clean`, script xóa stack `pdf-gen-service` cũ trước khi tạo lại toàn bộ từ đầu; bucket S3 và repository ECR nằm ngoài stack nên vẫn được giữ nguyên dữ liệu.

- **Lần 1 (`22/12/2026 13:03–13:06`, `v1.2`, có `-Clean`):** `sam validate` hợp lệ, push digest `sha256:61d3bb07...9062`, xóa stack cũ (`b87d31a0-...`), tạo mới 5 tài nguyên ở trạng thái `CREATE_COMPLETE`, cấp API mới `https://4bf2g6eo9f.execute-api.us-east-1.amazonaws.com/prod/generate-pdf`, smoke test sau deploy đạt **5/5**.
- **Lần 2 (`22/12/2026 22:25–22:27`, `v1.3`, cập nhật tại chỗ):** build và push digest `sha256:469145c6...9129`, cập nhật Lambda và HTTP API giữ nguyên endpoint, smoke test sau deploy đạt **5/5**.
- Với máy chưa cài SAM CLI, `infra/week2_deploy.ps1` đã có nhánh fallback dùng `aws lambda update-function-code` kết hợp `wait function-updated` (dùng khi triển khai `:v1.1` ngày `19/12`).

![Hình 1: CloudFormation stack pdf-gen-service cũ tạo ngày 15/12 trước khi xóa](../../evidence/week3/04-iac/stack_before_delete.png)  
> **Hình 1:** Stack `pdf-gen-service` tạo từ Tuần 2 (`15/12/2026`, Stack ID `b87d31a0-...`) trước khi chạy `week3_deploy.ps1 -Clean`.

![Hình 2: Stack pdf-gen-service mới ở trạng thái CREATE_COMPLETE sau khi deploy lại từ đầu](../../evidence/week3/04-iac/stack_after_deploy.png)  
> **Hình 2:** Stack mới được tạo lại từ `infra/template.yaml` ngày `22/12/2026` với Stack ID và thời gian tạo mới.

---

## 4. GIÁM SÁT CLOUDWATCH VÀ ĐO COLD/WARM START (`02-cloudwatch/`)

### 4.1. JSON structured logging và Log Group retention
Trong `src/handler.py`, dòng log sau mỗi lần tạo PDF thành công được đổi sang chuỗi JSON gồm đủ các trường: `event` (`"pdf_generated"`), `request_id` (lấy từ `context.aws_request_id`), `template`, `s3_key`, `render_time_ms`, `file_size_bytes` và `sha256`. Nhờ cấu trúc JSON, CloudWatch Logs có thể lọc hoặc chạy query trực tiếp theo từng mã request hoặc template. Log Group `/aws/lambda/PDFGenService-Generator` giữ cấu hình retention **7 ngày** (`1 week` trên Console).

![Hình 3: CloudWatch Log Group /aws/lambda/PDFGenService-Generator có retention 1 week](../../evidence/week3/02-cloudwatch/cw_log_group_retention.png)  
> **Hình 3:** Cấu hình Log Group `/aws/lambda/PDFGenService-Generator` (retention `1 week`, `Account 4539-5868-0615`, `us-east-1`).

![Hình 4: Log JSON structured có request_id và dòng REPORT Cold Start của image v1.1](../../evidence/week3/02-cloudwatch/cw_structured_and_report.png)  
> **Hình 4:** Bản ghi CloudWatch Logs của request `8dbd7647...` (`:v1.1`, `19/12/2026`), hiện đủ JSON structured log và dòng `REPORT` (`Init Duration: 3701.66 ms`).

### 4.2. Số liệu Cold Start / Warm Start thực tế trên AWS (`1024 MB`)
Đợt đo đầu ngày `19/12/2026` trên image `:v1.1` (template `certificate`, script `infra/week3_audit_and_cw.ps1`):
- **Cold Start** (`RequestId 8dbd7647...`, `06:19:43 UTC`): `Init Duration = 3701.66 ms`, `Duration = 1790.41 ms`, `Billed Duration = 5493 ms`, `render_time_ms = 920.20 ms`, `Max Memory Used = 140 MB`.
- **Warm Start** (4 lần liên tiếp `06:20:23–06:20:27 UTC`): `Duration` dao động **`650.68 – 750.05 ms`**, `render_time_ms` **`595.63 – 712.63 ms`**, `Max Memory Used` **`145 – 148 MB`**.
- **Tab Monitor Lambda (cửa sổ `1h`, gộp cả `:v1.0` và `:v1.1`):** `Invocations [sum: 9]`, `Errors [max: 0]`, `Success rate [min: 100%]`, `Throttles [max: 0]`, `Concurrent executions [max: 1]`.

![Hình 5: Biểu đồ CloudWatch metrics trên Lambda Console (Invocations 9, Errors 0, Throttles 0)](../../evidence/week3/02-cloudwatch/lambda_monitor_metrics.png)  
> **Hình 5:** Tab Monitor của `PDFGenService-Generator` ngày `19/12/2026` (`Invocations: 9`, `Errors: 0`, `Throttles: 0`).

Đợt đo lại tối `22/12/2026` trên image `:v1.3` (`cw_report_summary_v1_3.txt`, `22:35:31 +07:00`, chưa chụp thêm ảnh Console):

| Loại gọi | Template | Số mẫu | `Init Duration` (ms) | `Duration` (ms) |
| :--- | :--- | :---: | :---: | :---: |
| Cold Start | `invoice` | 1 | 1532.50 | 1072.60 |
| Cold Start | `certificate` | 1 | 1145.90 | 1234.34 |
| Warm Start | `certificate` | 4 | — | 619.42 – 911.57 |
| Warm Start | `report` | 1 | — | 512.18 |

`Max Memory Used` cao nhất là `147 MB`; metrics CLI trong 30 phút ghi nhận `Invocations = 11`, `Errors = 0`, `Throttles = 0`. Vì mỗi template ở trạng thái Cold chỉ có 1 mẫu nên nhóm không kết luận so sánh tốc độ giữa `:v1.1` và `:v1.3`.

---

## 5. KIỂM TRA BẢO MẬT 6 HẠNG MỤC (`03-security/`)

Đợt rà soát đầu thực hiện ngày `19/12/2026` (commit `c6143e2`). Khi rà soát chéo ngày `22/12`, nhóm phát hiện presigned URL cũ ký theo SigV2 (`Expires=<epoch>`) nên phép kiểm tra tự động dựa vào trường `expires_in` chưa đủ chặt. Nhóm đã chuyển `src/storage/s3_storage.py` sang ký **SigV4** (`X-Amz-Expires=600`), siết lại điều kiện kiểm tra trong `week3_smoke_test.ps1` và `week3_audit_and_cw.ps1`, triển khai `:v1.3` và chạy lại toàn bộ 6 hạng mục:

| STT | Hạng mục | Tiêu chí | Kết quả (`22/12`, `:v1.3`) |
| :---: | :--- | :--- | :--- |
| 1 | Quyền IAM | Chỉ dùng `LabRole`, không tạo IAM mới | **Đạt:** `arn:aws:iam::453958680615:role/LabRole` |
| 2 | S3 Private | Bật cả 4 cờ Block Public Access, không bucket policy public | **Đạt:** 4 cờ đều `true`, không có bucket policy |
| 3 | Presigned URL TTL | `PRESIGNED_TTL=600`, URL chứa `X-Amz-Expires=600` | **Đạt:** 5/5 ca smoke test và 4/4 lần gọi audit đều khớp SigV4 `600` |
| 4 | API Throttling | Stage `prod`: rate `5 req/s`, burst `10` | **Đạt cấu hình** *(chưa thấy HTTP `429` khi thử tải — ghi nhận bên dưới)* |
| 5 | Lambda Concurrency | `ReservedConcurrentExecutions` ≤ 10 | **Đạt:** `5` |
| 6 | Tagging | Đủ `Project`, `Owner`, `Environment` | **Đạt:** 7 ARN gắn đủ 3 tag chuẩn |

**Thử tải API throttling (`throttle_test.txt`, `22/12/2026 22:38:58 +07:00`):** Nhóm chạy `infra/week3_throttle_test.ps1` bắn đồng thời `60` và `300` payload lỗi vào endpoint `prod`. Cả hai lần toàn bộ request đều trả HTTP `400`, không xuất hiện mã `429` (`0 response 429`). Đây là hạn chế còn tồn tại cần ghi rõ: cấu hình throttling đúng `5/10`, song hành vi chặn thực tế chưa được kiểm chứng thành công.

*(Lưu ý: 3 ảnh Console dưới đây chụp tại ngày `19/12/2026` trên stack cũ để minh họa giao diện; kết quả mới nhất ngày `22/12` đối chiếu theo log CLI trong `03-security/security_check_output.txt`.)*

![Hình 6: Cấu hình Block all public access = On trên bucket S3 pdf-gen-output-24110300](../../evidence/week3/03-security/s3_block_public_access.png)  
> **Hình 6:** Bucket `pdf-gen-output-24110300` bật đủ 4 cờ Block Public Access và không gắn bucket policy công khai.

![Hình 7: Cấu hình throttling rate 5 req/s và burst 10 trên API Gateway stage prod](../../evidence/week3/03-security/apigw_prod_throttling.png)  
> **Hình 7:** HTTP API `pdf-gen-service`, stage `prod` đặt giới hạn tốc độ `5` req/s, burst `10`.

![Hình 8: Tags Project, Owner và Environment trên CloudFormation Stack pdf-gen-service](../../evidence/week3/03-security/tagging_resources.png)  
> **Hình 8:** Ba tag chuẩn trên trang Stack info của CloudFormation (dùng thay Tag Editor do Learner Lab hạn chế quyền).

---

## 6. BENCHMARK MEMORY TRÊN AWS (`05-benchmark/`) VÀ CHI PHÍ (`07-billing/`)

### 6.1. Kết quả benchmark 4 mức memory (`23/12/2026`)
Script `infra/week3_benchmark.ps1` lần lượt đổi `MemorySize` qua 4 mức `512`, `1024`, `1536`, `2048 MB`, gọi trực tiếp Lambda 3 lần/mức bằng payload `tests/sample_certificate.json` (`12/12` lần trả về `200`) rồi tự khôi phục cấu hình ban đầu `1024 MB`. Vì mỗi lần đổi memory khiến AWS dựng lại container, `Run = 1` ở từng mức là **Cold Start** (có `InitMs`), còn `Run = 2` và `3` là **Warm Start**.

| Memory (MB) | `InitMs` (Run 1) | Cold `Duration` (ms) | Warm `Duration` TB (ms) | Warm `Render` TB (ms) | Warm `Billed` TB (ms) | Warm `GB-s` TB | Tổng `GB-s` (3 lần) | `MaxUsedMB` |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `512` | 1057.23 | 2569.41 | 1406.62 | 1352.91 | 1407.5 | 0.7037 | 3.2210 | 147 MB |
| **`1024`** | 1651.23 | 1244.58 | **666.82** | **625.60** | 667.5 | **0.6675** | 4.2310 | 147 MB |
| `1536` | 1078.85 | 857.20 | 475.39 | 435.64 | 476.0 | 0.7140 | 4.3335 | 147 MB |
| `2048` | 1136.14 | 761.68 | 399.26 | 356.42 | 400.0 | 0.8000 | 5.3960 | 147 MB |

Các nhận xét rút ra từ bảng số liệu:
- Cả 4 mức đều chỉ tiêu thụ tối đa **`147 MB` RAM** (`140 MB` ở Run 1, `145 MB` ở Run 2, `147 MB` ở Run 3). Tốc độ render tăng mạnh khi tăng memory vì AWS Lambda cấp vCPU tỷ lệ thuận với bộ nhớ (WeasyPrint tốn CPU khi dàn trang HTML và font tiếng Việt).
- **`1024 MB` là mức khuyến nghị mặc định:** chi phí Warm thấp nhất trong 4 mức (**`0.6675 GB-s/req`**), đồng thời nhanh gấp **`2.11×`** so với `512 MB` (`666.82 ms` so với `1406.62 ms`).
- Nếu ưu tiên giảm độ trễ hơn chi phí, `1536 MB` kéo Warm xuống `475.39 ms` (`-28.7%`) và chi phí Warm chỉ tăng khoảng `7.0%` (`0.7140 GB-s/req`).
- Mức `2048 MB` chỉ nhanh hơn `1536 MB` thêm khoảng `16%` nhưng chi phí Warm tăng lên `0.8000 GB-s/req` (`+19.9%` so với `1024 MB`), bắt đầu giảm hiệu quả kinh tế.

![Hình 9: Kết quả chạy infra/week3_benchmark.ps1 với 12 phép đo trên 4 mức memory](../../evidence/week3/05-benchmark/benchmark_terminal.png)  
> **Hình 9:** Bảng output của `infra/week3_benchmark.ps1` lúc `09:05:26` ngày `23/12/2026` (trước khi chạy: `Memory 1024`, `Timeout 30`).

![Hình 10: Biểu đồ CloudWatch metrics Lambda sau 12 lần chạy benchmark](../../evidence/week3/05-benchmark/lambda_benchmark_metrics.png)  
> **Hình 10:** Tab Monitor sau benchmark (`Invocations: 12`, `Duration min 379 / avg 1,354 / max 3,627 ms`, `Errors: 0`, `Throttles: 0`, khớp với `BilledMs` trong `benchmark.csv`).

### 6.2. Chi phí cuối Tuần 3 và kiểm tra tài nguyên thừa (`07-billing/`)
Kiểm tra ngay sau phiên benchmark lúc `09:10–09:14` ngày `23/12/2026`:
- Trang **AWS Academy Learner Lab** hiển thị **`Used $0 of $50`**, đèn `AWS` xanh (tài khoản `453958680615`, `us-east-1`, thời gian lab tích lũy `15:22:00`, không có EC2 chạy ngầm). Ảnh `learner_lab_cost.png` đã được chụp lại sau khi đóng khung `AWS CLI` để không lộ session token.
- Trang **Billing and Cost Management** ghi nhận **`Month-to-date cost: $0.01`**, dự báo cả tháng **`$0.02`**, tháng trước **`$0.00`**. Khoản chi nhỏ phát sinh chủ yếu từ `Amazon EC2 Container Registry (ECR)` và `AmazonCloudWatch`.
- Lệnh `aws lambda list-functions --region us-east-1` chỉ trả về `PDFGenService-Generator` của nhóm cùng 5 hàm hệ thống mặc định của Learner Lab (`MainMonitoringFunction`, `RedshiftEventSubscription`, `ModLabRole`, `RoleCreationFunction`, `RedshiftOverwatch`). Stack `pdf-gen-service` vẫn giữ lại để quay video demo Tuần 4, sau khi nộp mới xóa theo `infra/README.md`.

![Hình 11: Trang AWS Academy Learner Lab hiển thị Used $0 of $50 (đã đóng khung AWS CLI)](../../evidence/week3/07-billing/learner_lab_cost.png)  
> **Hình 11:** Ngân sách Learner Lab chụp lại lúc `09:14:28` ngày `23/12/2026` (`Used $0 of $50`, không lộ khóa truy cập).

![Hình 12: Trang Billing and Cost Management hiển thị chi phí $0.01 MTD](../../evidence/week3/07-billing/billing_cost.png)  
> **Hình 12:** Billing Console tài khoản `4539-5868-0615` lúc `09:10:08` ngày `23/12/2026` (`$0.01` MTD, dự báo `$0.02`).

---

## 7. NHẬT KÝ CÔNG VIỆC VÀ PHÂN BỔ THỜI GIAN TUẦN 3 (`18/12/2026` – `24/12/2026`)

### 7.1. Tổng hợp giờ làm việc thực tế Tuần 3 (Yêu cầu ≥ 8.0 giờ/SV/tuần)

| Sinh viên | MSSV | Quy định | Thực tế Tuần 3 | Đánh giá |
| :--- | :---: | :---: | :---: | :---: |
| **Bùi Quang Hòa** (Trưởng nhóm) | `24110213` | ≥ 8.0 giờ | **8.0 giờ** (`4.5 + 3.5`) | **Đạt** |
| **Võ Thành Phát** | `24110300` | ≥ 8.0 giờ | **8.0 giờ** (`5.0 + 3.0`) | **Đạt** |
| **Tổng cả nhóm** | — | ≥ 16.0 giờ | **16.0 giờ** | **Hoàn thành** |

### 7.2. Chi tiết công việc từng thành viên theo ngày

**A. Bùi Quang Hòa (`24110213`) — Tổng: 8.0 giờ**

| Buổi | Khung giờ | Số giờ | Công việc thực hiện | Commit / Minh chứng |
| :--- | :---: | :---: | :--- | :--- |
| Thứ 7 (`19/12/2026`) | 09:00 – 13:30 | 4.5h | Rà kế hoạch `b21503d`; thêm JSON structured log trong `src/handler.py`, viết `week3_audit_and_cw.ps1`, thêm AWS CLI fallback trong `week2_deploy.ps1`; deploy `:v1.1`, kiểm tra bảo mật 6/6, đo Cold/Warm Start thật, chụp 6 ảnh Console (`02-cloudwatch/`, `03-security/`). | [`c6143e2`](https://github.com/HoaBQ/serverless-pdf-service/commit/c6143e2b22a75630a2dc73b2e36e9e56fc361a9b) |
| Thứ 4 (`23/12/2026`) | 07:35 – 09:05 | 1.5h | Bật Learner Lab, cấu hình AWS CLI, chạy `week3_benchmark.ps1` (12 phép đo trên 4 mức memory, chốt `1024 MB`), chụp `benchmark_terminal.png`. | `05-benchmark/` |
| Thứ 4 (`23/12/2026`) | 09:05 – 09:35 | 0.5h | Rà PR #5 (`b619db0`) & PR #7 (`02251ca`), kiểm tra hàm Lambda thừa, chụp `lambda_benchmark_metrics.png`, `billing_cost.png`, chụp lại `learner_lab_cost.png` sạch; cập nhật `05-benchmark/`, `07-billing/`, `evidence/week3/README.md`, mục 7–8 `KHUNG_BAO_CAO_TONG.md`. | `05-benchmark/`, `07-billing/` |
| Thứ 4 (`23/12/2026`) | 09:35 – 10:05 | 0.5h | Soạn kịch bản quay video demo ≤ 10 phút trong `docs/plans/KE_HOACH_CHI_TIET_TUAN_4.md` và chỉnh lại kế hoạch Tuần 3 trỏ đúng `docs/reports/week3/`. | `docs/plans/` |
| Thứ 4 (`23/12/2026`) | 10:05 – 11:05 | 1.0h | Viết Báo cáo Tuần 3 (`.md`, `.docx`, `.pdf`), chèn 12 ảnh minh chứng, xuất mục lục và danh mục hình ảnh qua Word COM, cập nhật worklog. | `docs/reports/week3/` |

**B. Võ Thành Phát (`24110300`) — Tổng: 8.0 giờ**

| Buổi | Khung giờ | Số giờ | Công việc thực hiện | Commit / Minh chứng |
| :--- | :---: | :---: | :--- | :--- |
| Thứ 3 (`22/12/2026`, trưa-chiều) | 11:00 – 16:00 | 5.0h | Viết `week3_smoke_test.ps1` (5/5 pass) và `week3_deploy.ps1`; chạy `-Clean` dựng lại `v1.2` từ stack sạch; rà soát chéo `02-cloudwatch/` và `03-security/` (phát hiện cần siết kiểm tra TTL); push nhánh `feat/week3-e2e-iac` (PR #5). | [`08d00a1`](https://github.com/HoaBQ/serverless-pdf-service/commit/08d00a1cfe0c56ceee8ca7c8ec4fe2064bd7b74a) / [`b619db0`](https://github.com/HoaBQ/serverless-pdf-service/commit/b619db06f1dcc4c13d812aba5472bd4ea7d482b3) |
| Thứ 3 (`22/12/2026`, tối) | 20:30 – 23:30 | 3.0h | Chuyển presigned URL sang SigV4, thêm unit test; deploy `v1.3`, smoke test 5/5, chạy lại audit 6 hạng mục, đo lại `:v1.3`; thử throttle 60 và 300 request (`week3_throttle_test.ps1`); thêm `week3_benchmark.ps1` và bản nháp Tuần 4 (PR #7). | [`cf5695c`](https://github.com/HoaBQ/serverless-pdf-service/commit/cf5695c976139f9dbc2ebbd64f77eaf2dfbe1f6b), [`36339cb`](https://github.com/HoaBQ/serverless-pdf-service/commit/36339cbe42072276311f0fc9ef54daa0f72b9413), [`02251ca`](https://github.com/HoaBQ/serverless-pdf-service/commit/02251ca4b15df789cc9d2e2c2a13cfd76c3399c1) |

---

## 8. ĐÁNH GIÁ KẾT QUẢ TUẦN 3 VÀ KẾ HOẠCH TUẦN 4

### 8.1. Kết quả đạt được và các hạn chế còn ghi nhận
Tính đến ngày `23/12/2026`, cả 5 mốc kỹ thuật của Tuần 3 (`01-e2e`, `02-cloudwatch`, `03-security`, `04-iac`, `05-benchmark`) cùng `07-billing` đều có dữ liệu đo thật trên AWS và lưu đủ trong repo; hai thành viên đều đạt đúng mức `8.0 giờ/tuần`. Một số hạn chế được giữ nguyên để ghi nhận trung thực trong báo cáo tổng:
- Phép thử throttling đồng thời `60` và `300` request vào stage `prod` chưa trả về mã `429`, nên mới xác nhận đạt về cấu hình (`5 req/s`, burst `10`).
- Mỗi lần đo Cold Start ở từng template (`:v1.1` và `:v1.3`) chỉ có 1 mẫu nên chưa đủ cơ sở so sánh chênh lệch Cold Start giữa hai bản image.
- Bộ 3 ảnh trong `03-security/` và `02-cloudwatch/` chụp ngày `19/12` trên stack cũ; các thay đổi ngày `22/12` (`:v1.3`, SigV4) được xác nhận bằng log CLI.

### 8.2. Việc cần làm trong Tuần 4
- Hoàn thiện Báo cáo tổng cuối kỳ tại `docs/reports/week4/` (phát triển từ `KHUNG_BAO_CAO_TONG.md`), giữ cấu hình bộ nhớ khuyến nghị `1024 MB`.
- Quay và kiểm tra video demo tối đa 10 phút theo kịch bản chi tiết trong `docs/plans/KE_HOACH_CHI_TIET_TUAN_4.md` (mục tiêu `8:30–9:45`).
- Chụp Billing lần cuối, xóa toàn bộ tài nguyên theo quy trình cuối đồ án trong `infra/README.md` (`delete-stack`, xóa bucket `pdf-gen-output-24110300`, xóa ECR `pdf-gen-lambda`, kiểm tra stack `aws-sam-cli-managed-default`) và bấm `End Lab`.
