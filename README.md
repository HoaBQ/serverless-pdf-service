# Dịch Vụ Tạo File PDF Tự Động (A PDF Generation Service with Lambda Container Images)

Dự án môn học **Điện toán đám mây (Cloud Computing)** - Đợt 2 - HK1 (2026 - 2027)  
**Nhóm đề tài:** Serverless · **Trạng thái Phase 1:** Đã hoàn thành 4 tuần và dọn sạch 100% tài nguyên AWS (`29/12/2026`)  
**Giảng viên hướng dẫn (GVHD):** TS. Huỳnh Xuân Phụng  
**Môi trường triển khai:** AWS Learner Lab (`us-east-1`, Account `453958680615`, `LabRole`)  
**GitHub Repository:** https://github.com/HoaBQ/serverless-pdf-service  
**Video demo (≤ 10 phút):** https://drive.google.com/drive/folders/1x8diwWt5KXfNpIXSqkpqS2yJBk9Bbvu-?usp=sharing  

---

## 📌 1. Giới thiệu đề tài
Hệ thống cung cấp dịch vụ tạo tệp PDF tự động (hóa đơn, chứng chỉ, phiếu xác nhận/báo cáo) từ mẫu HTML và dữ liệu JSON theo kiến trúc Serverless trên AWS. Công cụ render PDF (**WeasyPrint**) cùng bộ font tiếng Việt được đóng gói trong **Lambda Container Image** lưu trữ trên **Amazon ECR**. Khi nhận yêu cầu qua **API Gateway**, **AWS Lambda** sinh tệp PDF, lưu trữ an toàn trên **Amazon S3** (private) và trả về **Presigned URL** kèm thông số thời gian xử lý và dung lượng tệp.

## 👥 2. Thành viên nhóm
| STT | Họ và tên | MSSV | Vai trò chính |
| :---: | :--- | :---: | :--- |
| 1 | Bùi Quang Hòa | `24110213` | Trưởng nhóm: Kiến trúc Serverless, Docker/ECR, Lambda Container, IaC & Monitoring |
| 2 | Võ Thành Phát | `24110300` | Thành viên: 3+ HTML Templates & Font tiếng Việt, Logic S3 Presigned URL, Benchmark & QA |

---

## 🏗️ 3. Kiến trúc hệ thống (Serverless Container Architecture)
- **Client (Postman / Web / cURL):** Gửi request `POST /generate-pdf` chứa `template` (hoặc `template_name`) và dữ liệu `JSON`.
- **Amazon API Gateway (HTTP API):** Tiếp nhận yêu cầu, kiểm tra hợp lệ, giới hạn lưu lượng (Throttling) và chuyển tiếp tới Lambda.
- **Amazon ECR:** Lưu trữ Docker container image chứa runtime Python 3.12 (AL2023), engine tạo PDF **WeasyPrint** và bộ font tiếng Việt.
- **AWS Lambda (Container Image):**
  - Chạy với `LabRole` có sẵn, cấu hình **Memory hợp lý** và **Reserved Concurrency ≤ 10**.
  - Render HTML + JSON → PDF (hỗ trợ đầy đủ dấu tiếng Việt), đo thời gian thực thi (`render_time_ms`) và kích thước tệp (`file_size_bytes`).
- **Amazon S3:** Bucket private lưu trữ tệp PDF đầu ra và phát hành **Presigned URL** có thời hạn ngắn.
- **Amazon CloudWatch:** Thu thập structured logs, theo dõi độ trễ (Cold/Warm Start), lỗi và throttle.

---

## 📁 4. Cấu trúc thư mục dự án
```text
serverless-pdf-service/
├── src/
│   ├── handler.py            # Entry point AWS Lambda (API Gateway / RIE -> PDF -> S3)
│   ├── templates/            # 3 mẫu HTML/Jinja2 (invoice, certificate, report)
│   ├── renderer/             # Logic render HTML -> PDF (WeasyPrint + Jinja2)
│   └── storage/              # Logic upload S3 & tạo Presigned URL (boto3)
├── fonts/                    # Bộ font tiếng Việt Be Vietnam Pro (.ttf) nhúng vào container
├── infra/
│   ├── Dockerfile              # Đóng gói Lambda Python 3.12 + WeasyPrint + font Be Vietnam Pro
│   ├── template.yaml           # AWS SAM IaC (Lambda, HTTP API, LogGroup, S3 tùy chọn)
│   ├── week1_setup.sh          # Dựng nền S3 private + ECR + lifecycle + tag
│   ├── week2_rie_test.ps1      # Kiểm thử Lambda RIE cổng 9000 (6 ca)
│   ├── week2_deploy.ps1        # Build/push ECR + deploy (có fallback AWS CLI)
│   ├── week3_deploy.ps1        # Deploy một lệnh (-Clean xóa stack & dựng lại từ đầu)
│   ├── week3_smoke_test.ps1    # Smoke test E2E 5 ca qua API Gateway thật (SigV4, che URL)
│   ├── week3_audit_and_cw.ps1  # Audit 6 mục bảo mật & lấy log/metrics CloudWatch
│   ├── week3_throttle_test.ps1 # Gửi tải 60/300 request thử hành vi throttling
│   ├── week3_benchmark.ps1     # Benchmark 4 mức memory (512/1024/1536/2048 MB) x 3 lần
│   └── week4_cleanup.ps1       # Dọn sạch 100% tài nguyên (stack, S3, ECR, SAM) & lưu log xác minh
├── tests/                      # Payload JSON mẫu, unit/local handler & storage tests
├── docs/
│   ├── architecture/           # THIET_KE_KIEN_TRUC_HE_THONG.md & architecture_diagram_week1.png
│   ├── standards/              # QUY_CHUAN_TAGGING.md
│   ├── plans/                  # KE_HOACH_CHI_TIET_TUAN_1..4.md (gồm kịch bản demo ≤ 10 phút)
│   ├── research/               # Ghi chú nghiên cứu kỹ thuật theo tuần
│   ├── worklogs/               # NHAT_KY_CONG_VIEC_TUAN_1..4.md
│   ├── reports/
│   │   ├── week1/              # Bao_Cao_Tuan_1_PDF_Generation_Service.{md,docx,pdf}
│   │   ├── week2/              # Bao_Cao_Tuan_2_PDF_Generation_Service.{md,docx,pdf}
│   │   ├── week3/              # Bao_Cao_Tuan_3_PDF_Generation_Service.{md,docx,pdf}
│   │   └── week4/              # Bao_Cao_Tuan_4_Tong_Ket_PDF_Generation_Service.{md,docx,pdf}
│   └── evidence/               # Minh chứng theo tuần (week1/ .. week4/)
├── .gitignore
├── requirements.txt
└── README.md
```

---

## ✅ 5. Kết quả nổi bật & Kiểm chứng độc lập
- **Smoke test E2E (`01-e2e/`):** `5/5 pass` (`invoice`, `certificate`, `report` → HTTP `200`, 2 ca payload lỗi → HTTP `400`, SigV4 `X-Amz-Expires=600`, khớp SHA-256).
- **Benchmark Memory (`05-benchmark/`):** cả 4 mức dùng tối đa `147 MB` RAM; khuyến nghị **`1024 MB`** (`0.6675 GB-s/req` warm — rẻ nhất, nhanh gấp `2.11×` so với `512 MB`).
- **Bảo mật & Giám sát (`02-cloudwatch/`, `03-security/`):** đạt 6/6 cấu hình (`LabRole`, S3 private, SigV4 `600s`, throttle `5/10`, concurrency `5`, 7 ARN đủ tag), JSON structured log có `request_id`, retention `7` ngày. *(Hạn chế trung thực: test tải 60/300 request chưa ra HTTP `429`.)*
- **Chi phí & Dọn tài nguyên (`docs/evidence/week4/`):** Billing cuối đợt **`$0.03` MTD / `$0.03` dự báo** (`29/12/2026`); đã xóa sạch 100% tài nguyên của nhóm (`pdf-gen-service`, `pdf-gen-output-24110300`, `pdf-gen-lambda`, bucket và stack `aws-sam-cli-managed-default`).
- **Hướng dẫn tự kiểm chứng độc lập:** xem chi tiết Mục 6 trong [Báo cáo tổng kết Tuần 4](docs/reports/week4/Bao_Cao_Tuan_4_Tong_Ket_PDF_Generation_Service.pdf).

---

## 🚀 6. Quy chuẩn Tagging & Ràng buộc AWS Learner Lab
- **Tags bắt buộc:**
  - `Project`: `PDFGenService`
  - `Owner`: `24110213_24110300`
  - `Environment`: `Development`
- **Region:** Chỉ dùng `us-east-1` hoặc `us-west-2`.
- **IAM:** Chỉ sử dụng `LabRole` có sẵn (tuyệt đối không tạo IAM User/Role mới).
- **Concurrency:** Lambda Reserved Concurrency **≤ 10**.

---

## 🔭 7. Định hướng mở rộng (Path to a Large-Scale Special Topic)
Đồ án môn học 4 tuần hoàn thiện **Phase 1** (bản chạy thực tế trên AWS Learner Lab). Cấu trúc mã nguồn và IaC được tách module để sẵn sàng mở rộng lên đề tài lớn **An authenticated electronic document issuance system**:
- **Phase 2:** Ký số PDF (Digital PDF signatures) và gắn mã QR xác thực (QR verification code).
- **Phase 3:** Hàng đợi tạo chứng chỉ hàng loạt (Batch generation queue cho toàn bộ khóa học).
- **Hướng nghiên cứu:** Chống giả mạo tài liệu điện tử bằng cơ chế băm mật mã / sổ cái (hash/ledger).
