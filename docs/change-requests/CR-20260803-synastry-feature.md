# Change Request (CR) — Bổ sung tính năng Synastry vào MVP

**CR ID:** CR-20260803-synastry-feature
**Date Created:** 2026-08-03
**Status:** Approved

## 1) Request

- **Requester:** Phuongdt1 (Product/BA)
- **Reason (Why change?):**
  - Sản phẩm hiện chỉ có luận giải cho bản thân user (Ask The Priest + Life map). Synastry (so sánh lá số với người khác) là nhu cầu monetization mạnh (Love/Friendship/Partnership) nhưng đang bị **deferred Phase 2** với model cũ (multi-profile đầy đủ 5/8 slot, quota 2-6/tháng) — quá nặng để ship sớm.
  - Yêu cầu nghiệp vụ mới: đưa Synastry vào **MVP chính thức** với model **nhẹ hơn nhiều** — không cần multi-profile slot đầy đủ, giới hạn theo **pool turn dùng chung toàn tài khoản** (không phải theo từng profile), và tái dùng UX "thư tâm sự" đã có ở Ask The Priest (async, phong bì sealed) để nhất quán trải nghiệm và tiết kiệm effort thiết kế mới.
- **Priority:** P0
- **Deadline (if any):** _(chưa chốt — theo kế hoạch Wave 2)_

## 2) Scope

- [x] Flow
- [x] UI
- [x] Logic/Rules
- [x] Data/Schema
- [x] API Contract
- [ ] Copy/Content
- [ ] NFR (performance/security/legal)

**In scope (explicit):**
- [x] Feature mới **Synastry** (F11) — nhập/lưu ngày-giờ-nơi sinh người khác (profile nhẹ, tái sử dụng được).
- [x] Giới hạn quota theo **pool turn dùng chung/tài khoản** (không phải theo profile): Free 1 turn tổng, Pro/Lifetime 4 turn tổng — áp dụng cho **cả 3 loại tương hợp** (Love/Friendship/Partnership) cộng gộp.
- [x] Giới hạn **số profile** (người khác) được tạo: Free 1, Pro/Lifetime 4.
- [x] Free: 1 lượt synastry nhưng **ẩn bớt nội dung** câu trả lời (teaser/paywall một phần).
- [x] Pro Vệ đà và Pro thường **ngang quyền synastry** (giống nguyên tắc ngang giá hiện có ở Ask).
- [x] Cơ chế **top-up pool theo renewal năm** (Pro yearly renew / Lifetime mốc năm): cộng dồn **+4 turn** vào pool hiện có, **không giới hạn trần tích lũy**. Pro tháng **không** top-up khi renew hằng tháng.
- [x] Hết Pro/Lifetime (drop) → hạ Free ngay; **khóa nội dung** các synastry đã tạo (không xóa dữ liệu) — mở khóa lại ngay khi mua lại Pro/Lifetime.
- [x] Kết quả synastry hiển thị **dạng thư** (giống văn phong Ask The Priest), theo cơ chế **async + phong bì sealed** (chờ AI → chuông báo → mở phong bì mới đọc) — nhất quán với F06 Ask nhưng **tracking riêng** (không tốn quota chat).
- [x] Thêm **tab Synastry vào bottom nav bar**.
- [x] Màn mặc định của tab Synastry: **bản đồ sao rút gọn của bản thân bên trái**, **"Their chart" rút gọn để trống bên phải** (placeholder chọn/thêm người so sánh).
- [x] Chọn loại tương hợp: **Love / Friendship / Partnership** (áp dụng cùng giới hạn quota pool ở trên).

**Out of scope (explicit):**
- [ ] Multi-profile đầy đủ (relation_tag, slot Pro 5/Lifetime 8, mua thêm slot) — **không** khôi phục nguyên bản F07 Phase 2 cũ; profile trong CR này là bản **nhẹ, chỉ phục vụ Synastry**.
- [ ] Bán lượt lẻ / pay-per-use synastry — **giữ nguyên nguyên tắc hard-limit only** của MVP (không tạo ngoại lệ mua giọt nước/wallet).
- [ ] Cảnh báo vận hạn cho hồ sơ người khác (F09 Alerts) — vẫn Phase 2.
- [ ] Đổi/xóa profile sau khi tạo — giữ nguyên tắc hiện có "không cho xóa hồ sơ" trừ khi được yêu cầu khác đi.

