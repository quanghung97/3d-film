---
type: flow
name: user-flow
status: draft
---

> User Flow **độc lập** (migrate từ UserFlow/user-flow-lifelight.md).

# UI Flow Spec — Lifelight MVP (By Flow)

**Version:** 1.1.0
**Author:** Phuongdt1
**Last Updated:** 2026-08-03 (thêm UI Flow BF-09 Synastry — [CR-20260803](../change-requests/CR-20260803-synastry-feature.md))
**Source:** [01-business-flow.md](01-business-flow.md) · [permission-matrix](../srs/09-permission-matrix.md)
**Description:** Mỗi Business Flow (BF-xx) → 1 UI Flow. Map F01–F11 MVP (trừ F09 Cảnh báo/BF-05 → Phase 2) — xem [06-conventions.md](../srs/06-conventions.md).

---

## UI Flow: BF-00 — Auth · F01

**Goal:** User có session hợp lệ trước mọi luồng khác.
**Actors:** User chưa đăng nhập → User đã đăng nhập.

- **Entry points:** cold start app · session hết hạn (AUTH-001).
- **Core steps:** Welcome → Apple / Google / Email → verify → tạo hoặc khôi phục USER.
- **States:**
  - *Tài khoản mới* → chuyển BF-01 (onboarding bắt buộc).
  - *Tài khoản cũ + đã onboarding* → Home (BF-08).
  - *Provider lỗi* → AUTH-005, không tạo account.
- **Exit points:** JWT session; USER + 
## UI Flow: BF-01 — Onboarding & phân nhánh · F02

**Goal:** User mới hoàn thành onboarding → Journal mode hoặc Life map mode trong 1 phiên.
**Actors:** User đã đăng nhập (sau BF-00).

- **Entry points:** sau BF-00 với `onboarding_completed=false`.
- **Core steps (UI touchpoints):**
  1. **Carousel giải thích tính năng** (Journal, Ask The Priest, Life map, Rectification). *Cảnh báo (F09), Multi-profile, Lifestyle → Phase 2.*
  2. **Màn giới thiệu gói** (Free vs Pro) — có thể **mua Pro ngay**; paywall onboarding chỉ nói **Pro 2 style**.
  3. Nhập tên + **giới tính** + **xu hướng tính dục** (tùy chọn) → nhập nơi sinh (autocomplete).
  4. **Màn hỏi "có biết chắc giờ sinh không?"** → Có: nhập ngày+giờ; Không: chỉ nhập ngày (auto Journal mode).
  5. Chọn mối quan tâm ưu tiên → T&C + disclaimer (consent bắt buộc).
  6. Đặt **PIN journal** (bắt buộc).
- **States:**
  - *Không chắc giờ sinh* → **auto Journal mode** (CTA rectification trên Home).
  - *Có giờ sinh* → tính life map → aha moment (hiển thị qua BF-08 lần đầu Home).
  - *Mua Pro ở bước 2* → verify receipt (BF-04); tùy chọn.
  - *Chặn skip*: không bỏ qua onboarding (FR-02.3).
- **Exit points:** Home Journal (S-01-01) hoặc Home Life map (S-01-02). Ghi: USER_ONBOARDING, BIRTH_DATA, CONSENT, INTEREST.

## UI Flow: BF-02 — Rectification · F03

**Goal:** Tìm giờ sinh → mở Life map.
**Actors:** User · The Priest.

- **Entry points:** CTA Rectification trên Home (Journal mode) · banner "mở khóa Life map".
- **Core steps:** Screening → range giới hạn → Nhập sự kiện + Q&A (**3–14 câu**) → Màn kết quả (engine dò **≤4h** ⊂ range) → Áp dụng / Đổi phương án / Bỏ qua.
- **States:**
  - **Bounds phiên:** submit khi **≥3 câu**; khóa hỏi thêm khi **=14** (FR-03.11).
  - **Engine:** mỗi `proposed_time` ∈ cửa sổ **≤4h** ⊂ range screening (FR-03.10).
  - **Limit/Paywall:** lần 2+ → trừ quota re-rect; thiếu → paywall nâng Pro/Lifetime.
  - **Đổi phương án:** chọn lại phương án khác **miễn phí trong cửa sổ 2 ngày** (ngày áp dụng đầu = ngày 0, đến hết ngày 2); sau đó phải rectify lại (trừ quota re-rect).
  - **Safety:** giữ nguyên entry journal trước rectification.
