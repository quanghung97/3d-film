---
type: notifications
name: notification-catalog
status: draft
dependencies:
  - 08-error-catalog.md
---

# Notification Catalog — Lifelight MVP

> Tài liệu bắt buộc PREFLIGHT #6 — **có message text**. File **độc lập** (migrate từ notification-catalog).

**Version:** 1.2.0
**Author:** Phuongdt1
**Last Updated:** 2026-08-06 (Engagement/Growth push — N-PAY-05 mời mua Pro, N-TIP-01 bạn có biết)
**Nguồn:** [01-overview.md](01-overview.md) FR-06/07/09/10/12/13/14/15 · [rule](15-usecase-rules.md) · [ERD NOTIFICATION](../design/04-database-spec.md)

> Tài liệu bắt buộc #6 của PREFLIGHT GATE — **kèm nội dung message**. Danh mục thông báo: trigger · kênh · đối tượng · nội dung message · điều kiện/tần suất. Kênh: **Push** (APNs/FCM) · **In-app** (banner/toast trong app).

---

## 1. Cảnh báo vận hạn & sức khỏe (Push — Pro/Lifetime) · **Phase 2**

> FR-10 / F09 deferred — giữ message text để kích hoạt lại. MVP **không** gửi N-ALERT-*.

| ID | Trigger | Kênh | Đối tượng | Message text | Điều kiện / Tần suất |
|---|---|---|---|---|---|
| N-ALERT-01 | Sinh ALERT theo transit, tới lịch push | Push | Pro/Lifetime | "🔮 Có một chuyển động vận hạn đáng chú ý trong tuần này. Chạm để xem chi tiết." | **Tối đa 2 push/tuần** (FR-10.3); chỉ tóm tắt (FR-10.4); mở màn cảnh báo riêng, không mở Ask (FR-10.5) |
| N-ALERT-02 | Cảnh báo sức khỏe cho self/profile | Push | Pro/Lifetime | "🌿 Lời nhắc chăm sóc sức khỏe theo bản đồ sao của bạn. Xem gợi ý." | Tính vào hạn 2 push/tuần |

## 2. Sự nghiệp & Tài chính (Push/In-app — theo transit)

| ID | Trigger | Kênh | Đối tượng | Message text | Điều kiện |
|---|---|---|---|---|---|
| N-CAREER-01 | Điều kiện transit sự nghiệp/tài chính thay đổi | Push | Life map user | "💼 Có cập nhật mới cho màn Sự nghiệp & Tài chính của bạn." | FR-12.2/3; nội dung tham khảo (disclaimer) |

## 3. Ask & Letters (Push / In-app)

| ID | Trigger | Kênh | Đối tượng | Message text | Điều kiện / Hành vi UI |
|---|---|---|---|---|---|
| N-ASK-01 | Hết quota Ask ngày | In-app | Mọi user | "Bạn đã dùng hết lượt Ask miễn phí hôm nay. nâng Pro/Lifetime hoặc đợi reset ngày?" | Khi gửi Ask lúc quota=0 (FR-06.10) |
| N-ASK-02 | Câu hỏi sai cấu trúc | In-app (toast) | Mọi user | "Câu hỏi chưa đúng định dạng. Hãy đặt một câu hỏi rõ ràng nhé." | Không trừ lượt (FR-06.4) |
| N-ASK-03 | hoàn lượt quota do lỗi AI | In-app (toast) | Mọi user | "Đã hoàn lượt quota cho bạn do lỗi hệ thống." | Sau khi hoàn (FR-06.11); trong 24h |
| N-ASK-04 | Quota reset đầu ngày | In-app (badge) | Mọi user | "Lượt Ask hôm nay đã sẵn sàng." | Cron 00:00 local (FR-06.9) |
| **N-ASK-05** | AI The Priest **generate xong** → ASK_TURN `answered` + sealed | **Push** | Chủ Ask (mọi tier) | "✉️ The Priest đã gửi thư cho bạn. Chạm để mở phong bì." | Deep link → **S-03-02**; highlight thư mới. Đồng thời ghi unread vào **S-09-01** (+ badge chuông). Không lộ nội dung answer trên push. Cần OS push permission. |
| **N-ASK-06** | Cùng trigger N-ASK-05 (app foreground / vừa mở app) | **In-app** (S-09-01 + optional banner) | Chủ Ask | "Có thư mới từ The Priest." | **Luôn** tạo item trên **S-09-01** + badge chuông = `unread_inapp_count`. Banner tùy chọn; tap banner/item → S-03-02. |

> **Chuông header → S-09-01** (trung tâm thông báo in-app). Letters (S-03-02) là màn đọc phong bì — vào từ item/push “thư mới”, không phải đích mặc định của chuông.

## 3b. Synastry (Push / In-app) · **MVP F11**

