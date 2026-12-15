# 05 - Push image lên ECR

- Thời điểm: 15/12/2026 19:38 và 21:37 (UTC+7), Account `453958680615`, Region `us-east-1`
- Người thực hiện: Võ Thành Phát (24110300) | Commit: `b968990de150bd382b5d89643a0a5ea71a3db83a`
- Lệnh: `infra/week2_deploy.ps1` (build `linux/amd64`, không provenance, tag `v1.0`, push ECR)

## Kết quả
| Mục | Giá trị |
|---|---|
| Repository | `453958680615.dkr.ecr.us-east-1.amazonaws.com/pdf-gen-lambda` |
| Tag | `v1.0` |
| Digest hiện tại | `sha256:798c1de2d7f1487387166d658e2ead14fb130d882c3e64042e5a4ea83fc98a9f` |
| Pushed | 2026-12-15 21:37:54 +07:00 |
| Kích thước | ~239 MB |

## Ghi chú
- Lần push đầu (19:38) có digest `653ea8b5...4c7a`. Lần build lại không cache lúc 21:11 kéo base image Lambda Python 3.12 mới (digest `3bceb08f...`, trước đó `7b7d2df5...`), nên tag `v1.0` trỏ sang digest `798c1de2...`.
- Lambda không tự nhận image mới vì `ImageUri` (`:v1.0`) không đổi, nên đã chạy `aws lambda update-function-code` với digest mới. `CodeSha256` của Lambda khớp digest ECR.
- Lần push 21:11 bị timeout mạng ở một layer; chạy lại thì các layer đã push được bỏ qua.

## Ảnh
- `ecr_image_v1_0.png`: repository, tag `v1.0`, digest, ngày push (thấy Account ID, Region, giờ)

## Rà soát độc lập (mục 16/12)
- Ngày rà soát: 15/12/2026 (buổi tối) — Người rà soát: Bùi Quang Hòa (`24110213`, trưởng nhóm).
- Đối chiếu README với ảnh `ecr_image_v1_0.png`: tag `v1.0`, digest `sha256:798c1de2...8a9f`, ngày push `2026-12-15 21:37:54 +07:00`, Account `453958680615`, Region `us-east-1` — khớp.
- Repository/Region/Account ghi trong bảng khớp ảnh Console; kích thước ~239 MB khớp thông tin image local tuần trước.
- Ghi chú digest cũ `653ea8b5...4c7a` (push 19:38) và nguyên nhân build lại (kéo base image mới) hợp lý, có trong log build.
- Kết luận: evidence `05-ecr` đầy đủ, nhất quán; đã duyệt.

