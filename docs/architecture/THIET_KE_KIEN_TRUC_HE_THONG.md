# THIẾT KẾ KIẾN TRÚC HỆ THỐNG (SYSTEM ARCHITECTURE DESIGN)
### ĐỀ TÀI: A PDF GENERATION SERVICE (INVOICES, CERTIFICATES) WITH LAMBDA CONTAINER IMAGES
* **Học phần:** Điện toán đám mây (Cloud Computing) - Đợt 2 - HK1 (2026 - 2027)
* **Nhóm đề tài:** Serverless
* **Môi trường triển khai:** AWS Learner Lab (`us-east-1` / `us-west-2`, IAM: `LabRole`)

---

## 1. SƠ ĐỒ KIẾN TRÚC TỔNG THỂ (ARCHITECTURE DIAGRAM)

```mermaid
flowchart LR
    Client["Client (Postman / Web / cURL)"] -->|"HTTPS POST /generate-pdf (JSON + template)"| APIGW["Amazon API Gateway (HTTP API: Rate=5, Burst=10)"]
    APIGW -->|"Invoke"| Lambda["AWS Lambda (Container Image, LabRole, Concurrency = 5 <= 10)"]
    ECR["Amazon ECR (pdf-gen-lambda: WeasyPrint + VN Fonts)"] -.->|"Pull Container Image"| Lambda
    Lambda -->|"1. PutObject (PDF)"| S3["Amazon S3 (Private Bucket, Block Public Access)"]
    Lambda -->|"2. Generate Presigned URL"| S3
    Lambda -->|"3. Structured Logs & Metrics"| CW["Amazon CloudWatch (Logs + Dashboard + Alarm)"]
    Lambda -->|"4. JSON Response (Presigned URL, time, size)"| APIGW
    APIGW -->|"200 OK"| Client
    Client -->|"HTTPS GET (Presigned URL, TTL 5-15m)"| S3
```

### Giải thích các thành phần chính
- **Amazon API Gateway (HTTP API):** Cổng tiếp nhận yêu cầu HTTPS, áp dụng throttling (`ThrottlingRateLimit: 5 req/s`, `ThrottlingBurstLimit: 10`) để đồng bộ với giới hạn Concurrency của Lambda.
- **Amazon ECR (`pdf-gen-lambda`):** Lưu trữ Docker image đóng gói trên nền `public.ecr.aws/lambda/python:3.12` (Amazon Linux 2023), gồm engine **WeasyPrint**, các thư viện hệ thống (`pango`, `cairo`, `gdk-pixbuf2`, `fontconfig`, `harfbuzz`, `libffi`, `glib2`), đặt `XDG_CACHE_HOME=/tmp` và bộ font tiếng Việt (`Noto Sans` / `Be Vietnam Pro`).
- **AWS Lambda (`PDFGenService-Generator`):** Sử dụng package type **Container Image** (giới hạn 10 GB, vượt ngưỡng 250 MB của ZIP/Layer). Thực thi bằng **`LabRole`** có sẵn, chốt **Reserved Concurrency = 5** (thỏa `≤ 10` và tránh lỗi vượt giới hạn Unreserved Concurrency tối thiểu trong AWS Learner Lab).
- **Amazon S3 (`pdf-gen-output-24110213`):** Lưu trữ tệp PDF đầu ra ở chế độ **Private** (*Block all public access*). Người dùng chỉ tải file thông qua **Presigned URL** có thời hạn ngắn (600 giây). Cấu hình Lifecycle tự xóa file tạm trong `pdfs/` sau 3 ngày để tiết kiệm chi phí.
- **Amazon CloudWatch:** Ghi nhận log có cấu trúc (JSON) gồm `request_id`, `template`, `render_time_ms`, `file_size_bytes`, `sha256`, `memory_mb` (Retention 7 ngày) và theo dõi cảnh báo lỗi/throttle.
- **Giải trình VPC Foundation (Week 1):** Lambda chạy thuần Serverless không cần gắn vào Custom VPC vì chỉ giao tiếp với S3 và CloudWatch qua endpoint HTTPS có xác thực IAM (`LabRole`). Thiết kế này vừa loại bỏ chi phí NAT Gateway (~$32–35/tháng), vừa rút ngắn độ trễ Cold Start trong giới hạn AWS Learner Lab.

---

## 2. LUỒNG DỮ LIỆU (SEQUENCE / DATA FLOW)

