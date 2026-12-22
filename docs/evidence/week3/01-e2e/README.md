# 01 - Smoke test E2E qua API Gateway (22/12/2026)

- Người thực hiện: Võ Thành Phát (`24110300`) | Account: `453958680615` | Region: `us-east-1`
- Script: `infra/week3_smoke_test.ps1` | Chạy lúc `12:55:21 +07:00` trên stack cũ (API `f62e0ubg28`)
- Kiểm tra mỗi ca 200: TTL trong presigned URL, kích thước và SHA-256 của PDF tải về.

| Ca | Kỳ vọng | Kết quả | WallMs | RenderMs | Bytes |
|---|---:|---:|---:|---:|---:|
| invoice | 200 | 200 | 4043 | 600.96 | 22119 |
| certificate | 200 | 200 | 1968 | 789.19 | 77666 |
| report | 200 | 200 | 1118 | 435.39 | 23488 |
| err_bad_template | 400 | 400 | 591 | - | - |
| err_missing_data | 400 | 400 | 573 | - | - |

**5/5 pass.** WallMs đo tại máy client, không phải số Duration của CloudWatch. Log: `smoke_summary.txt`; response đã che presigned URL.
