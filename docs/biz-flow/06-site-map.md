---
type: sitemap
name: site-map
status: draft
dependencies:
  - ../srs/07-screen/screens/S-01-01-home-journal.md
  - ../srs/07-screen/screens/S-01-02-home-life-map.md
  - ../srs/07-screen/screens/S-01-03-onboarding.md
  - ../srs/07-screen/screens/S-02-01-rectification.md
  - ../srs/07-screen/screens/S-02-01a-rectification-questionnaire.md
  - ../srs/07-screen/screens/S-03-01-chat-priest.md
  - ../srs/07-screen/screens/S-03-02-letters-inbox.md
  - ../srs/07-screen/screens/S-04-01-life-map.md
  - ../srs/07-screen/screens/S-05-01-journal.md
  - ../srs/07-screen/screens/S-06-01-paywall.md
  - ../srs/07-screen/screens/S-07-01-settings.md
  - ../srs/07-screen/screens/S-07-02-profile.md
  - ../srs/07-screen/screens/S-09-01-inapp-notifications.md
  - ../srs/07-screen/screens/S-10-01-synastry.md
  - ../srs/07-screen/screens/S-10-02-synastry-letter.md
  - ../srs/04-features/F10-home-layout-transit-news.md
  - ../srs/04-features/F11-synastry.md
---

# Site Map — Lifelight MVP

Tổng hợp các màn hình, section trong mỗi màn và chức năng tương ứng. Mỗi section map ngược lại `Controls`/`Behaviors` trong file screen gốc — xem file gốc để biết chi tiết field/validation.

Mỗi bảng section có thêm cột **UC** tham chiếu use case tại [05-usecase-inventory.md](05-usecase-inventory.md) / [05-usecase-inventory.csv](05-usecase-inventory.csv). Bảng UC → Màn hình đầy đủ (62 UC MVP (+20 Phase 2), kèm gap) ở mục 12.

## 0. Cây điều hướng (Navigation tree)

```
S-01-03 Onboarding (13 bước, không skip)
 └─ Có giờ sinh? 
     ├─ Không → S-01-01 Home (Journal mode) [+ Transit news]
     │           └─ CTA Rectification → S-02-01 → S-02-01a
     │                                    └─ Áp dụng phương án → S-01-02 Home (Life map mode)
     └─ Có     → S-01-02 Home (Life map mode)
                  [lần đầu vào Home: hero Summary; từ lần 2: hero Transit news, Summary lùi thành tab đầu — F10]

Tab bar (sau khi unlock Life map mode):
 ├─ Home        → S-01-01 / S-01-02 (tùy access_mode)
 ├─ Life map    → S-04-01
 ├─ Ask         → S-03-01
 ├─ Journal     → S-05-01
 └─ Synastry    → S-10-01
                   └─ Chưa có profile: Form nhập ngày-giờ-nơi sinh người khác → Xác nhận & lưu
                   └─ Đã có profile: chọn/thêm người → chọn loại tương hợp → Gửi (trừ 1 turn pool)
                        └─ Trạng thái chờ (Pending) → Chuông báo khi AI xong → S-10-02 (mở phong bì)

Header (global, mọi tab):
 ├─ Avatar / Profile     → S-07-02 Hồ sơ
 │    └─ Cài đặt         → S-07-01 Settings
 ├─ Badge gói (optional) → S-06-01 Paywall
 └─ Chuông + badge unread → S-09-01 In-app notifications
      └─ Item "thư mới"  → S-03-02 Letters (phong bì)

*Tab Cảnh báo (S-08-01) → Phase 2 [docs-phase2](../docs-phase2/00-readme.md).*
```

## 1. S-01-01 — Home (Journal mode)

| Section | Chức năng | UC |
|---|---|---|
| Transit news | Tin global mới nhất theo `published_at` (F10); ẩn nếu chưa có entry | UC-NEWS-S-01 |
| Banner mode | Giải thích khác biệt Journal mode vs Life map mode | UC-USER-W-01 |
| CTA Rectification | Luôn hiện cố định; nhấn mạnh "lần đầu miễn phí"; entry point mở khóa Life map | UC-RECT-C-01 |
| Quick links | Điều hướng nhanh Journal, Ask, Cài đặt | — |
| Header — Avatar | → S-07-02 Profile | UC-BIRT-C-02 |
| Header — Chuông | Badge unread → S-09-01 In-app notifications | UC-NOTI-J-01, N-ASK-06 |

