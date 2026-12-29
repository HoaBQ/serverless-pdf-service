# NHẬT KÝ CÔNG VIỆC TUẦN 4 (WORKLOG — WEEK 4)

### Học phần: Điện toán đám mây · Đợt 2 — HK1 (2026–2027)
### Đề tài: Serverless PDF Generation Service
### Thời gian: 25/12/2026 – 31/12/2026
### Môi trường: AWS Learner Lab · `us-east-1` (`Account: 453958680615`)

## Tổng hợp giờ làm

| Thành viên | MSSV | Vai trò Tuần 4 | Giờ thực tế |
| :--- | :---: | :--- | :---: |
| Bùi Quang Hòa (trưởng nhóm) | `24110213` | Soạn báo cáo tổng kết 4 tuần, kiểm tra Billing cuối đợt, dọn sạch 100% tài nguyên & cập nhật tài liệu tổng | **8.0h** (`4.5 + 3.5`) |
| Võ Thành Phát | `24110300` | Sửa sơ đồ kiến trúc (PR #8), lên kịch bản và quay video demo ≤ 10 phút | **8.0h** (`2.5 + 2.5 + 3.0`) |
| **Tổng cả nhóm** | — | — | **16.0h** |

*(Ghi chú: khung giờ dưới đây được ước tính sơ bộ theo phân công ngày `26–29/12`; sinh viên rà lại và điều chỉnh khớp thời gian làm thực tế trước khi nộp.)*

## Nhật ký công việc theo ngày

### Thứ Bảy 26/12/2026 — Võ Thành Phát (`24110300`) — 2.5 giờ
- Khung giờ: `14:00–16:30` (2.5 giờ).
- Rà soát lại toàn bộ hệ thống trên AWS và kịch bản demo (`docs/plans/KE_HOACH_CHI_TIET_TUAN_4.md`), chỉnh lời dẫn thuyết minh cho khớp thời lượng ≤ 10 phút.

### Chủ Nhật 27/12/2026 — Võ Thành Phát (`24110300`) — 2.5 giờ
- Khung giờ: `19:00–21:30` (2.5 giờ).
- Sửa tên S3 bucket trong `docs/architecture/architecture_diagram_week1.png` sang `pdf-gen-output-24110300` (commit `e75f893` lúc `20:50`, merge PR #8 `6d026d0`).
- Chạy thử luồng gọi API thật 3 template tiếng Việt và 2 ca lỗi, kiểm tra CloudWatch/S3 để chuẩn bị quay video sáng hôm sau.

### Thứ Hai 28/12/2026 — Võ Thành Phát (`24110300`) — 3.0 giờ
- Khung giờ: `07:30–10:30` (3.0 giờ).
- Quay, cắt dựng và rà lại video demo ≤ 10 phút (âm thanh, độ phân giải, không lộ khóa truy cập), hoàn tất khoảng `10:30` sáng rồi tải lên Google Drive: https://drive.google.com/drive/folders/1x8diwWt5KXfNpIXSqkpqS2yJBk9Bbvu-?usp=sharing

### Thứ Hai 28/12/2026 — Bùi Quang Hòa (`24110213`) — 4.5 giờ
- Khung giờ: `18:00–22:30` (4.5 giờ).
- Tổng hợp toàn bộ dữ kiện, commit hash, số liệu kiểm thử, CloudWatch, bảo mật và benchmark qua 4 tuần từ repo.
- Soạn và xuất Báo cáo tổng kết Tuần 4 (`docs/reports/week4/Bao_Cao_Tuan_4_Tong_Ket_PDF_Generation_Service.{md,docx,pdf}`), bổ sung mục Hướng dẫn kiểm chứng độc lập (Mục 6), gắn link video demo và chỉnh đánh số trang bắt đầu từ phần nội dung chính.

### Thứ Ba 29/12/2026 — Bùi Quang Hòa (`24110213`) — 3.5 giờ
- Khung giờ: `09:15–12:45` (3.5 giờ).
- Rà soát lại toàn bộ repo, kiểm tra Billing and Cost Management cuối đợt (`12:20`, lưu `docs/evidence/week4/final_billing_cost.png`: `$0.03` MTD, dự báo `$0.03`, tháng trước `$0.00`).
- Viết `infra/week4_cleanup.ps1` và chạy dọn sạch 100% tài nguyên (`12:27–12:31`: xóa `pdf-gen-service`, `pdf-gen-output-24110300`, `pdf-gen-lambda`, bucket `aws-sam-cli-managed-default-samclisourcebucket-dmjm6effrchd` gồm 4 version/delete-marker và stack `aws-sam-cli-managed-default`); lưu `cleanup_verify.txt` và `cleanup_terminal.png`.
- Cập nhật `README.md` gốc, `docs/evidence/week4/README.md`, `NHAT_KY_CONG_VIEC_TUAN_4.md`, dựng lại báo cáo Tuần 4 đủ 16 hình minh chứng và kiểm tra bàn giao trước khi kết thúc Lab.
