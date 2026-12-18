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
5. **Chuẩn bị Tuần 4**: tổng hợp evidence, khung báo cáo tổng, kịch bản demo video ≤ 10 phút.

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
| Thứ Sáu `18/12` | Viết script smoke test tự động (`infra/week3_smoke_test.ps1`): gọi endpoint thật với 3 template + 2 ca lỗi, so sánh status/`sha256`, tải PDF; chạy sau deploy. Rà quyền & bảo mật: kiểm tra bucket policy/public access block, quyền LabRole, TTL, throttle, concurrency; soạn báo cáo bảo mật ngắn. | `feat(week3): add smoke test and security review` | `infra/week3_smoke_test.ps1`; `docs/evidence/week3/01-e2e/` (kết quả 5 ca); `docs/evidence/week3/03-security/` (báo cáo + ảnh). | Smoke test pass 5/5 qua endpoint thật; báo cáo bảo mật liệt kê đủ 6 hạng mục kiểm tra với kết quả từng mục. |
| Thứ Bảy `19/12` | CloudWatch monitoring: xác nhận format log structured hiện tại, bổ sung log cần thiết nếu thiếu; đo Cold/Warm Start thật (deploy image mới hoặc xóa/recreate function để ép cold), thống kê lỗi/throttle; cấu hình/ghi nhận retention 7 ngày. | `feat(week3): add cloudwatch monitoring evidence` | `docs/evidence/week3/02-cloudwatch/` — ảnh log stream, metric lỗi/throttle, bảng cold/warm. | Có ít nhất 1 cold start và 3 warm start đo được trên AWS với số ms cụ thể; retention 7 ngày hiển thị trong ảnh. |
| Chủ Nhật `20/12` | Tự động hóa deploy: chỉnh `infra/week2_deploy.ps1` (hoặc tách `week3_deploy.ps1`) thành quy trình một lệnh: `sam validate` → build (không provenance) → push ECR → `sam deploy` → chạy smoke test; thử nghiệm xóa stack và deploy lại từ đầu. | `feat(week3): one-command reproducible deploy` | Script cập nhật; `docs/evidence/week3/04-iac/` — ảnh/log `sam validate`, deploy từ sạch, smoke test sau deploy. | Xóa stack → deploy lại bằng một lệnh → smoke test 5/5 pass; không phải sửa tay tham số. |
| Thứ Hai `21/12` | Benchmark memory: deploy lần lượt `LambdaMemoryMB` 512 → 1024 → 1536 → 2048 (script một lệnh), mỗi mức gọi 3 lần, ghi `render_time_ms`, duration/billed time và `Max Memory Used` từ CloudWatch; rút ra mức khuyến nghị. | `feat(week3): memory benchmark on aws` | `docs/evidence/week3/05-benchmark/` — bảng số liệu 4 mức × 3 lần, ảnh CloudWatch duration/memory. | Đủ 12 phép đo thật từ AWS (không phải RIE); có bảng so sánh và mức khuyến nghị kèm lý do. |
| Thứ Ba `22/12` | Tổng hợp evidence tuần 3, cập nhật `docs/evidence/week3/README.md`, worklog; rà `.gitignore` (không commit log lớn/presigned URL); dọn tài nguyên tạm (nếu có), kiểm tra Billing. | `docs(week3): evidence, worklog and cleanup` | `docs/evidence/week3/README.md`; `docs/worklogs/NHAT_KY_CONG_VIEC_TUAN_3.md` (tạo từ đầu tuần). | Worklog có đủ buổi với giờ thực tế; billing chụp lại; không có file rác trong git status. |
| Thứ Tư `23/12` | Mở PR tuần 3 vào `main`, review chéo (người không làm mốc đó rà), merge; bắt đầu khung Báo cáo tổng (tuần 4) và kịch bản demo video ≤ 10 phút. | `merge PR tuần 3`; `docs(week3): start final report and demo plan` | PR link/hash trong worklog; `docs/reports/week4/` (khung); `docs/plans/KE_HOACH_CHI_TIET_TUAN_4.md` (nháp kịch bản demo). | PR merge sạch; khung báo cáo + kịch bản demo được cả hai thành viên duyệt. |
| Thứ Năm `24/12` | Dự phòng: xử lý nợ kỹ thuật phát hiện trong tuần (nếu có), chốt danh sách việc còn lại cho tuần 4; dừng Lab, kiểm tra Billing cuối tuần. | `chore(week3): wrap up and finalize week 4 backlog` | Cập nhật worklog + checklist tuần 3; ghi chú backlog tuần 4 trong kế hoạch tuần 4. | Checklist tuần 3 đủ điều kiện qua mốc; backlog tuần 4 được ghi rõ. |

