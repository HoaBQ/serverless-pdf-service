# Bàn giao tuần 3: Võ Thành Phát → Bùi Quang Hòa

Cập nhật: tối 22/12/2026. Nhánh: `feat/week3-e2e-iac`.

## Đã xong
- Commit `08d00a1`: smoke test E2E, deploy từ stack sạch `v1.2`, ghi chú dọn tài nguyên.
- Đã chạy trên AWS: image `v1.3` (SigV4), smoke test 5/5, audit 6 hạng mục, đo cold/warm. Evidence trong `docs/evidence/week3/`.
- Thử throttle 60 và 300 request: không có 429, hành vi chặn chưa được kiểm chứng.

## Còn lại
- Rà và merge PR vào `main`.
- Phần của Hòa: benchmark memory, kịch bản demo, khung báo cáo, chụp Billing.
- Cuối phiên: dọn tài nguyên theo `infra/README.md`, End Lab.
