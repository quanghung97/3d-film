---
type: constitution
name: lifelight-constitution
status: approved
version: 1.0
dependencies: []
---

# Lifelight — Constitution

> Ranh giới BẤT BIẾN của Lifelight MVP. Mọi quyết định design về sau phải đối chiếu với các nguyên tắc dưới đây. Nguồn: PRD §1/§6/§11 (đã migrate nguyên tắc vào file này — đọc độc lập).

## Principles

### PRIN-001 — Vệ đà (Jyotish), không phải Tây phương

Mọi luận giải dựa trên chiêm tinh Vệ đà (Jyotish), không dùng nền chiêm tinh Tây phương.

**Rationale:** Đây là điểm khác biệt cấp danh mục của sản phẩm, không chỉ là feature.

**Application:** Khi thêm bề mặt luận giải mới (chat, cảnh báo, lifestyle, synastry), luôn xuất phát từ engine Vedic; không mượn khung Tây phương.

### PRIN-002 — Bản thân đi trước, monetization phía sau

User mới nhận giá trị về chính họ (Summary — tổng quan lá số, hiển thị lần đầu vào Home) trước khi bị yêu cầu trả tiền hoặc đọc về người khác.

**Rationale:** Giải mâu thuẫn định vị "khám phá bản thân" và là cơ chế chuyển đổi Free→Pro chính.

**Application:** Không đặt paywall chặn trước khi user trải nghiệm giá trị cá nhân đầu tiên.

### PRIN-003 — Journal là dữ liệu hạng nhất

Cuộc sống do user tự ghi lại (journal) là dữ liệu hạng nhất, luôn truy cập được bất kể trạng thái mở khóa chiêm tinh.

**Rationale:** Journal là động cơ giữ chân và bề mặt suy ngẫm; tạo vòng lặp journal ↔ luận giải.

**Application:** Không khóa journal sau paywall; journal dùng được ở cả Journal mode và Life map mode.

### PRIN-004 — Giờ sinh chính xác mới mở khóa chiêm tinh

User chưa xác minh giờ sinh không nhận luận giải lá số đầy đủ; phải qua rectification hoặc nhập giờ chính xác.

**Rationale:** Độ chính xác Vedic phụ thuộc giờ sinh; tránh luận giải sai lệch.

**Application:** Fallback Journal mode cho user chưa có giờ sinh, không ép giờ trưa tạm.

### PRIN-005 — Nội dung là tham khảo, không phải tư vấn chuyên nghiệp

Hướng dẫn sức khỏe, tâm lý và tài chính luôn được định khung là thông tin tham khảo.

**Rationale:** Tuân thủ pháp lý (GDPR/CCPA) và an toàn người dùng.

**Application:** Hiển thị disclaimer tại onboarding và tại điểm dùng; với khủng hoảng nhạy cảm, AI trả lời chung và hướng chuyên gia.

### PRIN-006 — Dữ liệu cá nhân nhạy cảm được bảo vệ

Ngày/giờ/nơi sinh và journal là dữ liệu nhạy cảm: mã hóa khi lưu; AI đọc journal cần opt-in rõ ràng.

**Rationale:** Quyền riêng tư là yêu cầu cốt lõi; dữ liệu bên thứ ba cùng mô hình bảo mật.

**Application:** Mọi tính năng chạm journal/birth data phải mã hóa; không dùng journal cho AI khi chưa opt-in.

### PRIN-007 — Giao dịch minh bạch và có thể hoàn

Mọi tiêu/nạp/hoàn subscription ghi 1 giao dịch kiểm toán; lỗi hệ thống sau khi trừ phải hoàn tự động.

**Rationale:** Niềm tin vào tiền ảo trả theo lượt; tránh mất tiền do lỗi.

**Application:** Hoàn trong 24h, idempotent chống hoàn kép; out of MVP scope, giữ theo account.

### PRIN-008 — Entitlement gắn tài khoản

Quyền lợi gói và entitlement snapshot gắn tài khoản, giữ qua cài lại app / đổi máy.

**Rationale:** Người dùng mobile đổi thiết bị thường xuyên; không được mất quyền đã mua.

**Application:** Restore purchase theo account; drop gói giữ nguyên dữ liệu.

## What this project will NEVER do

- KHÔNG trở thành app tử vi cung hoàng đạo Tây phương.
- KHÔNG đẩy feed dự đoán một chiều không có input người dùng.
- KHÔNG dùng điểm số % cho synastry (luôn là văn bản chi tiết).
- KHÔNG thay thế tư vấn y tế/tâm lý/tài chính chuyên nghiệp.
- KHÔNG dùng journal cho AI khi user chưa opt-in.
