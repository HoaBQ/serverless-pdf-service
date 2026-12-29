# Bằng chứng Tuần 4 (Billing cuối đợt & Dọn sạch 100% tài nguyên)

Chụp ngày `29/12/2026` trên AWS Learner Lab (`Account: 4539-5868-0615`, `Region: us-east-1`). Không có credentials hay session token trong các tệp dưới đây.

| Hạng mục | Tệp bằng chứng | Kết quả ghi nhận |
| :--- | :--- | :--- |
| Billing cuối đợt | `final_billing_cost.png` (`12:20:14`) | `Month-to-date cost: $0.03`, `Total forecasted: $0.03`, tháng trước `$0.00` |
| Dọn sạch tài nguyên | `cleanup/cleanup_terminal.png` (`12:31:35`), `cleanup/cleanup_verify.txt` (`12:31:02`) | Đã xóa `pdf-gen-service`, `pdf-gen-output-24110300`, `pdf-gen-lambda`, bucket `aws-sam-cli-managed-default-samclisourcebucket-dmjm6effrchd` (4 version/delete-marker) và stack `aws-sam-cli-managed-default` |

## Trạng thái sau khi chạy `infra/week4_cleanup.ps1`
- **Stacks:** chỉ còn `c240753a6036346l19148807t1w453958680615` (stack gốc của AWS Academy Learner Lab — không xóa).
- **S3 Buckets:** `(none)`
- **ECR Repositories:** `(none)`
- **Lambda Functions:** chỉ còn 5 hàm hệ thống mặc định của Learner Lab (`MainMonitoringFunction`, `RedshiftEventSubscription`, `ModLabRole`, `RoleCreationFunction`, `RedshiftOverwatch`).
