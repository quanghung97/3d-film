---
type: non-functional
name: non-functional
status: draft
dependencies: []
---

# Non-Functional Requirements — Lifelight MVP

> Nguồn: PRD §10 — nội dung NFR nằm đầy đủ trong file này (độc lập).

## NFR-01 Bảo mật & quyền riêng tư
- Mã hóa journal và dữ liệu sinh khi lưu cloud.
- Bắt buộc opt-in trước khi dùng journal cho cá nhân hóa AI.
- Dữ liệu hồ sơ bên thứ ba cùng mô hình bảo mật user chính.

## NFR-02 Khả dụng & phục hồi
- Hoàn quota Ask tự động khi lỗi AI/server (trong 24h).
- Giữ entitlement qua cài lại/đổi máy nhờ lưu theo tài khoản.

## NFR-03 Hiệu năng
- Điều hướng Home→tính năng tương tác mà không cần offline.
- Màn chi tiết push không tính quota.

## NFR-04 Tuân thủ
- Đáp ứng GDPR và CCPA. Xóa tài khoản → hard delete toàn bộ dữ liệu cá nhân.
- Hiển thị disclaimer pháp lý trước/tại điểm dùng hướng dẫn sức khỏe/tài chính.

## NFR-05 Lưu trữ dữ liệu
- Giữ lịch sử Ask / Letters 30 ngày cho ngữ cảnh AI và xem lại.
- Giữ journal đến khi user xóa (hard delete).
