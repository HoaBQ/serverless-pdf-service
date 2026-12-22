# 04 - Deploy một lệnh từ stack sạch (22/12/2026)

- Người thực hiện: Võ Thành Phát (`24110300`) | Account: `453958680615` | Region: `us-east-1`
- Lệnh: `.\infra\week3_deploy.ps1 -Clean`
- Công cụ: Docker `29.10.1`, SAM CLI `1.175.0`

| Bước | Kết quả |
|---|---|
| sam validate | Template hợp lệ |
| docker build, push ECR | Tag `v1.2`, digest `sha256:61d3bb07e73926829c9548575dc5268cdfb243c144689f5176b711047c1b9062` |
| Xóa stack cũ | `pdf-gen-service` đã xóa |
| sam deploy | Tạo mới 5 tài nguyên lúc `13:06`, `CREATE_COMPLETE` |
| API mới | `https://4bf2g6eo9f.execute-api.us-east-1.amazonaws.com/prod/generate-pdf` |
| Smoke test sau deploy (`13:06:55`) | 5/5 pass (`smoke/`) |

Bucket S3 và repository ECR nằm ngoài stack nên được giữ lại.

## Ảnh và log

- `stack_before_delete.png`: stack tạo ngày `15/12` (Stack ID `b87d31a0-...`).
- `stack_after_deploy.png`: stack mới, Stack ID và Created time khác ảnh trước.
- `deploy_*.txt`: transcript của lần chạy.

## Cập nhật image `v1.3` (22/12/2026, `22:25:31 - 22:27:17`)

Lệnh: `.\infra\week3_deploy.ps1 -Tag v1.3 -OutDir docs\evidence\week3\04-iac\v1.3` (không `-Clean`, cập nhật stack đang có).

| Bước | Kết quả |
|---|---|
| docker build, push ECR | Tag `v1.3`, digest `sha256:469145c612ba3aa55cf013bc9f18b86a3e32175eb2269f295912b5f0369e9129` |
| sam deploy | `Modify` Lambda và HTTP API, cập nhật thành công |
| API | Giữ nguyên `https://4bf2g6eo9f.execute-api.us-east-1.amazonaws.com/prod/generate-pdf` |
| Smoke test (`22:27:17`) | 5/5 pass (`v1.3/smoke/`) |