## 3) References (existing docs / screens / tickets)

- [x] [`srs/09-permission-matrix.md`](../srs/09-permission-matrix.md) — §2 dòng 16/17/18/19, §4 bảng quota, §6 quy tắc chuyển gói — **nguồn số cũ (Phase 2) cần thay bằng model mới**.
- [x] [`design/04-database-spec.md`](../design/04-database-spec.md) — ERD `PROFILE`, `SYNASTRY_REQUEST`, `ENTITLEMENT.synastry_monthly_quota`, `profile_slots` — cần entity/field mới cho pool-based quota + trạng thái sealed/opened.
- [x] [`biz-flow/07-state-machines.md`](../biz-flow/07-state-machines.md) — state machine `PROFILE` (§5) hiện gắn với slot Pro/Lifetime cũ; cần state machine mới `SYNASTRY_TURN` (mirror `ASK_TURN` §4) + cập nhật `PROFILE` cho model nhẹ.
- [x] [`srs/04-features/F06-the-priest-chat.md`](../srs/04-features/F06-the-priest-chat.md) — mẫu tham chiếu cho async + Letters/phong bì (REQ-ASK-001b) áp dụng tương tự cho Synastry.
- [x] [`srs/04-features/F08-subscription-wallet.md`](../srs/04-features/F08-subscription-wallet.md) — REQ-SUBS-002 (drop gói giữ dữ liệu, khóa quyền) + cần thêm rule top-up pool theo renewal năm.
- [x] [`biz-flow/06-site-map.md`](../biz-flow/06-site-map.md) — mục 0 (cây điều hướng, tab bar 4 tab hiện tại) cần thêm tab Synastry; cần thêm mục màn hình mới.
- [x] [`srs/08-error-catalog.md`](../srs/08-error-catalog.md) — mã QUOTA-001/AUTH-003 dùng lại; cần thêm biến thể message cho Synastry.
- [x] [`srs/10-notifications.md`](../srs/10-notifications.md) — cần thêm N-SYNA-* (mirror N-ASK-05/06) cho "thư synastry sẵn sàng".
- [x] [`design/api/01-core-api.md`](../design/api/01-core-api.md) — mục "Profiles & synastry — F07 (Phase 2)" hiện đánh dấu **không ship MVP** — cần tách API Synastry MVP ra khỏi khối Phase 2.
- [x] [`srs/01-overview.md`](../srs/01-overview.md) — §4.1/4.2 (Synastry hiện ở Phase 2 §4.2), FR-08/FR-09 — cần đưa Synastry (bản rút gọn) vào §4.1 MVP, giữ multi-profile đầy đủ ở Phase 2.
- [x] [`srs/04-features/00-priority-matrix.md`](../srs/04-features/00-priority-matrix.md) — cần thêm dòng F11 Synastry vào bảng Wave 2 MVP.
- [x] [`doc-rework/docs-phase2/srs/04-features/F07-multi-profile-synastry.md`](../../doc-rework/docs-phase2/srs/04-features/F07-multi-profile-synastry.md) — nguồn logic cũ, **không sửa** (ngoài phạm vi doc-mvp) nhưng cần ghi chú "superseded cho MVP bởi F11" để tránh nhầm lẫn khi đối chiếu.

## 4) Acceptance Criteria

- [ ] User Free tạo được tối đa **1 profile** người khác và xem **1 lượt synastry** với nội dung **bị ẩn bớt** (teaser + CTA nâng cấp để xem đầy đủ).
- [ ] User Pro/Lifetime tạo được tối đa **4 profile**, dùng chung **pool 4 turn** cho bất kỳ tổ hợp profile × loại (Love/Friendship/Partnership) nào — ví dụ 3 turn cho 3 loại với cùng 1 người + 1 turn Love với người khác là hợp lệ.
- [ ] Khi Pro yearly renew hoặc Lifetime tới mốc năm → pool synastry **cộng dồn +4** vào số turn còn lại (không reset về 4, không có trần).
- [ ] Pro **tháng** renew hằng tháng **không** cộng thêm turn.
- [ ] Hết Pro/Lifetime (drop) → hạ Free ngay; các synastry đã tạo trước đó **bị khóa nội dung** (ẩn, không xóa) — mua lại Pro/Lifetime → mở khóa lại toàn bộ ngay lập tức.
- [ ] Kết quả synastry giao qua cơ chế **async + phong bì sealed** giống Ask (chuông báo khi AI xong → mở phong bì mới đọc) và **không trừ quota Ask/chat**.
- [ ] Tab **Synastry** xuất hiện trên bottom nav bar; màn mặc định hiển thị **lá số rút gọn bản thân (trái)** + **"Their chart" trống (phải)** làm điểm vào chọn/thêm người so sánh.
- [ ] User chọn 1 trong 3 loại tương hợp (Love/Friendship/Partnership) trước khi gửi yêu cầu synastry; mỗi lần gửi tốn đúng 1 turn trong pool.

