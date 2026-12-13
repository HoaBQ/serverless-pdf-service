# Dịch Vụ Tạo File PDF Tự Động (A PDF Generation Service with Lambda Container Images)

Dự án môn học **Điện toán đám mây (Cloud Computing)** - Đợt 2 - HK1 (2026 - 2027)  
**Nhóm đề tài:** Serverless  
**Giảng viên hướng dẫn (GVHD):** Huỳnh Xuân Phụng  
**Môi trường triển khai:** AWS Learner Lab (`us-east-1` hoặc `us-west-2`)  
**GitHub Repository:** https://github.com/HoaBQ/serverless-pdf-service  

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
├── infra/                    # Dockerfile, week1_setup.sh, template.yaml (SAM dùng LabRole)
├── tests/                    # Payload JSON mẫu, unit/local handler tests & script kiểm thử (Windows: cần MSYS2 UCRT64 + pango)
├── docs/
│   ├── architecture/         # THIET_KE_KIEN_TRUC_HE_THONG.md & architecture_diagram_week1.png
│   ├── standards/            # QUY_CHUAN_TAGGING.md (đặt tên, Tagging, giới hạn Learner Lab)
│   ├── plans/                # KE_HOACH_CHI_TIET_TUAN_1.md, KE_HOACH_CHI_TIET_TUAN_2.md
│   ├── research/             # Ghi chú nghiên cứu & quyết định kỹ thuật theo tuần
│   ├── worklogs/             # NHAT_KY_CONG_VIEC_TUAN_1.md, NHAT_KY_CONG_VIEC_TUAN_2.md
│   ├── reports/
│   │   └── week1/            # Bao_Cao_Tuan_1_PDF_Generation_Service.{md,docx,pdf}
│   └── evidence/             # Ảnh chụp minh chứng theo tuần (week1/, week2/)
├── .gitignore
├── requirements.txt
└── README.md
```

---

## 🚀 5. Quy chuẩn Tagging & Ràng buộc AWS Learner Lab
- **Tags bắt buộc:**
  - `Project`: `PDFGenService`
  - `Owner`: `24110213_24110300`
  - `Environment`: `Development`
- **Region:** Chỉ dùng `us-east-1` hoặc `us-west-2`.
- **IAM:** Chỉ sử dụng `LabRole` có sẵn (tuyệt đối không tạo IAM User/Role mới).
- **Concurrency:** Lambda Reserved Concurrency **≤ 10**.

---

## 🔭 6. Định hướng mở rộng (Path to a Large-Scale Special Topic)
Đồ án môn học 4 tuần hoàn thiện **Phase 1** (bản chạy thực tế trên AWS Learner Lab). Cấu trúc mã nguồn và IaC được tách module để sẵn sàng mở rộng lên đề tài lớn **An authenticated electronic document issuance system**:
- **Phase 2:** Ký số PDF (Digital PDF signatures) và gắn mã QR xác thực (QR verification code).
- **Phase 3:** Hàng đợi tạo chứng chỉ hàng loạt (Batch generation queue cho toàn bộ khóa học).
- **Hướng nghiên cứu:** Chống giả mạo tài liệu điện tử bằng cơ chế băm mật mã / sổ cái (hash/ledger).
