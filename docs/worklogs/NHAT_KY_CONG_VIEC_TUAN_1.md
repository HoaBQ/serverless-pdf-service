# NHẬT KÝ CÔNG VIỆC TUẦN 1 (WORKLOG - WEEK 1)
### HỌC PHẦN: ĐIỆN TOÁN ĐÁM MÂY (CLOUD COMPUTING) · ĐỢT 2 - HK1 (2026 - 2027)
* **Giảng viên hướng dẫn (GVHD):** TS. Huỳnh Xuân Phụng
* **Nhóm đề tài:** Serverless — A PDF Generation Service (invoices, certificates) with Lambda container images
* **Thời gian thực hiện Tuần 1:** Từ ngày `04/12/2026` đến ngày `10/12/2026`
* **Môi trường thực hành:** AWS Learner Lab | Region: `us-east-1` (N. Virginia)

---

## 1. THÔNG TIN THÀNH VIÊN NHÓM
1. **Sinh viên 1 (Trưởng nhóm):**
   - Họ và tên: Bùi Quang Hòa
   - Mã số sinh viên (MSSV): `24110213`
   - Vai trò: Phụ trách Thiết kế kiến trúc Serverless, Hạ tầng AWS (S3, ECR, LabRole), Docker/IaC & Giám sát
2. **Sinh viên 2:**
   - Họ và tên: Võ Thành Phát
   - Mã số sinh viên (MSSV): `24110300`
   - Vai trò: Phụ trách 3+ HTML Templates & Font tiếng Việt, JSON Schema, Kiểm thử & Benchmark

---

## 2. BẢNG TỔNG HỢP GIỜ LÀM VIỆC TUẦN 1
*(Yêu cầu môn học: Mỗi sinh viên ≥ 8 giờ/tuần)*

| Sinh viên | Tổng số giờ quy định | Tổng số giờ thực tế | Trạng thái đạt/không đạt |
| :--- | :---: | :---: | :---: |
| **Bùi Quang Hòa** (`24110213`) | ≥ 8.0 giờ | **8.5 giờ**  |
| **Võ Thành Phát** (`24110300`) | ≥ 8.0 giờ | **8.5 giờ**  |
| **Tổng cả nhóm** | ≥ 16.0 giờ | **17.0 giờ** | **HOÀN THÀNH TỐT** |

---

## 3. NHẬT KÝ CHI TIẾT TỪNG BUỔI LÀM VIỆC

### A. Sinh viên 1: Bùi Quang Hòa (`24110213`) — Tổng: 8.5 giờ
| Ngày | Khung giờ | Số giờ | Nội dung công việc chi tiết | Sản phẩm / Minh chứng |
| :---: | :---: | :---: | :--- | :--- |
| Thứ 6 (`04/12/2026`) | 19:30 - 21:30 | 2.0h | - Nghiên cứu AWS Lambda Container Image, Amazon ECR, S3 Presigned URL.<br>- So sánh WeasyPrint vs Headless Chromium về kích thước image, RAM, cold start và hỗ trợ tiếng Việt. | Ghi chú so sánh công nghệ & chốt chọn PDF engine |
| Chủ nhật (`06/12/2026`) | 14:00 - 16:30 | 2.5h | - Vẽ sơ đồ kiến trúc Serverless tổng thể.<br>- Thiết kế luồng xử lý request/response và xác định giới hạn Concurrency ≤ 10. | Sơ đồ & tài liệu `docs/architecture/THIET_KE_KIEN_TRUC_HE_THONG.md` |
| Thứ 3 (`08/12/2026`) | 19:30 - 21:30 | 2.0h | - Kiểm tra `LabRole` trên AWS Learner Lab (`us-east-1`).<br>- Khởi tạo S3 Bucket (private) và ECR Repository kèm gắn Tag chuẩn (`Project`, `Owner`, `Environment`).<br>- Chụp ảnh minh chứng Console có Account ID, Region, đồng hồ. | S3 Bucket + ECR Repo<br>Ảnh trong `docs/evidence/week1/` |
| Thứ 4 (`09/12/2026`) | 05:00 - 07:00 | 2.0h | - Khởi tạo Git repository, cấu hình `.gitignore`, soạn `README.md` và `docs/standards/QUY_CHUAN_TAGGING.md`.<br>- Commit cấu trúc và tài liệu Tuần 1. | Git Repository & Commit Tuần 1 |

---

### B. Sinh viên 2: Võ Thành Phát (`24110300`) — Tổng: 8.5 giờ
| Ngày | Khung giờ | Số giờ | Nội dung công việc chi tiết | Sản phẩm / Minh chứng |
| :---: | :---: | :---: | :--- | :--- |
| Thứ 7 (`05/12/2026`) | 14:00 - 16:00 | 2.0h | - Thiết kế API Contract `POST /generate-pdf` và 3 bộ dữ liệu JSON mẫu (`invoice`, `certificate`, `report`). | 3 file JSON mẫu trong `tests/` |
| Thứ 2 (`07/12/2026`) | 19:00 - 20:00 | 1.0h | - Chuẩn bị bộ font tiếng Việt (`Be Vietnam Pro`).<br>- Thiết kế 3 mẫu HTML/CSS (`invoice.html`, `certificate.html`, `report.html`) chuẩn khổ in A4. | Thư mục `fonts/` và `src/templates/` |
| Thứ 4 (`09/12/2026`) | 19:30 - 21:00 | 1.5h | - Chạy thử render PDF cục bộ với dữ liệu có dấu tiếng Việt phức tạp.<br>- Kiểm tra hiển thị font, ngắt trang và ghi nhận kích thước/thời gian render cơ bản. | Kết quả test render PDF cục bộ |
| Thứ 5 (`10/12/2026`) | 06:00 - 10:00 | 4.0h | - Rà soát bộ ảnh minh chứng Tuần 1 (`docs/evidence/week1/`).<br>- Chỉnh sửa template theo phản hồi: `certificate` đổi "Quê quán" thành "Lớp" (`class_name`) và bỏ "Thời lượng"; `report` bỏ khung nền của cột điểm chữ; cập nhật script test (ép UTF-8, tự dò DLL MSYS2 ổ C/D).<br>- Hoàn thiện Worklog Tuần 1 và rà soát báo cáo tiến độ.<br>- Kiểm tra chi phí Billing trên AWS Learner Lab và tắt phiên Lab. | File `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_1.md`<br>Ảnh chụp Billing/Cost |
