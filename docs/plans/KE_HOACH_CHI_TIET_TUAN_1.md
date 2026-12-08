# KẾ HOẠCH CHI TIẾT TUẦN 1 (WEEK 1 PLAN)
## ĐỀ TÀI: DỊCH VỤ TẠO FILE PDF TỰ ĐỘNG VỚI LAMBDA CONTAINER IMAGES (GROUP: SERVERLESS)
* **Học phần:** Điện toán đám mây (Cloud Computing) - Đợt 2 - HK1 (2026 - 2027)
* **Giảng viên hướng dẫn (GVHD):** TS. Huỳnh Xuân Phụng
* **Nhóm sinh viên thực hiện:** 2 Sinh viên
* **Môi trường triển khai:** AWS Learner Lab (Region mặc định: `us-east-1`)
* **Thời gian thực hiện Tuần 1:** Từ Thứ 6 (`04/12/2026`) đến Thứ 5 (`10/12/2026`)

---

## I. MỤC TIÊU TUẦN 1
1. **Nghiên cứu công nghệ & dịch vụ:** Nắm vững cơ chế vận hành của AWS Lambda Container Images, Amazon ECR, Amazon S3 (Presigned URL), Amazon API Gateway (HTTP API) và so sánh 2 engine tạo PDF (**WeasyPrint** vs **Headless Chromium**) về kích thước image, tốc độ cold start, RAM và hỗ trợ font tiếng Việt.
2. **Thiết kế kiến trúc hệ thống:** Vẽ sơ đồ kiến trúc Serverless tổng thể, luồng dữ liệu (Data Flow) từ JSON đầu vào đến S3 Presigned URL, định nghĩa API Contract (`POST /generate-pdf`) và cấu trúc JSON cho 3 loại tài liệu.
3. **Dựng nền tảng hạ tầng AWS (Foundations):**
   - Khảo sát và xác nhận quyền của `LabRole` trên AWS Learner Lab (Region `us-east-1`).
   - Khởi tạo **S3 Bucket** private (bật *Block all public access*) lưu trữ PDF đầu ra, tạo prefix tổ chức (`pdfs/invoice/`, `pdfs/certificate/`, `pdfs/report/`).
   - Khởi tạo **ECR Repository** để chuẩn bị lưu trữ container image.
   - Áp dụng chuẩn Tagging bắt buộc: `Project=PDFGenService`, `Owner=24110213_24110300`, `Environment=Development`.
4. **Chuẩn bị mẫu HTML & Font tiếng Việt:** Thiết kế khung 3 mẫu HTML (`invoice`, `certificate`, `report`) và bộ font tiếng Việt (`.ttf`, ví dụ `Noto Sans` / `Be Vietnam Pro`) để test render cục bộ.
5. **Khởi tạo mã nguồn & Quy trình làm việc:** Thiết lập Git repository, cấu trúc thư mục chuẩn, tài liệu quy chuẩn Tagging và file Nhật ký công việc (Worklog Tuần 1).

---

## II. PHÂN CHIA NHIỆM VỤ CHI TIẾT (2 THÀNH VIÊN)

> **Quy định môn học:** Mỗi sinh viên phải dành **≥ 8 giờ/tuần** cho dự án.

```text
+---------------------------------------------------------------------------------------------+
|                                      PHÂN CÔNG TUẦN 1                                       |
+-----------------------------------------------------+---------------------------------------+
| SINH VIÊN 1 (Trưởng nhóm / Kiến trúc & Hạ tầng AWS) | SINH VIÊN 2 (Templates, Font & QA)    |
| Tổng thời gian: 8.5 giờ                             | Tổng thời gian: 8.5 giờ               |
+-----------------------------------------------------+---------------------------------------+
| 1. Nghiên cứu Lambda Container, ECR, WeasyPrint(2.0h)| 1. Thiết kế JSON Schema & API Spec(2.0h)|
| 2. Thiết kế kiến trúc & vẽ sơ đồ hệ thống (2.5h)    | 2. Thiết kế 3 mẫu HTML + Font VN (3.0h)|
| 3. Khảo sát Learner Lab, tạo S3 & ECR + Tag (2.0h)  | 3. Test render PDF tiếng Việt local(1.5h)|
| 4. Khởi tạo Git Repo, README & Tagging doc (2.0h)   | 4. Tổng hợp Evidence & Worklog W1(2.0h)|
+-----------------------------------------------------+---------------------------------------+
```

### 1. Kế hoạch chi tiết của Sinh viên 1 (Kiến trúc & Hạ tầng AWS)