## 5) Estimate (time & effort)

> Estimate theo góc nhìn **01 dev middle**, có hỗ trợ **AI agent ~50%** (tăng tốc đọc/tóm tắt tài liệu, liệt kê impact, soạn draft docs, kiểm tra consistency; **không** giảm effort quyết định nghiệp vụ, xử lý ambiguity, reconcile mâu thuẫn tài liệu, review cuối).

**Estimate confidence:** Medium — số quota/profile đã chốt qua trao đổi trực tiếp với requester; điểm còn mở là UX chi tiết màn hình split-view và có cần entity `SYNASTRY_TURN` tách biệt `ASK_TURN` hay tái dùng chung bảng (xem §6B rủi ro).

### A) Effort breakdown

| Work item | Effort (hours) | Notes/assumptions |
|---|---:|---|
| Flow updates (site-map nav, user journey, state machine SYNASTRY_TURN + PROFILE nhẹ) | 6 | Thêm §0 nav tree, state diagram mới; sửa PROFILE state machine hiện có |
| UI spec updates (2 màn mới: split-view mặc định + chọn loại/gửi + đọc thư kết quả) | 8 | Theo pattern S-03-01/S-03-02 (Ask/Letters) — tái dùng phần lớn UX phong bì |
| Logic/rules updates (permission matrix, ERD, error/notification catalog, API contract, PRD FR-08/09, priority matrix) | 10 | Nhiều file con phải đồng bộ số liệu quota mới (pool thay vì per-profile) |
| Consistency pass (cross-doc: đối chiếu lại mọi chỗ tham chiếu "Synastry Phase 2" cũ, đảm bảo không còn số liệu 2/6-tháng cũ sót lại) | 4 | Rủi ro cao nhất — nhiều file (09-permission-matrix, 04-database-spec, 01-overview, priority-matrix, core-api) đều có số cũ |
| **Tổng** | **~28h (~3.5 MD)** | |

### B) Timeline

- **Start:** 2026-08-04
- **Finish:** 2026-08-07 (giả định 1 dev middle full-time, không blocker)
- **Milestones (optional):**
  - 2026-08-04: Duyệt CR + chốt open points (§6B)
  - 2026-08-05: Cập nhật flow + data/logic docs (permission matrix, ERD, state machine)
  - 2026-08-06: Feature spec F11 + 2 screen spec mới + API/error/notification catalog
  - 2026-08-07: Consistency pass toàn bộ doc-mvp + review cuối

### C) Risks / dependencies (affect estimate)

- [ ] Chưa chốt: entity `SYNASTRY_TURN` tách riêng hay mở rộng `ASK_TURN` — ảnh hưởng ERD + API + effort review.
- [ ] Chưa chốt: khi Free downgrade còn 1 profile hiển thị, hệ thống khóa profile nào nếu Free trước đó (lúc còn Pro) đã tạo nhiều hơn 1 — áp dụng rule "khóa theo thứ tự tạo mới nhất trước" (giống PROFILE hiện có) — **cần xác nhận** trước khi viết state machine.
- [ ] Chưa chốt: profile cap của **Lifetime** — CR này giả định **bằng Pro (4 profile)** theo tinh thần "Lifetime bằng Pro" đã chốt cho turn pool, nhưng requester chưa xác nhận rõ ràng riêng cho số profile.
- [ ] Đưa Synastry từ Phase 2 → MVP nghĩa là PRD FR-08/FR-09 phải viết lại (tách phần "multi-profile đầy đủ" giữ Phase 2 khỏi phần "profile nhẹ cho Synastry" chuyển MVP) — rủi ro contradiction nếu không review kỹ.

## 6) Impact Analysis

### A) Affected documents

