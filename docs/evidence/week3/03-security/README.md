# 03 - Báo cáo kiểm tra bảo mật

- Lần 1 (19/12/2026, `13:19:46 +07:00`): Bùi Quang Hòa (`24110213`), 6 hạng mục.
- Lần 2 (22/12/2026, image `v1.3`): Võ Thành Phát (`24110300`), chạy lại audit, kiểm tra TTL và thử throttle.
- Account: `453958680615` | Region: `us-east-1`
- Log CLI: `security_check_output.txt` (bản mới nhất là lần 22/12; bản 19/12 nằm trong commit `c6143e2`), `throttle_test.txt`.

## Kết quả kiểm tra 6 hạng mục

| STT | Hạng mục | Tiêu chí kiểm tra | Kết quả |
| :---: | :--- | :--- | :--- |
| 1 | Quyền IAM | Chỉ dùng `LabRole`, không tạo IAM User/Role | **Đạt**: `arn:aws:iam::453958680615:role/LabRole` |
| 2 | S3 Private | `Block all public access` bật cả 4 cờ, không policy public | **Đạt** (22/12): 4 cờ đều `true`, không có bucket policy |
| 3 | Presigned URL TTL | `PRESIGNED_TTL=600`, URL có `X-Amz-Expires=600` | **Đạt** (22/12): smoke test 5/5 pass, 4/4 lần gọi audit có `X-Amz-Expires=600` |
| 4 | API Gateway Throttling | Stage `prod`: rate 5, burst 10 | **Đạt về cấu hình** (22/12); chưa quan sát được 429 khi thử tải |
| 5 | Lambda Concurrency | `ReservedConcurrentExecutions` ≤ 10 | **Đạt** (22/12): 5 |
| 6 | Tagging | Đủ `Project`, `Owner`, `Environment` | **Đạt** (22/12): 7 ARN, xác minh qua Stack Tags và CLI |

## Thử throttle (22/12/2026)

Đã gửi 60 và 300 request đồng thời. Cả hai lần đều nhận toàn bộ 400, không có 429. File `throttle_test.txt` lưu lần 300 request. Hành vi chặn chưa được kiểm chứng.

## Ảnh đã lưu (chụp ngày 19/12, stack cũ)

Ảnh minh họa cấu hình tại ngày 19/12. Kết quả ngày 22/12 căn cứ vào log CLI.

- `s3_block_public_access.png`: Block all public access = On, không có bucket policy.
- `apigw_prod_throttling.png`: rate 5, burst 10.
- `tagging_resources.png`: 3 tag của stack `pdf-gen-service`.

## Rà soát chéo: Võ Thành Phát (24110300)

- Lần 1: `LabRole`, Block Public Access, throttle, concurrency và tag khớp với log CLI và ảnh. Riêng TTL chưa được chứng minh vì URL ký SigV2 (`Expires=<epoch>`) và script chấp nhận `expires_in`.
- Đã xử lý (22/12): chuyển sang SigV4, bỏ điều kiện `expires_in`, deploy `v1.3` và kiểm tra lại đạt.