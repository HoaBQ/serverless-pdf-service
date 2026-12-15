# 06 - Deploy SAM stack và kiểm tra API thật

- Thời điểm: 15/12/2026 19:40, 21:38 và 21:53 (UTC+7), Account `453958680615`, Region `us-east-1`
- Người thực hiện: Võ Thành Phát (24110300) | Commit: `b968990de150bd382b5d89643a0a5ea71a3db83a`
- Lệnh: `infra/week2_deploy.ps1` (`sam validate`, `sam deploy`, gọi API, tải PDF)

## Hạ tầng
| Mục | Giá trị |
|---|---|
| Stack | `pdf-gen-service` (`UPDATE_COMPLETE`, tạo lần đầu 19:40) |
| Lambda | `PDFGenService-Generator`, 1024 MB, timeout 30 s, role `LabRole`, reserved concurrency 5 |
| Image | `...pdf-gen-lambda:v1.0`, digest `798c1de2...8a9f` (khớp `CodeSha256` của Lambda) |
| API | `POST /generate-pdf` (API Gateway HTTP API, stage `prod`, throttle 5 rps / burst 10) |
| S3 | `pdf-gen-output-24110300`, prefix `pdfs/` |
| Tags | `Project=PDFGenService`, `Owner=24110213_24110300`, `Environment=Development` |

## Kiểm tra API (template `certificate`)
| Lần gọi | render_time_ms | file_size_bytes | sha256 |
|---|---|---|---|
| 19:41 | 879.2 | 77666 | `c33933ce...1542` |
| 21:38 | 844.57 | 77666 | `c33933ce...1542` |
| 21:54 | 878.84 | 77666 | `c33933ce...1542` |

Kết quả ổn định giữa 3 lần gọi. PDF tải về: `aws_rendered_sample.pdf` (không commit presigned URL, `expires_in` 600 s).

## Ghi chú
- `sam deploy` lần đầu thiếu `--image-repository`; đã thêm vào `week2_deploy.ps1`.
- Tag `Owner` của Lambda, log group và API ban đầu là `2411021324110300` (mất dấu `_`); đã truyền `OwnerTag=24110213_24110300` vào `--parameter-overrides` và deploy lại.
- Sau khi tag `v1.0` đổi digest, Lambda chưa dùng image mới; đã chạy `aws lambda update-function-code` bằng digest.

## Ảnh
- `cfn_stack_outputs.png`, `lambda_config_general.png`, `lambda_config_permissions.png`, `lambda_config_concurrency.png`, `lambda_tags.png`, `s3_pdf_objects.png` (thấy Account ID, Region, giờ)

## Rà soát độc lập (mục 16/12)
- Ngày rà soát: 15/12/2026 (buổi tối) — Người rà soát: Bùi Quang Hòa (`24110213`, trưởng nhóm).
- Đối chiếu README với 6 ảnh Console: stack `pdf-gen-service` `UPDATE_COMPLETE`; Lambda `PDFGenService-Generator` 1024 MB / 30 s / `LabRole` / concurrency 5; image digest `798c1de2...8a9f` khớp `CodeSha256`; API throttle 5 rps / burst 10; bucket `pdf-gen-output-24110300`; 3 tags đúng chuẩn — khớp hết.
- Bảng 3 lần gọi API (879.2 / 844.57 / 878.84 ms, 77666 bytes, cùng `sha256`) nhất quán, kết quả ổn định.
- Ghi chú lỗi đã sửa (`--image-repository` thiếu, tag Owner mất dấu `_`, update-function-code) phản ánh đúng quá trình deploy buổi tối 15/12.
- `aws_rendered_sample.pdf` 77666 bytes khớp `file_size_bytes` trong bảng — bằng chứng PDF render thật từ AWS hợp lệ.
- Kết luận: evidence `06-sam` đầy đủ, nhất quán; đã duyệt.

