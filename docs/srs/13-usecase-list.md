---
type: usecase-list
name: usecase-list
status: draft
---

> Danh sách Epic/UC **độc lập** (migrate từ `UseCase/ba-usecase-list-gen.md`).

Version: 1.1.0
Author: Phuongdt1
Last Updated: 2026-07-02
Description: Danh sách Epics và Use Case tổng hợp cho Lifelight MVP, phân tích qua 7 nhóm use case từ PRD v2.1, ERD v1.3 và kết quả khơi gợi (req_brainstormed).

# TÀI LIỆU DANH SÁCH USE CASE (TỔNG HỢP) — Lifelight MVP

> Nguồn: [01-overview.md](01-overview.md) (FR-01→FR-15), [erd-lifelight.md](../design/04-database-spec.md), [permission-matrix-lifelight.md](09-permission-matrix.md).
> Actor (chuẩn hoá): **U0** chưa đăng nhập · **User** (đã đăng nhập, mọi gói) · **User Pro/Lifetime** · **The Priest (AI)** · **System/Scheduler** · **Chuyên gia Jyotish** (gián tiếp).

## 1. Change Log

| Version | Ngày cập nhật | Người thực hiện | Nội dung cập nhật chi tiết |
|---|---|---|---|
| 1.0 | 2026-07-02 | Agent | Phân tích và tạo mới danh sách Use Case từ PRD v2.1 (FR-01→FR-15) + ERD v1.3 |
| 1.1 | 2026-07-02 | Agent | Epic 1 thêm Xóa tài khoản + Restore purchase; Epic 2 dùng danh sách mối quan tâm từ khơi gợi (không cứng số 7); Epic 3 thêm Đổi phương án giờ sinh miễn phí; Epic 4 thêm khóa PIN journal; bỏ cột "Thuộc Nhóm" |
| 1.2 | 2026-07-02 | Agent | Thêm Epic 3b — Xem luận giải Life map theo lĩnh vực & ngày/tuần/tháng/năm (FR-05b) |

## 2. Danh sách Epics và Use Case chi tiết

### Epic 1: Tài khoản & Truy cập
**Ý nghĩa Epic:** Đăng ký/đăng nhập, quản lý chế độ truy cập (Journal ↔ Life map). Bám FR-01.

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 1.1 | Đăng ký tài khoản | U0 | Apple/Google/email (FR-01.1) |
| 1.2 | Đăng nhập | U0 | |
| 1.3 | Vào Journal mode | User | Khi chưa xác minh giờ sinh (FR-01.2, FR-05) |
| 1.4 | Vào Life map mode | User | Sau xác minh giờ sinh / rectification Applied (FR-01.3) |
| 1.5 | Đăng xuất | User | |
| 1.6 | Xóa tài khoản | User | Xóa account + dữ liệu (GDPR/CCPA — NFR-04); cần xác nhận |
| 1.7 | Restore purchase | User | Khôi phục entitlement/gói qua IAP khi cài lại/đổi máy (NFR-02.2) |

### Epic 2: Onboarding & Dữ liệu sinh
**Ý nghĩa Epic:** Luồng onboarding bắt buộc, thu thập dữ liệu sinh, chọn mối quan tâm. Bám FR-02, FR-14.

> **Mối quan tâm onboarding MVP (5 chip):** vận hạn & sức khỏe · người yêu/đối tác · sự nghiệp · tài chính · tâm linh. *(Gia đình, phong thủy/yoga → Phase 2.)*

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 2.1 | Hoàn thành onboarding | User | Không được skip (FR-02.3) |
| 2.2 | Nhập nơi sinh (autocomplete + timezone) | User | Suy timezone tự động (FR-02.1/2) |
| 2.3 | Nhập ngày/giờ sinh | User | Giờ sinh quyết định nhánh mode (FR-01) |
| 2.4 | Chọn mối quan tâm ưu tiên | User | Danh sách mối quan tâm từ khơi gợi; nhắm aha moment Free (FR-02.5) |
| 2.5 | Xem dữ liệu sinh | User | Read-only sau onboarding (FR-02.4) |
| 2.6 | Chấp nhận T&C + disclaimer | User | Consent (FR-14.1/2) |

### Epic 3: Rectification
**Ý nghĩa Epic:** Tìm giờ sinh qua AI hỏi-đáp, mở khóa Life map. Bám FR-03.

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 3.1 | Bắt đầu rectification từ Home | User | Lần đầu miễn phí (FR-03.1/5) |
| 3.2 | Nhập sự kiện đời sống cho rectification | User | Đầu vào cho AI (FR-03.2) |
| 3.3 | Nhận nhiều phương án giờ sinh | User + System | Hệ thống trả nhiều option (FR-03.3) |
| 3.4 | Áp dụng phương án giờ sinh | User | Mở khóa Life map (FR-03.4); chuyển mode |
| 3.5 | Đổi sang phương án giờ sinh khác | User | **Miễn phí trong cửa sổ 2 ngày** (ngày áp dụng đầu = ngày 0, đến hết ngày 2); hết hạn phải rectify lại (FR-03.8/9) |
| 3.6 | Bỏ qua phương án | User | Không áp dụng (FR-03.4) |
| 3.7 | Rectification lần 2+ (trừ quota re-rect) | User | Chạy lại rectify tiêu quota re-rect (FR-03.6) |

### Epic 3b: Xem luận giải Life map
**Ý nghĩa Epic:** Bề mặt chính của Life map — xem luận giải theo lĩnh vực và theo khung thời gian. Bám FR-05b.

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 3b.1 | Xem luận giải theo lĩnh vực | User | 5 lĩnh vực MVP: sức khỏe/sự nghiệp/tài chính/tình yêu/tâm linh (FR-05b.1). *Gia đình/phong thủy-lifestyle → Phase 2* |
| 3b.2 | Xem luận giải theo khung thời gian | User | Ngày/tuần/tháng/năm (FR-05b.2) |
| 3b.3 | Chọn ngày bất kỳ để xem luận giải | User | Chọn ngày trên lịch (FR-05b.3) |
| 3b.4 | Hiển thị nội dung theo style | The Priest | Free ngắn / Pro sâu / Vệ đà thuật ngữ — Free full lĩnh vực, khác ở style (FR-05b.4/5) |
| 3b.5 | Điều hướng từ luận giải sang cảnh báo | User | Liên kết cảnh báo (FR-05b.6). *Lifestyle link → Phase 2* |

### Epic 4: Journal & Lịch
**Ý nghĩa Epic:** Ghi nhật ký text, quản lý theo lịch. Bám FR-04, FR-05, FR-10.8.

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 4.1 | Tạo journal entry | User | Text-only, timestamp tự động (FR-04.1/2) |
| 4.2 | Xem danh sách journal | User | Mới nhất trước (FR-04.5) |
| 4.3 | Sửa journal entry | User | Không backdate (FR-04.3/4) |
| 4.4 | Xóa journal entry | User | Hard delete, không undo (FR-04.4) |
| 4.5 | Xem lịch (journal/sự kiện/cảnh báo) | User | Trục CALENDAR_DAY (FR-10.8) |
| 4.6 | Bật/tắt opt-in AI đọc journal | User | Cần opt-in rõ ràng (FR-07.2) |
| 4.7 | Đặt mã PIN khóa journal (bắt buộc) | User | Bắt buộc đặt khi lần đầu vào tab Journal (FR-04.8) |
| 4.8 | Mở khóa journal bằng PIN (mỗi session) | User | Bắt buộc nhập PIN mỗi session khi mở tab (FR-04.9) |
| 4.9 | Đổi mã PIN journal | User | Cần xác thực PIN hiện tại |

### Epic 5: Ask The Priest
**Ý nghĩa Epic:** Hỏi-đáp với AI guide, quản lý quota, ngữ cảnh 30 ngày. Bám FR-06, FR-07.

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 5.1 | Gửi câu hỏi cho The Priest | User | ≤500 ký tự, đúng cấu trúc (FR-06.1) |
| 5.2 | Nhận trả lời AI (1 lượt) | The Priest | 1 hỏi + 1 đáp = 1 lượt (FR-06.2) |
| 5.3 | Từ chối câu hỏi sai cấu trúc | System | Không trừ lượt (FR-06.4) |
| 5.4 | Tiếp tục Ask (out of MVP — hard stop) | User | Hết quota miễn phí (FR-06.10) |
| 5.5 | Hoàn lượt quota khi lỗi AI | System | Tự động (FR-06.11) |
| 5.6 | Xem lịch sử Ask / Letters 30 ngày | User | Chia theo ngày (FR-06.6) |
| 5.7 | Report câu trả lời AI | User | (FR-07.3) |
| 5.8 | Reset quota Ask hằng ngày | System | Cron 00:00 local (FR-06.9) |
| 5.9 | Nạp ngữ cảnh memory 30 ngày | System | Ask + journal(opt-in) + sự kiện (FR-07.1) |

