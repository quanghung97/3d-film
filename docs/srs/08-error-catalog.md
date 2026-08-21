---
type: error-catalog
name: error-catalog
status: draft
dependencies:
  - 06-conventions.md
  - 10-notifications.md
---

# Error Catalog — Lifelight MVP

Single source of truth cho **machine codes**, HTTP status, và **user-facing messages** (toast / inline / paywall).

> Single source of truth cho error codes. File **độc lập** — US/F/S chỉ reference code, không tự định nghĩa string mới.

## Format

API error response:

```json
{ "code": "AUTH-001", "message": "<user-facing text>", "details": {} }
```

| Cột | Quy ước |
|:--|:--|
| **Code** | `DOMAIN-NNN` — khớp `06-conventions.md` |
| **HTTP** | Status trả về API |
| **Hiển thị** | Toast · Inline · Paywall · Banner |
| **Message** | Chuỗi hiển thị cho user (i18n key sau) |
| **REQ / Feature** | Trace về feature rework |

---

## AUTH — Xác thực & quyền truy cập

| Code | HTTP | Hiển thị | Message | Tình huống | Feature |
|:--|:--:|:--|:--|:--|:--|
| AUTH-001 | 401 | Toast | Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại. | JWT/phiên hết hạn giữa onboarding, journal, xóa TK | F01, F02, F04 |
| AUTH-002 | 409 | Inline | Email này đã được đăng ký. Hãy đăng nhập. | Trùng email/định danh khi đăng ký | F01 |
| AUTH-003 | 403 | Paywall / CTA | Bạn chưa có quyền truy cập tính năng này. | Journal mode xem Life map; Free multi-profile (Phase 2); không phải owner entry; cố sửa birth data | F05, F07, F04, F02 |
| AUTH-003 | 403 | Paywall / CTA | Bạn đã đạt giới hạn số người có thể thêm. Nâng cấp để thêm nhiều hơn. | Free/Pro/Lifetime vượt cap profile Synastry (1/4/4) | F11 |
| AUTH-004 | 423 | In-app | Bạn đã nhập sai mã 3 lần. Nhật ký bị khóa trong 3 tiếng. | Sai PIN journal 3 lần liên tiếp (N-JOUR-01) | F04 |
| AUTH-005 | 401 | Toast | Đăng nhập thất bại. Vui lòng thử lại. | OAuth/token provider lỗi — không tạo account | F01 |

### AUTH-003 — biến thể UI

| Ngữ cảnh | Hành động UI |
|:--|:--|
| Journal mode → Life map | CTA Rectification (S-02-01) |
| Free → Pro feature | Mở paywall Pro (S-06-01) |
| Không phải chủ journal entry | Chặn 403, không paywall |

---

## VAL — Validation

| Code | HTTP | Hiển thị | Message | Tình huống | Feature |
|:--|:--:|:--|:--|:--|:--|
| VAL-001 | 400 / 422 | Inline | Vui lòng kiểm tra lại thông tin đã nhập. | Thiếu bước onboarding; chưa tick T&C; email/password sai policy | F02 |
| VAL-001 | 422 | Inline | Vui lòng hỏi nghiêm túc, đúng cấu trúc. | Ask: sai cấu trúc câu hỏi — **không trừ lượt** | F06 |
| VAL-001 | 400 | Inline | Thư Ask tối đa 500 ký tự. | Ask: vượt độ dài | F06 |
| VAL-001 | 400 | Inline | Mã PIN phải có 6 chữ số và khớp khi xác nhận. | Đặt/đổi PIN journal | F04 |
| VAL-001 | 401 | Inline | Mã PIN không đúng. | Unlock journal — giảm lượt thử | F04 |
| VAL-001 | 400 | Inline | Không thể đổi ngày của mục nhật ký. | Cố backdate journal entry | F04 |
| VAL-001 | 400 | Inline | Vui lòng nhập đủ ngày, giờ và nơi sinh. | Thêm profile thiếu dữ liệu | F07, F11 |
| VAL-001 | 400 | Inline | Vui lòng chọn loại tương hợp trước khi gửi. | Gửi synastry chưa chọn Love/Friendship/Partnership | F11 |
| VAL-001 | 400 | Inline | Chọn ngày trong khoảng từ 1 năm trước đến 2 năm sau. | Interpretation ngoài [-1y, +2y] | F05 |
| VAL-001 | 400 | Inline | Vui lòng thêm đủ sự kiện để tiếp tục. | Rectification chưa đủ sự kiện tối thiểu | F03 |
| VAL-001 | 400 | Inline | Nội dung không được để trống. | Journal entry rỗng | F04 |

---

## RES — Resource

| Code | HTTP | Hiển thị | Message | Tình huống | Feature |
|:--|:--:|:--|:--|:--|:--|
| RES-001 | 404 | Toast | Không tìm thấy nội dung yêu cầu. | Journal entry đã xóa; profile/synastry target không tồn tại | F04, F07 |
| RES-002 | 409 | — | — (idempotent) | ASK_TURN / SYNASTRY_TURN đã refunded — bỏ qua hoàn lần 2 | F06, F11 |
| RES-002 | 409 | Toast | Không thể thực hiện ở trạng thái hiện tại. | Rectification session không ở Proposed khi apply/swap; subscription style change sai trạng thái | F03, F08 |

