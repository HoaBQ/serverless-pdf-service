# 07 - Billing / Chi phí Tuần 3

Chụp lúc `09:10–09:14` ngày `23/12/2026` (sau khi chạy xong benchmark memory 12 lần gọi).

## Learner Lab (`learner_lab_cost.png`, chụp lại `09:14:28`)
- Ngân sách đã dùng: `Used $0 of $50` (phiên `03:46` còn lại, đèn `AWS` xanh)
- Đã đóng khung `AWS Details` / `AWS CLI` trước khi lưu ảnh nên không lộ credentials hay session token.
- *(Ghi chú: thông tin `AWSAccountId 453958680615`, `us-east-1`, `Accumulated lab time 15:22:00`, `No running instance` đã kiểm tra trực tiếp trên AWS Details cùng phiên; Account ID và Region xác nhận song song trên `billing_cost.png` và `lambda_benchmark_metrics.png`.)*

## Billing and Cost Management (`billing_cost.png`)
- Account ID: `4539-5868-0615` (`Global`)
- `Month-to-date cost`: **`$0.01`**
- `Total forecasted cost for current month`: **`$0.02`**
- `Last month's total cost`: **`$0.00`**
- Chi phí `Dec 2026` chủ yếu phát sinh nhỏ từ `Amazon EC2 Container Registry (ECR)` và `AmazonCloudWatch`.

## Kiểm tra tài nguyên thừa (`23/12/2026`)
- `aws lambda list-functions --region us-east-1`: chỉ có `PDFGenService-Generator` là hàm của đồ án nhóm; 5 hàm còn lại (`MainMonitoringFunction`, `RedshiftEventSubscription`, `ModLabRole`, `RoleCreationFunction`, `RedshiftOverwatch`) là hàm hệ thống mặc định của AWS Academy Learner Lab (không xóa).
- Giữ nguyên stack `pdf-gen-service` để phục vụ quay demo Tuần 4; chỉ xóa sau khi nộp bài và demo theo `infra/README.md`.