**Ghi chú:** không có entry Life map interpretation — mọi truy cập bị chặn và redirect về CTA Rectification. Transit news hiển thị độc lập `access_mode`.

## 2. S-01-02 — Home (Life map mode)

| Section | Chức năng | UC |
|---|---|---|
| Hero — Summary (lần đầu) | Tổng quan lá số hôm nay, render inline; hiển thị khi `life_map_home_visited=false` (mốc chuyển đổi Free→Pro chính) | UC-SUMM-C-01, UC-USER-J-01 |
| Hero — Transit news (từ lần 2) | Thay Summary từ lần vào Home thứ 2, vĩnh viễn; Summary lùi thành tab đầu | UC-NEWS-S-01 |
| Hàng tab lĩnh vực | Shortcut → S-04-01, lọc theo lĩnh vực; luôn đủ **6 tab** (Summary + 5 MVP) — Free chỉ mở Summary + `selected_interest`, **4 tab** khóa → paywall | UC-USER-W-02, UC-INTP-S-01 |
| Header — Avatar | → S-07-02 Profile | UC-BIRT-C-02 |
| Header — Chuông | Badge unread → S-09-01 | UC-NOTI-J-01, N-ASK-06 |

Modal dùng chung: S-06-01 Paywall (rectification lần 2+, hết quota Ask, CTA nâng cấp). *Profile slot → Phase 2.*

## 3. S-01-03 — Onboarding (13 bước)

| Section | Chức năng | UC |
|---|---|---|
| Auth | Tạo tài khoản (gắn account trước khi thu thập dữ liệu sinh) | UC-USER-C-01, UC-USER-C-02 |
| Hồ sơ cơ bản | Tên (bắt buộc); giới tính & xu hướng tính dục (tùy chọn) | UC-USER-C-03 |
| Carousel giới thiệu | Truyền thông định vị sản phẩm | — |
| Chọn gói | Tùy chọn mua Pro sớm (bỏ qua được) | UC-SUBS-C-01 |
| Dữ liệu sinh | Ngày/nơi/giờ sinh; autocomplete nơi sinh tự suy timezone | UC-BIRT-C-01 |
| Câu hỏi "Có biết giờ sinh?" | Rẽ nhánh Journal mode (không biết) vs Life map mode (biết) | UC-USER-W-01, UC-USER-W-02 |
| Chip mối quan tâm | Chọn đúng 1/5 lĩnh vực MVP (không gia đình / phong thủy-lifestyle); Free dùng cố định làm tab duy nhất trên Home | UC-USER-C-03 |
| **Style luận giải (B8a)** | Chọn 1 trong **6 style**; mặc định `beginner_friendly` | UC-USER-C-06 |
| **Độ dài luận giải (B8b)** | Segmented 3 độ dài; Free 🔒 `balanced`/`deep` | UC-USER-C-06 |
| T&C checkbox | Bắt buộc đồng ý trước khi hoàn tất | UC-USER-C-03 |
| PIN setup | Thiết lập mã khóa Journal (6 số) | UC-JOUR-W-01 |

**Ghi chú:** flow modal/stack, không cho skip (FR-02.3); không sửa dữ liệu sinh sau khi hoàn thành. Toàn bộ luồng gộp lại tương ứng UC-USER-C-03 (Hoàn thành onboarding).

## 4. S-02-01 — Rectification session

| Section | Chức năng | UC |
|---|---|---|
| Form sự kiện đời sống | Nhập nhiều sự kiện + câu trả lời AI, dẫn sang bộ câu hỏi chi tiết (S-02-01a) | UC-RECT-W-01 |
| Danh sách phương án | Hiển thị nhiều `proposed_times` do AI trả về | UC-RECT-V-01 |
| Nút Áp dụng | Chọn 1 phương án → mở Life map mode, đánh dấu ngày 0 | UC-RECT-W-02 |
| Nút Đổi phương án | Đổi miễn phí trong cửa sổ ≤2 ngày; hiển thị "còn N ngày" | UC-RECT-W-04 |
| *(Bỏ qua phương án — chưa có nút riêng trên file gốc)* | Không áp dụng phương án | UC-RECT-W-03 |
| *(Rectification lần 2+ — vào lại CTA Home)* | trừ quota re-rect trước khi chạy | UC-RECT-C-02 |

## 5. S-02-01a — Bộ câu hỏi Rectification

