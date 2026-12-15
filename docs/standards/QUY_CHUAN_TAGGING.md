# QUY CHUẨN ĐẶT TÊN VÀ GẮN TAG TÀI NGUYÊN AWS (TAGGING STANDARD)
### ĐỀ TÀI: A PDF GENERATION SERVICE WITH LAMBDA CONTAINER IMAGES · GROUP: SERVERLESS

---

## 1. MỤC TIÊU
- Tuân thủ nghiêm ngặt quy định quản lý tài nguyên trong môi trường **AWS Learner Lab**.
- Phân biệt rõ tài nguyên của đồ án với các bài thực hành khác, phục vụ theo dõi chi phí (Cost Allocation), kiểm tra bằng chứng và dọn dẹp cuối kỳ.

---

## 2. QUY CHUẨN TAGGING BẮT BUỘC
Mọi tài nguyên khởi tạo trên AWS (Amazon S3, Amazon ECR, AWS Lambda, API Gateway, CloudWatch Log Group...) phải được gắn tối thiểu 3 Tags sau:

| Tag Key | Giá trị quy chuẩn (Tag Value) | Mô tả |
| :--- | :--- | :--- |
| **`Project`** | `PDFGenService` | Tên dự án |
| **`Owner`** | `24110213_24110300` | Mã số sinh viên của 2 thành viên (Bùi Quang Hòa & Võ Thành Phát) |
| **`Environment`** | `Development` | Môi trường phát triển và thử nghiệm |

---

## 3. QUY CHUẨN ĐẶT TÊN TÀI NGUYÊN (NAMING CONVENTION)
| Dịch vụ AWS | Quy tắc đặt tên | Giá trị áp dụng |
| :--- | :--- | :--- |
| **Amazon S3** | `pdf-gen-output-[mssv]` | `pdf-gen-output-24110213` (Private, Block all public access) |
| **Amazon ECR** | `pdf-gen-lambda` | `pdf-gen-lambda` (Image tag: `v1.0`, `latest`) |
| **AWS Lambda** | `PDFGenService-Generator` | `PDFGenService-Generator` (Package type: Container Image) |
| **API Gateway** | `PDFGenService-API` | `PDFGenService-API` (HTTP API, route `POST /generate-pdf`) |
| **CloudWatch Logs** | `/aws/lambda/PDFGenService-Generator` | Retention: 7 ngày (tiết kiệm chi phí) |

> **Cập nhật Tuần 2 (15/12/2026):** Tên bucket thực tế đang sử dụng trên AWS Learner Lab là **`pdf-gen-output-24110300`** (đổi theo MSSV của thành viên thực hiện vận hành); các tên trong bảng trên giữ nguyên để tham chiếu Tuần 1. Mọi lệnh chạy từ Tuần 2 trở đi dùng bucket `pdf-gen-output-24110300`.

---

## 4. RÀNG BUỘC BẮT BUỘC TRONG AWS LEARNER LAB
- **Region cho phép:** Chỉ dùng **`us-east-1`** hoặc **`us-west-2`**.
- **IAM Role:** Tuyệt đối **không tạo IAM User hoặc IAM Role mới**.
  - Bắt buộc sử dụng **`LabRole`** có sẵn (`arn:aws:iam::<AccountID>:role/LabRole`) khi tạo Lambda và trong toàn bộ file IaC.
- **Giới hạn Lambda:**
  - **Reserved Concurrency:** Chốt **`5`** (thỏa điều kiện `≤ 10` và tránh lỗi vượt giới hạn Unreserved Concurrency tối thiểu trong AWS Learner Lab), kết hợp API Gateway Throttling (`Rate = 5 req/s`, `Burst = 10`).
  - **Memory:** Cấu hình mức hợp lý sau khi benchmark (mặc định IaC `1024 MB` với WeasyPrint; benchmark qua các mức `512`, `1024`, `1536`, `2048 MB`).
- **Ghi chú về VPC & EC2/EBS:**
  - Hệ thống chạy thuần **Serverless** nên **không cần đặt Lambda trong VPC custom** (tránh phát sinh chi phí NAT Gateway và tăng cold start; Lambda giao tiếp an toàn với S3 qua HTTPS bằng `LabRole`).
  - Hệ thống **không dùng EC2/EBS** trong runtime. Trường hợp cần mượn tạm máy ảo EC2 để build Docker image (nếu máy cá nhân không chạy được Docker), bắt buộc tuân thủ giới hạn Learner Lab: dùng `LabInstanceProfile`, instance từ `nano` đến `large` (tối đa 9 instances / 32 vCPU), EBS ≤ 100 GB (`gp2`/`gp3`), và **terminate ngay** sau khi push image lên ECR.
- **Quản lý chi phí:**
  - S3 Lifecycle: Tự động xóa file PDF trong `pdfs/` sau 1–3 ngày.
  - ECR Lifecycle: Chỉ giữ tối đa 3–5 container image mới nhất.