#### Buổi 1 (Thứ 6 - 04/12/2026: 19:30 - 21:30 | 2.0 giờ): Nghiên cứu dịch vụ & Lựa chọn PDF Engine
* **Mục tiêu:** Nắm rõ cách đóng gói Lambda Container Image và chọn engine tạo PDF tối ưu cho AWS Learner Lab.
* **Nhiệm vụ cụ thể:**
  - Đọc tài liệu AWS Lambda Container Image (base image `public.ecr.aws/lambda/python`, Runtime Interface Client `awslambdaric`, giới hạn 10 GB) và Amazon ECR.
  - So sánh **WeasyPrint** vs **Headless Chromium**: kích thước Docker image, tiêu thụ RAM (512MB–2048MB), tốc độ cold start, khả năng render CSS `@page` cho hóa đơn & chứng chỉ.
  - Chốt phương án kiến trúc (đề xuất **WeasyPrint + Jinja2 + Python 3.12**) và ghi chú phương án dự phòng.
* **Sản phẩm:** Bảng so sánh công nghệ và quyết định kỹ thuật lưu trong tài liệu kiến trúc.

#### Buổi 2 (Chủ nhật - 06/12/2026: 14:00 - 16:30 | 2.5 giờ): Thiết kế Kiến trúc & Sơ đồ hệ thống
* **Mục tiêu:** Hoàn thiện bản vẽ kiến trúc tổng thể và thiết kế luồng xử lý Serverless.
* **Nhiệm vụ cụ thể:**
  - Vẽ sơ đồ kiến trúc (Architecture Diagram) bằng Draw.io / Mermaid thể hiện rõ: Client → API Gateway (HTTP API) → Lambda Container (ECR, `LabRole`, Reserved Concurrency ≤ 10) → S3 (Private + Presigned URL) & CloudWatch.
  - Thiết kế lược đồ luồng dữ liệu (Sequence/Data Flow) cho 2 kịch bản: thành công (`200 OK` trả Presigned URL + `render_time_ms` + `file_size_bytes`) và lỗi (`400`/`404`/`429 Throttled`/`500`).
  - Xác định các chỉ số cần đo đạc ở Tuần 4 (Cold Start, Warm Start, PDF size theo các mức RAM).
* **Sản phẩm:** Tài liệu & sơ đồ kiến trúc `docs/architecture/THIET_KE_KIEN_TRUC_HE_THONG.md`.

#### Buổi 3 (Thứ 3 - 08/12/2026: 19:30 - 21:30 | 2.0 giờ): Khảo sát Learner Lab & Khởi tạo S3, ECR
* **Mục tiêu:** Dựng xong hạ tầng nền tảng trên AWS Console đúng quy chuẩn Learner Lab.
* **Nhiệm vụ cụ thể:**
  - Đăng nhập AWS Learner Lab (Region `us-east-1`), kiểm tra ARN của `LabRole` (`arn:aws:iam::<AccountID>:role/LabRole`) và xác nhận không tạo IAM Role/User mới.
  - Tạo S3 Bucket `pdf-gen-output-24110213` (bật *Block all public access*), tạo prefix `pdfs/`, gắn đầy đủ Tag (`Project`, `Owner`, `Environment`).
  - Tạo ECR Repository `pdf-gen-lambda` (bật *Scan on push* nếu hỗ trợ), gắn Tag chuẩn.
  - Chụp ảnh minh chứng Console (thấy rõ **Account ID, Region `us-east-1` và đồng hồ hệ thống**).
* **Sản phẩm:** S3 Bucket + ECR Repository sẵn sàng; ảnh minh chứng trong `docs/evidence/week1/`.

#### Buổi 4 (Thứ 4 - 09/12/2026: 06:00 - 08:00 | 2.0 giờ): Khởi tạo Git Repository & Quy chuẩn Tagging
* **Mục tiêu:** Chuẩn hóa cấu trúc dự án trên Git và tài liệu quy chuẩn cho cả nhóm.
* **Nhiệm vụ cụ thể:**
  - Khởi tạo Git repository, cấu hình `.gitignore` (chặn `.env`, AWS credentials, file `.pdf` tạm, `venv/`).
  - Hoàn thiện `README.md`, `docs/standards/QUY_CHUAN_TAGGING.md` và các file README mô tả từng thư mục con.
  - Commit & push mốc khởi tạo Tuần 1.
* **Sản phẩm:** Git Repository có cấu trúc rõ ràng và commit chuẩn cho Tuần 1.

---

### 2. Kế hoạch chi tiết của Sinh viên 2 (HTML Templates, Font Tiếng Việt & QA)

#### Buổi 1 (Thứ 7 - 05/12/2026: 14:00 - 16:00 | 2.0 giờ): Thiết kế API Contract & JSON Schema
* **Mục tiêu:** Thống nhất định dạng dữ liệu đầu vào/đầu ra cho cả 3 loại tài liệu.
* **Nhiệm vụ cụ thể:**
  - Thiết kế JSON payload mẫu cho 3 template:
    1. `invoice`: Thông tin công ty, khách hàng, mã hóa đơn, danh sách mặt hàng, thuế VAT, tổng tiền.
    2. `certificate`: Tên học viên (có dấu tiếng Việt đầy đủ), tên khóa học, ngày cấp, mã chứng chỉ, tên giảng viên.
    3. `report`: Phiếu xác nhận/báo cáo học tập với bảng điểm và nhận xét.
  - Thiết kế cấu trúc JSON response chuẩn (bao gồm `presigned_url`, `s3_key`, `template`, `render_time_ms`, `file_size_bytes`, `expires_in`).
