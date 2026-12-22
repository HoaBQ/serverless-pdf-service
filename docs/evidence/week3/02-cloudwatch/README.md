# 02 - CloudWatch Monitoring & Cold/Warm Start (19/12/2026)

- Người thực hiện: Bùi Quang Hòa (`24110213`) | Account: `453958680615` | Region: `us-east-1`
- Log Group: `/aws/lambda/PDFGenService-Generator` | Image tag: `:v1.1`
- Script thu thập: `infra/week3_audit_and_cw.ps1` (`2026-12-19 13:20:05 +07:00`) -> `cw_report_summary.txt`

## Kết quả đo thật trên AWS (`:v1.1`, `1024 MB`)

- **Retention:** `7` ngày (`1 week` trên CloudWatch Console).
- **Structured JSON log:** Đã xác nhận log thực tế trên CloudWatch chứa đủ `event: "pdf_generated"`, `request_id`, `template`, `s3_key`, `render_time_ms`, `file_size_bytes` (`77666`), `sha256` (`c33933ce...1542`).
- **Cold Start (lần gọi đầu sau `update-function-code :v1.1`, `RequestId: 8dbd7647-6603-4a4b-a5de-7454fff75c3b` lúc `06:19:43 UTC`):**
  - `Init Duration`: `3701.66 ms`
  - `Duration`: `1790.41 ms` (`Billed Duration`: `5493 ms`)
  - `render_time_ms`: `920.2 ms` | `Max Memory Used`: `140 MB`
- **Warm Start (4 lần gọi liên tiếp lúc `06:20:23 – 06:20:27 UTC`):**
  - Lần 1 (`cadb74ed...`): `WallMs = 1160`, `render_time_ms = 595.63`, `Duration = 695.38 ms`, `Max Memory Used = 145 MB`
  - Lần 2 (`2b44a39c...`): `WallMs = 1204`, `render_time_ms = 712.63`, `Duration = 750.05 ms`, `Max Memory Used = 147 MB`
  - Lần 3 (`671286dc...`): `WallMs = 1140`, `render_time_ms = 611.14`, `Duration = 650.68 ms`, `Max Memory Used = 147 MB`
  - Lần 4 (`b01d2e66...`): `WallMs = 1101`, `render_time_ms = 615.58`, `Duration = 652.57 ms`, `Max Memory Used = 148 MB`
- **Metrics (tab Monitor trong 1h — gồm cả 4 lần `:v1.0` và 5 lần `:v1.1`):**
  - `Invocations`: `sum = 9` | `Errors`: `max = 0` (`Success rate 100%`) | `Throttles`: `max = 0` | `Concurrent executions`: `max = 1`.

## Ảnh đã lưu trong thư mục

- `cw_log_group_retention.png`: thấy `/aws/lambda/PDFGenService-Generator` và `Retention: 1 week`.
- `cw_structured_and_report.png`: thấy log JSON structured có `request_id` và dòng `REPORT` có `Init Duration: 3701.66 ms` (chụp `13:21:24`).
- `lambda_monitor_metrics.png`: tab Monitor trên Lambda Console (`Invocations: 9`, `Errors: 0`, `Throttles: 0`, chụp `13:23:42`).
- `aws_v1_1_sample.pdf`: PDF mẫu `certificate` (`77666` bytes) do image `:v1.1` sinh ra ở lần Cold Start.

## Rà soát chéo — Võ Thành Phát (24110300)

- Khớp: retention 1 week; log JSON có đủ trường; `REPORT` cold start (`Init 3701.66 ms`, `Duration 1790.41 ms`); 4 warm start khớp `cw_report_summary.txt`; Console `Invocations 9`, `Errors 0`, `Throttles 0`.
- Lưu ý: mục metrics trong `cw_report_summary.txt` chỉ cộng được 6 invocation (2 + 4), ít hơn 9 trên Console; nhiều khả năng do truy vấn khi metric chưa ghi nhận đủ. Lấy số Console.
- Giới hạn: chỉ 1 mẫu cold start và chỉ đo template `certificate`.
