# 07 - Billing / Chi phí Tuần 2

Chụp lúc 23:05 ngày 15/12/2026.

## Learner Lab (`learner_lab_cost.png`)
- AWSAccountId: `453958680615`, Region: `us-east-1`
- Ngân sách đã dùng: `Used $0 of $50`
- Accumulated lab time: 05:10:00 (310 phút)
- Không có instance EC2 đang chạy

## Cost Explorer (`billing_cost.png`)
- Account ID: `4539-5868-0615`
- Khoảng thời gian: 2026-12-12 đến 2026-12-15, Granularity Monthly
- Total cost `$0.00`, Service count `0`

## Nhận xét
- Cost Explorer và Learner Lab cập nhật chi phí có độ trễ, nên số liệu tại thời điểm chụp có thể chưa phản ánh các request ngày 15/12.
- Tài nguyên Tuần 2 (Lambda, API Gateway, S3, ECR) với số request và dung lượng nhỏ nhiều khả năng nằm trong free tier hoặc chỉ vài xu.
- Sẽ chụp lại Cost Explorer (Granularity Daily) vào ngày kế tiếp và báo cáo chi phí cuối ở Tuần 4.

## Rà soát độc lập (mục 16/12)
- Ngày rà soát: 15/12/2026 (buổi tối) — Người rà soát: Bùi Quang Hòa (`24110213`, trưởng nhóm).
- Đối chiếu 2 ảnh: `learner_lab_cost.png` cho `Used $0 of $50`, lab time 05:10:00, không có EC2 đang chạy; `billing_cost.png` cho Total cost `$0.00` (12/12–15/12, Monthly) — khớp mô tả.
- Ghi chú về độ trễ cập nhật chi phí đúng đắn; kế hoạch chụp lại Daily phù hợp.
- Kết luận: evidence `07-billing` đủ yêu cầu mốc 16/12; đã duyệt.
