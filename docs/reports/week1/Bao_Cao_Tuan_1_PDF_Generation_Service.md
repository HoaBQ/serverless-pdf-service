# BÁO CÁO TIẾN ĐỘ THỰC HIỆN TUẦN 1

**ĐỀ TÀI:** DỊCH VỤ TẠO TỆP PDF TỰ ĐỘNG BẰNG AWS LAMBDA CONTAINER IMAGE  
*(A PDF Generation Service (invoices, certificates) with Lambda Container Images)*

| Hạng mục | Thông tin chi tiết |
| :--- | :--- |
| **Học phần** | Điện toán đám mây (Cloud Computing) — Đợt 2, HK1 (2026 – 2027) |
| **Giảng viên hướng dẫn** | TS. Huỳnh Xuân Phụng |
| **Nhóm đề tài** | Serverless |
| **Sinh viên thực hiện 1** | Bùi Quang Hòa — MSSV: `24110213` (Trưởng nhóm: Kiến trúc Serverless, Hạ tầng AWS, Docker/IaC & Giám sát) |
| **Sinh viên thực hiện 2** | Võ Thành Phát — MSSV: `24110300` (Thành viên: 3+ HTML Templates & Font tiếng Việt, JSON Schema, Presigned URL, Benchmark & QA) |
| **Thời gian Tuần 1** | `04/12/2026` – `10/12/2026` |
| **Môi trường triển khai** | AWS Learner Lab \| Region: `us-east-1` (N. Virginia) \| IAM: `LabRole` |
| **GitHub Repository** | https://github.com/HoaBQ/serverless-pdf-service |

---

## 1. TỔNG QUAN ĐỀ TÀI VÀ MỤC TIÊU TUẦN 1

### 1.1. Mục tiêu đề tài và sản phẩm dự kiến (Phase 1)
Đề tài hướng tới việc xây dựng dịch vụ tạo tệp PDF tự động (hóa đơn, chứng chỉ, phiếu xác nhận/báo cáo) từ mẫu HTML và dữ liệu JSON theo kiến trúc không máy chủ (**Serverless Architecture**) trên nền tảng Amazon Web Services (AWS). Công cụ render PDF (**WeasyPrint**) cùng bộ font tiếng Việt được đóng gói vào **AWS Lambda Container Image** lưu trữ trên **Amazon ECR**. Khi tiếp nhận yêu cầu qua **Amazon API Gateway**, hàm **AWS Lambda** render tệp PDF, lưu vào **Amazon S3** (private bucket) và trả về **Presigned URL** có thời hạn ngắn kèm thông số thời gian xử lý và kích thước tệp.

Sản phẩm dự kiến của Giai đoạn 1 (4 tuần môn học):
- **Dịch vụ AWS bắt buộc:** AWS Lambda (Container Image), Amazon ECR, Amazon S3, Amazon API Gateway (HTTP API) và Amazon CloudWatch.
- **Cấu hình tài nguyên hợp lý:** Chọn mức Lambda Memory tối ưu qua đo đạc thực nghiệm (dự kiến 512 MB – 1024 MB cho WeasyPrint); thiết lập **Reserved Concurrency ≤ 10** để kiểm soát tải và chi phí.
- **Sản phẩm đầu ra chức năng:**
  - 01 Container Image đóng gói hoàn chỉnh trên Amazon ECR.
  - 01 AWS Lambda nhận JSON + tên template, sinh PDF lưu S3 và trả về Presigned URL.
  - Tối thiểu **3 mẫu HTML** (`invoice`, `certificate`, `report`), hỗ trợ đầy đủ **font tiếng Việt** không lỗi dấu.
  - Đo đạc và ghi nhận thời gian xử lý (`render_time_ms`, `total_time_ms`) và kích thước tệp (`file_size_bytes`).

### 1.2. Tuân thủ ràng buộc AWS Learner Lab
- **Region:** Chỉ sử dụng `us-east-1` (hoặc `us-west-2`).
- **IAM:** Sử dụng duy nhất **`LabRole`** / **`LabInstanceProfile`** có sẵn; tuyệt đối không tạo IAM User hoặc IAM Role mới.
- **EC2 / EBS:** Hệ thống chạy thuần Serverless (không dùng EC2/EBS trong runtime). Nếu cần mượn tạm máy ảo EC2 để build Docker image, chỉ dùng instance từ `nano` đến `large` (tối đa 9 instances / 32 vCPU), EBS ≤ 100 GB (`gp2`/`gp3`), và dừng/xóa ngay sau khi push image lên ECR.
- **Quản lý chi phí & Tagging:** Gắn đầy đủ Tag (`Project`, `Owner`, `Environment`) cho mọi tài nguyên; tắt/xóa tài nguyên tạm sau mỗi phiên và báo cáo chi phí cuối đợt.

### 1.3. Lộ trình 4 tuần và định hướng mở rộng đề tài lớn