| Doc | Type (Flow/UI/Logic/...) | Impact summary |
|---|---|---|
| `srs/01-overview.md` | Logic/PRD | Chuyển Synastry (bản rút gọn) từ §4.2 Phase 2 sang §4.1 MVP Wave 2; viết lại FR-09 (bỏ Pro 1/ngày·2/tháng, Lifetime 1/ngày·6/tháng cũ → pool 4 turn dùng chung); FR-08 chỉ giữ phần multi-profile đầy đủ ở Phase 2 |
| `srs/09-permission-matrix.md` | Logic/Pricing | Dòng 18/19 (§2), bảng §4 Synastry/tháng, §5.0/5.1 capacity — thay số cũ (Pro 2/tháng, Lifetime 6/tháng, cùng slot Pro5/LT8) bằng model pool 4-turn + profile cap 1/4 |
| `design/04-database-spec.md` | Data/Schema | `ENTITLEMENT` thêm field pool synastry (không phải `synastry_monthly_quota` cố định); `PROFILE` bỏ ràng buộc `relation_tag`/slot Pro5-LT8 cũ, thêm cap 1 (Free)/4 (Pro,LT); entity mới hoặc mở rộng cho trạng thái sealed/opened của kết quả synastry |
| `biz-flow/07-state-machines.md` | Flow | Thêm state machine `SYNASTRY_TURN` (mirror ASK_TURN §4: Pending → AnsweredSealed → AnsweredOpened); sửa `PROFILE` (§5) bỏ phụ thuộc slot cũ |
| `biz-flow/06-site-map.md` | UI/Flow | §0 cây điều hướng: tab bar 4→5 tab (thêm Synastry); thêm mục màn hình Synastry (split-view mặc định, chọn loại, kết quả) |
| `srs/04-features/00-priority-matrix.md` | Logic | Thêm dòng F11 Synastry (P0, Wave 2, FR-09) vào bảng Feature × Wave |
| `srs/04-features/F11-synastry.md` *(mới)* | Logic | Feature spec đầy đủ (REQ-SYNA-*) theo pattern F06 |
| `srs/03-user-stories/11-synastry.md` *(mới)* | Flow | User story độc lập, sequence diagram, AC — theo pattern US-PROF-01 cũ nhưng số liệu mới |
| `srs/07-screen/screens/S-10-01-synastry.md` *(mới)* | UI | Màn mặc định split-view (lá số bản thân trái / Their chart trống phải) + chọn loại tương hợp |
| `srs/07-screen/screens/S-10-02-synastry-letter.md` *(mới)* | UI | Màn/khối kết quả dạng thư — phong bì sealed/opened |
| `srs/08-error-catalog.md` | Logic | Thêm biến thể AUTH-003 (Free vượt 1 profile), QUOTA-001 (hết pool turn) cho Synastry |
| `srs/10-notifications.md` | Copy/Logic | Thêm N-SYNA-05/06 (mirror N-ASK-05/06) — "The Priest đã gửi thư tương hợp" |
| `design/api/01-core-api.md` | API | Tách khối "Profiles & synastry — F07 (Phase 2)" — MVP có API riêng `POST /synastry-profiles`, `POST /synastry`, `POST /synastry/{id}/open`, `GET /synastry` |
| `srs/06-domains-mvp.md` | Logic | *(kiểm tra)* — xác nhận không xung đột với domain luận giải hiện có |
| `00-readme.md` (doc-mvp root) | Doc-index | Bỏ dòng "Phase 2 (alerts, multi-profile, synastry...) vẫn deferred" — làm rõ **synastry rút gọn đã vào MVP**, multi-profile đầy đủ vẫn Phase 2 |
| `biz-flow/01-business-flow.md` *(bổ sung 2026-08-03, phát hiện khi consistency pass)* | Flow | Thêm BPMN mới **BF-09 Synastry** (mirror BF-03 Ask); sửa dòng mô tả đầu file "F01–F10" → gồm F11 |
| `biz-flow/02-user-flow.md` *(bổ sung)* | Flow | Thêm UI Flow BF-09 Synastry (mirror BF-03); sửa dòng mô tả đầu file |
| `biz-flow/03-user-journey.md` *(bổ sung)* | Flow | Thêm nhánh Synastry vào hành trình C (Free→Pro) hoặc "một ngày điển hình" §4 |
| `biz-flow/05-usecase-inventory.md` + `.csv` *(bổ sung)* | Flow | Thêm 8 UC Synastry (UC-SYPR-*/UC-SYNA-*) vào bảng tổng, use case diagram, RACI; sửa dòng "62 UC MVP"; sửa 3 dòng CSV UC-SUBS-C-01/C-02/J-01 (số slot/synastry cũ trong `Business_Rules` — cấp ENTITLEMENT không còn "2/6 synastry/tháng") |
| `biz-flow/08-system-context.md` *(bổ sung)* | Flow | Sửa dòng "Phase 2 (2026-07-22): FR-08/09/10/11/12 deferred (...Synastry...)" — bỏ Synastry khỏi liệt kê Phase 2 |
| `srs/06-conventions.md` *(bổ sung)* | Logic/Convention | Thêm dòng F11 vào bảng "Feature ↔ User Story" và "Feature ↔ Business Flow" (BF-09 = F11) — nguồn chuẩn ID/naming, cần khớp F11 mới |

