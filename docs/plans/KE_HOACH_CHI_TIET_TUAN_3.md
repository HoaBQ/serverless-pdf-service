# KẾ HOẠCH CHI TIẾT TUẦN 3 (WEEK 3 PLAN)
## ĐỀ TÀI: DỊCH VỤ TẠO FILE PDF TỰ ĐỘNG VỚI LAMBDA CONTAINER IMAGES

* **Học phần:** Điện toán đám mây — Đợt 2, HK1 (2026–2027)
* **Nhóm:** Bùi Quang Hòa (`24110213`), Võ Thành Phát (`24110300`)
* **Môi trường:** AWS Learner Lab, mặc định `us-east-1`; chỉ dùng `us-east-1` hoặc `us-west-2`
* **Thời gian:** `18/12/2026` – `24/12/2026`
* **Trạng thái:** Kế hoạch sau khi Tuần 2 hoàn thành (deploy ECR/SAM thành công, commit `b968990`; tổng nhóm 18.0h)

---

## I. MỤC TIÊU VÀ PHẠM VI

Tuần 3 theo đề bài môn học: **tích hợp, bảo mật, monitoring (CloudWatch) và tự động hóa/IaC**. Trên nền đã chạy thật của Tuần 2 (stack `pdf-gen-service`, image `v1.0` trên ECR, bucket `pdf-gen-output-24110300`), đưa hệ thống thành phiên bản hoàn chỉnh có giám sát, có kiểm thử hồi quy tự động và quy trình deploy chạy lại được từ đầu.

Phạm vi Tuần 3:
1. **Tích hợp end-to-end**: kiểm thử hồi quy qua endpoint thật với đủ 3 template + các ca lỗi; xác nhận toàn luồng API Gateway → Lambda → S3 → presigned URL.
2. **Bảo mật**: rà soát quyền S3/Lambda (chỉ `LabRole`, không tạo IAM mới), bucket private, presigned URL TTL 600s, API throttling 5/10, Reserved Concurrency 5; kiểm tra tags đủ 3 giá trị chuẩn trên mọi tài nguyên.
3. **Monitoring CloudWatch**: xác nhận structured logs của Lambda có `request_id`, `template`, `render_time_ms`, `file_size_bytes`, `sha256`; đo Cold/Warm Start thật trên AWS (không phải RIE), đếm lỗi/throttle; Log Group retention 7 ngày.
4. **Tự động hóa/IaC**: gom `infra/template.yaml` + `infra/week2_deploy.ps1` thành quy trình deploy tái lập từ đầu (`sam validate` → build → push ECR → deploy → smoke test); thêm script smoke test tự động và benchmark nhỏ theo mức memory (512/1024/1536/2048 MB) làm đầu vào cho tối ưu chi phí Tuần 4.
5. **Chuẩn bị nộp & Tuần 4**: tổng hợp evidence, soạn báo cáo Tuần 3 (`docs/reports/week3/`), kịch bản demo video ≤ 10 phút.

Ngoài phạm vi (giữ cho Phase 2–3): ký số PDF, QR verification, batch queue, hash/ledger.

### Tiêu chí hoàn thành

- Endpoint `POST /generate-pdf` thật trả 200 cho cả 3 template và 400 cho payload lỗi; kết quả ghi vào evidence `01-e2e/`.
- CloudWatch Log Group `/aws/lambda/PDFGenService-Generator` có log structured, retention 7 ngày; có số liệu Cold/Warm Start, lỗi, throttle thực tế; evidence `02-cloudwatch/`.
- Báo cáo bảo mật ngắn (quyền, public access, TTL, throttle, concurrency, tags) lưu `03-security/`; không có phát hiện nào là "nghiêm trọng chưa xử lý" khi nộp.
- Quy trình deploy một lệnh chạy lại được từ sạch (stack xóa → deploy lại → smoke test pass); script smoke test không cần chỉnh tay; evidence `04-iac/`.
- Bảng benchmark memory (3 lần gọi/mức, ghi render_time_ms và Max Memory Used từ CloudWatch) lưu `05-benchmark/`; khuyến nghị mức memory cho Tuần 4.
- Mỗi mốc có commit hash đầy đủ; worklog ghi giờ thực tế từng thành viên (≥ 8h/SV).

---

## II. LỊCH THỰC HIỆN VÀ CỔNG BẰNG CHỨNG

