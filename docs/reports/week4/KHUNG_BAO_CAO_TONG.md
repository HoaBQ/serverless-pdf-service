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
[Chờ kết quả benchmark: bảng 4 mức memory, mức khuyến nghị và lý do]

## 8. Kết luận và hướng phát triển
[Viết sau khi có mục 7] Hướng Phase 2–3: ký số PDF, QR, batch queue.
