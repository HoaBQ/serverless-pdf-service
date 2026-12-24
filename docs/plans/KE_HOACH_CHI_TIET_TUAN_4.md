# Kế hoạch Tuần 4 & Kịch bản Video Demo (≤ 10 phút)

* **Học phần:** Điện toán đám mây — Đợt 2, HK1 (2026–2027)
* **Đề tài:** Dịch vụ tạo file PDF tự động với Lambda Container Images (Phase 1)
* **Nhóm:** Bùi Quang Hòa (`24110213`), Võ Thành Phát (`24110300`)
* **Môi trường:** AWS Learner Lab (`us-east-1`, Account `4539-5868-0615`, stack `pdf-gen-service`)

---

## I. Việc cần làm trong Tuần 4

1. Chốt cấu hình bộ nhớ khuyến nghị (`1024 MB` theo kết quả benchmark `docs/evidence/week3/05-benchmark/`).
2. Hoàn thiện Báo cáo tổng (`docs/reports/week4/` từ `KHUNG_BAO_CAO_TONG.md`) và rà soát toàn bộ minh chứng Tuần 1–3.
3. Quay và kiểm tra video demo **tối đa 10 phút** theo kịch bản mục II dưới đây (đảm bảo âm thanh rõ, thấy Account ID, Region, thời gian).
4. Chụp Billing cuối cùng, xuất báo cáo chi phí, sau đó **dọn toàn bộ tài nguyên** theo `infra/README.md` (`delete-stack`, xóa S3 bucket, xóa ECR repo, kiểm tra stack `aws-sam-cli-managed-default`) và bấm **End Lab**.

---

## II. Chuẩn bị trước khi bấm quay (không tính vào 10 phút)

1. Bật AWS Learner Lab (đèn xanh), nạp credentials mới vào PowerShell tại gốc repo `serverless-pdf-service`.
2. Mở sẵn các tab trình duyệt (ẩn tab thừa, phóng to `110–125%` cho dễ đọc chữ):
   - Tab 1: **AWS CloudFormation** → stack `pdf-gen-service` → `Outputs` & `Stack info / Tags`.
   - Tab 2: **Amazon ECR** → repository `pdf-gen-lambda` (thấy image tag `v1.3`).
   - Tab 3: **AWS Lambda** → `PDFGenService-Generator` (`Configuration` & `Monitor`).
   - Tab 4: **Amazon S3** → bucket `pdf-gen-output-24110300` (`Permissions` & thư mục `pdfs/`).
   - Tab 5: **API Gateway** → `pdf-gen-service` → stage `prod` (thấy throttling `5 / 10`).
   - Tab 6: **CloudWatch** → Log group `/aws/lambda/PDFGenService-Generator` (retention `1 week`).
   - Tab 7: **Billing and Cost Management** (thấy `$0.01` MTD / Learner Lab `Used $0 of $50`).
3. Mở sẵn **IDE / VS Code** với các file: `docs/architecture/architecture_diagram_week1.png`, `infra/template.yaml`, `src/handler.py`, `docs/evidence/week3/05-benchmark/benchmark.csv`.
4. Kiểm tra **không lộ** `aws_access_key_id`, `aws_secret_access_key`, `aws_session_token` trên màn hình (đóng khung `AWS Details` / `AWS CLI` trước khi quay).
5. Chuẩn bị thư mục tạm mở PDF vừa sinh: dùng sẵn lệnh `.\infra\week3_smoke_test.ps1 -OutDir "$env:TEMP\demo_e2e"` để gọi thật không làm bẩn `git status`.

---

## III. Kịch bản quay video demo (tổng thời lượng dự kiến `9:30` — giữ dưới `10:00`)

