# Bằng chứng Tuần 2

Thư mục này lưu evidence cho từng mốc tuần 2. Ghi commit hash đầy đủ, ngày/giờ chụp và mô tả ngắn vào README của mốc sau khi có kết quả thực tế.

| Mốc | Nội dung | Bằng chứng | Commit |
|---|---|---|---|
| `01-handler` | Kiểm tra handler tích hợp và renderer cục bộ | `01-handler/handler_local_checks.png` (9/9 PASS — chụp `13/12/2026 13:00`) | Điền ở lần cập nhật kế tiếp |
| `02-storage` | `src/storage/s3_storage.py` & unit checks | Đã merge PR #2 (`ba8f6e3` — `12/12/2026 22:07`); chờ bổ sung unit test riêng và ảnh trong `02-storage/` | `8c5787f5eed05927ec8d03033908a4809a617bda` |
| `03-container` | Docker build | Chưa thực hiện | Chưa có |
| `04-rie` | Lambda RIE trên port 9000 | Chưa thực hiện | Chưa có |
| `05-ecr` | ECR image tag/digest trên Console | Chưa thực hiện | Chưa có |
| `06-sam` | SAM deploy, tài nguyên AWS và PDF render từ AWS | Chưa thực hiện | Chưa có |

Không ghi credentials, session token hoặc presigned URL còn hiệu lực vào evidence.