- **Exit points:** Life map mode (nếu Áp dụng) / vẫn Journal mode (nếu Bỏ qua). Ghi: RECTIFICATION_SESSION, LIFE_EVENT, cập nhật BIRTH_DATA.time_verified, USER.access_mode.

## UI Flow: BF-03 — Ask The Priest · F06

**Goal:** Gửi Ask async; nhận thư qua chuông + phong bì (không chat realtime).
**Actors:** User · The Priest · System.

- **Entry points:** tab **Ask** · CTA Home · chuông header → Letters.
- **Core steps:**
  1. S-03-01: soạn thư tâm sự ≤**500** → Gửi → 202 pending + Đang chờ.
  2. AI trả lời nền → **N-ASK-05 Push** + **N-ASK-06 In-app** + badge chuông +1 (sealed).
  3. S-03-02: khung dạng hộp thư theo ngày; mở **phong bì thư cổ** → đọc answer (từ chuông hoặc deep link push).
- **States:**
  - **Validation:** sai cấu trúc → không trừ lượt.
  - **Pending:** không hiện answer trên Ask.
  - **Sealed / Opened:** Letters; mở không trừ quota.
  - **Limit/Paywall:** hết quota → subscription / S-06-01.
  - **Error/Refund:** lỗi AI → hoàn + toast.
  - **Safety:** khủng hoảng → trả lời chung (vẫn sealed envelope).
- **Exit points:** ASK_TURN (Answered sealed→opened / Refunded). **Reused UI:** Paywall; header chuông global.

## UI Flow: BF-07 — Xem luận giải Life map · F05

**Goal:** Xem luận giải theo lĩnh vực và theo ngày/tuần/tháng/năm.
**Actors:** User (Life map mode) · The Priest (sinh nội dung).

- **Entry points:** tab Life map · Home CTA · từ lịch (chọn ngày).
- **Core steps:**
  1. Chọn **lĩnh vực** (chip MVP: sức khỏe, sự nghiệp, tài chính, tình yêu, tâm linh).
  2. Chọn **khung thời gian** (segmented: Ngày / Tuần / Tháng / Năm).
  3. *(tùy chọn)* Chọn **một ngày bất kỳ** trên lịch → xem luận giải ngày đó (**biên ngày / “hôm nay” theo timezone thiết bị**, FR-05b.7).
  4. Đọc nội dung. *(Link cảnh báo / Lifestyle → Phase 2.)*
- **States:**
  - **Timezone transit:** `scope_date` và transit/dasha tính theo **timezone thiết bị**, không TZ nơi sinh (FR-05b.7).
  - **Style × length (user pref):** cùng lĩnh vực/khung theo **`preferred_interpretation_style`** + **`preferred_interpretation_length`** (glossary); Free cap độ dài `brief`.
  - **Đổi tuỳ chọn:** Settings hoặc onboarding B8a/B8b — apply ngay (UC-USER-C-06).
  - **Journal mode block:** chưa mở Life map → không truy cập (FR-05.2), thấy CTA rectification.
  - **Loading:** đang sinh luận giải theo transit/dasha.
- **Exit points:** INTERPRETATION (viewed). **Reused UI:** Lịch (chung BF-06).

## UI Flow: BF-04 — Monetization & tier · F08

**Goal:** Free→Pro/Lifetime; đổi style tại Settings; drop khi hết hạn.
**Actors:** User · IAP Store · System.

- **Entry points:** paywall khi chạm value khóa · Settings · CTA "Nâng cấp".
- **Core steps:** Màn so sánh gói (Free/Pro/Lifetime) → Chọn gói → IAP → Xác nhận.
- **States:**
  - **Verify:** receipt fail → báo lỗi, không đổi gói.
  - **Drop:** hết hạn → hạ Free ngay, **giữ dữ liệu**; cap **độ dài** về `brief`.
  - **Restore:** "Khôi phục giao dịch" khi cài lại/đổi máy.
