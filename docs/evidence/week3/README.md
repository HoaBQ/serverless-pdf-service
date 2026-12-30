# Bằng chứng Tuần 3

Lưu bằng chứng cho từng mốc tuần 3 theo `docs/plans/KE_HOACH_CHI_TIET_TUAN_3.md`. Không đưa presigned URL còn hiệu lực, credentials hoặc session token vào repo.

| Mốc | Nội dung | Bằng chứng | Commit |
|---|---|---|---|
| `01-e2e` | Smoke test tự động E2E (5 ca) | 5/5 pass (22/12): `01-e2e/README.md` | `08d00a1cfe0c56ceee8ca7c8ec4fe2064bd7b74a` |
| `02-cloudwatch` | Structured log, Cold/Warm Start AWS (`:v1.1`, đo lại `:v1.3`), Errors/Throttles, Retention 7 ngày | `02-cloudwatch/README.md`, `cw_report_summary.txt`, `cw_report_summary_v1_3.txt`, 3 ảnh Console (`cw_log_group_retention.png`, `cw_structured_and_report.png`, `lambda_monitor_metrics.png`) | `c6143e2b22a75630a2dc73b2e36e9e56fc361a9b` |
| `03-security` | Kiểm tra bảo mật 6 hạng mục | `03-security/README.md`, `security_check_output.txt`, 3 ảnh Console (`s3_block_public_access.png`, `apigw_prod_throttling.png`, `tagging_resources.png`) | `c6143e2b22a75630a2dc73b2e36e9e56fc361a9b` |
| `04-iac` | Deploy một lệnh từ stack sạch | Đạt (22/12, `v1.2` từ stack sạch; cập nhật `v1.3`): `04-iac/README.md` | `08d00a1cfe0c56ceee8ca7c8ec4fe2064bd7b74a` |
| `05-benchmark` | Benchmark memory 4 mức trên AWS (`512/1024/1536/2048 MB` × 3 lần) | Đạt (23/12, 12/12 phép đo, khuyến nghị `1024 MB`): `05-benchmark/README.md`, `benchmark.csv`, `benchmark_terminal.png`, `lambda_benchmark_metrics.png` | `65e5ba164397810f55684f1ad5ea0c1d32d4fc1b` |
| `07-billing` | Chi phí cuối tuần 3 & kiểm tra tài nguyên | Đạt (23/12, `$0.01` MTD / `Used $0 of $50`): `07-billing/README.md`, `billing_cost.png`, `learner_lab_cost.png` | `65e5ba164397810f55684f1ad5ea0c1d32d4fc1b` |