| Ngày | Công việc và đầu ra | Commit bắt buộc | Bằng chứng lưu trong repo | Điều kiện qua mốc |
|---|---|---|---|---|
| Thứ Sáu `18/12` | Viết script smoke test tự động (`infra/week3_smoke_test.ps1`: 3 template + 2 ca lỗi, lưu `01-e2e/`). Hạng mục rà quyền & bảo mật 6 mục (`03-security/`) gộp thực hiện chung ở phiên Learner Lab ngày `19/12`. | `feat(week3): add smoke test` / `03-security` *(gộp `19/12`)* | `infra/week3_smoke_test.ps1`; `docs/evidence/week3/01-e2e/`; `docs/evidence/week3/03-security/` (đã xong `19/12`). | Smoke test pass 5/5 qua endpoint thật; báo cáo bảo mật đủ 6 hạng mục. |
| Thứ Bảy `19/12` *(Đã xong)* | Hoàn thiện `03-security` (6/6 hạng mục đạt) và `02-cloudwatch`: bổ sung JSON structured log có `request_id` trong `src/handler.py`, fallback AWS CLI trong `infra/week2_deploy.ps1`, viết `infra/week3_audit_and_cw.ps1`, deploy `:v1.1` đo 1 Cold Start + 4 Warm Start thật trên AWS, retention `7` ngày, `Errors=0`, `Throttles=0`. | `feat(week3): add security review and cloudwatch monitoring` | `src/handler.py`, `tests/test_handler.py`, `infra/week3_audit_and_cw.ps1`, `docs/evidence/week3/02-cloudwatch/`, `03-security/`. | Có đủ JSON structured log, Cold/Warm Start đo thật trên AWS, retention 7 ngày và 6 ảnh Console. |
| Chủ Nhật `20/12` | Tự động hóa deploy: chỉnh `infra/week2_deploy.ps1` (hoặc tách `week3_deploy.ps1`) thành quy trình một lệnh: `sam validate` → build (không provenance) → push ECR → `sam deploy` → chạy smoke test; thử nghiệm xóa stack và deploy lại từ đầu *(chạy trên máy có SAM CLI; máy chỉ có AWS CLI dùng fallback update code)*. | `feat(week3): one-command reproducible deploy` | Script cập nhật; `docs/evidence/week3/04-iac/` — ảnh/log `sam validate`, deploy từ sạch, smoke test sau deploy. | Xóa stack → deploy lại bằng một lệnh → smoke test 5/5 pass; không phải sửa tay tham số. |
| Thứ Hai `21/12` | Benchmark memory: deploy lần lượt `LambdaMemoryMB` 512 → 1024 → 1536 → 2048 (script một lệnh), mỗi mức gọi 3 lần, ghi `render_time_ms`, duration/billed time và `Max Memory Used` từ CloudWatch; rút ra mức khuyến nghị. | `feat(week3): memory benchmark on aws` | `docs/evidence/week3/05-benchmark/` — bảng số liệu 4 mức × 3 lần, ảnh CloudWatch duration/memory. | Đủ 12 phép đo thật từ AWS (không phải RIE); có bảng so sánh và mức khuyến nghị kèm lý do. |
| Thứ Ba `22/12` | Tổng hợp evidence tuần 3, cập nhật `docs/evidence/week3/README.md`, worklog; rà `.gitignore` (không commit log lớn/presigned URL); dọn tài nguyên tạm (nếu có), kiểm tra Billing. | `docs(week3): evidence, worklog and cleanup` | `docs/evidence/week3/README.md`; `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_3.md` (tạo từ đầu tuần). | Worklog có đủ buổi với giờ thực tế; billing chụp lại; không có file rác trong git status. |
| Thứ Tư `23/12` | Mở PR tuần 3 vào `main`, review chéo (người không làm mốc đó rà), merge; soạn khung Báo cáo Tuần 3 và kịch bản demo video ≤ 10 phút. | `merge PR tuần 3`; `docs(week3): start week 3 report and demo plan` | PR link/hash trong worklog; `docs/reports/week3/` (khung báo cáo); `docs/plans/KE_HOACH_CHI_TIET_TUAN_4.md` (kịch bản demo). | PR merge sạch; khung báo cáo Tuần 3 + kịch bản demo được cả hai thành viên duyệt. |
| Thứ Năm `24/12` | Dự phòng: xử lý nợ kỹ thuật phát hiện trong tuần (nếu có), chốt danh sách việc còn lại cho tuần 4; dừng Lab, kiểm tra Billing cuối tuần. | `chore(week3): wrap up and finalize week 4 backlog` | Cập nhật worklog + checklist tuần 3; ghi chú backlog tuần 4 trong kế hoạch tuần 4. | Checklist tuần 3 đủ điều kiện qua mốc; backlog tuần 4 được ghi rõ. |