Mỗi ngày gom mã + worklog + evidence vào một commit cuối ngày; ghi hash đầy đủ vào worklog ở lần cập nhật kế tiếp. Không điền giờ dự kiến như giờ đã làm.

---

## III. PHÂN CÔNG VÀ GIỜ DỰ KIẾN

Mỗi thành viên tối thiểu 8 giờ/tuần. Người làm và giờ thực tế ghi trung thực vào worklog sau mỗi buổi.

| Thành viên | Trọng tâm tuần 3 | Phân bổ dự kiến | Tổng dự kiến |
|---|---|---|---:|
| Bùi Quang Hòa (`24110213`) — Trưởng nhóm | Báo cáo bảo mật (03); giám sát CloudWatch + đo cold/warm (02); chuẩn hóa deploy một lệnh (04); review chéo PR; khung báo cáo tổng + kịch bản demo. | `18/12` `19:30–21:30` rà quyền + báo cáo bảo mật (2.0h); `19/12` `19:30–22:00` CloudWatch + đo cold/warm (2.5h); `20/12` `19:30–21:00` chuẩn hóa deploy (1.5h); `23/12` `19:30–21:00` khung báo cáo tổng + demo (1.5h); `24/12` `19:30–20:30` wrap-up + backlog (1.0h). | 8.5h |
| Võ Thành Phát (`24110300`) | Smoke test tự động + chạy E2E (01); benchmark memory trên AWS (05); thử nghiệm xóa stack/deploy lại; tổng hợp evidence + worklog; dọn tài nguyên/billing. | `18/12` `19:30–22:00` viết smoke test + chạy E2E (2.5h); `21/12` `19:30–22:00` benchmark 4 mức memory (2.5h); `20/12` phối hợp thử deploy từ sạch (1.5h); `22/12` `19:30–21:30` evidence + worklog + billing (2.0h); `23/12` review PR (0.5h). | 9.0h |

Nguyên tắc phối hợp: SV2 viết script, SV1 rà bảo mật/log — tách vai để phần "người thứ hai rà soát" tiếp tục có giá trị như Tuần 2. Khung giờ trên là dự kiến; ghi thực tế vào worklog, không điền khung giờ dự kiến như giờ đã làm.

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

- [ ] Smoke test tự động 5/5 pass qua endpoint AWS thật (3 template + 2 ca lỗi); evidence `01-e2e/`.
- [ ] CloudWatch: log structured xác nhận, cold/warm start đo thật trên AWS, lỗi/throttle ghi nhận, retention 7 ngày; evidence `02-cloudwatch/`.
- [ ] Báo cáo bảo mật 6 hạng mục (quyền, public access, TTL, throttle, concurrency, tags) đều có kết quả; evidence `03-security/`.
- [ ] Deploy một lệnh tái lập được từ stack sạch; evidence `04-iac/`.
- [ ] Benchmark 4 mức memory × 3 lần đo từ CloudWatch; có bảng + mức khuyến nghị; evidence `05-benchmark/`.
- [ ] PR tuần 3 review chéo và merge vào `main`.
- [ ] Worklog tuần 3 ghi giờ thực tế từng thành viên (≥ 8h/SV); evidence README tổng hợp đầy đủ.
- [ ] Billing cuối tuần được chụp; không có tài nguyên sót ngoài stack.
- [ ] Khung báo cáo tổng (tuần 4) và kịch bản demo video ≤ 10 phút được hai thành viên duyệt.