| Mốc thời gian | Phân đoạn | Thao tác trên màn hình | Lời thuyết minh gợi ý (ngắn gọn, tự nhiên) |
| :---: | :--- | :--- | :--- |
| **`0:00 – 0:50`** | **1. Giới thiệu bài toán & nhóm** | Slide/màn hình `README.md` (hoặc trang bìa báo cáo), giới thiệu nhanh tên nhóm, MSSV, đề tài. | *"Chào thầy và các bạn. Nhóm gồm Bùi Quang Hòa (24110213) và Võ Thành Phát (24110300), thực hiện đề tài Dịch vụ tạo PDF tự động từ JSON bằng Lambda Container Image trên AWS Learner Lab. Sản phẩm nhận JSON cùng tên template (`invoice`, `certificate`, `report`), render tiếng Việt bằng WeasyPrint, lưu vào S3 private và trả về presigned URL dùng trong 10 phút."* |
| **`0:50 – 2:10`** | **2. Kiến trúc & IaC (SAM)** | Mở `architecture_diagram_week1.png` (chỉ luồng Client → API Gateway → Lambda Container → S3 → CloudWatch). Chuyển nhanh sang `infra/template.yaml` chỉ các tham số chính: `PackageType: Image`, `LabRole`, `ReservedConcurrentExecutions: 5`, `Rate 5 / Burst 10`, `RetentionInDays: 7`. | *"Kiến trúc đi qua API Gateway HTTP API có giới hạn tốc độ 5 request/s, gọi hàm Lambda đóng gói container image trên ECR dùng WeasyPrint + font Be Vietnam Pro, lưu file vào S3 private và trả URL SigV4 hết hạn sau 600 giây. Toàn bộ hạ tầng khai báo bằng SAM trong `infra/template.yaml`, triển khai tự động qua `infra/week3_deploy.ps1` và tuân thủ ràng buộc Learner Lab: chỉ dùng `us-east-1`, `LabRole`, concurrency ≤ 10."* |
| **`2:10 – 3:10`** | **3. Hạ tầng thực tế trên AWS** | Lướt nhanh Tab 1 (CloudFormation `pdf-gen-service` + Tags), Tab 2 (ECR `v1.3`), Tab 3 (Lambda `1024 MB`, `Timeout 30s`, `LabRole`), Tab 5 (API Gateway throttling `5 / 10`). Đảm bảo góc trên thấy Account `4539-5868-0615`, Region `us-east-1`. | *"Trên Console AWS vùng `us-east-1`, stack `pdf-gen-service` đã gắn đủ 3 tag chuẩn `Project`, `Owner`, `Environment`. Image `v1.3` nằm trên ECR private có bật scan on push. Hàm Lambda cấu hình `1024 MB`, timeout `30s`, dùng `LabRole` có sẵn và reserved concurrency là `5`. Stage `prod` trên API Gateway đặt throttling `5 req/s`, burst `10`."* |
| **`3:10 – 5:45`** | **4. Demo gọi API thật (3 template + 2 ca lỗi)** | Chạy `.\infra\week3_smoke_test.ps1 -OutDir "$env:TEMP\demo_e2e"` trên PowerShell. Trong lúc đợi xong, giải thích 5 ca test. Sau khi hiện bảng `5/5 pass`, lần lượt mở 3 file PDF vừa tải (`e2e_invoice.pdf`, `e2e_certificate.pdf`, `e2e_report.pdf`), zoom nhẹ vào dòng dấu tiếng Việt phức tạp (`Đắk Lắk`, `Nguyễn Thị Ánh Tuyết`...). Mở nhanh 1 file `response_err_bad_template.json` và `response_err_missing_data.json` cho thấy HTTP `400`. | *"Giờ nhóm chạy script smoke test gọi trực tiếp vào endpoint thật của API Gateway. Script kiểm tra đủ 3 template trả về 200, xác nhận presigned URL ký SigV4 đúng `X-Amz-Expires=600`, tải PDF về đối chiếu kích thước và mã SHA-256, đồng thời thử 2 payload lỗi (`template` không tồn tại và thiếu trường `data`). Kết quả pass `5/5`. Mở thực tế 3 file: hóa đơn A4 dọc, chứng chỉ A4 ngang và báo cáo học tập — toàn bộ dấu tiếng Việt hiển thị sắc nét, không lỗi font. Hai ca lỗi trả về HTTP `400` kèm thông báo rõ ràng."* |
| **`5:45 – 7:05`** | **5. Bảo mật S3 & Giám sát CloudWatch** | Tab 4 (S3 `pdf-gen-output-24110300` → mở `Permissions` thấy **Block all public access = On**, mở `pdfs/` thấy file mới vừa tạo, nhắc lifecycle xóa sau 3 ngày). Tab 6 (CloudWatch Log Group `/aws/lambda/PDFGenService-Generator` → mở log stream mới nhất thấy JSON structured log `event: pdf_generated`, `request_id`, `render_time_ms`, `file_size_bytes`, `sha256` và dòng `REPORT`). Lướt qua Tab 3 `Monitor`. | *"File PDF nằm hoàn toàn trong bucket private, bật đủ 4 cờ Block Public Access và tự hết hạn sau 3 ngày để tiết kiệm dung lượng. Người dùng chỉ tải được qua presigned URL SigV4 có hạn 10 phút. Bên CloudWatch, Log Group giữ log 7 ngày; mỗi lần chạy đều ghi log JSON có cấu trúc kèm `request_id`, `s3_key`, `render_time_ms`, `file_size_bytes` và `sha256` để dễ truy vết."* |
| **`7:05 – 8:30`** | **6. Benchmark Memory & Chi phí** | Mở `docs/evidence/week3/05-benchmark/benchmark.csv` (hoặc `README.md` có bảng tổng hợp) và ảnh `lambda_benchmark_metrics.png`. Chuyển sang Tab 7 (Billing Console + Learner Lab `Used $0 of $50`). | *"Nhóm đã benchmark 4 mức memory `512`, `1024`, `1536`, `2048 MB`, mỗi mức gọi 3 lần thật trên AWS. Cả 4 mức đều chỉ dùng tối đa `147 MB` RAM, nhưng tăng memory giúp WeasyPrint chạy nhanh hơn do Lambda cấp vCPU theo RAM. Mức `1024 MB` tối ưu chi phí nhất cho request warm (`0.6675 GB-s/req`, trung bình `667 ms`, nhanh gấp 2,1 lần mức `512 MB`), nên nhóm giữ `1024 MB` làm cấu hình mặc định. Tổng chi phí đến `23/12` trên Billing là `$0.01`, dự báo cả tháng `$0.02`, Learner Lab vẫn hiển thị `Used $0 of $50`."* |
| **`8:30 – 9:30`** | **7. Hạn chế, hướng phát triển & kết thúc** | Mở `docs/reports/week4/KHUNG_BAO_CAO_TONG.md` mục 5 và 8 (hoặc slide kết). | *"Một hạn chế nhóm ghi nhận trung thực là khi thử gửi đồng thời 60 và 300 request vào API Gateway, chưa quan sát được mã `429` dù cấu hình throttling đã đúng `5/10` — do thời gian test ngắn hoặc hành vi bộ giới hạn của môi trường. Sau Phase 1, đề tài có thể phát triển tiếp lên Phase 2 với chữ ký số PDF và mã QR xác minh, Phase 3 thêm hàng đợi sinh chứng chỉ hàng loạt, và hướng nghiên cứu dùng hash/ledger chống giả mạo tài liệu. Cảm ơn thầy và các bạn đã theo dõi!"* |

---

## IV. Mẹo quay nhanh cho gọn đẹp

- Quay ở độ phân giải `1920×1080`, `30 fps`, cắt gọn các đoạn chờ lệnh chạy hoặc `Start Lab` để tổng thời lượng giữ khoảng **`8:30 – 9:45`** (không sát mốc `10:00`).
- **Không** đọc nguyên dòng JSON dài hay code dài; chỉ chỉ vào từ khóa chính và nói ý nghĩa.
- Nếu chạy lệnh `smoke_test` vào `$env:TEMP\demo_e2e` thì nhớ chạy `Remove-Item "$env:TEMP\demo_e2e" -Recurse -Force` sau khi quay xong.
- Kiểm tra lại cả video trước khi nộp: đảm bảo **không** có khoảnh khắc nào lộ credential hay presigned URL còn hạn dài (URL sẽ hết hạn sau 10 phút).
