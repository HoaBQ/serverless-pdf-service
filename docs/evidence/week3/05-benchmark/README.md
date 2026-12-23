# 05 - Benchmark Memory trên AWS Lambda

- Ngày chạy: `23/12/2026` (`09:05 +07:00`) — Người chạy: Bùi Quang Hòa (`24110213`)
- Account: `453958680615` | Region: `us-east-1` | Function: `PDFGenService-Generator` (`Timeout: 30s`, trả về `1024 MB` sau benchmark)
- Payload: `tests/sample_certificate.json` (template `certificate`, 12 phép đo thật bằng `infra/week3_benchmark.ps1`)
- Bằng chứng: `benchmark.csv`, `benchmark_terminal.png`, `lambda_benchmark_metrics.png`

## Bảng tổng hợp theo mức memory (mỗi mức 3 lần: Run 1 Cold Start, Run 2–3 Warm Start)

| Memory (MB) | InitMs (Run 1) | Cold Duration (ms) | Warm Duration TB (ms) | Warm Render TB (ms) | Warm Billed TB (ms) | Warm GB-s TB | Tổng GB-s (3 lần) | Max Memory Used |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `512` | `1057.23` | `2569.41` | `1406.62` | `1352.91` | `1407.5` | `0.7037` | `3.2210` | `147 MB` |
| `1024` | `1651.23` | `1244.58` | `666.82` | `625.60` | `667.5` | **`0.6675`** | `4.2310` | `147 MB` |
| `1536` | `1078.85` | `857.20` | `475.39` | `435.64` | `476.0` | `0.7140` | `4.3335` | `147 MB` |
| `2048` | `1136.14` | `761.68` | `399.26` | `356.42` | `400.0` | `0.8000` | `5.3960` | `147 MB` |

Chi tiết đủ 12 dòng nằm trong `benchmark.csv`.

## Đối chiếu CloudWatch Monitor (`lambda_benchmark_metrics.png`, cửa sổ `1h`, UTC)

- `Invocations [sum: 12]`
- `Duration`: `Minimum [379]` ms, `Average [1,354]` ms, `Maximum [3,627]` ms *(tương khớp với `BilledMs` trong CSV: min `380`, avg `1355.0`, max `3627` ms)*
- `Errors [max: 0]`, `Success rate [min: 100%]`, `Throttles [max: 0]`, `Concurrent executions [max: 1]`

## Phân tích & khuyến nghị cho Tuần 4

- Cả 4 mức đều chỉ dùng tối đa `147 MB` RAM (`140 MB` Run 1, `145 MB` Run 2, `147 MB` Run 3). Tốc độ tăng theo memory vì Lambda cấp vCPU tỷ lệ thuận với memory (WeasyPrint chủ yếu CPU-bound khi render HTML/font tiếng Việt).
- **`1024 MB` là mức khuyến nghị mặc định** (giữ nguyên `infra/template.yaml`): chi phí Warm thấp nhất (`0.6675 GB-s/req`), nhanh gấp `2.11×` so với `512 MB` (`666.82 ms` so với `1406.62 ms`).
- Nếu ưu tiên giảm độ trễ hơn chi phí, `1536 MB` rút Warm xuống `475.39 ms` (`-28.7%`) nhưng chi phí Warm tăng nhẹ khoảng `7.0%` (`0.7140 GB-s/req`).
- `2048 MB` chỉ nhanh hơn `1536 MB` thêm khoảng `16%` nhưng chi phí Warm tăng lên `0.8000 GB-s/req` (`+19.9%` so với `1024 MB`), không tối ưu về chi phí.