| Section | Chức năng | UC |
|---|---|---|
| Progress stepper (A→B→C) | Theo dõi tiến trình; hiển thị **số câu đã hỏi / 14** | UC-RECT-W-01 |
| Nhóm 0 — Screening | Phân loại biết/không biết giờ → **range thời gian giới hạn** | UC-RECT-W-01 |
| Nhóm 1 — Ngoại hình & linh hồn cung mọc | Thu thập input suy Lagna/Nakshatra AC/Pada AC | UC-RECT-W-01 |
| Nhóm 3 — Mốc sự kiện đời | Nhập sự kiện + năm để ướm đại vận (Mahadasha) | UC-RECT-W-01 |
| Ô ghi chú free text (mỗi câu) | Bổ sung sắc thái riêng, ≤250 ký tự | UC-RECT-W-01 |
| Nút "Thêm sự kiện" | Cho phép nhập nhiều mốc ở Nhóm 3 (vẫn trong trần 14 câu) | UC-RECT-W-01 |
| Ô hỏi-đáp Q&A động | The Priest hỏi thêm; **tổng ≤ 14** | UC-RECT-V-01 |
| Nút "Gửi cho The Priest" | Enable khi **≥ 3 câu**; engine dò **≤ 4h** ⊂ range | UC-RECT-W-01, UC-RECT-V-01 |

## 6. S-03-01 — Ask The Priest

| Section | Chức năng | UC |
|---|---|---|
| Form Ask | TextArea thư tâm sự ≤500 + Gửi → 202 pending | UC-CHAT-C-01 |
| Badge quota | Free 1 / Pro 3 / Lifetime 10 | UC-CHAT-J-01 |
| List Đang chờ | Turn `pending` | UC-CHAT-C-01 |
| CTA subscription | Hết quota → debit out of MVP scope | UC-CHAT-V-02 |
| Header — Avatar / Chuông | → S-07-02 / S-09-01 (global) | — |

## 6b. S-03-02 — Letters inbox (phong bì)

| Section | Chức năng | UC |
|---|---|---|
| List Letters | Thread theo ngày, 30 ngày; item = phong bì | UC-CHAT-S-01 |
| Phong bì sealed | Ẩn answer; sealed_count −1 khi mở | UC-CHAT-C-02 |
| Phong bì opened | Hiện answer + Report | UC-CHAT-C-02, UC-SAFE / report |
| Empty → Ask | CTA về S-03-01 | — |

**Entry:** deep link từ item “thư mới” trên **S-09-01**, Push N-ASK-05, hoặc banner N-ASK-06 — **không** phải đích mặc định của chuông header.

## 7. S-04-01 — Life map interpretation

| Section | Chức năng | UC |
|---|---|---|
| Chip lĩnh vực | Chọn 1 trong **5 lĩnh vực MVP** (sức khỏe, sự nghiệp, tài chính, tình yêu/đối tác, tâm linh). *Gia đình / phong thủy-lifestyle → Phase 2* | UC-INTP-S-01 |
| Segmented thời gian | Chọn khung Ngày/Tuần/Tháng/Năm | UC-INTP-S-02 |
| DatePicker | Chọn ngày bất kỳ trong [-1 năm, +2 năm] từ **hôm nay (device TZ)** | UC-INTP-S-03 |
| RichText nội dung | Hiển thị theo **style × length**; transit/dasha theo **timezone thiết bị** (FR-05b.7) | UC-INTP-V-01 |
| *(Link cảnh báo — Phase 2)* | S-08-01 deferred | — |

## 8. S-05-01 — Journal list & editor

| Section | Chức năng | UC |
|---|---|---|
| PinInput | Xác thực PIN 6 số mỗi session trước khi vào tab | UC-JOUR-W-02 |
| List entry | Hiển thị danh sách entry, mới nhất trước | UC-JOUR-S-01 |
| TextArea soạn/sửa | Ghi nội dung text-only, timestamp tự động (read-only) | UC-JOUR-C-01, UC-JOUR-C-02, UC-JOUR-C-03 |
| Xóa entry | Xác nhận trước khi hard delete (không khôi phục) | UC-JOUR-C-04 |
| *(Đổi mã PIN → S-07-01 Settings)* | Đổi passcode journal | UC-JOUR-W-03 |
| *(Xem theo lịch — chưa có màn riêng trong 07-screen)* | Gắn CALENDAR_DAY | UC-JOUR-S-02 |

