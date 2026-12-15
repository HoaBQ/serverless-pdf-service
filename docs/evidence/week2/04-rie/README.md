# Bằng chứng kiểm thử RIE — 15/12/2026

Người thực hiện: Võ Thành Phát (`24110300`). Thời điểm chạy: `15/12/2026 14:49–14:51 (UTC+07:00)`.

## Cách chạy

```powershell
.\infra\week2_rie_test.ps1 -Build
```

Script build image `pdf-gen-lambda:week2` (`linux/amd64`, base `public.ecr.aws/lambda/python:3.12`, build 79 s), chạy container với Lambda Runtime Interface Emulator ở cổng `9000 -> 8080`, rồi gọi 6 request tới `http://localhost:9000/2015-03-31/functions/function/invocations`. Credentials Learner Lab (account `453958680615`) nằm trong biến môi trường của PowerShell nên request hợp lệ upload được lên S3 thật (`pdf-gen-output-24110300`).

## Kết quả (`rie_summary.txt`)

| Case | Mong đợi | Thực tế | Pass | Wall (ms) | Render (ms) | Kích thước (byte) |
|---|---:|---:|:---:|---:|---:|---:|
| invoice_cold | 200 | 200 | ✔ | 2445 | 122.37 | 22119 |
| certificate | 200 | 200 | ✔ | 1315 | 184.82 | 77666 |
| report | 200 | 200 | ✔ | 708 | 98.51 | 23488 |
| invoice_warm | 200 | 200 | ✔ | 739 | 101.14 | 22119 |
| err_bad_template | 400 | 400 | ✔ | 27 | | |
| err_missing_data | 400 | 400 | ✔ | 38 | | |

- Cold start: request đầu (invoice) mất 2445 ms tổng; log RIE ghi `INIT REPORT durationMs: 328.975`. Request invoice thứ hai (warm) chỉ 739 ms.
- `sha256` của `invoice_cold` và `invoice_warm` giống nhau (`42b50d19…2e322c`), khớp với `rie_container.log`.
- Hai request lỗi trả đúng 400: template không hợp lệ (`nope`) và thiếu `data`.

## Kiểm tra PDF

Mở/trích văn bản 4 file PDF trong thư mục này: mỗi file 1 trang A4 (certificate nằm ngang), font Be Vietnam Pro được nhúng, dấu tiếng Việt hiển thị đúng, không bị ngắt trang.

## File trong thư mục

- `response_*.json`: response từng case (presigned URL đã thay bằng `<redacted>`).
- `rie_*.pdf`: PDF tải về từ S3 qua presigned URL.
- `rie_summary.txt`, `rie_container.log`: bảng kết quả và log container.

## Giới hạn

- RIE chạy cục bộ nên **không chứng minh** API Gateway, Lambda hay quyền LabRole thật; các phần này kiểm tra ở mốc `05-ecr`/`06-sam`.
- Dòng `Memory Size: 3008 MB / Max Memory Used: 3008 MB` trong `rie_container.log` là giá trị mặc định của RIE, **không** phải mức bộ nhớ thực tế; số liệu bộ nhớ thật lấy từ CloudWatch sau khi deploy.
- Không lưu credentials, session token hoặc presigned URL còn hiệu lực trong thư mục này.

Commit: điền hash sau khi commit.
