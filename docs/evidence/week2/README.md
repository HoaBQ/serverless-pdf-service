# Bằng chứng Tuần 2

Thư mục này lưu evidence cho từng mốc tuần 2. Ghi commit hash đầy đủ, ngày/giờ chụp và mô tả ngắn vào README của mốc sau khi có kết quả thực tế.

| Mốc | Nội dung | Bằng chứng | Commit |
|---|---|---|---|
| `01-handler` | Kiểm tra handler tích hợp và renderer cục bộ | `01-handler/handler_local_checks.png` (9/9 PASS — chụp `13/12/2026 13:00`) | `afa06d80e9b6e660cc67ded8a2aae35ca73213c4` |
| `02-storage` | `src/storage/s3_storage.py` & unit checks | `02-storage/storage_tests_pass.png` — 4 tests, OK; mock boto3, không gọi AWS | `63bbbba12202c5599ae5efdcae74cb2424c88ae3` |
| `03-container` | Docker build local | `03-container/docker_build_pass.png` và `docker_build_local_tag.png`; build hoàn tất, image ID `44d66c1781b2`, chưa push ECR | `63bbbba12202c5599ae5efdcae74cb2424c88ae3` |
| `04-rie` | Lambda RIE trên port 9000 | `04-rie/README.md`, `rie_summary.txt` — 6/6 case đúng kỳ vọng (4×200, 2×400), chạy `15/12/2026 14:49` | `5cd7ffd50ea7378e686120a359beb64f5ac0070b` |
| `05-ecr` | ECR image tag/digest trên Console | `05-ecr/ecr_image_v1_0.png`, `05-ecr/README.md` (v1.0, digest `798c1de2...8a9f`, push 15/12/2026 21:37) | `b968990de150bd382b5d89643a0a5ea71a3db83a` |
| `06-sam` | SAM deploy, tài nguyên AWS và PDF render từ AWS | `06-sam/README.md`, 6 ảnh Console, `aws_rendered_sample.pdf` (API 3 lần, 77666 bytes) | `b968990de150bd382b5d89643a0a5ea71a3db83a` |
| `07-billing` | Billing / chi phí Tuần 2 | `07-billing/README.md`, `billing_cost.png`, `learner_lab_cost.png` — Learner Lab `Used $0 of $50`, Cost Explorer `$0.00`, chụp `15/12/2026 23:05` | `da9a4a6e32fc73901588f5eda19c8525602bfac9` |

Rà soát độc lập mốc `05-ecr`, `06-sam`, `07-billing`: Bùi Quang Hòa (`24110213`) — 15/12/2026 (buổi tối); ghi chi tiết trong README từng mốc.

Không ghi credentials, session token hoặc presigned URL còn hiệu lực vào evidence.