---

## QUOTA — Hạn mức & subscription

| Code | HTTP | Hiển thị | Message | Tình huống | Feature |
|:--|:--:|:--|:--|:--|:--|
| QUOTA-001 | 402 | Paywall | Bạn đã dùng hết lượt miễn phí hôm nay. nâng Pro/Lifetime hoặc đợi reset ngày? | Hết quota Ask + hết subscription (N-ASK-01) | F06 |
| QUOTA-001 | 402 | Paywall | Bạn cần thêm subscription để tiếp tục. Nạp ngay? | Rectification lần 2+; hết slot profile multi-profile (Phase 2) (N-PAY-01) | F03, F07, F08 |
| QUOTA-001 | 402 | Paywall | Đã dùng hết slot hồ sơ. Mua thêm bằng subscription? | Pro/Lifetime hết slot profile (Phase 2) | F07 |
| QUOTA-001 | 402 | Paywall | Bạn đã dùng hết lượt tương hợp. Nâng Pro/Lifetime hoặc đợi renew năm để cộng thêm lượt? | Hết pool turn synastry (Free 1, Pro/Lifetime 4) — N-SYNA-01 | F11 |

---

## PAY — Thanh toán & IAP

| Code | HTTP | Hiển thị | Message | Tình huống | Feature |
|:--|:--:|:--|:--|:--|:--|
| PAY-001 | 402 | Toast | Giao dịch chưa hoàn tất. Vui lòng thử lại. | Verify receipt fail — giữ gói cũ (N-PAY-04) | F08 |
| PAY-002 | 409 | Toast | Không thể xác minh giao dịch cho tài khoản này. | Receipt không khớp account — log đối soát | F08 |

---

## AI — Luận giải & LLM

| Code | HTTP | Hiển thị | Message | Tình huống | Feature |
|:--|:--:|:--|:--|:--|:--|
| AI-001 | 503 | Toast | Hệ thống tạm thời không phản hồi. Đã hoàn lượt cho bạn. | Ask: lỗi sau khi trừ → hoàn quota/subscription (N-ASK-03) | F06 |
| AI-001 | 503 | Toast | Hệ thống tạm thời không phản hồi. Đã hoàn lượt tương hợp cho bạn. | Synastry: lỗi sau khi trừ turn → hoàn pool (N-SYNA-03) | F11 |
| AI-001 | 503 | Inline | Không tải được luận giải. Thử lại. | Interpretation / rectification engine lỗi — giữ session, cho retry | F05, F03 |

---

## JOB — Background & push

| Code | HTTP | Hiển thị | Message | Tình huống | Feature |
|:--|:--:|:--|:--|:--|:--|
| JOB-001 | — | — | (retry nội bộ) | Subscription drop job lỗi — retry, không hạ nhầm user còn hạn | F08 |
| JOB-001 | — | — | (retry nội bộ) | Push APNs/FCM lỗi — retry; giữ Scheduled, hiển thị in-app | F09 |
| JOB-001 | — | — | (DLQ) | Hoàn subscription/quota lỗi ghi TXN — retry 24h SLA | F06, F08 |

---

## SRV — Máy chủ

| Code | HTTP | Hiển thị | Message | Tình huống | Feature |
|:--|:--:|:--|:--|:--|:--|
| SRV-001 | 500 | Toast | Đã xảy ra lỗi. Vui lòng thử lại sau. | Lỗi DB/transaction xóa tài khoản — rollback | F01 |
| SRV-001 | 500 | Toast | Không thể mở khóa Life map. Vui lòng thử lại. | Lỗi tính life map khi apply rectification — giữ Proposed | F03 |

---

## Ma trận code × HTTP (tóm tắt)

| Code | HTTP mặc định | Có hoàn tiền ảo? |
|:--|:--:|:--|
| AUTH-* | 401 / 403 / 409 / 423 | — |
| VAL-001 | 400 / 422 | Không trừ lượt (chat cấu trúc) |
| RES-* | 404 / 409 | — |
| QUOTA-001 | 402 | — |
| PAY-* | 402 / 409 | — |
| AI-001 | 503 | Có (chat) |
| JOB-001 | — | Retry async |
| SRV-001 | 500 | Rollback TX |

---

## Liên kết notification catalog

| Error / event | Notification ID |
|:--|:--|
| AUTH-004 | N-JOUR-01 |
| QUOTA-001 (chat) | N-ASK-01 |
| QUOTA-001 (synastry) | N-SYNA-01 |
| AI-001 hoàn lượt (chat) | N-ASK-03 |
| AI-001 hoàn lượt (synastry) | N-SYNA-03 |
| PAY-001 | N-PAY-04 |
| Subscription drop | N-PAY-03 |
| Rectification apply | N-RECT-02 |
| AI journal opt-in | N-LEGAL-02 |
| Synastry answered sealed | N-SYNA-05 / N-SYNA-06 |

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Thêm biến thể AUTH-003/QUOTA-001/VAL-001/AI-001/RES-002 cho Synastry (F11); thêm liên kết N-SYNA-* | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |
