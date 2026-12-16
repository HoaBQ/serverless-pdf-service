# BÁO CÁO TIẾN ĐỘ THỰC HIỆN TUẦN 2

**ĐỀ TÀI:** DỊCH VỤ TẠO TỆP PDF TỰ ĐỘNG BẰNG AWS LAMBDA CONTAINER IMAGE  
*(A PDF Generation Service (invoices, certificates) with Lambda Container Images)*

| Hạng mục | Thông tin chi tiết |
| :--- | :--- |
| **Học phần** | Điện toán đám mây (Cloud Computing) — Đợt 2, HK1 (2026 – 2027) |
| **Giảng viên hướng dẫn** | TS. Huỳnh Xuân Phụng |
| **Nhóm đề tài** | Serverless |
| **Sinh viên thực hiện 1** | Bùi Quang Hòa — MSSV: `24110213` (Trưởng nhóm: Kiến trúc Serverless, Handler/Tests, Container, Rà soát độc lập & Tài liệu) |
| **Sinh viên thực hiện 2** | Võ Thành Phát — MSSV: `24110300` (Thành viên: S3 Storage, RIE, Đẩy ECR, Triển khai AWS SAM & Kiểm thử PDF AWS) |
| **Thời gian Tuần 2** | `12/12/2026` – `17/12/2026` *(cập nhật đến `10:00` ngày `16/12/2026`)* |
| **Môi trường triển khai** | AWS Learner Lab \| Account: `453958680615` \| Region: `us-east-1` \| IAM: `LabRole` |
| **GitHub Repository** | https://github.com/HoaBQ/serverless-pdf-service |

---

## 1. MỤC TIÊU TUẦN 2 VÀ RÀNG BUỘC LEARNER LAB

### 1.1. Mục tiêu triển khai
Tuần 2 nối tiếp nền tảng S3, ECR và 3 mẫu HTML tiếng Việt từ Tuần 1 để hoàn thiện luồng tạo tệp PDF từ request HTTP đến tệp lưu trên S3 và triển khai chạy thật trên AWS Learner Lab. Các đầu việc chính gồm:
- Hoàn thiện Lambda handler (`src/handler.py`) nhận JSON payload, kiểm tra đầu vào, gọi `src/renderer/` và kết nối `src/storage/` (`upload_pdf`, `generate_presigned_url`).
- Viết bộ kiểm thử đơn vị và kiểm thử tích hợp cục bộ cho handler và S3 storage không phụ thuộc AWS credentials.
- Đóng gói Docker Container Image cho kiến trúc `linux/amd64` từ `infra/Dockerfile`, chạy thử qua AWS Lambda Runtime Interface Emulator (RIE) trên cổng `9000`.
- Đẩy container image lên Amazon ECR repository `pdf-gen-lambda`, triển khai stack `pdf-gen-service` bằng AWS SAM (`infra/template.yaml`) với API Gateway HTTP API, gọi API thật và tải về PDF mẫu từ AWS để kiểm tra hiển thị tiếng Việt.

### 1.2. Tuân thủ ràng buộc AWS Learner Lab
- Chỉ triển khai trên Region `us-east-1`, tài khoản Learner Lab `453958680615`.
- Sử dụng vai trò `LabRole` có sẵn cho AWS Lambda; không tạo mới IAM User hay IAM Role.
- Hệ thống chạy thuần Serverless, không khởi tạo EC2 hoặc EBS.
- Giữ giới hạn tải đúng đề bài: Lambda `MemorySize = 1024 MB`, `Timeout = 30 s`, `ReservedConcurrentExecutions = 5` (≤ 10), API Gateway HTTP API stage `prod` throttling `5 req/s` và `burst = 10`.
- Lưu trữ trên bucket private `pdf-gen-output-24110300` (chặn truy cập công khai, prefix `pdfs/`, Lifecycle tự động xóa sau 3 ngày), Presigned URL có TTL 600 giây và CloudWatch Log Group giữ log 7 ngày.
- Gắn đủ 3 tag chuẩn `Project=PDFGenService`, `Owner=24110213_24110300`, `Environment=Development` cho stack và các tài nguyên do stack tạo.

---

## 2. LIÊN KẾT GITHUB VÀ MÃ NGUỒN TRIỂN KHAI TUẦN 2

- Đường dẫn Repository GitHub: https://github.com/HoaBQ/serverless-pdf-service (nhánh `main`, trạng thái Public).
- Trong Tuần 2, nhóm bổ sung mã nguồn xử lý API, lưu trữ S3, bộ test tự động, script triển khai PowerShell và toàn bộ hồ sơ bằng chứng theo cấu trúc:

```text
serverless-pdf-service/
├── src/
│   ├── handler.py                      # Entry point AWS Lambda: JSON/base64 -> render_pdf -> S3 -> Presigned URL
│   └── storage/
│       ├── __init__.py
│       └── s3_storage.py               # upload_pdf() và generate_presigned_url() dùng boto3
├── infra/
│   ├── template.yaml                   # Cập nhật OutputBucketName=pdf-gen-output-24110300, CreateOutputBucket
│   ├── week2_rie_test.ps1              # Build container & test Lambda RIE cổng 9000 với 6 kịch bản
│   └── week2_deploy.ps1                # Build linux/amd64 -> push ECR -> sam deploy -> test API thật -> tải PDF
├── tests/
│   ├── test_handler.py                 # 6 unit test handler (mock renderer & S3)
│   ├── test_handler_local.py           # 9 kiểm thử tích hợp handler (render PDF thật + mock S3)
│   └── test_storage.py                 # 4 unit test module S3 storage (mock boto3)
└── docs/
    ├── plans/KE_HOACH_CHI_TIET_TUAN_2.md
    ├── research/week2/2026-12-13-handler-design.md
    ├── worklogs/NHAT_KY_CONG_VIEC_TUAN_2.md
    └── evidence/week2/                 # 01-handler .. 07-billing (ảnh Console, log RIE, aws_rendered_sample.pdf)
```

**Bảng tổng hợp commit và bằng chứng trên GitHub đến sáng `16/12/2026`:**

| Mốc | Ngày | Hạng mục & File chính | Commit Hash (nhánh `main`) | Bằng chứng trong repo |
| :---: | :---: | :--- | :--- | :--- |
| PR #2 | `12/12` | Khung `src/handler.py`, `src/storage/`, `tests/test_handler.py` | [`8c5787f`](https://github.com/HoaBQ/serverless-pdf-service/commit/8c5787f5eed05927ec8d03033908a4809a617bda) / merge [`ba8f6e3`](https://github.com/HoaBQ/serverless-pdf-service/commit/ba8f6e33d57d86db3e7df58c054125746dcd7bcb) | 5 unit tests nền tảng |
| `01-handler` | `13/12` | Nghiên cứu API, gia cố `src/handler.py`, `test_handler_local.py`, kế hoạch Tuần 2 | [`afa06d8`](https://github.com/HoaBQ/serverless-pdf-service/commit/afa06d80e9b6e660cc67ded8a2aae35ca73213c4) | `01-handler/handler_local_checks.png` (9/9 PASS) |
| `02-storage` | `14/12` | Bổ sung `tests/test_storage.py` (4 unit tests mock `boto3`) | [`63bbbba`](https://github.com/HoaBQ/serverless-pdf-service/commit/63bbbba12202c5599ae5efdcae74cb2424c88ae3) | `02-storage/storage_tests_pass.png` (4/4 OK) |
| `03-container` | `14/12` | Build Docker image local `pdf-gen-lambda:week2` (`linux/amd64`) | [`63bbbba`](https://github.com/HoaBQ/serverless-pdf-service/commit/63bbbba12202c5599ae5efdcae74cb2424c88ae3) | `03-container/docker_build_pass.png`, `docker_build_local_tag.png` |
| `04-rie` | `15/12` | Chạy RIE cổng `9000`, `infra/week2_rie_test.ps1` | [`5cd7ffd`](https://github.com/HoaBQ/serverless-pdf-service/commit/5cd7ffd50ea7378e686120a359beb64f5ac0070b) | `04-rie/rie_summary.txt`, `rie_container.log`, 4 PDF |
| `05-ecr` | `15/12` | Push image `v1.0` lên ECR `pdf-gen-lambda` | [`b968990`](https://github.com/HoaBQ/serverless-pdf-service/commit/b968990de150bd382b5d89643a0a5ea71a3db83a) | `05-ecr/ecr_image_v1_0.png` |
| `06-sam` | `15/12` | Deploy SAM `pdf-gen-service`, sửa `OwnerTag`, test API & tải PDF AWS | [`b968990`](https://github.com/HoaBQ/serverless-pdf-service/commit/b968990de150bd382b5d89643a0a5ea71a3db83a) | 6 ảnh Console + `aws_rendered_sample.pdf` |
| `07-billing` | `15/12` | Kiểm tra ngân sách Learner Lab & Cost Explorer | [`da9a4a6`](https://github.com/HoaBQ/serverless-pdf-service/commit/da9a4a6e32fc73901588f5eda19c8525602bfac9) / [`bbf8ce7`](https://github.com/HoaBQ/serverless-pdf-service/commit/bbf8ce7) | `07-billing/learner_lab_cost.png`, `billing_cost.png` |
| Đồng bộ & Rà soát | `16/12` | Rà soát độc lập `05-07`, đồng bộ bucket `pdf-gen-output-24110300` | [`b85ad1e`](https://github.com/HoaBQ/serverless-pdf-service/commit/b85ad1e) | README các mốc `05-07`, `infra/`, `NHAT_KY_CONG_VIEC_TUAN_2.md` |

---

## 3. HIỆN THỰC LAMBDA HANDLER, S3 STORAGE VÀ KIỂM THỬ CỤC BỘ

### 3.1. Lambda Handler (`src/handler.py`)
Hàm `lambda_handler(event, context)` tiếp nhận đồng thời hai dạng gọi: direct invoke JSON (từ Lambda Console hoặc RIE) và API Gateway HTTP API Proxy (`event["body"]` dạng chuỗi hoặc mã hóa Base64 với `isBase64Encoded=True`). Khi phân tích request trong `_parse_payload`:
- Kiểm tra `event` là `dict`, từ chối `body` rỗng hoặc `None`; nếu bật `isBase64Encoded=True`, giải mã bằng `base64.b64decode(raw, validate=True)` để bắt ngay chuỗi Base64 sai định dạng.
- Hỗ trợ cả khóa chính `"template"` (khớp với 3 tệp dữ liệu mẫu từ Tuần 1) lẫn alias `"template_name"` theo đặc tả API; ép `template` là chuỗi không rỗng và `data` là `dict`, nếu sai trả HTTP `400`.
- Sinh khóa đối tượng duy nhất trên S3 theo quy ước `pdfs/{template}/{YYYYMMDD-HHMMSS}-{uuid8}.pdf`, gọi `upload_pdf` rồi `generate_presigned_url`.
- Bọc toàn bộ lỗi cấu hình thiếu `BUCKET_NAME`, lỗi WeasyPrint và lỗi boto3 S3 thành HTTP `500` với thông báo chung, không lộ stack trace hay đường dẫn nội bộ ra response; chi tiết lỗi được ghi bằng `logger.exception` về CloudWatch Logs.
- Trả về HTTP `200` gồm: `status`, `template`, `bucket`, `key`, `s3_key`, `url`, `presigned_url`, `expires_in` (`600`), `render_time_ms`, `file_size_bytes` và `sha256` (trả song song cặp khóa cũ/mới để giữ tương thích cho cả unit test PR #2 lẫn đặc tả Tuần 2).

### 3.2. Lưu trữ Amazon S3 (`src/storage/s3_storage.py`)
Module sử dụng client `boto3.client("s3")` khởi tạo lười (`_get_client()`) nhằm giữ nguyên kết nối giữa các lần gọi warm của Lambda:
- `upload_pdf(bucket, key, pdf_bytes)`: đẩy tệp nhị phân lên bucket private với `ContentType="application/pdf"`.
- `generate_presigned_url(bucket, key, expires_in=None)`: đọc giá trị TTL từ tham số hoặc biến môi trường `PRESIGNED_TTL` (mặc định `DEFAULT_PRESIGNED_TTL = 600` giây) rồi tạo URL GET tạm thời qua `generate_presigned_url("get_object", ...)`.

### 3.3. Kiểm thử đơn vị và tích hợp trên Windows
Trên máy phát triển Windows, các script test tự dò thư mục `C:/msys64/ucrt64/bin` hoặc `D:/msys64/ucrt64/bin` gán vào `WEASYPRINT_DLL_DIRECTORIES` và cấu hình stdout UTF-8. Kết quả thực tế:
- `tests/test_handler.py`: 6/6 test pass (`0.005s`, mock `render_pdf` và S3) kiểm tra thành công `template`/`template_name`, Base64 hợp lệ/lỗi, thiếu trường, template lạ và lỗi S3 không lộ chuỗi bí mật.
- `tests/test_handler_local.py`: 9/9 `[PASS]` — render PDF thật trong bộ nhớ cho cả 3 mẫu `invoice`, `certificate`, `report` kết hợp mock S3 (`upload_pdf`, `generate_presigned_url`), kiểm tra JSON lỗi, thiếu khóa, sai kiểu `data`, template lạ, Base64 và lỗi 500 giả lập.
- `tests/test_storage.py`: 4/4 test OK (mock `boto3`) kiểm tra tham số `put_object`, `ContentType="application/pdf"`, TTL truyền tường minh (`120`), TTL đọc từ `PRESIGNED_TTL` (`300`) và giá trị mặc định `600`.

![Hình 1: Kết quả kiểm tra Lambda handler tích hợp 9/9 PASS](../../evidence/week2/01-handler/handler_local_checks.png)  
> **Hình 1:** Kết quả chạy `tests/test_handler_local.py` (render PDF thật trong bộ nhớ + mock S3, 9/9 PASS).

![Hình 2: Kết quả 4 unit test cho module S3 storage](../../evidence/week2/02-storage/storage_tests_pass.png)  
> **Hình 2:** Kết quả chạy `tests/test_storage.py` (4/4 test OK, mock boto3).

---

## 4. ĐÓNG GÓI LAMBDA CONTAINER IMAGE VÀ KIỂM THỬ RIE CỔNG 9000

### 4.1. Build Container Image (`infra/Dockerfile`)
Nhóm build image từ nền `public.ecr.aws/lambda/python:3.12` kèm các gói đồ họa hệ thống (`pango`, `cairo`, `gdk-pixbuf2`, `fontconfig`, `harfbuzz`, `libffi`, `glib2`), đặt `XDG_CACHE_HOME=/tmp` để ghi cache Fontconfig vào vùng `/tmp` có quyền ghi duy nhất trên Lambda, chép 4 kiểu font `Be Vietnam Pro` vào `/usr/share/fonts/custom/` và chạy `fc-cache -fv`.

Khi build bằng Docker Desktop hướng tới AWS Lambda, lệnh build trong `infra/week2_deploy.ps1` bắt buộc truyền hai cờ `--platform linux/amd64 --provenance=false` để tránh lỗi định dạng manifest đa kiến trúc hoặc attestation metadata khiến AWS Lambda từ chối image. Lần build kiểm chứng cục bộ ngày `14/12` gắn tag `pdf-gen-lambda:week2`, tạo image ID `44d66c1781b2` với content size `239 MB` (disk usage `950 MB`).

![Hình 3: Docker Desktop báo build container image hoàn tất](../../evidence/week2/03-container/docker_build_pass.png)  
> **Hình 3:** Kết quả build Docker image cục bộ `pdf-gen-lambda:week2` trên nền `linux/amd64`.

![Hình 4: Chi tiết image local pdf-gen-lambda:week2 (content size 239 MB)](../../evidence/week2/03-container/docker_build_local_tag.png)  
> **Hình 4:** Thông tin image `pdf-gen-lambda:week2` (ID `44d66c1781b2`, content size 239 MB, disk usage 950 MB).

### 4.2. Kiểm thử qua AWS Lambda RIE (`infra/week2_rie_test.ps1`)
Lúc `14:49–14:51` ngày `15/12/2026`, script `.\infra\week2_rie_test.ps1 -Build` dựng lại container image (mất `79 s`), khởi chạy container ánh xạ cổng `9000 -> 8080` kèm AWS credentials tạm thời từ Learner Lab (account `453958680615`), rồi gửi lần lượt 6 request POST vào `http://localhost:9000/2015-03-31/functions/function/invocations`:

| Kịch bản (`Case`) | Mã mong đợi | Thực tế | Tổng thời gian (`WallMs`) | Thời gian render (`RenderMs`) | Dung lượng PDF (`SizeBytes`) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `invoice_cold` | 200 | 200 | 2445 ms | 122.37 ms | 22.119 B |
| `certificate` | 200 | 200 | 1315 ms | 184.82 ms | 77.666 B |
| `report` | 200 | 200 | 708 ms | 98.51 ms | 23.488 B |
| `invoice_warm` | 200 | 200 | 739 ms | 101.14 ms | 22.119 B |
| `err_bad_template` | 400 | 400 | 27 ms | — | — |
| `err_missing_data` | 400 | 400 | 38 ms | — | — |

Số liệu đo trong `rie_summary.txt` và `rie_container.log` cho thấy:
- Chênh lệch Cold Start vs Warm Start trên cùng mẫu `invoice`: request đầu (`invoice_cold`) hết `2445 ms` wall time (`Duration: 2297.69 ms` trong log container), còn lần gọi lại ngay sau đó (`invoice_warm`) giảm xuống `739 ms` wall time (`Duration: 704.02 ms`). Giá trị `sha256` của hai lần render khớp nhau tuyệt đối (`42b50d198c1588b65ef5d30381478e14e5f58e6408591819e31c05cab12e322c`).
- Hai request sai đầu vào (`template = nope` và thiếu `data`) trả ngay HTTP `400` trong `27–38 ms` (Duration container `1.26–1.52 ms`).
- Mở kiểm tra 4 tệp PDF tải qua Presigned URL trong `docs/evidence/week2/04-rie/` (`rie_invoice_cold.pdf`, `rie_certificate.pdf`, `rie_report.pdf`, `rie_invoice_warm.pdf`): mỗi tệp đúng 1 trang A4 (`certificate` nằm ngang), nhúng font `Be Vietnam Pro`, không lỗi dấu tiếng Việt và không tràn trang.
- **Giới hạn phép thử RIE:** RIE chỉ mô phỏng runtime cục bộ nên không chứng minh được cấu hình API Gateway, giới hạn Concurrency hay quyền IAM `LabRole` thật. Dòng `Memory Size: 3008 MB / Max Memory Used: 3008 MB` ghi trong `rie_container.log` là thông số mặc định của RIE, không phải bộ nhớ tiêu thụ thực tế của container.

---

## 5. ĐẨY IMAGE LÊN AMAZON ECR VÀ TRIỂN KHAI AWS SAM TRÊN LEARNER LAB

### 5.1. Chuẩn bị nền tảng trên tài khoản mới & Đẩy image lên Amazon ECR
Chiều `15/12/2026` (~13:30, `06:32 UTC`), nhóm chạy `infra/week1_setup.sh` trên CloudShell của tài khoản Learner Lab `453958680615` (`us-east-1`), khởi tạo S3 bucket `pdf-gen-output-24110300` (kèm Block Public Access, Lifecycle 3 ngày, 3 prefix `pdfs/` và 3 Tag) và ECR repository `pdf-gen-lambda` (`scanOnPush=true`, Lifecycle 5 images, 3 Tag). Cấu hình trong `infra/template.yaml`, `infra/week1_setup.sh` và `tests/test_handler_local.py` sau đó được đồng bộ thống nhất sang tên bucket thật `pdf-gen-output-24110300`.

Buổi tối `15/12`, `infra/week2_deploy.ps1` đăng nhập ECR và đẩy image tag `v1.0` lên `453958680615.dkr.ecr.us-east-1.amazonaws.com/pdf-gen-lambda:v1.0`:
- Lần đẩy lúc `19:38` tạo digest `sha256:653ea8b5...4c7a`.
- Lần build lại không dùng cache lúc `21:11` kéo lớp base image Python 3.12 mới hơn từ AWS (`3bceb08f...`), gặp lỗi timeout mạng ở một layer rồi tự bỏ qua các layer đã lên khi chạy lại, hoàn tất lúc `21:37:54 (+07:00)` với digest mới `sha256:798c1de2d7f1487387166d658e2ead14fb130d882c3e64042e5a4ea83fc98a9f` (dung lượng ~239 MB).

![Hình 5: Repository pdf-gen-lambda trên Amazon ECR với tag v1.0 và digest mới nhất](../../evidence/week2/05-ecr/ecr_image_v1_0.png)  
> **Hình 5:** ECR Repository `pdf-gen-lambda` (`us-east-1`, Account `453958680615`) lưu tag `v1.0` đẩy lúc `2026-12-15 21:37:54 +07:00`.

### 5.2. Triển khai AWS SAM và xử lý sự cố thực tế (`infra/week2_deploy.ps1`)
Stack `pdf-gen-service` được triển khai bằng `sam validate` và `sam deploy` từ `infra/template.yaml` với thông số: Lambda `PDFGenService-Generator` (`1024 MB`, `Timeout 30 s`, `LabRole`, `ReservedConcurrentExecutions = 5`), Log Group `/aws/lambda/PDFGenService-Generator` (retention 7 ngày), HTTP API `PdfHttpApi` stage `prod` (`ThrottlingRateLimit = 5`, `ThrottlingBurstLimit = 10`, route `POST /generate-pdf`). Quá trình triển khai gặp và xử lý 3 lỗi thực tế:
1. Lần chạy `sam deploy` đầu tiên thiếu cờ `--image-repository` nên SAM CLI không biết nơi ánh xạ container image; đã bổ sung `--image-repository $repo` vào `infra/week2_deploy.ps1`.
2. Khi kiểm tra tag bằng Resource Groups Tagging API, giá trị `Owner` trên Lambda, Log Group và API Gateway bị PowerShell/CLI nuốt mất dấu gạch dưới (thành `2411021324110300`); đã truyền tường minh `"OwnerTag=24110213_24110300"` vào `--parameter-overrides` và deploy lại để stack đạt trạng thái `UPDATE_COMPLETE` với đủ 3 tag chuẩn.
3. Do cùng dùng tag `:v1.0` nên sau khi ECR cập nhật sang digest `798c1de2...8a9f` lúc `21:37`, CloudFormation không tự cập nhật lại mã hàm Lambda; nhóm chạy thêm `aws lambda update-function-code` trỏ thẳng digest mới, đưa `CodeSha256` của Lambda khớp đúng với digest trên ECR.

### 5.3. Kiểm tra API thực tế trên AWS và tệp PDF đầu ra
Sau khi deploy và cập nhật mã Lambda, nhóm gọi trực tiếp endpoint thật `POST /generate-pdf` trên API Gateway với payload mẫu `tests/sample_certificate.json` ở 3 thời điểm:

| Lần gọi (ngày `15/12/2026`) | `render_time_ms` | `file_size_bytes` | `sha256` (rút gọn) |
| :---: | :---: | :---: | :--- |
| `19:41` *(trước khi rebuild base image)* | 879.20 | 77.666 B | `c33933ce...1542` |
| `21:38` *(sau khi update digest mới)* | 844.57 | 77.666 B | `c33933ce...1542` |
| `21:54` *(xác nhận ổn định)* | 878.84 | 77.666 B | `c33933ce...1542` |

- Tệp PDF trả về qua Presigned URL (TTL `600 s`) được tải về lưu tại `docs/evidence/week2/06-sam/aws_rendered_sample.pdf` (dung lượng `77.666` bytes, khớp `file_size_bytes` trong JSON response), kiểm tra đúng 1 trang A4 ngang, nhúng đủ font `Be Vietnam Pro` và hiển thị chính xác toàn bộ dấu tiếng Việt.
- Hai mẫu `invoice` và `report` đã được kiểm thử qua pipeline container RIE (mục 4.2); trên endpoint AWS thật mới gọi xác nhận lặp lại cho `certificate`.

---

## 6. HÌNH ẢNH MINH CHỨNG TRIỂN KHAI AWS, TAGGING VÀ CHI PHÍ (BILLING)

### 6.1. Minh chứng CloudFormation, Lambda, Tags và Amazon S3
*(Toàn bộ ảnh dưới đây chụp từ tài khoản AWS Learner Lab `453958680615` tại Region `us-east-1`, và đã được rà soát độc lập chéo trong sáng `16/12/2026`).*

![Hình 6: Stack pdf-gen-service trên AWS CloudFormation ở trạng thái UPDATE_COMPLETE](../../evidence/week2/06-sam/cfn_stack_outputs.png)  
> **Hình 6:** Outputs của CloudFormation Stack `pdf-gen-service` (`ApiEndpoint`, `S3BucketName`, `LambdaFunctionArn`).

![Hình 7: Cấu hình chung hàm AWS Lambda PDFGenService-Generator (1024 MB, 30s)](../../evidence/week2/06-sam/lambda_config_general.png)  
> **Hình 7:** Cấu hình Memory (`1024 MB`), Timeout (`30 s`) và image digest `798c1de2...8a9f` trên AWS Lambda Console.

![Hình 8: Cấu hình quyền IAM thực thi sử dụng LabRole có sẵn](../../evidence/week2/06-sam/lambda_config_permissions.png)  
> **Hình 8:** Hàm Lambda sử dụng đúng Execution Role `LabRole` theo ràng buộc AWS Learner Lab.

![Hình 9: Cấu hình Reserved Concurrency = 5 (<= 10) trên AWS Lambda](../../evidence/week2/06-sam/lambda_config_concurrency.png)  
> **Hình 9:** Giới hạn đồng thời `Reserved concurrency = 5` nhằm kiểm soát tải và chi phí.

![Hình 10: Tags Project, Owner và Environment trên AWS Lambda Console](../../evidence/week2/06-sam/lambda_tags.png)  
> **Hình 10:** Đủ 3 tag chuẩn (`Project=PDFGenService`, `Owner=24110213_24110300`, `Environment=Development`) sau khi sửa `OwnerTag`.

![Hình 11: Các tệp PDF được tạo và lưu trữ trong Amazon S3 bucket private](../../evidence/week2/06-sam/s3_pdf_objects.png)  
> **Hình 11:** Đối tượng PDF thực tế được ghi vào `pdf-gen-output-24110300` dưới tiền tố `pdfs/`.

### 6.2. Minh chứng chi phí AWS Learner Lab và Cost Explorer (`07-billing`)
Tại thời điểm chụp lúc `23:05` ngày `15/12/2026`:
- Trang quản lý AWS Learner Lab ghi nhận `Used $0 of $50`, thời gian tích lũy `05:10:00` (310 phút), không có EC2 instance chạy ngầm.
- AWS Cost Explorer (kỳ `2026-12-12` đến `2026-12-15`, Granularity `Monthly`) hiển thị `Total cost $0.00`, `Service count 0`.
- **Ghi chú về độ trễ dữ liệu:** hệ thống ghi nhận billing của AWS có độ trễ cập nhật nên con số `$0.00` lúc `23:05` có thể chưa phản ánh ngay các lượt gọi tối `15/12`; nhóm sẽ chụp bổ sung màn hình Cost Explorer chế độ `Daily` vào cuối Tuần 2 (`16/12 – 17/12`) và tổng hợp chi phí cuối đợt ở Tuần 4.

![Hình 12: Trạng thái ngân sách AWS Learner Lab (Used $0 of $50)](../../evidence/week2/07-billing/learner_lab_cost.png)  
> **Hình 12:** Giao diện Learner Lab lúc `23:05` ngày `15/12/2026` (`Used $0 of $50`, `05:10:00` accumulated lab time).

![Hình 13: AWS Cost Explorer hiển thị chi phí kỳ 12/12 – 15/12/2026](../../evidence/week2/07-billing/billing_cost.png)  
> **Hình 13:** Bảng AWS Cost Explorer tại Region `us-east-1` (`Total cost $0.00`).

---

## 7. NHẬT KÝ CÔNG VIỆC VÀ PHÂN BỔ THỜI GIAN TUẦN 2 (`12/12/2026` – `17/12/2026`)

### 7.1. Tổng hợp giờ làm việc thực tế Tuần 2 (Yêu cầu ≥ 8.0 giờ/SV/tuần)

| Sinh viên | MSSV | Quy định | Thực tế Tuần 2 | Đánh giá |
| :--- | :---: | :---: | :---: | :---: |
| **Bùi Quang Hòa** (Trưởng nhóm) | `24110213` | ≥ 8.0 giờ | **8.5 giờ** (`3.0 + 1.5 + 2.0 + 2.0`) | **Đạt** |
| **Võ Thành Phát** | `24110300` | ≥ 8.0 giờ | **9.5 giờ** (`2.0 + 3.5 + 4.0`) | **Đạt** |
| **Tổng cả nhóm** | — | ≥ 16.0 giờ | **18.0 giờ** | **Hoàn thành** |

### 7.2. Chi tiết công việc từng thành viên theo ngày

**A. Võ Thành Phát (`24110300`) — 9.5 giờ đã ghi nhận**

| Buổi | Khung giờ | Số giờ | Công việc thực hiện | Commit / Minh chứng |
| :--- | :---: | :---: | :--- | :--- |
| Thứ 7 (`12/12/2026`) | 20:30 – 22:30 | 2.0h | Khởi tạo `src/storage/` (`upload_pdf`, `generate_presigned_url`), viết khung `src/handler.py` và 5 unit tests mock S3 (`tests/test_handler.py`), merge PR #2. | [`8c5787f`](https://github.com/HoaBQ/serverless-pdf-service/commit/8c5787f5eed05927ec8d03033908a4809a617bda) / [`ba8f6e3`](https://github.com/HoaBQ/serverless-pdf-service/commit/ba8f6e33d57d86db3e7df58c054125746dcd7bcb) |
| Thứ 3 (`15/12/2026`, chiều) | 12:30 – 16:00 | 3.5h | Chạy `week1_setup.sh` trên Learner Lab `453958680615`; cài AWS/SAM CLI, WSL, Docker Desktop; chạy `week2_rie_test.ps1 -Build` (6/6 case) và rà soát 4 PDF RIE. | [`5cd7ffd`](https://github.com/HoaBQ/serverless-pdf-service/commit/5cd7ffd50ea7378e686120a359beb64f5ac0070b) / `04-rie/` |
| Thứ 3 (`15/12/2026`, tối) | 19:00 – 23:00 | 4.0h | Push ECR `v1.0`, sửa lỗi `week2_deploy.ps1` (`--image-repository`, `OwnerTag`, `update-function-code`), deploy stack `pdf-gen-service`, gọi API 3 lần, tải `aws_rendered_sample.pdf`, chụp 7 ảnh Console và 2 ảnh Billing. | [`b968990`](https://github.com/HoaBQ/serverless-pdf-service/commit/b968990de150bd382b5d89643a0a5ea71a3db83a), [`da9a4a6`](https://github.com/HoaBQ/serverless-pdf-service/commit/da9a4a6e32fc73901588f5eda19c8525602bfac9) / `05-ecr/`, `06-sam/`, `07-billing/` |

**B. Bùi Quang Hòa (`24110213`) — Tổng: 8.5 giờ**

| Buổi | Khung giờ | Số giờ | Công việc thực hiện | Commit / Minh chứng |
| :--- | :---: | :---: | :--- | :--- |
| Chủ nhật (`13/12/2026`) | 10:00 – 13:00 | 3.0h | Nghiên cứu API Gateway proxy/RIE/Presigned URL (5 nguồn AWS); hợp nhất và gia cố `src/handler.py`, sửa MSYS2 DLL cho `test_handler.py`, viết và chạy `test_handler_local.py` (9/9 PASS); soạn kế hoạch & worklog Tuần 2. | [`afa06d8`](https://github.com/HoaBQ/serverless-pdf-service/commit/afa06d80e9b6e660cc67ded8a2aae35ca73213c4) / `01-handler/` |
| Thứ 2 (`14/12/2026`) | 19:30 – 21:00 | 1.5h | Bổ sung `tests/test_storage.py` (4/4 OK mock boto3); build Docker image local `pdf-gen-lambda:week2` (`44d66c1781b2`, 239 MB); tổng hợp evidence `02-storage` & `03-container`. | [`63bbbba`](https://github.com/HoaBQ/serverless-pdf-service/commit/63bbbba12202c5599ae5efdcae74cb2424c88ae3) / `02-storage/`, `03-container/` |
| Thứ 4 (`16/12/2026`, ca 1) | 05:00 – 07:00 | 2.0h | Rà soát độc lập chéo các mốc `05-ecr`, `06-sam`, `07-billing`; đồng bộ tên bucket thật `pdf-gen-output-24110300` trong `infra/` và `tests/`; cập nhật worklog Tuần 2. | [`b85ad1e`](https://github.com/HoaBQ/serverless-pdf-service/commit/b85ad1ee4256157ca1131289f62527ea1df22d0f) / `05-ecr`–`07-billing` README |
| Thứ 4 (`16/12/2026`, ca 2) | 08:00 – 10:00 | 2.0h | Viết Báo cáo Tuần 2 (`.md`, `.docx`, `.pdf`) tổng hợp mã nguồn, commit hash, log RIE, stack outputs và 13 ảnh minh chứng; hiệu chỉnh định dạng Word/PDF và cập nhật `NHAT_KY_CONG_VIEC_TUAN_2.md`. | `docs/reports/week2/`, `NHAT_KY_CONG_VIEC_TUAN_2.md` |

---

## 8. ĐÁNH GIÁ KẾT QUẢ TUẦN 2 VÀ KẾ HOẠCH TUẦN 3 (`18/12/2026` – `24/12/2026`)

### 8.1. Kết quả đạt được và điểm bổ sung tùy chọn (`16/12 – 17/12`)
Tính đến `10:00` ngày `16/12/2026`, toàn bộ luồng cốt lõi từ `API Gateway HTTP API` → `AWS Lambda (Container Image)` → `Amazon S3` → `Presigned URL` đã chạy thật trên tài khoản Learner Lab `453958680615`, có commit hash, log RIE và 13 ảnh minh chứng đi kèm; cả hai thành viên đều hoàn thành vượt mức 8.0 giờ/tuần (`8.5h` và `9.5h`). Các mục có thể kiểm tra bổ sung trước khi đóng Tuần 2 (`17/12`):
- Chụp bổ sung ảnh Cost Explorer chế độ `Daily` để kiểm tra chi phí phát sinh thực tế sau các request ngày `15/12`.
- Gọi bổ sung 2 payload `invoice` và `report` trực tiếp qua endpoint API Gateway trên AWS nếu cần tệp PDF mẫu từ AWS cho cả 3 template (hiện `aws_rendered_sample.pdf` là mẫu `certificate`; cả 3 mẫu đều đã kiểm thử trong container RIE).

### 8.2. Kế hoạch triển khai Tuần 3 (`18/12/2026` – `24/12/2026`)
- **Tích hợp & Bảo mật:** Kiểm soát kích thước JSON payload đầu vào, giới hạn số dòng bảng và tiêu chuẩn hóa phản hồi lỗi HTTP (`400`/`404`/`429`/`500`) trên API Gateway và Lambda; rà soát lại `url_fetcher` chặn SSRF/LFI và `autoescape=True`.
- **Giám sát CloudWatch:** Cấu hình CloudWatch Logs Insights query mẫu theo `render_time_ms`, `file_size_bytes`, `sha256` và `INIT_START` (Cold Start); tạo Metric Filter / Alarm cho lỗi `5xx` hoặc vượt ngưỡng duration/throttle.
- **Tự động hóa IaC:** Hoàn thiện các tham số trong `infra/template.yaml` để triển khai lặp lại một lệnh cho nhiều mức `LambdaMemoryMB` (`512`, `1024`, `1536`, `2048` MB), phục vụ giai đoạn benchmark và tối ưu chi phí ở Tuần 4.