| Tuần | Nội dung trọng tâm | Sản phẩm bàn giao chính |
| :---: | :--- | :--- |
| **Tuần 1** (`04/12 – 10/12/2026`) | Nghiên cứu dịch vụ, so sánh engine, thiết kế kiến trúc & sơ đồ, dựng nền tảng AWS (`LabRole`, S3, ECR) + Tagging, chuẩn bị 3 mẫu HTML & font VN, khởi tạo Git. | Báo cáo Tuần 1, Sơ đồ kiến trúc, Tài liệu Tagging, S3/ECR + ảnh minh chứng, Worklog Tuần 1. |
| **Tuần 2** (`11/12 – 17/12/2026`) | Đóng gói Dockerfile (WeasyPrint + font VN), push image lên ECR, triển khai Lambda Container Image (`LabRole`, Concurrency ≤ 10), tích hợp S3 Presigned URL & kiểm thử từng thành phần. | Image trên ECR, Lambda chạy thực tế sinh 3 mẫu PDF tiếng Việt lưu S3, ảnh test từng thành phần. |
| **Tuần 3** (`18/12 – 24/12/2026`) | Tích hợp API Gateway (`POST /generate-pdf` + Throttling), hoàn thiện bảo mật (`autoescape`, `url_fetcher`), thiết lập CloudWatch Logs/Alarm, viết IaC (`infra/`). | API hoạt động end-to-end, CloudWatch Dashboard/Alarm, file IaC tái sử dụng được. |
| **Tuần 4** (`25/12 – 31/12/2026`) | Benchmark hiệu năng theo 4 mức RAM (512/1024/1536/2048 MB), đo Cold/Warm Start & file size, kiểm thử giới hạn Concurrency ≤ 10, tối ưu chi phí, dọn dẹp tài nguyên, báo cáo & video demo ≤ 10 phút. | Báo cáo tổng kết + bảng benchmark, báo cáo chi phí cuối đợt, repo Git hoàn chỉnh, video demo ≤ 10 phút. |

Kết quả 4 tuần môn học là **Phase 1**. Kiến trúc và IaC (`infra/template.yaml`) được thiết kế dạng module kèm **Extension Hooks** (`sha256` trong `metrics` & S3 Object Metadata, tách biệt event dispatcher) để tái sử dụng cho đề tài lớn **An authenticated electronic document issuance system**:
- **Phase 2 (Ký số & Xác thực QR):** Bổ sung cơ chế ký số PDF (Digital PDF signatures) và nhúng mã QR xác thực ngay trong bước render.
- **Phase 3 (Phát hành hàng loạt theo hàng đợi):** Xây dựng kiến trúc bất đồng bộ với Amazon SQS Batch Queue + Lambda worker để phát hành chứng chỉ đồng loạt cho toàn bộ khóa học mà vẫn giữ `ReservedConcurrentExecutions <= 10`.
- **Hướng nghiên cứu (Chống giả mạo bằng Hash/Ledger):**
  - *Câu hỏi nghiên cứu:* Làm thế nào thiết kế cơ chế lưu vết mã băm (`SHA-256`) kết hợp cấu trúc sổ cái bất biến trên hạ tầng Serverless chi phí thấp để phát hiện mọi chỉnh sửa trái phép trên tài liệu PDF điện tử mà vẫn đảm bảo độ trễ xác thực thấp?
  - *Phương pháp thực nghiệm & đo đạc trên AWS:* Triển khai đối chứng 3 phương án trên `us-east-1` (`LabRole`), đo thời gian phát hành (ms), độ trễ xác thực (ms), thông lượng tối đa và chi phí vận hành/10.000 chứng chỉ:

| Phương án lưu bằng chứng | Cơ chế chống sửa đổi | Độ trễ xác thực | Chi phí trên AWS Learner Lab | Khả năng triển khai |
| :--- | :--- | :---: | :---: | :--- |
| **S3 Object Lock (WORM)** | Khóa đối tượng không cho ghi đè/xóa | Trung bình | Rất thấp (chỉ phí S3) | Tốt cho lưu trữ file gốc |
| **DynamoDB Hash Chain** | Lưu `sha256` + `prev_hash` dạng chuỗi nối | Rất nhanh (< 20 ms) | Thấp (On-Demand / Free Tier) | **Tối ưu cho Phase 2–3 trên Lab** |
| **Managed Ledger (QLDB/Blockchain)** | Sổ cái mật mã chuyên dụng | Trung bình | Cao / thường bị chặn quyền Lab | Không khả thi trong Learner Lab |

---

## 2. LIÊN KẾT MÃ NGUỒN GITHUB VÀ CẤU TRÚC THƯ MỤC

- **Đường dẫn Repository GitHub:** https://github.com/HoaBQ/serverless-pdf-service
- **Trạng thái truy cập:** Công khai (Public) — Giảng viên và người đánh giá có thể truy cập, xem code và clone trực tiếp.
- **Nhánh hiện tại:** `main`

```text
serverless-pdf-service/
├── infra/
│   ├── Dockerfile                              # Đóng gói Lambda Container Image (AL2023 + WeasyPrint + Font VN)
│   ├── week1_setup.sh                          # Script AWS CLI dựng S3, ECR, Lifecycle & Tagging Tuần 1
│   ├── template.yaml                           # AWS SAM / CloudFormation IaC (LabRole, Concurrency <= 10)
│   └── README.md
├── docs/
│   ├── architecture/
│   │   ├── THIET_KE_KIEN_TRUC_HE_THONG.md      # Tài liệu thiết kế kiến trúc & luồng dữ liệu
│   │   └── architecture_diagram_week1.png      # Sơ đồ kiến trúc hệ thống Tuần 1
│   ├── standards/
│   │   └── QUY_CHUAN_TAGGING.md                # Quy chuẩn Tagging, đặt tên & ràng buộc Learner Lab
│   ├── plans/
│   │   └── KE_HOACH_CHI_TIET_TUAN_1.md         # Kế hoạch phân công chi tiết Tuần 1
│   ├── worklogs/
│   │   └── NHAT_KY_CONG_VIEC_TUAN_1.md         # Nhật ký công việc Tuần 1
│   ├── reports/
│   │   └── week1/                              # Báo cáo tiến độ Tuần 1 (.md, .docx, .pdf)
│   └── evidence/
│       └── week1/                              # Ảnh chụp AWS Console/CLI minh chứng Tuần 1
├── fonts/                                      # Bộ font tiếng Việt .ttf (Phần SV2 hoàn thiện)
├── src/                                        # Mã nguồn Lambda & 3 mẫu HTML templates (Triển khai Tuần 1-2)
├── tests/                                      # Payload JSON mẫu & script kiểm thử cục bộ (Phần SV2)
├── .gitignore
├── requirements.txt
└── README.md
```

**Bảng tổng hợp liên kết Commit và File mã nguồn minh chứng Tuần 1 trên GitHub:**

| STT | Hạng mục / Chức năng kỹ thuật | Thành viên phụ trách | Minh chứng Commit cụ thể | Minh chứng File mã nguồn (blob) |
| :---: | :--- | :--- | :--- | :--- |
| 1 | Đóng gói Lambda Container Image (`WeasyPrint` + AL2023) | Bùi Quang Hòa (`24110213`) | [commits/main/infra/Dockerfile](https://github.com/HoaBQ/serverless-pdf-service/commits/main/infra/Dockerfile) | [infra/Dockerfile](https://github.com/HoaBQ/serverless-pdf-service/blob/main/infra/Dockerfile) |
| 2 | Script khởi tạo hạ tầng S3 & ECR Tuần 1 | Bùi Quang Hòa (`24110213`) | [commits/main/infra/week1_setup.sh](https://github.com/HoaBQ/serverless-pdf-service/commits/main/infra/week1_setup.sh) | [infra/week1_setup.sh](https://github.com/HoaBQ/serverless-pdf-service/blob/main/infra/week1_setup.sh) |
| 3 | Template IaC AWS SAM / CloudFormation | Bùi Quang Hòa (`24110213`) | [commits/main/infra/template.yaml](https://github.com/HoaBQ/serverless-pdf-service/commits/main/infra/template.yaml) | [infra/template.yaml](https://github.com/HoaBQ/serverless-pdf-service/blob/main/infra/template.yaml) |
| 4 | Thiết kế Kiến trúc Serverless & Sơ đồ hệ thống | Bùi Quang Hòa (`24110213`) | [commits/main/docs/architecture](https://github.com/HoaBQ/serverless-pdf-service/commits/main/docs/architecture) | [THIET_KE_KIEN_TRUC_HE_THONG.md](https://github.com/HoaBQ/serverless-pdf-service/blob/main/docs/architecture/THIET_KE_KIEN_TRUC_HE_THONG.md) |
| 5 | Quy chuẩn Tagging & Ràng buộc AWS Learner Lab | Bùi Quang Hòa (`24110213`) | [commits/main/docs/standards/QUY_CHUAN_TAGGING.md](https://github.com/HoaBQ/serverless-pdf-service/commits/main/docs/standards/QUY_CHUAN_TAGGING.md) | [QUY_CHUAN_TAGGING.md](https://github.com/HoaBQ/serverless-pdf-service/blob/main/docs/standards/QUY_CHUAN_TAGGING.md) |
| 6 | Bộ 3 mẫu HTML (`invoice`, `certificate`, `report`) & Font VN | Võ Thành Phát (`24110300`) | [commits/main/src/templates](https://github.com/HoaBQ/serverless-pdf-service/commits/main/src/templates) | [src/templates/](https://github.com/HoaBQ/serverless-pdf-service/tree/main/src/templates), [fonts/](https://github.com/HoaBQ/serverless-pdf-service/tree/main/fonts) |
| 7 | Bộ JSON payload mẫu & kiểm thử render cục bộ | Võ Thành Phát (`24110300`) | [commits/main/tests](https://github.com/HoaBQ/serverless-pdf-service/commits/main/tests) | [tests/](https://github.com/HoaBQ/serverless-pdf-service/tree/main/tests) |
| 8 | Nhật ký công việc & Minh chứng AWS Console Tuần 1 | Cả nhóm (`24110213`, `24110300`) | [commits/main/docs/evidence/week1](https://github.com/HoaBQ/serverless-pdf-service/commits/main/docs/evidence/week1) | [NHAT_KY_CONG_VIEC_TUAN_1.md](https://github.com/HoaBQ/serverless-pdf-service/blob/main/docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_1.md), [docs/evidence/week1/](https://github.com/HoaBQ/serverless-pdf-service/tree/main/docs/evidence/week1) |

---

## 3. THIẾT KẾ KIẾN TRÚC HỆ THỐNG SERVERLESS

### 3.1. Thành phần dịch vụ AWS cốt lõi
Hệ thống vận hành theo mô hình kiến trúc hướng sự kiện (**Event-driven Serverless Architecture**) trên AWS, chỉ tính phí theo số lượt thực thi thực tế (*Pay-as-you-go*).

| Thành phần / Dịch vụ AWS | Tên tài nguyên | Vai trò và Chức năng kỹ thuật |
| :--- | :--- | :--- |
| **Amazon API Gateway** | `PDFGenService-API` | HTTP API tiếp nhận request HTTPS `POST /generate-pdf`, cấu hình Throttling (`Rate=5 req/s`, `Burst=10`) đồng bộ với giới hạn đồng thời của Lambda. |
| **AWS Lambda (Container Image)** | `PDFGenService-Generator` | Thực thi trên nền Python 3.12 (AL2023) dùng `LabRole`, `ReservedConcurrentExecutions = 5` (≤ 10). Render HTML + JSON → PDF qua WeasyPrint, đo thời gian và kích thước file. |
| **Amazon ECR** | `pdf-gen-lambda` | Kho lưu trữ Docker Container Image riêng tư (tới 10 GB), bật `scanOnPush=true` và Lifecycle Policy giữ 5 bản build gần nhất. |
| **Amazon S3** | `pdf-gen-output-24110213` | Bucket private (*Block all public access*), lưu PDF đầu ra theo tiền tố `pdfs/{template}/`, Lifecycle xóa sau 3 ngày và cấp quyền tải tạm thời qua Presigned URL (TTL 600s). |
| **Amazon CloudWatch** | `/aws/lambda/PDFGenService-Generator` | Thu thập structured logs (JSON) về Cold/Warm Start, `render_time_ms`, `file_size_bytes`, `sha256`, lỗi và số lần throttle (Retention 7 ngày). |

### 3.2. Sơ đồ kiến trúc tổng thể và luồng xử lý dữ liệu

![Hình 1: Sơ đồ kiến trúc Serverless của dịch vụ tạo tệp PDF tự động](../../architecture/architecture_diagram_week1.png)  
> **Hình 1:** Sơ đồ kiến trúc Serverless của dịch vụ tạo tệp PDF tự động trên AWS Learner Lab (`us-east-1`).

**Luồng xử lý dữ liệu (Data Flow) gồm 7 bước:**
1. Client (Postman / Web / cURL) gửi yêu cầu `POST /generate-pdf` kèm JSON gồm `template` và `data` tới Amazon API Gateway.
2. API Gateway kiểm tra ngưỡng throttling (`Rate=5`, `Burst=10`) và kích hoạt AWS Lambda (`PDFGenService-Generator`).
3. Lambda kiểm tra tính hợp lệ của JSON, chọn template tương ứng trong `src/templates/` và render HTML bằng Jinja2 (`autoescape=True`).
4. WeasyPrint chuyển đổi HTML sang PDF sử dụng bộ font tiếng Việt tích hợp sẵn trong container; hàm đo `render_time_ms` và `file_size_bytes`.
5. Lambda đẩy tệp PDF lên Amazon S3 theo đường dẫn `pdfs/{template}/{timestamp}_{uuid}.pdf` kèm metadata `sha256` và tạo **Presigned URL** có hiệu lực 600 giây.
6. Lambda ghi structured log vào CloudWatch Logs và trả JSON kết quả về Client qua API Gateway.
7. Client dùng Presigned URL tải trực tiếp tệp PDF hoàn chỉnh từ Amazon S3.

### 3.3. So sánh và lựa chọn PDF Engine: WeasyPrint vs Headless Chromium

| Tiêu chí | WeasyPrint (Python + Pango/Cairo) | Headless Chromium (Playwright / Puppeteer) |
| :--- | :--- | :--- |
| **Kích thước Container Image** | Nhẹ (~300 – 450 MB) | Nặng (~700 MB – 1.2 GB) |
| **RAM tối thiểu khuyến nghị** | 512 MB – 1024 MB | 1024 MB – 2048 MB |
| **Độ trễ Cold Start** | Nhanh (~1 – 2.5 giây) | Chậm hơn (~3 – 6 giây) |
| **Hỗ trợ CSS in ấn (`@page`)** | Rất tốt (khổ A4 dọc/ngang, lề, ngắt trang, số trang) | Tốt; mạnh hơn ở JS động/Flexbox phức tạp |
| **Xử lý Font tiếng Việt** | Trực tiếp qua `/usr/share/fonts` + `fc-cache -fv` | Cần cài thêm gói font hệ thống và cấu hình Chromium |
| **Phù hợp AWS Learner Lab** | **Tối ưu về chi phí, tốc độ build/push và RAM** | Tốn nhiều RAM và thời gian cold start hơn |

> **Quyết định kỹ thuật Tuần 1:** Chọn **WeasyPrint + Python 3.12 + Jinja2** làm engine chính cho Phase 1 nhằm tối ưu kích thước image trên ECR, rút ngắn thời gian cold start và giữ chi phí thấp trong AWS Learner Lab.

### 3.4. Giải trình VPC và thiết kế bảo mật ứng dụng
- **Giải trình không dùng Custom VPC (Week 1):** Lambda chạy thuần Serverless không gắn vào Custom VPC vì chỉ giao tiếp với Amazon S3 và CloudWatch qua endpoint HTTPS có xác thực `LabRole`. Thiết kế này loại bỏ hoàn toàn chi phí NAT Gateway (~$32–35/tháng) và rút ngắn thời gian Cold Start trong giới hạn AWS Learner Lab.
- **Bảo mật dữ liệu và template:**
  - Bật `Jinja2 autoescape=True` để ngăn chèn mã HTML/XSS từ dữ liệu JSON đầu vào.
  - Cấu hình `url_fetcher` an toàn trong WeasyPrint để chặn tải URL ngoài hoặc tệp nội bộ, phòng chống **SSRF / Local File Inclusion**.
  - Ghi cache Fontconfig về `/tmp` (`ENV XDG_CACHE_HOME=/tmp`) do hệ thống tệp Lambda ở chế độ read-only ngoài `/tmp`.

---

## 4. THIẾT KẾ LƯU TRỮ, ĐẶC TẢ API VÀ QUY CHUẨN TAGGING

### 4.1. Quy chuẩn lưu trữ trên Amazon S3 và Amazon ECR
- **Amazon S3 Bucket:** `pdf-gen-output-24110213` tại Region `us-east-1`, bật **Block all public access**, truy cập gián tiếp qua Presigned URL (TTL 600 giây).
  - Cấu trúc tiền tố phân vùng: `pdfs/invoice/`, `pdfs/certificate/`, `pdfs/report/`.
  - Lifecycle Rule (`ExpireGeneratedPDFsAfter3Days`): tự động xóa đối tượng dưới `pdfs/` sau **3 ngày** để tránh phình dung lượng lưu trữ.
- **Amazon ECR Repository:** `pdf-gen-lambda` tại Region `us-east-1`, bật `scanOnPush=true` và Lifecycle Policy tự động giữ tối đa **5 bản build gần nhất**.

### 4.2. Đặc tả API Contract (`POST /generate-pdf`)
- **Request Payload:** JSON gồm `template` (`invoice` | `certificate` | `report`) và đối tượng `data` chứa dữ liệu chi tiết.
- **Mã trạng thái HTTP chuẩn:**
  - `200 OK`: Tạo PDF thành công, trả về `presigned_url`, `s3_key`, `expires_in_seconds` và đối tượng `metrics` (`render_time_ms`, `upload_time_ms`, `total_time_ms`, `file_size_bytes`, `sha256`, `cold_start`).
  - `400 Bad Request`: JSON sai cú pháp, thiếu trường bắt buộc hoặc vượt kích thước cho phép.
  - `404 Not Found`: Giá trị `template` không nằm trong tập hợp cho phép (`invoice`, `certificate`, `report`).
  - `429 Too Many Requests`: Vượt ngưỡng giới hạn throttling / Concurrency ≤ 10.
  - `500 Internal Server Error`: Lỗi nội bộ khi render PDF hoặc ghi S3 (chi tiết lưu trên CloudWatch Logs).

### 4.3. Quy chuẩn Tagging và đặt tên tài nguyên
Mọi tài nguyên AWS khởi tạo trong đồ án đều gắn tối thiểu 3 Tag bắt buộc:

| Tag Key | Giá trị chuẩn (Tag Value) | Mục đích |
| :--- | :--- | :--- |
| `Project` | `PDFGenService` | Định danh dự án, tách biệt với bài lab khác |
| `Owner` | `24110213_24110300` | MSSV của 2 thành viên (Bùi Quang Hòa & Võ Thành Phát) |
| `Environment` | `Development` | Phân loại môi trường phát triển & thử nghiệm |

---

## 5. CHI TIẾT HIỆN THỰC HẠ TẦNG TUẦN 1 (DOCKER, SCRIPT & IaC)

### 5.1. Đóng gói Container Image (`infra/Dockerfile`)
```dockerfile
FROM public.ecr.aws/lambda/python:3.12

RUN dnf install -y \
    pango cairo gdk-pixbuf2 fontconfig harfbuzz libffi glib2 \
    && dnf clean all && rm -rf /var/cache/dnf

ENV XDG_CACHE_HOME=/tmp \
    FONTCONFIG_PATH=/etc/fonts

COPY fonts/ /usr/share/fonts/custom/
RUN fc-cache -fv

COPY requirements.txt ${LAMBDA_TASK_ROOT}/
RUN pip install --no-cache-dir -r ${LAMBDA_TASK_ROOT}/requirements.txt

COPY src/ ${LAMBDA_TASK_ROOT}/src/
CMD ["src.handler.lambda_handler"]
```

### 5.2. Script khởi tạo hạ tầng AWS Tuần 1 (`infra/week1_setup.sh`)
Script tự động hóa kiểm tra danh tính (`sts get-caller-identity`), xác nhận `LabRole` có sẵn (`iam get-role --role-name LabRole`), khởi tạo S3 bucket `pdf-gen-output-24110213` (Block Public Access, Tagging, Lifecycle 3 ngày, 3 prefixes `pdfs/{invoice,certificate,report}/`) và ECR repository `pdf-gen-lambda` (`scanOnPush=true`, Lifecycle 5 images, Tagging):
```bash
LAB_ROLE_ARN=$(aws iam get-role --role-name LabRole --query "Role.Arn" --output text)
aws s3api put-public-access-block --bucket "$BUCKET_NAME" \
  --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
aws ecr create-repository --repository-name "$ECR_REPO" --region "$REGION" \
  --image-scanning-configuration scanOnPush=true \
  --tags Key=Project,Value="${TAG_PROJECT}" Key=Owner,Value="${TAG_OWNER}" Key=Environment,Value="${TAG_ENV}"
```

### 5.3. Hạ tầng dưới dạng mã AWS SAM (`infra/template.yaml`)
Template định nghĩa đầy đủ S3 Bucket, CloudWatch LogGroup (7 ngày), HTTP API (`ThrottlingRateLimit: 5`, `ThrottlingBurstLimit: 10`) và Lambda Container Function sử dụng `LabRole` với `ReservedConcurrentExecutions: 5` (≤ 10):
```yaml
  PdfGeneratorFunction:
    Type: AWS::Serverless::Function
    DependsOn: PdfGeneratorLogGroup
    Properties:
      FunctionName: PDFGenService-Generator
      PackageType: Image
      ImageUri: !Ref ImageUri
      Role: !Sub arn:aws:iam::${AWS::AccountId}:role/LabRole
      MemorySize: !Ref LambdaMemoryMB
      Timeout: 30
      ReservedConcurrentExecutions: !Ref ReservedConcurrencyLimit
```

---

## 6. BỘ MẪU TÀI LIỆU HTML, FONT TIẾNG VIỆT & KẾT QUẢ KIỂM THỬ CỤC BỘ (PHẦN SV2)

*(Hạng mục do thành viên **Võ Thành Phát — MSSV `24110300`** thực hiện trong Tuần 1; Trưởng nhóm chỉ tổng hợp đặc tả giao diện và tiêu chuẩn đầu ra).*

### 6.1. Ba mẫu tài liệu HTML/CSS (`src/templates/`)

| Tên `template` | File | Khổ giấy (`@page`) | Nội dung chính |
| :--- | :--- | :--- | :--- |
| `invoice` | `invoice.html` | A4 Portrait | Hóa đơn GTGT: thông tin bên bán/mua, bảng hàng hóa nhiều dòng, thuế VAT, tổng tiền (định dạng `1.500.000` bằng bộ lọc `format_vnd`). |
| `certificate` | `certificate.html` | A4 Landscape | Chứng chỉ hoàn thành khóa học: logo, khung viền, họ tên học viên, tên khóa học, ngày cấp, hai khối chữ ký, huy hiệu xác thực. |
| `report` | `report.html` | A4 Portrait | Phiếu xác nhận / báo cáo học tập: thông tin sinh viên, bảng điểm các học phần và nhận xét. |

Cả 3 mẫu dùng chung một cách tổ chức: khai báo `@font-face` trỏ tới `font_base_uri`, đặt khổ giấy bằng `@page`, và chỉ lấy dữ liệu từ biến `data` do Jinja2 truyền vào. Riêng `certificate` cho phép truyền logo riêng qua trường tùy chọn `data.logo_uri` (chuỗi `data:image/png;base64,...`); nếu không có trường này, mẫu dùng logo mặc định `src/templates/assets/logo_hcmute.png`.

### 6.2. Font tiếng Việt (`fonts/`)

- **Font sử dụng:** **Be Vietnam Pro**, giấy phép **SIL Open Font License 1.1** (kèm tệp `LICENSE-BeVietnamPro-OFL.txt`), gồm 4 kiểu: Regular, Bold, Italic, BoldItalic (`.ttf`).
- **Cách nhúng:** khi chạy cục bộ, template đọc font từ thư mục `fonts/` của dự án; trong container, `infra/Dockerfile` sao chép `fonts/` vào `/usr/share/fonts/custom/` và chạy `fc-cache -fv`. Hàm `_resolve_font_dir()` trong renderer tự chọn đúng thư mục ở mỗi môi trường.
- **Phủ ký tự:** đã kiểm tra đủ các nguyên âm có dấu tiếng Việt (Ă, Â, Đ, Ê, Ô, Ơ, Ư và các tổ hợp dấu), dấu gạch ngang `—`, `–` và ký hiệu `₫`.
- **Chỉ dùng font của dự án:** chữ trong huy hiệu SVG của chứng chỉ cũng khai báo `Be Vietnam Pro`. Nhờ vậy PDF chỉ nhúng 4 kiểu font của dự án, không phụ thuộc font hệ thống (container Lambda không có sẵn các font như Verdana của Windows).

### 6.3. Dữ liệu JSON mẫu (`tests/`)

Ba tệp `sample_invoice.json`, `sample_certificate.json`, `sample_report.json` có cùng cấu trúc `{ "template": "...", "data": { ... } }`, khớp với API Contract `POST /generate-pdf` ở mục 4.2. Dữ liệu cố ý chứa nhiều tổ hợp dấu tiếng Việt phức tạp (`Nguyễn Thị Ánh Tuyết`, `Đắk Lắk`, `Võ Thành Phát`, `Điện toán Đám mây`, `Hệ quản trị Cơ sở dữ liệu Phân tán`) để kiểm tra hiển thị font.

| Template | Các trường dữ liệu chính trong `data` |
| :--- | :--- |
| `invoice` | `invoice_number`, `issue_date`, `due_date`, thông tin `seller_*` / `customer_*`, `payment_method`, `currency`, `tax_rate`, `items[]` (`name`, `unit`, `qty`, `unit_price`), `notes` |
| `certificate` | `certificate_id`, `logo_uri` (tùy chọn), `organization_name`, `title`, `recipient_name`, `recipient_id`, `class_name`, `course_name`, `project_name`, `completion_date`, `grade`, `instructor_*`, `coordinator_*`, `verification_note` |
| `report` | `report_id`, `institution_name`, `faculty`, `report_title`, `academic_term`, `issue_date`, `student_name`, `student_id`, `class_name`, `subjects[]`, `remarks`, `advisor_name` |

### 6.4. Module render và cách kiểm thử cục bộ

Hàm `render_pdf(template_name, data)` trong `src/renderer/pdf_renderer.py` thực hiện các bước sau:

1. Kiểm tra `template_name` thuộc tập cho phép (`invoice`, `certificate`, `report`); nếu không, báo lỗi `TemplateNotFoundError` (tương ứng mã `404` ở API).
2. Render HTML bằng Jinja2 với `autoescape` bật, chống chèn mã HTML/XSS từ dữ liệu JSON.
3. Chuyển HTML sang PDF bằng WeasyPrint với `url_fetcher` giới hạn: chỉ cho phép URI `data:` và tệp nằm trong `fonts/` hoặc `assets/`; mọi URL ngoài hoặc tệp ngoài hai thư mục này bị chặn (phòng SSRF / Local File Inclusion).
4. Trả về `pdf_bytes`, `render_time_ms` (đo bằng `time.perf_counter()` cho cả hai bước render HTML và ghi PDF), `file_size_bytes` và `sha256`.

Script `tests/test_local_render.py` đọc lần lượt 3 tệp JSON mẫu, gọi `render_pdf`, kiểm tra kết quả bắt đầu bằng `%PDF-`, ghi tệp vào `tests/output/` và in một dòng kết quả cho mỗi template. Lệnh chạy: `py tests/test_local_render.py`. Trên Windows, script tự phát hiện thư viện MSYS2 UCRT64 cung cấp DLL Pango/Cairo cho WeasyPrint (dò ổ `C:` hoặc `D:`) và ép đầu ra console sang UTF-8 để in tiếng Việt không lỗi ký tự.

### 6.5. Kết quả kiểm thử cục bộ (ngày 10/12/2026)

Môi trường: máy Windows cá nhân của sinh viên, WeasyPrint chạy trực tiếp (không qua Lambda), bộ font Be Vietnam Pro. Mỗi template chạy một lần bằng script ở mục 6.4.

| Template | Khổ giấy | Số trang | Thời gian render (ms) | Dung lượng | SHA-256 (16 ký tự đầu) |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `invoice` | A4 Portrait | 1 | 504.03 | 22.094 byte (21,6 KB) | `9fdc193394399c0e` |
| `certificate` | A4 Landscape | 1 | 561.97 | 78.504 byte (76,7 KB) | `73731585077ce283` |
| `report` | A4 Portrait | 1 | 489.30 | 23.459 byte (23,2 KB) | `3021472df6555d76` |
| **Trung bình** | — | — | **518.43** | **≈ 41.352 byte (40,4 KB)** | — |

**Nhận xét:**
- Cả 3 template đều render dưới 600 ms và dưới 80 KB (lần chạy đầu trong tiến trình Python, bao gồm khởi tạo WeasyPrint và nạp font lần đầu). Chứng chỉ có dung lượng lớn hơn hai mẫu còn lại vì có thêm logo và huy hiệu đồ họa.
- Cả 3 tệp đều ra đúng 1 trang A4 (invoice và report dọc, certificate ngang), không tràn trang.
- Dấu tiếng Việt hiển thị đầy đủ và không lỗi ký tự trên cả 3 tệp; mỗi tệp chỉ nhúng các kiểu font Be Vietnam Pro (hóa đơn và báo cáo nhúng 3 kiểu, chứng chỉ nhúng 4 kiểu).
- Tính toàn vẹn: mỗi tệp có giá trị `sha256` riêng, làm cơ sở cho hướng ký số / xác thực ở Phase 2 (mục 1.3).

**Phạm vi của số liệu:** đây là mốc cục bộ, chỉ đo một lần chạy trên máy cá nhân, chưa bao gồm cold start, upload S3 hay độ trễ mạng. Số liệu trên Lambda với các mức RAM 512/1024/1536/2048 MB sẽ được đo ở Tuần 2 và Tuần 4 để đối chiếu.

### 6.6. Lưu ý kỹ thuật và hướng tiếp theo

- **Phiên bản WeasyPrint:** `requirements.txt` dùng `weasyprint==70.0`. Bản `62.3` ban đầu làm bố cục chứng chỉ bị vỡ (chữ dồn thành một cột hẹp) khi thử nghiệm, nên nhóm nâng lên 70.0. Dockerfile cài theo `requirements.txt`, vì vậy bản trong container sẽ khớp với bản đã kiểm thử; cần chạy lại test trong container ở Tuần 2 để xác nhận.
- **Điểm vào Lambda:** `infra/Dockerfile` đã khai báo `CMD ["src.handler.lambda_handler"]`; file `src/handler.py` sẽ được hoàn thiện ở Tuần 2 (mục 9).
- **Định hướng mở rộng cho chứng chỉ:** cho phép tổ chức tự cung cấp logo (đã hỗ trợ qua `logo_uri`), cùng với ảnh chữ ký và dấu mộc riêng; ảnh lớn sẽ được lưu trên S3 private thay vì gửi trực tiếp trong JSON. Chữ ký số mật mã thuộc Phase 2 (mục 1.3).

---

## 7. BẢNG PHÂN CÔNG CÔNG VIỆC VÀ TỔNG HỢP GIỜ LÀM VIỆC (WORKLOG TUẦN 1)

### 7.1. Tổng hợp giờ làm việc Tuần 1 (Yêu cầu ≥ 8.0 giờ/sinh viên/tuần)

| Sinh viên | MSSV | Quy định | Thực tế Tuần 1 | Đánh giá |
| :--- | :---: | :---: | :---: | :---: |
| **Bùi Quang Hòa** (Trưởng nhóm) | `24110213` | ≥ 8.0 giờ | **8.5 giờ** | Đạt |
| **Võ Thành Phát** | `24110300` | ≥ 8.0 giờ | **8.5 giờ** | Đạt |
| **Tổng cả nhóm** | — | ≥ 16.0 giờ | **17.0 giờ** | **Hoàn thành** |

### 7.2. Chi tiết công việc từng thành viên (`04/12/2026` – `10/12/2026`)

**A. Bùi Quang Hòa (`24110213`) — Tổng: 8.5 giờ**

| Buổi | Khung giờ | Số giờ | Công việc thực hiện | Sản phẩm / Đầu ra |
| :---: | :---: | :---: | :--- | :--- |
| Buổi 1 (Thứ 6, 04/12/2026) | 19:30 – 21:30 | 2.0h | Nghiên cứu AWS Lambda Container Image, Amazon ECR, S3 Presigned URL; so sánh WeasyPrint vs Headless Chromium. | Bảng so sánh công nghệ & quyết định chọn WeasyPrint |
| Buổi 2 (Chủ nhật, 06/12/2026) | 14:00 – 16:30 | 2.5h | Thiết kế kiến trúc Serverless tổng thể, vẽ sơ đồ kiến trúc, luồng dữ liệu và giới hạn Concurrency ≤ 10. | `docs/architecture/THIET_KE_KIEN_TRUC_HE_THONG.md` & sơ đồ kiến trúc |
| Buổi 3 (Thứ 3, 08/12/2026) | 19:30 – 21:30 | 2.0h | Kiểm tra `LabRole` trên AWS Learner Lab (`us-east-1`), khởi tạo S3 Bucket private & ECR Repository kèm Tag chuẩn; chụp minh chứng. | S3 Bucket, ECR Repo, ảnh trong `docs/evidence/week1/` |
| Buổi 4 (Thứ 4, 09/12/2026) | 5:00 – 7:00 | 2.0h | Khởi tạo Git repository, cấu hình `.gitignore`, soạn `README.md`, `infra/` và `docs/standards/QUY_CHUAN_TAGGING.md`, commit mốc Tuần 1. | Git Repository, IaC & tài liệu quy chuẩn |

**B. Võ Thành Phát (`24110300`) — Tổng: 8.5 giờ**

| Buổi | Khung giờ | Số giờ | Công việc thực hiện | Sản phẩm / Đầu ra |
| :---: | :---: | :---: | :--- | :--- |
| Buổi 1 (Thứ 7, 05/12/2026) | 14:00 – 16:00 | 2.0h | Thiết kế API Contract `POST /generate-pdf` và 3 bộ JSON payload mẫu (`invoice`, `certificate`, `report`). | Đặc tả API & 3 cấu trúc JSON mẫu |
| Buổi 2 (Thứ 2, 07/12/2026) | 19:00 – 20:00 | 1.0h | Chuẩn bị bộ font tiếng Việt (`Be Vietnam Pro`) và thiết kế khung 3 mẫu HTML/CSS chuẩn khổ in A4. | Thư mục `fonts/` và khung 3 mẫu `src/templates/` |
| Buổi 3 (Thứ 4, 09/12/2026) | 19:30 – 21:00 | 1.5h | Kiểm thử render PDF tiếng Việt cục bộ với dữ liệu có dấu phức tạp, rà soát bố cục và ngắt trang. | Ghi nhận kết quả test font & bố cục cục bộ |
| Buổi 4 (Thứ 5, 10/12/2026) | 06:00 – 10:00 | 4.0h | Rà soát bộ ảnh minh chứng Tuần 1, tổng hợp Worklog, kiểm tra Billing và tắt phiên Lab. | Worklog Tuần 1 & Báo cáo tiến độ Tuần 1 |

---

## 8. HÌNH ẢNH MINH CHỨNG CẤU HÌNH TRÊN AWS CONSOLE

*(Dưới đây là các ảnh chụp màn hình thực tế trên AWS Management Console của nhóm trong môi trường AWS Learner Lab tại Region `us-east-1`, thể hiện rõ Account ID `9554-3910-5676`, Region, thời gian hệ thống và các tài nguyên đã khởi tạo thành công).*

1. **Hình 2 — IAM `LabRole` (`docs/evidence/week1/labrole_console.png`):**  
   ![Hình 2: IAM Console xác nhận LabRole](../../evidence/week1/labrole_console.png)
2. **Hình 3 — Amazon S3 Bucket (`docs/evidence/week1/s3_console.png`):**  
   ![Hình 3: S3 Bucket pdf-gen-output-24110213](../../evidence/week1/s3_console.png)
3. **Hình 4 — Cấu trúc thư mục trong S3 Bucket (`docs/evidence/week1/s3_folders.png`):**  
   ![Hình 4: Cấu trúc thư mục pdfs/ bên trong S3 Bucket](../../evidence/week1/s3_folders.png)
4. **Hình 5 — Amazon ECR Repository (`docs/evidence/week1/ecr_console.png`):**  
   ![Hình 5: Amazon ECR Repository pdf-gen-lambda](../../evidence/week1/ecr_console.png)
5. **Hình 6 — Quản lý chi phí AWS Billing (`docs/evidence/week1/billing_cost.png`):**  
   ![Hình 6: Quản lý chi phí AWS Billing](../../evidence/week1/billing_cost.png)

---

## 9. KẾ HOẠCH TRIỂN KHAI TUẦN 2 (`11/12/2026` – `17/12/2026`)

Dựa trên nền tảng Tuần 1 đã thiết lập, kế hoạch triển khai Tuần 2 của nhóm bao gồm:
- Hoàn thiện mã nguồn hàm AWS Lambda (`src/handler.py`, `src/renderer/`, `src/storage/`) nhận JSON + tên template, render PDF qua WeasyPrint + Jinja2, upload S3 và trả Presigned URL kèm `render_time_ms`, `file_size_bytes` và `sha256`.
- Build Docker Container Image từ `infra/Dockerfile` (nhúng bộ font tiếng Việt từ `fonts/`), kiểm thử cục bộ bằng AWS Lambda Runtime Interface Emulator (RIE) trên port `9000`.
- Đăng nhập Amazon ECR trên `us-east-1`, tag và push image lên repository `pdf-gen-lambda`.
- Triển khai hàm `PDFGenService-Generator` trên AWS Lambda Console (hoặc `sam deploy` từ `infra/template.yaml`) sử dụng `LabRole` và thiết lập `ReservedConcurrentExecutions = 5` (`≤ 10`).
- Kiểm thử từng thành phần trên AWS Learner Lab với 3 payload mẫu (`invoice`, `certificate`, `report`), xác nhận hiển thị đúng dấu tiếng Việt và lưu bằng chứng thực thi Tuần 2.
