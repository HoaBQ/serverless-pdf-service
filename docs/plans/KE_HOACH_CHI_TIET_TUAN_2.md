# KẾ HOẠCH CHI TIẾT TUẦN 2 (WEEK 2 PLAN)
## ĐỀ TÀI: DỊCH VỤ TẠO FILE PDF TỰ ĐỘNG VỚI LAMBDA CONTAINER IMAGES

* **Học phần:** Điện toán đám mây — Đợt 2, HK1 (2026–2027)
* **Nhóm:** Bùi Quang Hòa (`24110213`), Võ Thành Phát (`24110300`)
* **Môi trường:** AWS Learner Lab, mặc định `us-east-1`; chỉ dùng `us-east-1` hoặc `us-west-2`
* **Thời gian:** `12/12/2026` – `17/12/2026` *(PR #2 của SV2 triển khai nền `handler` + `storage` từ tối `12/12`; hoàn thành Tuần 2 vào Thứ Năm `17/12`)*
* **Trạng thái:** Kế hoạch sau khi Tuần 1 được duyệt (`1/4`) và đồng bộ sau PR #2 (`ba8f6e3`)

---

## I. MỤC TIÊU VÀ PHẠM VI

Hoàn thiện đường đi từ request JSON đến PDF trên S3: hoàn thiện `src/handler.py` và `src/storage/`, đóng gói Lambda container, chạy thử bằng Runtime Interface Emulator (RIE) trên cổng `9000`, đẩy image lên ECR và triển khai stack bằng AWS SAM. Mỗi mốc phải có commit, hash đầy đủ, kết quả kiểm tra và ảnh Console phù hợp. Mốc deploy cần thêm một PDF được tạo bởi dịch vụ đã triển khai trên AWS.

Các thành phần đã có: `src/renderer/pdf_renderer.py`, ba HTML template, dữ liệu mẫu, `infra/Dockerfile`, `infra/template.yaml`, ECR/S3 nền tảng Tuần 1, và nền `src/handler.py` + `src/storage/s3_storage.py` từ **PR #2 (`ba8f6e3` / `8c5787f`)**. Các phần tiếp theo cần hoàn thiện: chuẩn hóa & gia cố validation/contract ở `src/handler.py`, bổ sung unit test riêng cho `src/storage/`, build Docker image, kiểm thử RIE cổng `9000`, push ECR và deploy AWS SAM thật.

### Tiêu chí hoàn thành

- `POST /generate-pdf` nhận JSON có `template` (hoặc alias `template_name`) và `data`; trả lỗi đầu vào rõ ràng (400), xử lý lỗi nội bộ an toàn (500), không lộ traceback hay thông tin nhạy cảm.
- PDF được render bởi `src/renderer/`, upload vào prefix `pdfs/` của bucket private và response trả `status`, `template`, `bucket`, `key`/`s3_key`, `url`/`presigned_url`, `expires_in`, `render_time_ms`, `file_size_bytes`, `sha256`.
- Container khởi động qua Lambda Runtime Interface Emulator và xử lý được request mẫu tại `http://localhost:9000/2015-03-31/functions/function/invocations`.
- Image được push lên ECR `pdf-gen-lambda`; SAM deploy thành công với `LabRole`, Lambda concurrency `5`, API throttling `5/10`, và stack outputs được lưu lại.
- Tất cả tài nguyên AWS mới tạo hoặc do stack tạo có đủ tags: `Project=PDFGenService`, `Owner=24110213_24110300`, `Environment=Development`. Không tạo IAM user/role mới.
- Mỗi mốc trong bảng dưới có commit hash và bằng chứng. Ảnh Console phải thể hiện dịch vụ/tài nguyên liên quan, region và thời điểm chụp; che thông tin xác thực và dữ liệu nhạy cảm.

---

## II. LỊCH THỰC HIỆN VÀ CỔNG BẰNG CHỨNG

| Ngày | Công việc và đầu ra | Commit bắt buộc | Bằng chứng lưu trong repo | Điều kiện qua mốc |
|---|---|---|---|---|
| Thứ Bảy `12/12` *(Đã xong)* | Xây dựng khung `src/handler.py`, `src/storage/s3_storage.py` (`upload_pdf`, `generate_presigned_url`) và unit test `tests/test_handler.py` (PR #2). | `8c5787f` / merge `ba8f6e3`: `feat(handler): add Lambda handler with S3 upload and presigned URL` | Code & 5 unit tests trong repo (chạy bổ sung kiểm thử trên Windows). | Code merge sạch vào `main`, unit test mock S3 pass. |
| Chủ Nhật `13/12` | Ghi note nghiên cứu API Gateway → Lambda proxy, Lambda container/RIE và S3 presigned URL; đồng bộ & gia cố `src/handler.py` (hỗ trợ `template` & `template_name`, validate base64/data, trả `s3_key`/`presigned_url`/`expires_in`), cập nhật `tests/test_handler.py`, `tests/test_handler_local.py`, worklog và evidence. | `feat(week2): add handler research and local validation` (một commit gộp trong ngày) | `docs/research/week2/`; `tests/test_handler_local.py`; `docs/evidence/week2/01-handler/`; `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_2.md`. | Chạy cả `tests/test_handler.py` và `tests/test_handler_local.py` trên Windows đều pass; chụp kết quả terminal. |
| Thứ Hai `14/12` | Hoàn thiện unit test độc lập cho `src/storage/s3_storage.py` (kiểm tra `put_object`, `ContentType="application/pdf"`, prefix `pdfs/`, `PRESIGNED_TTL` dùng mock `boto3`) tại `02-storage/`; rà soát Docker build context, `/tmp`, build image Linux và sửa lỗi dependency tại `03-container/`. | `feat(week2): verify storage tests and build container` | `docs/evidence/week2/02-storage/`, `docs/evidence/week2/03-container/` — ảnh unit test mock storage, kết quả Docker build và thông tin image/tag local. | Unit test storage pass không cần AWS credentials; Docker image build hoàn tất và ghi hướng dẫn chạy. |
| Thứ Ba `15/12` | Chạy image bằng Lambda RIE, gọi invocation API cổng `9000` với `invoice`, `certificate`, `report` và payload lỗi; xác nhận response và lưu bằng chứng. | `test(container): verify Lambda RIE invocation on port 9000` | `docs/evidence/week2/04-rie/` — ảnh lệnh run, endpoint `localhost:9000`, status/response và PDF kiểm thử (fixture, không chứa dữ liệu cá nhân). | Có ít nhất một request thành công và một request sai đầu vào; ghi rõ giới hạn RIE local không chứng minh kết nối AWS/S3 thật. |
| Thứ Tư `16/12` | Đăng nhập ECR, tag & push image lên `pdf-gen-lambda`; chạy SAM validate/build/deploy với image URI (`LabRole`, concurrency `5`, tags chuẩn); gọi endpoint AWS kiểm tra luồng thật và sửa lỗi nếu có. | `deploy(week2): push ECR image and deploy SAM stack` | `docs/evidence/week2/05-ecr/`, `docs/evidence/week2/06-sam/` — ảnh ECR tag/digest, CloudFormation stack `CREATE_COMPLETE`/`UPDATE_COMPLETE`, API/Lambda và `aws_rendered_sample.pdf`. | Digest ECR khớp image đã push; stack hoạt động, đủ 3 tags chuẩn và endpoint tạo object PDF thật trong S3. |
| Thứ Năm `17/12` | Hoàn tất kiểm tra PDF tạo bởi AWS (tải/mở và rà dấu tiếng Việt), chụp đủ ảnh Console/outputs, tổng hợp `docs/evidence/week2/README.md`, `NHAT_KY_CONG_VIEC_TUAN_2.md` và Báo cáo Tuần 2; kiểm tra Billing và dừng phiên Lab. | `docs(week2): complete deployment evidence, report and worklog` | `docs/evidence/week2/README.md`, `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_2.md`, `docs/reports/week2/`. | Bộ nộp có ảnh Console SAM deploy thành công, PDF render thật từ AWS, commit hash đầy đủ và worklog ghi giờ thực tế (≥ 8h/SV). |

Mỗi ngày làm việc gom mã nguồn, ghi chú, worklog và bằng chứng vào một commit cuối ngày. Sau commit, ghi hash vào worklog/evidence ở lần cập nhật kế tiếp để tránh tạo commit thứ hai chỉ nhằm bổ sung hash. Nếu công việc kéo dài sang ngày sau, ghi rõ lý do và thời gian thực tế; không tạo commit giả ngày.

---

## III. PHÂN CÔNG VÀ GIỜ DỰ KIẾN

Mỗi thành viên dành tối thiểu 8 giờ trong tuần. Phân công có thể phối hợp, nhưng người làm và thời lượng thực tế phải được ghi trung thực trong worklog.

| Thành viên | Trọng tâm | Phân bổ dự kiến | Tổng dự kiến |
|---|---|---|---:|
| Bùi Quang Hòa (`24110213`) | Điều phối API/handler, đồng bộ PR #2, container và RIE; ECR/SAM, kiểm tra tags và ảnh Console. | `13/12` nghiên cứu + handler/tests (3.0h); `14/12` Docker build (1.5h); `15/12` RIE (1.5h); `16/12` ECR + SAM deploy (1.5h); `17/12` rà tags/Billing & báo cáo (1.0h). | 8.5h |
| Võ Thành Phát (`24110300`) | Storage/S3 (`8c5787f`), handler + PR #2, kiểm thử RIE, kiểm tra API AWS, rà soát PDF AWS và evidence/worklog/báo cáo. | `12/12` `20:30–22:30` storage/S3 + handler + PR #2 (2.0h); `15/12` `12:30–16:00` kiểm thử RIE + chuẩn bị môi trường AWS CLI/SAM/Docker (3.5h); `15/12` `19:00–22:30` kiểm tra API AWS + rà soát PDF AWS + evidence/worklog (3.5h). | 9.0h |

Ghi ngày, khung giờ và giờ thực tế sau từng buổi trong `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_2.md`; liên kết mỗi đầu việc đến commit hash và đường dẫn bằng chứng.

---

## IV. QUY TRÌNH COMMIT VÀ BẰNG CHỨNG

1. Tạo thư mục bằng chứng theo các mốc trong bảng; lưu ảnh PNG/JPG gốc, không chỉnh sửa nội dung ảnh chụp Console.
2. Gom mã, nghiên cứu, worklog và evidence của cùng một ngày vào một commit cuối ngày. Ghi hash đầy đủ trong lần cập nhật hồ sơ kế tiếp để tránh commit thứ hai chỉ nhằm bổ sung hash. Ảnh chụp evidence sau khi commit cần thể hiện mã đang được minh chứng.
3. Với nghiên cứu, thêm note Markdown có ngày, câu hỏi, kết luận, nguồn tham khảo và quyết định ảnh hưởng đến triển khai; commit ngay trong ngày nghiên cứu.
4. Ảnh AWS Console cần cho thấy dịch vụ/tài nguyên và region; ghi timestamp trong evidence README nếu Console không hiển thị đồng hồ. Không đưa access key, session token, presigned URL còn hiệu lực hoặc dữ liệu cá nhân vào repo.
5. Lưu PDF AWS đã tải bằng invocation endpoint thật; ghi template, thời điểm tạo, `s3_key` (nếu phù hợp), hash commit triển khai và cách xác nhận PDF mở/render đúng. Không dùng PDF render local để thay bằng chứng AWS.
6. Chỉ đưa PDF mẫu không có dữ liệu nhạy cảm vào repo. Kiểm tra `.gitignore` để tránh commit output tạm, credentials, `.env`, build cache và PDF ngoài file AWS được yêu cầu lưu.

---

## V. KIỂM SOÁT TAG VÀ CHI PHÍ AWS

- Giá trị tag bắt buộc trên mọi tài nguyên mới: `Project=PDFGenService`, `Owner=24110213_24110300`, `Environment=Development`.
- Giữ region thống nhất với ECR image URI và SAM deploy (`us-east-1` mặc định). Dùng `LabRole` sẵn có; không tạo IAM user/role mới.
- Dùng bucket private hiện có (`pdf-gen-output-24110300`), Lifecycle xóa PDF sau 3 ngày; TTL presigned URL mặc định 600 giây; CloudWatch Log retention 7 ngày; Lambda concurrency 5.
- Sau deploy, kiểm tra Billing/Cost Explorer, tránh tạo tài nguyên ngoài stack; khi kết thúc buổi, dừng Learner Lab.

---

## VI. CHECKLIST NGHIỆM THU TUẦN 2

- [x] Ghi chú nghiên cứu được commit theo ngày, có nguồn tham khảo (`docs/research/week2/2026-12-13-handler-design.md`, 5 nguồn chính thức AWS).
- [x] `src/storage/s3_storage.py` upload PDF lên S3 private và tạo presigned URL đúng TTL (PR #2 `8c5787f`); unit test riêng `tests/test_storage.py` (4 tests, OK, mock boto3) và bằng chứng `02-storage/storage_tests_pass.png`.
- [x] `src/handler.py` và unit/local tests pass đầy đủ; bằng chứng `01-handler/handler_local_checks.png` (9/9 PASS).
- [x] Docker image build thành công; RIE xử lý invocation qua port `9000` (`04-rie/`: 6/6 case 4×200 + 2×400, 4 PDF kiểm thử, container log/summary, commit `5cd7ffd`). Lưu ý giới hạn: RIE local không chứng minh kết nối AWS/S3 thật.
- [ ] Image được push lên ECR; lưu ảnh Console có repository, tag/digest và region.
- [ ] SAM deploy thành công; Lambda dùng `LabRole`, concurrency 5; API hoạt động.
- [ ] PDF được tạo qua endpoint AWS, tải về và lưu tại `docs/evidence/week2/06-sam/aws_rendered_sample.pdf`; ảnh Console deploy thành công đi kèm.
- [ ] Tất cả tài nguyên mới có đủ ba tags chuẩn; ngoại lệ được ghi lại.
- [ ] Mỗi mốc có commit hash đầy đủ, ảnh/bằng chứng, và được liên kết trong worklog tuần 2.
- [ ] Worklog ghi giờ thực tế của từng thành viên (mỗi người ≥ 8h); báo cáo tuần 2 dẫn chiếu commit/evidence.