> **Ghi chú minh bạch:** 7 file trên bị **sót khỏi Impact Analysis ban đầu** (2026-08-03) — phát hiện khi user rà soát lại `biz-flow/`. Bổ sung vào Approved Change Set §8 cùng ngày, thuộc phạm vi "Consistency pass" đã duyệt ở §5A.

### B) Dependencies / risks

- [ ] Risk: nếu không tách rõ "Synastry MVP (profile nhẹ)" khỏi "Multi-profile Phase 2 (đầy đủ)", dễ gây nhầm giữa 2 bộ số liệu (4 turn/pool MVP vs 2-6/tháng Phase 2) khi dev tra cứu.
- [ ] Dependency: cần xác nhận 3 open point ở §5C trước khi triển khai state machine + ERD chi tiết.
- [ ] Risk: bottom nav bar hiện có 4 tab cố định (Home/Life map/Ask/Journal) — thêm tab thứ 5 có thể cần review UX (chật tab bar trên màn nhỏ) — flag cho design review, không thuộc phạm vi BA doc.

## 7) Proposed Changes (must be exhaustive)

### 7.1 Flow changes

- **[Must]** Thêm tab **Synastry** vào bottom nav bar (5 tab: Home · Life map · Ask · Journal · Synastry).
- **[Must]** Flow tạo profile người khác: nhập ngày-giờ-nơi sinh → xác nhận → lưu (tái sử dụng nhiều lần) — không có bước "relation_tag" bắt buộc như F07 cũ (trừ khi được yêu cầu khác đi khi review).
- **[Must]** Flow gửi synastry: chọn "Their chart" (profile đã lưu hoặc tạo mới) → chọn loại (Love/Friendship/Partnership) → gửi → trừ 1 turn trong pool → trạng thái Pending → AI xử lý nền → AnsweredSealed (chuông báo) → user mở phong bì → AnsweredOpened.
- **[Must]** Flow top-up pool: job renew subscription (chỉ Pro **yearly** / Lifetime **mốc năm**) → cộng dồn +4 vào pool hiện có của user (không giới hạn trần).
- **[Must]** Flow drop gói: Pro/Lifetime hết hạn → hạ Free ngay → khóa nội dung mọi SYNASTRY_TURN đã `AnsweredOpened`/`AnsweredSealed` trước đó (ẩn nội dung, giữ record) + khóa quyền tạo profile mới ngoài 1 profile được phép (áp dụng rule "khóa profile mới nhất trước" — cần xác nhận ở §5C).
- **[Must]** Flow mua lại Pro/Lifetime sau khi bị drop: mở khóa lại toàn bộ nội dung synastry cũ ngay lập tức (không cần thao tác gì thêm từ user).

### 7.X Stitch — Screen order (required for any Flow/UI change)

`Screen order (Stitch): Home (S-01-02) → Bottom nav "Synastry" tap → Synastry split-view mặc định (S-10-01, lá số bản thân trái / Their chart trống phải) → (Nếu chưa có profile: Form nhập ngày-giờ-nơi sinh người khác → Xác nhận & lưu) → Chọn loại tương hợp (Love/Friendship/Partnership) → Gửi yêu cầu (trừ 1 turn pool) → (Optional: hết turn → Paywall S-06-01) → Trạng thái chờ (Pending) → Chuông báo khi AI xong → Mở phong bì kết quả (S-10-02, dạng thư)`

### 7.2 UI changes