## 9. S-06-01 — Paywall (gói Pro/Lifetime)

| Section | Chức năng | UC |
|---|---|---|
| Bảng so sánh gói | So sánh Free / Pro / Lifetime | UC-SUBS-C-01, UC-SUBS-C-02 |
| Restore purchase | Khôi phục entitlement đã mua trước đó | UC-USER-W-03, UC-SUBS-J-02 |

> Style luận giải: **S-07-01 Settings** / onboarding B8a — UC-USER-C-06 (không trên paywall).

## 10. S-07-02 — Profile (Hồ sơ)

| Section | Chức năng | UC |
|---|---|---|
| Avatar + tên + badge gói | Tóm tắt account | UC-SUBS-J-02 |
| Dữ liệu sinh (read-only) | Ngày / nơi / giờ / timezone — immutable | UC-BIRT-C-02 |
| Access mode | Journal vs Life map; CTA rectify nếu chưa xác minh | UC-USER-W-01/02 |
| Nút Cài đặt | → S-07-01 | — |
| Nâng cấp / Restore | → S-06-01 | UC-SUBS-C-01, UC-USER-W-03 |

**Entry:** Avatar trên header (global).

## 10b. S-07-01 — Settings

| Section | Chức năng | UC |
|---|---|---|
| Style luận giải (6) | Radio list 6 style | UC-USER-C-06 |
| Độ dài luận giải (3) | Segmented; Free 🔒 balanced/deep | UC-USER-C-06 |
| Gói & restore | Trạng thái Pro/Lifetime, nâng cấp, restore | UC-SUBS-C-02, UC-USER-W-03 |
| AI đọc journal | Toggle opt-in | Consent (FR-07.2) |
| Ngôn ngữ | `preferred_language` | — |
| Đổi mã PIN journal | Sheet 3 ô PIN + quên PIN re-auth | UC-JOUR-W-03 |
| Đăng xuất | Dialog xác nhận → revoke session | UC-USER-C-04 |
| Xóa tài khoản | Flow 2 bước, hard delete GDPR | UC-USER-C-05 |

**Entry:** từ S-07-02 Profile · Quick link “Cài đặt” trên Home · (không bắt buộc icon ⚙ riêng trên header nếu đã có Avatar).

## 11. S-09-01 — In-app notifications (chuông)

| Section | Chức năng | UC / N-* |
|---|---|---|
| List thông báo | Group theo ngày; unread dot | UC-NOTI-J-01 |
| Item thư mới (N-ASK-06) | Tap → S-03-02 Letters | N-ASK-05/06 |
| Item paywall / quota | Tap → S-06-01 / S-03-01 | N-ASK-01, N-PAY-* |
| Item rectify / aha / career | Deep link màn tương ứng | N-RECT-*, N-AHA-01, N-CAREER-01 |
| Mark all read | Đánh dấu đã đọc hết | — |
| Badge chuông (header) | = `unread_inapp_count` | GET `/notifications/badge` |

> **S-08-01 Cảnh báo (F09)** — deferred Phase 2 → [docs-phase2](../docs-phase2/00-readme.md). Khi bật, N-ALERT-* cũng vào S-09-01.

## 11b. S-10-01 — Synastry (split-view mặc định) · **MVP F11**

| Section | Chức năng | UC |
|---|---|---|
| Split-view trái | Bản đồ sao rút gọn của bản thân (tính sẵn từ Life map) | UC-SYPR-S-01 |
| Split-view phải (chưa có profile) | "Their chart" trống + CTA thêm người | UC-SYPR-C-01 |
| Split-view phải (đã có ≥1 profile) | Selector chọn profile đã lưu / CTA "Thêm người mới" (disable khi đạt cap 1 Free · 4 Pro,Lifetime) | UC-SYPR-S-01, UC-SYPR-C-01 |
| ChipGroup loại tương hợp | Love · Friendship · Partnership | UC-SYNA-C-01 |
| Badge pool | Số turn còn lại (ví dụ "3/4 lượt") | UC-SYNA-C-01 |
| Nút Gửi | Trừ 1 turn pool → 202 pending | UC-SYNA-C-01 |
| Header — Avatar / Chuông | → S-07-02 / S-09-01 (global) | — |

## 11c. S-10-02 — Synastry letter (kết quả dạng thư) · **MVP F11**

| Section | Chức năng | UC |
|---|---|---|
| Phong bì sealed | Ẩn `result_text`; tap mở → `POST /synastry/{id}/open` | UC-SYNA-C-02 |
| Phong bì opened | Rich text kết quả theo style × length; Free: nội dung ẩn bớt + CTA nâng cấp | UC-SYNA-C-02, UC-SYNA-W-01 |
| Card khóa (locked) | Khi bị drop Pro/Lifetime — mờ + CTA "Nâng cấp để mở lại" | UC-SYNA-W-02 |
| Empty → Synastry | CTA về S-10-01 | — |

**Entry:** deep link từ item "thư mới" trên **S-09-01**, N-SYNA-05/06 (mirror N-ASK-05/06) — không phải đích mặc định của chuông header.

## 12. Bảng UC → Màn hình (MVP — 62 UC)

> Phase 2 (Cảnh báo / F09, Gia đình, Lifestyle): [docs-phase2/14-usecase-from-object-phase2.csv](../../docs-phase2/srs/14-usecase-from-object-phase2.csv) · 20 UC.

| UC_ID | Tên | Actor | Màn hình |
|---|---|---|---|
| UC-USER-C-01 | Đăng ký tài khoản | User chưa đăng nhập | S-01-03 |
| UC-USER-C-02 | Đăng nhập | User chưa đăng nhập | S-01-03 |
| UC-USER-C-03 | Hoàn thành onboarding | User | S-01-03 |
| UC-USER-W-01 | Vào Journal mode | User | S-01-01 |
| UC-USER-W-02 | Vào Life map mode | User | S-01-02 |
| UC-USER-C-04 | Đăng xuất | User | S-07-01 |
| UC-USER-C-05 | Xóa tài khoản | User | S-07-01 |
| UC-USER-W-03 | Restore purchase | User | S-06-01 |
| UC-USER-J-01 | Reset trạng thái aha đã dùng | System | S-01-02 (ngầm) |
| UC-USER-V-01 | Nhận aha moment Free 1 lần | User | S-01-02 |
| UC-BIRT-C-01 | Nhập dữ liệu sinh | User | S-01-03 |
| UC-BIRT-C-02 | Xem dữ liệu sinh | User | S-07-02 |
| UC-BIRT-V-01 | Tính life map | System | S-01-02 (ngầm) |
| UC-RECT-C-01 | Bắt đầu rectification | User | S-01-01 → S-02-01 |
| UC-RECT-C-02 | Bắt đầu rectification lần 2+ | User | S-02-01 |
| UC-RECT-W-01 | Gửi sự kiện và chạy | User | S-02-01, S-02-01a |
| UC-RECT-W-02 | Áp dụng phương án giờ sinh | User | S-02-01 |
| UC-RECT-W-03 | Bỏ qua phương án | User | S-02-01 |
| UC-RECT-W-04 | Đổi sang phương án giờ sinh khác | User | S-02-01 |
| UC-RECT-V-01 | AI hỏi-đáp suy giờ sinh | The Priest | S-02-01 |
| UC-INTP-S-01 | Xem luận giải theo lĩnh vực | User | S-04-01 |
| UC-INTP-S-02 | Xem luận giải theo khung thời gian | User | S-04-01 |
| UC-INTP-S-03 | Chọn ngày bất kỳ xem luận giải | User | S-04-01 |
| UC-INTP-V-01 | Sinh luận giải theo style tier | The Priest | S-04-01 |
| UC-INTP-J-01 | Cập nhật luận giải theo transit/dasha | System | S-04-01 (ngầm) |
| UC-JOUR-C-01 | Tạo journal entry | User | S-05-01 |
| UC-JOUR-C-02 | Xem chi tiết journal | User | S-05-01 |
| UC-JOUR-C-03 | Sửa journal entry | User | S-05-01 |
| UC-JOUR-C-04 | Xóa journal entry | User | S-05-01 |
| UC-JOUR-S-01 | Xem danh sách journal | User | S-05-01 |
| UC-JOUR-S-02 | Xem journal theo lịch | User | — (Lịch) |
| UC-JOUR-J-01 | Mã hóa journal khi lưu | System | S-05-01 (ngầm) |
| UC-JOUR-V-01 | Dùng journal cá nhân hóa AI | The Priest | S-03-01 (ngầm) |
| UC-JOUR-W-01 | Đặt mã PIN khóa journal (bắt buộc) | User | S-01-03 / S-05-01 |
| UC-JOUR-W-02 | Mở khóa journal bằng PIN (mỗi session) | User | S-05-01 |
| UC-JOUR-W-03 | Đổi mã PIN journal | User | S-07-01 / S-07-01a |
| UC-CHAT-C-01 | Gửi Ask cho The Priest | User | S-03-01 |
| UC-CHAT-C-02 | Mở / đọc thư (phong bì) | User | S-03-02 |
| UC-CHAT-W-01 | AI trả lời Ask (async) | The Priest | S-03-02 (sealed) |
| UC-CHAT-W-02 | Đánh dấu lỗi AI/server | System | S-03-01 (ngầm) |
| UC-CHAT-W-03 | hoàn lượt quota | System | S-03-01 (ngầm) |
| UC-CHAT-S-01 | Xem Letters 30 ngày | User | S-03-02 |
| UC-CHAT-J-01 | Reset quota Ask hằng ngày | System | S-03-01 (ngầm) |
| UC-CHAT-J-02 | Nạp memory context 30 ngày | System | S-03-01 (ngầm) |
| UC-CHAT-V-01 | Trả lời theo ngữ cảnh account | The Priest | S-03-02 (ngầm) |
| UC-CHAT-V-02 | Tiếp tục Ask (out of MVP — hard stop) | User | S-03-01 → S-06-01 |
| UC-SUBS-C-01 | Mua Pro tháng/năm | User | S-06-01 |
| UC-SUBS-C-02 | Mua Lifetime | User | S-06-01 |
| UC-USER-C-06 | Đổi style luận giải (6) | User | S-01-03 B8a / S-07-01 |
| UC-SUBS-W-02 | Drop gói khi hết hạn | System | S-06-01 (ngầm) |
| UC-SUBS-W-03 | Nâng Lifetime từ Pro | User Pro/Lifetime | S-06-01 |
| UC-SUBS-J-01 | Verify receipt IAP | System | S-06-01 (ngầm) |
| UC-SUBS-J-02 | Khôi phục entitlement | System | S-06-01 (ngầm) |
| UC-NOTI-J-01 | Gửi thông báo push/in-app | System | S-09-01 (+ Push) |
| UC-LIFE-S-01 | Xem màn Sự nghiệp-Tài chính | User | — (Màn Sự nghiệp-Tài chính — gap) |
| UC-LIFE-J-01 | Đẩy cập nhật theo transit | System | app (ngầm) / N-CAREER-01 |
| UC-SAFE-V-01 | Xử lý câu hỏi khủng hoảng nhạy cảm | The Priest | S-03-01 (ngầm) |
| UC-SAFE-J-01 | Rate-limit chống lạm dụng | System | S-03-01 (ngầm) |
| UC-SYPR-C-01 | Tạo profile người khác (nhẹ, tái sử dụng) | User | S-10-01 |
| UC-SYPR-S-01 | Xem/chọn profile đã lưu | User | S-10-01 |
| UC-SYNA-C-01 | Gửi yêu cầu synastry (chọn loại + trừ pool) | User | S-10-01 |
| UC-SYNA-W-01 | AI trả lời synastry (async, sealed) | The Priest | S-10-02 (sealed) |
| UC-SYNA-C-02 | Mở phong bì kết quả synastry | User | S-10-02 |
| UC-SYNA-J-01 | Top-up pool +4 khi Pro yearly/Lifetime mốc năm | System | S-10-01 (ngầm) |
| UC-SYNA-W-02 | Khóa nội dung + profile khi drop Pro/Lifetime | System | S-10-01/S-10-02 (ngầm) |
| UC-SYNA-W-03 | Mở khóa lại toàn bộ khi mua lại Pro/Lifetime | System | S-10-01/S-10-02 (ngầm) |

### Gap — chưa có screen file (MVP)

- Màn **Lịch** — UC-JOUR-S-02
- Màn **Sự nghiệp & Tài chính** (FR-12) — UC-LIFE-S-01, UC-LIFE-J-01

> *Màn Cảnh báo (S-08-01) / UC-ALER-* → Phase 2.*  
> *Đã có:* **S-07-02 Profile**, **S-07-01 Settings**, **S-09-01 In-app notifications** (chuông), **S-10-01/S-10-02 Synastry**.

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Thêm tab Synastry (5 tab bar); thêm §11b S-10-01, §11c S-10-02; thêm 8 dòng UC F11 vào bảng §12 | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |
