# Vietnamese Fonts (`fonts/`)

Bộ font tiếng Việt mã nguồn mở **Be Vietnam Pro** (giấy phép **SIL Open Font License 1.1**, xem `LICENSE-BeVietnamPro-OFL.txt`), gồm 4 kiểu: Regular, Bold, Italic, BoldItalic (`.ttf`).

- Được nhúng trực tiếp vào Lambda Container Image tại `/usr/share/fonts/custom/` (xem `infra/Dockerfile`) và khai báo bằng `@font-face` trong `src/templates/*.html`.
- Đã kiểm tra phủ đủ toàn bộ nguyên âm có dấu tiếng Việt (Ă Â Đ Ê Ô Ơ Ư và các tổ hợp dấu), dấu gạch ngang `—`, `–` và ký hiệu `₫`.
- Nguồn: https://github.com/google/fonts/tree/main/ofl/bevietnampro