Mỗi ngày gom mã + worklog + evidence vào một commit cuối ngày; ghi hash đầy đủ vào worklog ở lần cập nhật kế tiếp. Không điền giờ dự kiến như giờ đã làm.

---

## III. YÊU CẦU THỜI LƯỢNG VÀ PHỐI HỢP

- Mỗi thành viên dành tối thiểu **8.0 giờ/tuần** (tổng nhóm ≥ **16.0 giờ/tuần**).
- Công việc được điều phối linh hoạt theo tiến độ thực tế trong tuần, giữ nguyên nguyên tắc tách người thực hiện và người rà soát chéo đối với các bằng chứng triển khai và PR.
- Người thực hiện, khung giờ, số giờ thực tế và commit hash được ghi trung thực sau từng buổi vào `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_3.md` (không gán cứng phần việc hay ghi giờ dự kiến trước).

---

## IV. QUY TRÌNH COMMIT VÀ BẰNG CHỨNG

1. Giữ nguyên quy trình Tuần 2: một commit cuối ngày gom mã + worklog + evidence; hash đầy đủ cập nhật ở lần sau.
2. Ảnh CloudWatch phải thấy Log Group, region, timestamp; số liệu benchmark lấy từ CloudWatch Insights/Log (không dùng số RIE).
3. Không commit presigned URL còn hiệu lực, credentials, log thô quá lớn; log trích phần cần thiết vào README evidence.
4. Smoke test là bước bắt buộc cuối mọi lần deploy; fail thì dừng, sửa, chạy lại trước khi ghi evidence.
5. Sau mỗi phiên: dừng Learner Lab, chụp Billing nếu có tạo/xóa tài nguyên.

---

## V. KIỂM SOÁT TAG VÀ CHI PHÍ AWS

- Không tạo tài nguyên mới ngoài stack hiện có; mọi thay đổi qua SAM (`LabRole`, tags chuẩn `Project=PDFGenService`, `Owner=24110213_24110300`, `Environment=Development`).
- Benchmark chỉ đổi `LambdaMemoryMB` qua parameter, không tạo function mới; sau benchmark trả về mức khuyến nghị.
- Log retention giữ 7 ngày; theo dõi Billing sau benchmark (billed GB-s tăng nhẹ là bình thường, ghi nhận số liệu).
- Kết thúc mỗi phiên: dừng Lab; cuối tuần đối chiếu chi phí, ghi vào `07-billing` tuần 3 (tái dùng cấu trúc tuần 2).

---

## VI. CHECKLIST NGHIỆM THU TUẦN 3

- [x] Smoke test tự động 5/5 pass qua endpoint AWS thật (3 template + 2 ca lỗi); evidence `01-e2e/`.
- [x] CloudWatch: log structured xác nhận (`request_id`, `template`, `render_time_ms`, `file_size_bytes`, `sha256`), Cold/Warm Start đo thật trên AWS (`:v1.1`), lỗi/throttle (`0/0`), retention 7 ngày; evidence `02-cloudwatch/`.
- [x] Báo cáo bảo mật 6 hạng mục (quyền `LabRole`, public access, TTL `600`, throttle `5/10`, concurrency `5`, tags 7 ARN) đều đạt; evidence `03-security/`.
- [x] Deploy một lệnh tái lập được từ stack sạch; evidence `04-iac/`.
- [x] Benchmark 4 mức memory × 3 lần đo từ CloudWatch; có bảng + mức khuyến nghị (`1024 MB`); evidence `05-benchmark/`.
- [x] PR tuần 3 review chéo và merge vào `main` (PR #5 `b619db0`, PR #7 `02251ca`).
- [x] Worklog tuần 3 ghi giờ thực tế từng thành viên (≥ 8h/SV); evidence README tổng hợp đầy đủ (`Hòa 8.0h`, `Phát 8.0h`, tổng nhóm `16.0h`).
- [x] Billing cuối tuần được chụp; không có tài nguyên sót ngoài stack (`$0.01` MTD, `Used $0 of $50`, đã thay `learner_lab_cost.png` sạch).
- [x] Báo cáo Tuần 3 (`docs/reports/week3/`) và kịch bản demo video ≤ 10 phút được hai thành viên duyệt. *(Đã viết xong `Bao_Cao_Tuan_3_PDF_Generation_Service.{md,docx,pdf}` và kịch bản demo trong `KE_HOACH_CHI_TIET_TUAN_4.md`; chờ rà soát chéo.)*
