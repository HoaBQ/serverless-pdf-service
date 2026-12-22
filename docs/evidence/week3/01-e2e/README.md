# 01 - Smoke test E2E qua API Gateway (22/12/2026)

- Người thực hiện: Võ Thành Phát (`24110300`) | Account: `453958680615` | Region: `us-east-1`
- Script: `infra/week3_smoke_test.ps1` | Chạy lúc `22:34:34 +07:00` trên image `v1.3` (API `4bf2g6eo9f`)
- Kiểm tra mỗi ca 200: TTL trong presigned URL, kích thước và SHA-256 của PDF tải về.

| Ca | Kỳ vọng | Kết quả | WallMs | RenderMs | Bytes |
|---|---:|---:|---:|---:|---:|
| invoice | 200 | 200 | 3760 | 630.18 | 22119 |
| certificate | 200 | 200 | 1736 | 843.5 | 77666 |
| report | 200 | 200 | 948 | 458.72 | 23488 |
| err_bad_template | 400 | 400 | 537 | - | - |
| err_missing_data | 400 | 400 | 577 | - | - |

**5/5 pass.** WallMs đo tại máy client, không phải số Duration của CloudWatch. Log: `smoke_summary.txt`; response đã che presigned URL.