- **Exit points:** SUBSCRIPTION/ENTITLEMENT cập nhật; header hiển entitlement snapshot. **Reused UI:** Paywall (chung nhiều flow).

> **UI Flow BF-05 / F09 (Cảnh báo)** — deferred Phase 2 → [docs-phase2](../docs-phase2/00-readme.md).

## UI Flow: BF-06 — Journal (khóa PIN) & Lịch · F04

**Goal:** Ghi/đọc journal an toàn, xem theo lịch.
**Actors:** User.

- **Entry points:** tab Journal · màn Lịch · CTA từ Home.
- **Core steps:** **Mở khóa bằng PIN (mỗi session)** → Danh sách journal (mới nhất trước) → Tạo/Sửa/Xóa entry → Xem lịch (journal/sự kiện).
- **States:**
  - **PIN bắt buộc:** lần đầu → đặt PIN; mỗi session → nhập PIN (FR-04.8/9).
  - **No backdate:** không cho đổi ngày entry sang ngày khác.
  - **Opt-in:** bật AI đọc journal (mặc định tắt).
- **Exit points:** JOURNAL_ENTRY (created/updated/deleted soft), CALENDAR_DAY cập nhật has_journal.

## UI Flow: BF-09 — Synastry · F11

**Goal:** Gửi yêu cầu tương hợp async; nhận thư qua chuông + phong bì riêng (mirror BF-03, không trừ quota Ask).
**Actors:** User · The Priest · System.

- **Entry points:** tab **Synastry** · chuông header → Synastry letters.
- **Core steps:**
  1. S-10-01: split-view (bản thân trái / "Their chart" phải) → chọn/thêm profile → chọn loại tương hợp (Love/Friendship/Partnership) → Gửi → 202 pending.
  2. AI trả lời nền → **N-SYNA-05 Push** + **N-SYNA-06 In-app** + badge chuông +1 (sealed, tracking riêng Ask).
  3. S-10-02: khung dạng hộp thư theo ngày; mở **phong bì thư cổ** → đọc result_text (Free: nội dung ẩn bớt).
- **States:**
  - **Validation:** chưa chọn loại tương hợp → không trừ turn.
  - **Profile cap:** Free 1, Pro/Lifetime 4 — đạt cap → AUTH-003, CTA nâng cấp.
  - **Pool:** dùng chung mọi profile × loại; hết pool → QUOTA-001 → paywall.
  - **Top-up:** chỉ Pro yearly renew / Lifetime mốc năm → +4, không trần; Pro monthly renew không top-up.
  - **Sealed / Opened:** Free thấy teaser, không hard block.
  - **Drop/Re-unlock:** hết Pro/Lifetime → khóa nội dung + profile (mới nhất trước, giữ dữ liệu); mua lại → mở khóa toàn bộ ngay.
  - **Error/Refund:** lỗi AI → hoàn turn vào pool + toast.
- **Exit points:** SYNASTRY_TURN (AnsweredSealed→AnsweredOpened / Refunded / AnsweredLocked). **Reused UI:** Paywall; header chuông global.

## UI Flow: BF-08 — Home Summary / Transit news & tab lĩnh vực · F10

**Goal:** Hero động + shortcut sang Life map; Transit news trên cả hai mode Home.
**Actors:** User đã đăng nhập.

- **Entry points:** tab Home · quay lại app sau onboarding/rectification.
- **Core steps:**
  1. Life map lần đầu: hero **Summary** + hàng tab **6 tab** (Summary + 5 lĩnh vực MVP).
  2. Life map từ lần 2: hero **Transit news**; Summary lùi thành tab đầu.
  3. Journal Home: chỉ **Transit news** inline (S-01-01).
  4. Bấm tab mở khóa → S-04-01; tab khóa (Free) → S-06-01.
- **States:**
  - *Free:* 6 tab hiển thị; chỉ Summary + `selected_interest` mở; **4 tab** khóa.
  - *Transit news empty:* ẩn hero, không chặn Home.
  - *Pro/Lifetime:* mọi tab mở khóa.
- **Exit points:** S-04-01 (interpretation), S-06-01 (paywall). Ghi: `life_map_home_visited`, TRANSIT_NEWS read.

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Thêm UI Flow BF-09 Synastry (mirror BF-03) | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |
