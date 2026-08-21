---
type: error-message-catalog
name: error-message-catalog
status: draft
---

> Error message catalog BA **độc lập** (bổ sung 08-error-catalog) (migrate từ `Analysis/error-message-catalog.md`).

# Error / Validation Message Catalog — Lifelight MVP

**Version:** 1.0.0  
**Last Updated:** 2026-07-22  
**Nguồn:** [15-usecase-rules.md](15-usecase-rules.md) · [08-error-catalog.md](08-error-catalog.md) · [10-notifications.md](10-notifications.md)

> Wave 5c — catalog mã lỗi × trường hợp × message text × hành vi UI. US/F chỉ **reference code**, không tự định nghĩa string mới.

---

## Quy ước

| Cột | Ý nghĩa |
|:--|:--|
| **Code** | `DOMAIN-NNN` |
| **HTTP** | Status API (nếu có) |
| **Hiển thị** | Toast · Inline · Paywall · Banner · — (nội bộ) |
| **Message** | Chuỗi tiếng Việt cho user |
| **Hành vi** | Chặn / retry / hoàn / mở paywall |
| **UC / US** | Trace |

---

## AUTH — Xác thực & quyền

| Code | HTTP | Hiển thị | Message | Trường hợp | Hành vi | UC / US |
|:--|:--:|:--|:--|:--|:--|:--|
| AUTH-001 | 401 | Toast | Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại. | JWT/phiên hết hạn | Đưa về login | Epic 1 |
| AUTH-002 | 409 | Inline | Email này đã được đăng ký. Hãy đăng nhập. | Trùng email khi đăng ký | Chặn tạo account | 1.1 |
| AUTH-003 | 403 | Paywall / CTA | Bạn chưa có quyền truy cập tính năng này. | Journal→Life map; Free→Pro feature; không phải owner | CTA rectify / mở paywall / chặn | [[US-RECT-01]] [[US-PROF-01]] |
| AUTH-004 | 423 | In-app | Bạn đã nhập sai mã 3 lần. Nhật ký bị khóa trong 3 tiếng. | Sai PIN 3 lần | Khóa 3h (N-JOUR-01) | [[US-JOUR-01]] |
| AUTH-005 | 401 | Toast | Đăng nhập thất bại. Vui lòng thử lại. | OAuth/provider lỗi | Không tạo account | 1.1/1.2 |

---

## VAL — Validation

| Code | HTTP | Hiển thị | Message | Trường hợp | Hành vi | UC / US |
|:--|:--:|:--|:--|:--|:--|:--|
| VAL-001 | 400/422 | Inline | Vui lòng kiểm tra lại thông tin đã nhập. | Onboarding thiếu bước / chưa T&C | Chặn tiếp | [[US-ONBD-01]] |
| VAL-001 | 422 | Inline | Vui lòng hỏi nghiêm túc, đúng cấu trúc. | Ask sai cấu trúc | **Không trừ** lượt | [[US-CHAT-01]] 5.3 |
| VAL-001 | 400 | Inline | Thư Ask tối đa 500 ký tự. | Ask vượt độ dài | Chặn gửi | [[US-CHAT-01]] |
| VAL-001 | 400 | Inline | Mã PIN phải có 6 chữ số và khớp khi xác nhận. | Đặt/đổi PIN | Chặn lưu | [[US-JOUR-01]] |
| VAL-001 | 401 | Inline | Mã PIN không đúng. | Unlock journal | Giảm lượt thử | [[US-JOUR-01]] |
| VAL-001 | 400 | Inline | Không thể đổi ngày của mục nhật ký. | Cố backdate journal | Chặn | [[US-JOUR-01]] |
| VAL-001 | 400 | Inline | Vui lòng nhập đủ ngày, giờ và nơi sinh. | Thêm profile thiếu data | Chặn | [[US-PROF-01]] |
| VAL-001 | 400 | Inline | Chọn ngày trong khoảng từ 1 năm trước đến 2 năm sau. | Interpretation ngoài cửa sổ | Chặn | [[US-INTP-01]] |
| VAL-001 | 400 | Inline | Vui lòng thêm đủ sự kiện để tiếp tục. | Rectify thiếu sự kiện tối thiểu | Chặn | [[US-RECT-01]] |
| VAL-001 | 400 | Inline | Nội dung không được để trống. | Journal rỗng | Chặn | [[US-JOUR-01]] |

---

## RES — Resource / state

| Code | HTTP | Hiển thị | Message | Trường hợp | Hành vi | UC / US |
|:--|:--:|:--|:--|:--|:--|:--|
| RES-001 | 404 | Toast | Không tìm thấy nội dung yêu cầu. | Entry/profile đã xóa | Toast | [[US-JOUR-01]] [[US-PROF-01]] |
| RES-002 | 409 | Toast | Không thể thực hiện ở trạng thái hiện tại. | Rectify/subscription sai state | Chặn | [[US-RECT-01]] [[US-SUBS-01]] |
| RES-002 | 409 | — | — (idempotent) | Ask đã refunded | Bỏ qua hoàn lần 2 | [[US-CHAT-01]] 5.5 |

---

## QUOTA — Hạn mức & subscription

| Code | HTTP | Hiển thị | Message | Trường hợp | Hành vi | UC / US |
|:--|:--:|:--|:--|:--|:--|:--|
| QUOTA-001 | 402 | Paywall | Bạn đã dùng hết lượt miễn phí hôm nay. nâng Pro/Lifetime hoặc đợi reset ngày? | Hết quota Ask | Paywall gói (S-06-01) (N-ASK-01) | [[US-CHAT-01]] 5.4 |
| QUOTA-001 | 402 | Paywall | Bạn cần thêm subscription để tiếp tục. Nạp ngay? | Rectify lần 2+ / synastry vượt / thiếu số dư | Paywall (N-PAY-01) | [[US-RECT-01]] [[US-PROF-01]] |
| QUOTA-001 | 402 | Paywall | Đã dùng hết slot hồ sơ. Mua thêm bằng subscription? | Hết profile slot | Paywall | [[US-PROF-01]] 6.4 |

---

## PAY — IAP

| Code | HTTP | Hiển thị | Message | Trường hợp | Hành vi | UC / US |
|:--|:--:|:--|:--|:--|:--|:--|
| PAY-001 | 402 | Toast | Giao dịch chưa hoàn tất. Vui lòng thử lại. | Verify receipt fail | Giữ gói cũ (N-PAY-04) | [[US-SUBS-01]] 9.8 |
| PAY-002 | 409 | Toast | Không thể xác minh giao dịch cho tài khoản này. | Receipt không khớp account | Log đối soát | [[US-SUBS-01]] |

---

## AI — LLM / engine

| Code | HTTP | Hiển thị | Message | Trường hợp | Hành vi | UC / US |
|:--|:--:|:--|:--|:--|:--|:--|
| AI-001 | 503 | Toast | Hệ thống tạm thời không phản hồi. Đã hoàn lượt cho bạn. | Ask lỗi sau khi trừ | Hoàn quota/subscription (N-ASK-03) | [[US-CHAT-01]] 5.5 |
| AI-001 | 503 | Inline | Không tải được luận giải. Thử lại. | Interpretation / rectify engine lỗi | Retry, giữ session | [[US-INTP-01]] [[US-RECT-01]] |

---

## JOB / SRV

| Code | HTTP | Hiển thị | Message | Trường hợp | Hành vi | UC / US |
|:--|:--:|:--|:--|:--|:--|:--|
| JOB-001 | — | — | (retry nội bộ) | Drop gói / push / refund TXN lỗi | Retry; SLA hoàn 24h | Epic 9 / 7 |
| SRV-001 | 500 | Toast | Đã xảy ra lỗi. Vui lòng thử lại sau. | Lỗi DB xóa TK | Rollback | 1.6 |
| SRV-001 | 500 | Toast | Không thể mở khóa Life map. Vui lòng thử lại. | Lỗi tính life map khi apply | Giữ Proposed | [[US-RECT-01]] |

---

## Liên kết notification

| Error | Notification |
|:--|:--|
| AUTH-004 | N-JOUR-01 |
| QUOTA-001 (chat) | N-ASK-01 |
| AI-001 hoàn | N-ASK-03 |
| PAY-001 | N-PAY-04 |