### Epic 6: Multi-profile & Synastry — **Phase 2**

> Deferred → [docs-phase2/00-readme.md](../docs-phase2/00-readme.md) (FR-08, FR-09).
**Ý nghĩa Epic:** Hồ sơ người thân và luận giải quan hệ. Bám FR-08, FR-09.

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 6.1 | Thêm hồ sơ phụ | User Pro/Lifetime | Pro 5 / Lifetime 8 slot (FR-08.1) |
| 6.2 | Gắn tag quan hệ + xác nhận dữ liệu | User Pro/Lifetime | Tag cố định (FR-08.3/4) |
| 6.3 | Xem hồ sơ phụ | User Pro/Lifetime | (không cho xóa — FR-08.5) |
| 6.4 | Mua thêm profile slot | User Pro/Lifetime | trừ quota re-rect (FR-08.7) |
| 6.5 | Yêu cầu synastry | User Pro/Lifetime | Văn bản, không % (FR-09.1/2) |
| 6.6 | Mua thêm synastry (vượt hạn) | User Pro/Lifetime | trừ quota re-rect (FR-09.5) |

### Epic 7: Cảnh báo & Lịch vận hạn
**Ý nghĩa Epic:** Cảnh báo vận hạn/sức khỏe chủ động. Bám FR-10.

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 7.1 | Sinh cảnh báo theo transit | System | Cho self + profile (FR-10.1/2) |
| 7.2 | Gửi push cảnh báo (≤2/tuần) | System | Push tóm tắt (FR-10.3/4) |
| 7.3 | Xem chi tiết cảnh báo | User Pro/Lifetime | Miễn phí, không tốn quota (FR-10.6) |
| 7.4 | Xem lịch cảnh báo sắp tới | User Pro/Lifetime | (FR-10.8) |

### Epic 8a: Lifestyle — **Phase 2**

> Deferred → [docs-phase2/00-readme.md](../docs-phase2/00-readme.md) (FR-11 only).

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 8.1 | Xem gợi ý lifestyle chung | User | Free generic (FR-11.2) |
| 8.2 | Xem gợi ý lifestyle cá nhân hóa | User Pro/Lifetime | Từ life map (FR-11.3) |
| 8.5 | Duyệt nguồn nội dung lifestyle | Chuyên gia Jyotish | Trước khi AI dùng (FR-11.6) |

> FR-12 — chip `career`/`finance` trên Life map + màn gộp + push N-CAREER-01.

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 8.3 | Xem màn Sự nghiệp & Tài chính | User | Gộp chung (FR-12.1) |
| 8.4 | Đẩy cập nhật sự nghiệp/tài chính theo transit | System | Tự động (FR-12.2/3) |

### Epic 9: Monetization (Gói, subscription, Aha)
**Ý nghĩa Epic:** Subscription, lifetime, ví subscription, aha moment. Bám FR-06/13.

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 9.1 | Mua Pro (tháng/năm) | User | Free→Pro (FR-13.4) |
| 9.2 | Mua Lifetime | User | One-time IAP (FR-13.4) |
| 9.3 | Đổi tuỳ chọn luận giải (6 style + 3 độ dài) | User | B8a/B8b / Settings — UC-USER-C-06 |
| 9.4 | Hạ Free khi hết hạn (drop gói) | System | Hạ ngay (FR-13.7) |
| 9.5 | out of MVP scope | User | Không hết hạn (FR-13.1/2) |
| 9.6 | Xem entitlement snapshot (header) | User | (FR-13.3) |
| 9.7 | Nhận aha moment Free (1 lần) | User + System | Gắn account (FR-13.8) |
| 9.8 | Verify receipt IAP | System | Webhook Apple/Google |
| 9.9 | Giữ entitlement qua cài lại/đổi máy | System | Theo tài khoản (NFR-02.2) |

### Epic 10: Thông báo, Consent & An toàn
**Ý nghĩa Epic:** Thông báo, consent, an toàn AI. Bám FR-07, FR-14.

| STT | Tên Use Case | Actor | Mô tả tóm tắt |
|---|---|---|---|
| 10.1 | Gửi thông báo (push/in-app) | System | Theo danh mục (FR-10/12/14) |
| 10.2 | Xử lý câu hỏi khủng hoảng nhạy cảm | The Priest | Trả lời chung, hướng chuyên gia (FR-07.5) |
| 10.3 | Rate-limit chống lạm dụng | System | (FR-07.4) |
| 10.4 | Lưu consent dữ liệu bên thứ ba | System | Qua T&C (FR-14.3) |

