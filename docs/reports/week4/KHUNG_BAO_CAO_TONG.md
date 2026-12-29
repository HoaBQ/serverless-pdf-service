# Báo cáo tổng: Serverless PDF Generation Service (khung nháp)

Nhóm: Bùi Quang Hòa (`24110213`), Võ Thành Phát (`24110300`)

## 1. Bài toán và mục tiêu
Sinh PDF (hóa đơn, chứng chỉ, báo cáo) từ JSON bằng Lambda Container Image.

## 2. Kiến trúc
API Gateway (HTTP API) → Lambda (image trên ECR) → S3 private → presigned URL (SigV4, 600 s).

## 3. Triển khai
Template SAM `infra/template.yaml`, deploy một lệnh `infra/week3_deploy.ps1`.

## 4. Kiểm thử
Smoke test qua endpoint thật: 3 template + 2 ca lỗi, 5/5 pass (`evidence/week3/01-e2e/`).

## 5. Bảo mật
`LabRole`, S3 Block Public Access, throttle 5/10, Reserved Concurrency 5, tag chuẩn.
Hạn chế: thử 60 và 300 request không thấy 429, chưa kiểm chứng được hành vi chặn.

## 6. Giám sát
Structured log, retention 7 ngày, số liệu cold/warm (`evidence/week3/02-cloudwatch/`).

## 7. Hiệu năng và chi phí
Đo benchmark thật trên AWS (`23/12/2026`, template `certificate`, `infra/week3_benchmark.ps1`, chi tiết tại `docs/evidence/week3/05-benchmark/`):

| Memory (MB) | Cold Duration (ms) | Warm Duration TB (ms) | Warm Render TB (ms) | Warm GB-s TB | Max Memory Used |
|---:|---:|---:|---:|---:|---:|
| `512` | `2569.41` | `1406.62` | `1352.91` | `0.7037` | `147 MB` |
| `1024` | `1244.58` | `666.82` | `625.60` | **`0.6675`** | `147 MB` |
| `1536` | `857.20` | `475.39` | `435.64` | `0.7140` | `147 MB` |
| `2048` | `761.68` | `399.26` | `356.42` | `0.8000` | `147 MB` |

- **Mức khuyến nghị:** giữ **`1024 MB`** (chi phí Warm thấp nhất `0.6675 GB-s/req`, nhanh gấp `2.11×` so với `512 MB`). Có thể cân nhắc `1536 MB` nếu ưu tiên độ trễ thấp hơn (`475 ms`, tăng ~`7%` GB-s).
- **Chi phí thực tế (đến `23/12/2026`):** `Month-to-date cost $0.01`, dự báo cả tháng `$0.02`, Learner Lab `Used $0 of $50` (`docs/evidence/week3/07-billing/`).

## 8. Kết luận và hướng phát triển
Hệ thống Phase 1 đáp ứng đầy đủ luồng API Gateway → Lambda Container (WeasyPrint tiếng Việt) → S3 private (SigV4 presigned URL 600s) → CloudWatch JSON logs, có IaC tái lập và chi phí rất thấp (`$0.01` MTD). Hướng Phase 2–3: ký số PDF, mã QR xác minh, hàng đợi batch queue và cơ chế hash/ledger chống giả mạo.