```mermaid
sequenceDiagram
    autonumber
    participant C as Client
    participant A as API Gateway (HTTP API)
    participant L as AWS Lambda (Container)
    participant S as Amazon S3 (Private)
    participant W as CloudWatch Logs

    C->>A: POST /generate-pdf (template_name, data)
    A->>L: Forward event payload
    L->>L: Validate JSON & chọn HTML template (Jinja2 autoescape)
    L->>L: Render HTML -> PDF (WeasyPrint + VN Fonts) & đo time/size
    L->>S: PutObject pdfs/{template}/{uuid}.pdf
    S-->>L: 200 OK (ETag)
    L->>S: Generate Presigned URL (TTL = 600s)
    L->>W: Ghi structured log (template, render_time_ms, file_size_bytes)
    L-->>A: 200 OK (presigned_url, s3_key, render_time_ms, file_size_bytes)
    A-->>C: Trả JSON kết quả
    C->>S: GET Presigned URL để tải file PDF
    S-->>C: File PDF tiếng Việt hoàn chỉnh
```

---

## 3. SO SÁNH & LỰA CHỌN PDF ENGINE

| Tiêu chí | WeasyPrint (Python + Pango/Cairo) | Headless Chromium (Playwright / Puppeteer) |
| :--- | :--- | :--- |
| **Kích thước Container Image** | Nhẹ (~300 – 450 MB) | Nặng (~700 MB – 1.2 GB) |
| **RAM tối thiểu khuyến nghị** | 512 MB – 1024 MB | 1024 MB – 2048 MB |
| **Độ trễ Cold Start** | Nhanh (~1 – 2.5 giây) | Chậm hơn (~3 – 6 giây) |
| **Hỗ trợ CSS in ấn (`@page`)** | Rất tốt (lề, số trang, khổ ngang/dọc) | Tốt, nhưng mạnh hơn ở Flexbox/Grid/JS động |
| **Xử lý Font tiếng Việt** | Dễ dàng (copy `.ttf` vào `/usr/share/fonts` + `fc-cache`) | Dễ dàng nhưng cần thêm font gói hệ thống |
| **Phù hợp AWS Learner Lab** | **Tối ưu chi phí & tốc độ triển khai** | Tốn nhiều RAM và thời gian build/push hơn |

> **Quyết định kỹ thuật:** Chọn **WeasyPrint (Python 3.12 + Jinja2)** làm engine chính cho Phase 1 để tối ưu kích thước image trên ECR, rút ngắn thời gian cold start và giữ chi phí thấp trong AWS Learner Lab.

---

## 4. ĐẶC TẢ API CONTRACT (`POST /generate-pdf`)

### 4.1. Request Body (JSON)
```json
{
  "template": "invoice",
  "data": {
    "invoice_number": "HD-2026-0001",
    "issue_date": "05/12/2026",
    "customer_name": "Nguyễn Thị Ánh Tuyết",
    "customer_address": "123 Lê Lợi, Quận 1, TP. Hồ Chí Minh",
    "items": [
      { "name": "Dịch vụ lưu trữ đám mây", "qty": 1, "unit_price": 1500000 }
    ],
    "tax_rate": 0.1
  }
}
```

### 4.2. Ba mẫu HTML hỗ trợ (Tối thiểu 3 templates)
| Giá trị `template` | Khổ giấy | Nội dung chính |
| :--- | :--- | :--- |
| `invoice` | A4 Portrait | Hóa đơn bán hàng / GTGT: thông tin bên bán/mua, bảng sản phẩm, thuế VAT, tổng cộng. |
| `certificate` | A4 Landscape | Chứng chỉ hoàn thành khóa học: khung viền, tên học viên tiếng Việt, tên khóa học, ngày cấp, chữ ký. |
| `report` | A4 Portrait | Phiếu xác nhận / Bảng điểm học tập: thông tin sinh viên, bảng kết quả, nhận xét. |

### 4.3. Response Body (200 OK)
```json
{
  "status": "success",
  "template": "invoice",
  "s3_key": "pdfs/invoice/20261205_a1b2c3d4.pdf",
  "presigned_url": "https://pdf-gen-output-xxxx.s3.amazonaws.com/pdfs/invoice/...",
  "expires_in_seconds": 600,
  "metrics": {
    "render_time_ms": 412,
    "upload_time_ms": 85,
    "total_time_ms": 510,
    "file_size_bytes": 48320,
    "sha256": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
    "cold_start": false
  }
}
```

### 4.4. Mã lỗi HTTP chuẩn
| HTTP Code | Nguyên nhân |
| :---: | :--- |
| `200 OK` | Tạo PDF thành công, trả về Presigned URL và metrics. |
| `400 Bad Request` | JSON sai cú pháp, thiếu trường bắt buộc hoặc payload vượt giới hạn. |
| `404 Not Found` | Tên `template` không nằm trong danh sách cho phép (`invoice`, `certificate`, `report`). |
| `429 Too Many Requests` | Vượt ngưỡng giới hạn API Gateway Throttling / Lambda Concurrency ≤ 10. |
| `500 Internal Server Error` | Lỗi nội bộ khi render PDF hoặc ghi S3 (ghi chi tiết vào CloudWatch Logs). |

---

## 5. XỬ LÝ FONT TIẾNG VIỆT & BẢO MẬT
- **Font tiếng Việt:** Đóng gói trực tiếp bộ font mã nguồn mở `Noto Sans` / `Be Vietnam Pro` (Regular, Bold, Italic) vào `/usr/share/fonts/custom/` trong `Dockerfile` và chạy `fc-cache -fv` lúc build image để không phụ thuộc mạng ngoài khi Lambda chạy.
- **Bảo mật dữ liệu & Template:**
  - Bật `Jinja2 autoescape=True` để chống chèn mã HTML/XSS từ dữ liệu JSON đầu vào.
  - Chặn tải tài nguyên từ URL bên ngoài/file hệ thống (`url_fetcher` an toàn) trong WeasyPrint để phòng chống **SSRF / Local File Inclusion**.
  - S3 Bucket giữ chế độ Private tuyệt đối; Presigned URL hết hạn sau 10 phút.

---

## 6. KẾ HOẠCH ĐO ĐẠC HIỆU NĂNG (BENCHMARK PLAN - TUẦN 4)
Đo đạc trên AWS Lambda thật với 3 mẫu (`invoice`, `certificate`, `report`) qua 3–4 cấu hình bộ nhớ: **512 MB, 1024 MB, 1536 MB, 2048 MB**:
- **Chỉ số đo:** Cold Start Duration (ms), Warm Start Duration (ms), PDF Render Time (ms), File Size (KB), Max Memory Used (MB) từ `REPORT` log của CloudWatch.
- **Mục tiêu:** Chọn mức Lambda Memory tối ưu nhất về tỷ lệ **tốc độ / chi phí** và chứng minh cơ chế giới hạn Reserved Concurrency = 5 (`≤ 10`).

---

## 7. ĐỊNH HƯỚNG MỞ RỘNG PHASE 2–3 & HƯỚNG NGHIÊN CỨU (PATH TO A LARGE-SCALE SPECIAL TOPIC)

Mã nguồn và IaC (`infra/template.yaml`) của Phase 1 được tách module để tái sử dụng trực tiếp cho đề tài lớn **An authenticated electronic document issuance system** (tuân thủ giới hạn AWS Learner Lab):

- **Extension Hooks tích hợp sẵn từ Phase 1:**
  - `src/storage/` và `metrics` tính sẵn mã băm **`sha256`** của tệp PDF và gắn vào S3 Object Metadata (`x-amz-meta-sha256`) làm nền cho bước ký số và kiểm chứng toàn vẹn.
  - `src/handler.py` tách phần điều phối sự kiện để Phase 3 có thể nhận đồng thời payload từ **API Gateway** và **Amazon SQS Batch Queue** mà không viết lại logic render.
- **Phase 2 (Ký số & Mã QR xác thực):** Tích hợp chữ ký số PDF và gắn mã QR chứa URL/mã tra cứu vào mẫu HTML trước khi render.
- **Phase 3 (Phát hành hàng loạt theo hàng đợi):** Bổ sung Amazon SQS + Lambda worker xử lý cấp phát chứng chỉ cho toàn bộ khóa học, giữ nguyên `ReservedConcurrentExecutions <= 10`.
- **Hướng nghiên cứu (Research Direction — Chống giả mạo bằng Hash/Ledger):**
  - *Research Question:* Làm thế nào thiết kế cơ chế lưu vết mã băm (`SHA-256`) kết hợp cấu trúc sổ cái bất biến trên hạ tầng Serverless chi phí thấp để phát hiện mọi chỉnh sửa trái phép trên tài liệu PDF điện tử mà vẫn đảm bảo độ trễ xác thực thấp?
  - *Experimental Method & AWS Measurements:* Triển khai đối chứng 3 phương án trên `us-east-1` (`LabRole`), đo đạc: thời gian phát hành (ms), độ trễ xác thực (ms), thông lượng tối đa và chi phí vận hành/10.000 chứng chỉ.

| Phương án lưu bằng chứng | Cơ chế chống sửa đổi | Độ trễ xác thực | Chi phí trên AWS Learner Lab | Khả năng triển khai |
| :--- | :--- | :---: | :---: | :--- |
| **S3 Object Lock (WORM)** | Khóa đối tượng không cho ghi đè/xóa | Trung bình | Rất thấp (chỉ phí S3) | **Tốt cho lưu trữ file gốc** |
| **DynamoDB Hash Chain** | Lưu `sha256` + `prev_hash` dạng chuỗi nối | Rất nhanh (< 20 ms) | Thấp (On-Demand / Free Tier) | **Tối ưu cho Phase 2–3 trên Lab** |
| **Managed Ledger (QLDB/Blockchain)** | Sổ cái mật mã chuyên dụng | Trung bình | Cao / thường bị chặn quyền Lab | Không khả thi trong Learner Lab |