- **[Must]** Màn mặc định Synastry (S-10-01, mới): split hai nửa màn hình — **trái** = bản đồ sao rút gọn của bản thân user (đã tính sẵn từ Life map), **phải** = khung "Their chart" trống + CTA thêm/chọn người.
- **[Must]** Khi đã có ≥1 profile: bên phải chuyển thành danh sách/selector chọn profile đã lưu, hoặc CTA "Thêm người mới" (disable nếu đã đạt cap 1 Free / 4 Pro,Lifetime).
- **[Must]** ChipGroup/Segmented chọn loại tương hợp: **Love · Friendship · Partnership**.
- **[Must]** Badge hiển thị số turn còn lại trong pool (ví dụ "3/4 lượt tương hợp còn lại") — nhất quán với badge quota Ask hiện có (S-03-01).
- **[Must]** Màn/khối kết quả (S-10-02, mới): card phong bì sealed (giống S-03-02 Letters) → tap mở → hiện nội dung dạng thư (rich text theo style × length user pref, cùng persona The Priest).
- **[Must]** Free: nội dung thư kết quả **ẩn bớt** (hiện một phần + CTA nâng cấp để xem đầy đủ) — không phải paywall chặn hoàn toàn như Free hiện tại (Free trước đây bị chặn hẳn AUTH-003).
- **[Must]** Trạng thái khóa (locked) khi bị drop gói: card synastry cũ hiển thị mờ/khóa + CTA "Nâng cấp để mở lại" thay vì hiện nội dung.
- **[Should]** Nút "Thêm người mới" disable + tooltip khi đạt cap profile theo gói, trỏ CTA paywall nếu Free đã có 1 profile.

### 7.3 Logic/Rules changes

- **[Must]** Quota model mới: **pool turn dùng chung toàn tài khoản** (không phải theo profile) — Free 1 turn tổng (vĩnh viễn, không renew vì Free không có chu kỳ mua), Pro 4 turn tổng, Lifetime 4 turn tổng (ngang Pro).
- **[Must]** Pool dùng chung cho **cả 3 loại tương hợp cộng gộp** và **mọi profile** — ví dụ hợp lệ: 3 turn cho 3 loại với profile B + 1 turn Love với profile C.
- **[Must]** Top-up: **chỉ** khi Pro **yearly** renew hoặc Lifetime tới **mốc năm** kể từ ngày mua → **cộng dồn +4** vào turn còn lại trong pool, **không có trần tích lũy**. Pro **tháng** renew hằng tháng **không** top-up.
- **[Must]** Giới hạn số profile tạo được: Free **1**, Pro **4**, Lifetime **4** *(giả định bằng Pro — cần xác nhận §5C)*.
- **[Must]** Drop Pro/Lifetime → Free ngay: khóa **nội dung** mọi synastry đã có (ẩn, giữ dữ liệu) + giới hạn số profile truy cập về 1 (rule khóa theo thứ tự tạo mới nhất trước, tương tự PROFILE hiện có) — **không xóa** dữ liệu.
- **[Must]** Mua lại Pro/Lifetime → mở khóa lại **toàn bộ** nội dung synastry cũ + toàn bộ profile ngay lập tức.
- **[Must]** Free: 1 lượt synastry miễn phí nhưng nội dung câu trả lời **bị ẩn bớt** (không phải hard block AUTH-003 hoàn toàn như hiện tại).
- **[Must]** Kết quả synastry giao qua **async + phong bì sealed** (mirror ASK_TURN state machine: Pending → AnsweredSealed → AnsweredOpened), **tracking riêng** — không trừ quota Ask/chat, không dùng chung `ASK_SESSION`.
- **[Must]** Pro thường và Pro Vệ đà **ngang quyền synastry** (cùng pool, cùng cap profile) — chỉ khác style trình bày nội dung (giống nguyên tắc hiện có ở Ask/Life map).
- **[Should]** Không cho xóa profile sau khi tạo (kế thừa nguyên tắc F07 cũ) — **cần xác nhận** có giữ nguyên tắc này hay đổi khác cho model nhẹ.

## 8) Approved Change Set (the only changes allowed to implement)

> Điền sau khi CR được approve. Sau khi approve, thay đổi phải khớp chính xác danh sách này — **chưa sửa file nào ở bước tạo CR này**.

### Files to modify