| ID | Trigger | Kênh | Đối tượng | Message text | Điều kiện / Hành vi UI |
|---|---|---|---|---|---|
| N-SYNA-01 | Hết pool turn synastry | In-app | Mọi user | "Bạn đã dùng hết lượt tương hợp. Nâng Pro/Lifetime hoặc đợi renew năm để cộng thêm lượt?" | Khi gửi synastry lúc pool=0 (FR-09.2) |
| N-SYNA-03 | Hoàn turn do lỗi AI | In-app (toast) | Mọi user | "Đã hoàn lượt tương hợp cho bạn do lỗi hệ thống." | Sau khi hoàn, idempotent (mirror N-ASK-03) |
| **N-SYNA-05** | AI The Priest **generate xong** synastry → SYNASTRY_TURN `answered` + sealed | **Push** | Chủ yêu cầu (mọi tier) | "✉️ The Priest đã gửi thư tương hợp cho bạn. Chạm để mở phong bì." | Deep link → **S-10-02**; highlight thư mới; ghi unread vào **S-09-01** (+ badge chuông, tracking **riêng** với badge Ask). Không lộ `result_text` trên push. |
| **N-SYNA-06** | Cùng trigger N-SYNA-05 (app foreground / vừa mở app) | **In-app** (S-09-01 + optional banner) | Chủ yêu cầu | "Có thư tương hợp mới từ The Priest." | Luôn tạo item trên **S-09-01**; tap → S-10-02 |
| N-SYNA-07 | Top-up pool +4 (Pro yearly renew / Lifetime mốc năm) | In-app (toast) | Pro/Lifetime | "🎉 Bạn vừa nhận thêm 4 lượt tương hợp!" | Sau job renew năm (FR-09.4) — **không** gửi khi renew tháng |
| N-SYNA-08 | Drop Pro/Lifetime → khóa nội dung synastry | In-app (banner) | User bị drop | "Các thư tương hợp trước đây đã bị khóa. Nâng cấp lại để mở khóa." | Cùng lúc N-PAY-03 (FR-09.8) |

## 4. subscription & Monetization (In-app)

| ID | Trigger | Kênh | Đối tượng | Message text | Điều kiện |
|---|---|---|---|---|---|
| N-PAY-01 | entitlement snapshot không đủ | In-app | Mọi user | "Bạn cần thêm subscription để tiếp tục. Nạp ngay?" | Tại mọi paywall gói |
| N-PAY-02 | Mua gói thành công | In-app (toast) | User vừa mua | "Chúc mừng! Bạn đã mở khóa [Pro/Lifetime]." | Sau verify receipt OK (FR-13.4) |
| N-PAY-03 | Gói hết hạn → hạ Free | In-app (banner) | User bị drop | "Gói của bạn đã hết hạn và chuyển về Free. Dữ liệu của bạn vẫn được giữ." | Khi drop (FR-13.7) |
| N-PAY-04 | Verify receipt thất bại | In-app (toast) | User mua | "Giao dịch chưa hoàn tất. Vui lòng thử lại." | PAY-001 |
| **N-PAY-05** | Nhắc nâng cấp Pro định kỳ | **Push** | Free user | "✨ Mở khóa toàn bộ luận giải sâu với Pro — chỉ từ $4.99/tháng. Xem ngay." | **Weekly**, Thứ 3 14:00 theo timezone thiết bị của user (FR-15.3); chỉ gửi cho **Free** (dừng khi user lên Pro/Lifetime); tap → màn paywall (mirror N-PAY-01) |

## 5. Rectification & Life map (In-app)

| ID | Trigger | Kênh | Đối tượng | Message text | Điều kiện |
|---|---|---|---|---|---|
| N-RECT-01 | Rectification trả về phương án | In-app | User đang rectify | "Đã tìm thấy các phương án giờ sinh cho bạn. Xem và áp dụng." | Sau khi AI xử lý xong (FR-03.3) |
| N-RECT-02 | Áp dụng phương án → mở Life map | In-app (toast) | User | "🎉 Life map đã mở khóa! Bạn còn 2 ngày để đổi phương án miễn phí." | Sau áp dụng (FR-03.8) |
| N-AHA-01 | Aha moment Free sẵn sàng | In-app | User mới (life map) | "Luận giải riêng cho bạn đã sẵn sàng. Khám phá ngay." | Một lần (FR-13.8) |

## 6. Journal & Bảo mật (In-app)

| ID | Trigger | Kênh | Đối tượng | Message text | Điều kiện |
|---|---|---|---|---|---|
| N-JOUR-01 | Sai PIN journal 3 lần | In-app | Chủ tài khoản | "Bạn đã nhập sai mã 3 lần. Nhật ký bị khóa trong 3 tiếng." | AUTH-004 (FR-04.10) |
| N-JOUR-02 | Xác nhận xóa entry (hard delete) | In-app (dialog) | Chủ entry | "Xóa nhật ký này? Hành động không thể hoàn tác." | Trước hard delete (FR-04.4) |

## 7. Consent & Pháp lý (In-app)

| ID | Trigger | Kênh | Đối tượng | Message text | Điều kiện |
|---|---|---|---|---|---|
| N-LEGAL-01 | Onboarding — disclaimer | In-app | User mới | "Nội dung Lifelight mang tính tham khảo cho suy ngẫm, không thay thế tư vấn chuyên nghiệp." | FR-14.1 |
| N-LEGAL-02 | Bật opt-in AI đọc journal | In-app (dialog) | User | "Cho phép The Priest đọc nhật ký để cá nhân hóa luận giải? Bạn có thể tắt bất cứ lúc nào." | Cần opt-in rõ ràng (FR-07.2) |

## 7b. Engagement / Growth (Push) · **Hook FR-15**

> Push mang tính engagement/marketing định kỳ, không gắn trigger sự kiện — dùng **cron theo timezone thiết bị của user** (mirror cách N-ASK-04 dùng cron local). Chưa có FR riêng mô tả nhóm push này trong `01-overview.md`; đang bám **FR-15.3** (hook upsell Pro/Lifetime) cho N-PAY-05. N-TIP-01 là khái niệm **mới**, chưa có FR che — cần bổ sung FR hoặc sub-clause khi chốt scope chính thức.

| ID | Trigger | Kênh | Đối tượng | Message text | Điều kiện / Tần suất |
|---|---|---|---|---|---|
| **N-TIP-01** | "Bạn có biết" — kiến thức/tip chiêm tinh Vệ đà | **Push** | Mọi user | "🔭 Bạn có biết: [nội dung tip — xem danh sách nội dung]" | **Weekly**, Thứ 5 09:00 theo timezone thiết bị của user; nội dung lấy tuần tự/ngẫu nhiên từ **danh sách "bạn có biết"** *(content list — bổ sung sau, chưa có trong repo)*; tap → mở màn liên quan (TBD: Home hoặc màn chi tiết tip) |

> **Danh sách nội dung "bạn có biết":** chưa có sẵn trong repo tại thời điểm viết (2026-08-06) — team content sẽ cung cấp sau. Khi có, lưu dưới dạng bảng riêng (vd. `10b-tip-content.md` hoặc phụ lục trong file này) với cột `Tip ID | Nội dung VI | Nội dung EN (nếu có) | Nguồn tham khảo`, tuân PRIN-001 (Vệ đà, không Tây phương) và PRIN-005 (tham khảo, không tư vấn chuyên nghiệp).

## 8. Quy tắc chung

- **Push MVP:** (1) **Thư Ask sẵn sàng** (N-ASK-05) — mọi tier; (2) **Thư tương hợp Synastry sẵn sàng** (N-SYNA-05) — mọi tier; (3) cập nhật sự nghiệp/tài chính (N-CAREER-01); (4) **nhắc nâng cấp Pro** (N-PAY-05) — weekly, Free only; (5) **"bạn có biết"** (N-TIP-01) — weekly, mọi tier. *Push cảnh báo vận hạn N-ALERT-* → Phase 2 (≤2/tuần FR-10.3).*
- **Push engagement định kỳ (N-PAY-05, N-TIP-01):** tính riêng, **không** tính vào hạn 2 push/tuần của N-ALERT-*.
- Push chỉ chứa **nội dung tóm tắt**; **không** nhét full answer / luận giải / `result_text` synastry vào payload.
- Bấm **N-ASK-05** → mở **S-03-02 Letters** (phong bì sealed tương ứng) — **không** mở thẳng tab Ask compose, **không** auto-mở phong bì.
- Bấm **N-SYNA-05** → mở **S-10-02** (phong bì sealed synastry tương ứng) — cùng nguyên tắc không auto-mở.
- Bấm push cảnh báo (Phase 2) → màn cảnh báo riêng, không mở Ask (FR-10.5).
- Cần quyền push OS (xin ở onboarding hoặc lần đầu gửi Ask / lần đầu có thư).
- **Chuông:** badge = số sealed (Ask **+** Synastry gộp trên S-09-01, nhưng pool/quota bên dưới **tracking riêng**); tăng khi N-ASK-05/06 hoặc N-SYNA-05/06; giảm khi user mở phong bì tương ứng.
- Nội dung message ở đây là **bản nháp** — team content/legal rà lại tone & tuân thủ trước khi phát hành.

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Thêm §3b Synastry (N-SYNA-01/03/05/06/07/08); cập nhật §8 push MVP list và quy tắc chuông | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |
| 2026-08-06 | Thêm §7b Engagement/Growth: N-PAY-05 (mời mua Pro, weekly Thứ 3 14:00 local) và N-TIP-01 (bạn có biết, weekly Thứ 5 09:00 local); cập nhật §8 push MVP list. Danh sách nội dung "bạn có biết" **chưa có** — bổ sung sau | Phuongdt1 | _(pending)_ | _(chưa có CR)_ |