* **Sản phẩm:** 3 file JSON mẫu trong `tests/` (`sample_invoice.json`, `sample_certificate.json`, `sample_report.json`).

#### Buổi 2 (Thứ 2 - 07/12/2026: 19:00 - 22:00 | 3.0 giờ): Thiết kế 3 mẫu HTML/CSS & Bộ Font tiếng Việt
* **Mục tiêu:** Xây dựng 3 template HTML chuyên nghiệp, chuẩn khổ giấy in A4 và hiển thị đúng tiếng Việt.
* **Nhiệm vụ cụ thể:**
  - Tải bộ font tiếng Việt mã nguồn mở có bản quyền SIL OFL (`Noto Sans` / `Be Vietnam Pro`, đủ Regular & Bold) lưu vào thư mục `fonts/`.
  - Thiết kế 3 file HTML/Jinja2 (`invoice.html`, `certificate.html`, `report.html`) trong `src/templates/`, dùng CSS `@page` (A4 portrait cho hóa đơn/báo cáo, A4 landscape cho chứng chỉ).
  - Đảm bảo khai báo `@font-face` / `font-family` rõ ràng và xử lý ngắt trang khi bảng dữ liệu dài.
* **Sản phẩm:** Bộ font trong `fonts/` và 3 template HTML trong `src/templates/`.

#### Buổi 3 (Thứ 4 - 09/12/2026: 19:30 - 21:00 | 1.5 giờ): Kiểm thử render PDF tiếng Việt cục bộ
* **Mục tiêu:** Xác nhận 3 template render ra PDF đẹp, không vỡ layout và không lỗi dấu tiếng Việt.
* **Nhiệm vụ cụ thể:**
  - Chạy thử render 3 template với dữ liệu JSON mẫu chứa đầy đủ các ký tự tiếng Việt phức tạp (`Nguyễn Thị Ánh Tuyết`, `Đắk Lắk`, `Thừa Thiên Huế`, `Hóa đơn GTGT`).
  - Kiểm tra dung lượng file PDF đầu ra và thời gian render cơ bản trên local để làm mốc so sánh.
* **Sản phẩm:** Kết quả test local và ghi nhận lỗi font/CSS đã khắc phục (nếu có).

#### Buổi 4 (Thứ 5 - 10/12/2026: 19:30 - 21:30 | 2.0 giờ): Tổng hợp Minh chứng & Worklog Tuần 1
* **Mục tiêu:** Hoàn thiện bộ hồ sơ nộp Tuần 1 cho GVHD.
* **Nhiệm vụ cụ thể:**
  - Kiểm tra toàn bộ ảnh chụp màn hình trong `docs/evidence/week1/` (bắt buộc có Account ID, Region, timestamp).
  - Điền đầy đủ `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_1.md` (đảm bảo mỗi thành viên ≥ 8h) và rà soát báo cáo tiến độ.
  - Kiểm tra trang Billing/Cost trên AWS Learner Lab và tắt phiên lab sau khi hoàn tất.
* **Sản phẩm:** File `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_1.md` và bộ ảnh minh chứng Tuần 1 đầy đủ.

---

## III. CHECK-LIST NGHIỆM THU TUẦN 1

- [ ] **Tài liệu & Kiến trúc:**
  - [ ] Đã chốt engine PDF (WeasyPrint/Chromium) và có sơ đồ kiến trúc tổng thể.
  - [ ] Đã định nghĩa API Contract (`POST /generate-pdf`) và JSON schema cho 3 template.
  - [ ] Đã hoàn thiện `docs/standards/QUY_CHUAN_TAGGING.md`.
- [ ] **Hạ tầng AWS Learner Lab (`us-east-1`):**
  - [ ] S3 Bucket private đã tạo thành công, bật *Block all public access* và gắn Tag chuẩn.
  - [ ] ECR Repository đã tạo thành công và gắn Tag chuẩn.
  - [ ] Đã kiểm tra quyền `LabRole` (không tạo IAM User/Role mới).
- [ ] **Templates & Mã nguồn:**
  - [ ] Có bộ font tiếng Việt trong `fonts/` và 3 mẫu HTML (`invoice`, `certificate`, `report`) trong `src/templates/`.
  - [ ] Đã test render PDF tiếng Việt trên local không lỗi dấu.
  - [ ] Git repository đã commit đầy đủ cấu trúc và tài liệu Tuần 1.
- [ ] **Hồ sơ minh chứng:**
  - [ ] Ảnh chụp S3 Console, ECR Console, LabRole và Billing Cost (có Account ID, Region, Timestamp) trong `docs/evidence/week1/`.
  - [ ] File `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_1.md` ghi đủ giờ (≥ 8h/SV) và đúng vai trò từng thành viên.