- [x] `srs/01-overview.md`
- [x] `srs/09-permission-matrix.md`
- [x] `design/04-database-spec.md`
- [x] `biz-flow/07-state-machines.md`
- [x] `biz-flow/06-site-map.md`
- [x] `srs/04-features/00-priority-matrix.md`
- [x] `srs/08-error-catalog.md`
- [x] `srs/10-notifications.md`
- [x] `design/api/01-core-api.md`
- [x] `00-readme.md`
- [x] `biz-flow/01-business-flow.md` *(bổ sung 2026-08-03)*
- [x] `biz-flow/02-user-flow.md` *(bổ sung 2026-08-03)*
- [x] `biz-flow/03-user-journey.md` *(bổ sung 2026-08-03)*
- [x] `biz-flow/05-usecase-inventory.md` *(bổ sung 2026-08-03)*
- [x] `biz-flow/05-usecase-inventory.csv` *(bổ sung 2026-08-03)*
- [x] `biz-flow/08-system-context.md` *(bổ sung 2026-08-03)*
- [x] `srs/06-conventions.md` *(bổ sung 2026-08-03)*

### Files to create

- [x] `srs/04-features/F11-synastry.md` — Feature spec đầy đủ (REQ-SYNA-*)
- [x] `srs/03-user-stories/11-synastry.md` — User story độc lập + sequence + AC
- [x] `srs/07-screen/screens/S-10-01-synastry.md` — Màn mặc định split-view
- [x] `srs/07-screen/screens/S-10-02-synastry-letter.md` — Màn/khối kết quả dạng thư

## 9) Approval

**Approver:** Phuongdt1 (Product/BA)
**Approved on:** 2026-08-03
**Approval note (optional):** `APPROVE CR: doc-mvp/change-requests/CR-20260803-synastry-feature.md` — approve nguyên trạng, bao gồm 3 giả định mở ở §5C (SYNASTRY_TURN là entity riêng; khóa profile mới nhất trước khi downgrade; Lifetime cap profile = Pro = 4) trừ khi có phản hồi khác trong quá trình review.

## 10) Implementation Log (optional but recommended)

| Date | What was implemented | Implementer | Notes |
|---|---|---|---|
| 2026-08-03 | Triển khai 10 file sửa + 4 file mới ban đầu trong §8 | Claude (AI agent) | Toàn bộ nội dung nghiệp vụ F11 Synastry |
| 2026-08-03 | Phát hiện qua rà soát của requester: `biz-flow/` còn 6 file (01-business-flow, 02-user-flow, 03-user-journey, 05-usecase-inventory.md+csv, 08-system-context) + `srs/06-conventions.md` chưa cập nhật, dù thuộc phạm vi "Consistency pass" đã duyệt ở §5A | Claude (AI agent) | Bổ sung 7 file vào §8, triển khai đầy đủ: BF-09 Synastry (BPMN + UI flow mirror BF-03), user journey nhánh Synastry, use case diagram/bảng tổng/RACI +8 UC, CSV +8 dòng UC + sửa 3 dòng UC-SUBS cũ chứa số liệu Synastry cũ, system-context bỏ Synastry khỏi Phase 2, conventions thêm mapping F11↔BF-09 |
| 2026-08-03 | Sửa lỗi kỹ thuật **tiền tồn tại** (không do CR này gây ra) trong `biz-flow/05-usecase-inventory.csv`: 3 dòng bị dính chùm sai do dấu `"` đóng lệch chỗ trong cột `Business_Rules` (UC-CHAT-C-01 nuốt UC-CHAT-C-02+UC-CHAT-J-01; UC-CHAT-V-02 nuốt UC-CHAT-W-01; UC-CHAT-W-03 nuốt UC-INTP-J-01+UC-INTP-S-01) khiến 8 UC_ID biến mất khỏi CSV khi parse chuẩn (RFC 4180) dù vẫn hiện trong file dạng text thô | Claude (AI agent) | Tách lại đúng 15 cột/dòng cho cả 3 vị trí lỗi, khôi phục đủ 8 UC_ID bị nuốt (UC-CHAT-C-02, UC-CHAT-J-01, UC-CHAT-W-01, UC-INTP-J-01, UC-INTP-S-01 vốn có nhưng không parse được + hoàn thiện 2 câu Business_Rules bị cắt cụt giữa chừng do lỗi merge, đối chiếu [F06-the-priest-chat.md](../srs/04-features/F06-the-priest-chat.md)). File giờ có 66 dòng, không còn dòng lệch cột, không trùng UC_ID |
