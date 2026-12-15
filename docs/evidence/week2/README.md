# Bằng chứng Tuần 2

Thư mục này lưu evidence cho từng mốc tuần 2. Ghi commit hash đầy đủ, ngày/giờ chụp và mô tả ngắn vào README của mốc sau khi có kết quả thực tế.

| Mốc | Nội dung | Bằng chứng | Commit |
|---|---|---|---|
| `01-handler` | Kiểm tra handler tích hợp và renderer cục bộ | `01-handler/handler_local_checks.png` (9/9 PASS — chụp `13/12/2026 13:00`) | Điền ở lần cập nhật kế tiếp |
| `02-storage` | `src/storage/s3_storage.py` & unit checks | `02-storage/storage_tests_pass.png` — 4 tests, OK; mock boto3, không gọi AWS | Điền sau commit |
| `03-container` | Docker build local | `03-container/docker_build_pass.png` và `docker_build_local_tag.png`; build hoàn tất, image ID `44d66c1781b2`, chưa push ECR | Điền sau commit |
| `04-rie` | Lambda RIE trên port 9000 | `04-rie/README.md`, `rie_summary.txt` — 6/6 case đúng kỳ vọng (4×200, 2×400), chạy `15/12/2026 14:49` | Điền sau commit |
| `05-ecr` | ECR image tag/digest trên Console | Chưa thực hiện | Chưa có |
| `06-sam` | SAM deploy, tài nguyên AWS và PDF render từ AWS | Chưa thực hiện | Chưa có |

Không ghi credentials, session token hoặc presigned URL còn hiệu lực vào evidence.
