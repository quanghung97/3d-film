# Product Requirements Document (PRD) — Lifelight MVP

**Tác giả:** Phuongdt1  
**Ngày:** 2026-07-02  
**Phiên bản:** v2.4  
**Trạng thái:** Đã duyệt

> **Changelog v2.5 (2026-08-03 — [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md)):** **Synastry (F11, bản rút gọn)** chuyển từ Phase 2 vào **MVP Wave 2** — model **pool turn dùng chung/tài khoản** (Free 1, Pro/Lifetime 4) thay vì quota theo profile/tháng cũ. Multi-profile **đầy đủ** (relation_tag, slot mua thêm, F07) vẫn Phase 2. FR-09 viết lại toàn bộ. Ảnh hưởng: §4.1, §4.2, §4.6, §5, FR-08, FR-09.
> **Changelog v2.4 (2026-07-22):** **6 style + 3 độ dài** luận giải — hai chiều tách riêng (B8a/B8b); Free: mọi style, chỉ `brief`. MVP **62 UC**; Phase 2 **20 UC**.
> **Changelog v2.3 (2026-07-22):** Style luận giải — onboarding + Settings; tách khỏi mua Pro (UC-USER-C-06). Cắt **F09 / FR-10 Cảnh báo** khỏi MVP → Phase 2.

> **Changelog v2.1 (2026-07-02):** `Pro thường` và `Pro Vệ đà` **ngang giá** (bỏ "Pro Vệ đà giá cao hơn"). Bổ sung hạn mức gói `Lifetime`: 10 lượt Ask/ngày, 8 hồ sơ phụ, 6 synastry/tháng. Bổ sung FR-04.8/9: journal **bắt buộc có mã khóa PIN, nhập mã mỗi session**. Bổ sung FR-03.8/9: **đổi phương án giờ sinh miễn phí trong cửa sổ 2 ngày (ngày 0 = ngày áp dụng đầu), hết hạn phải rectify lại**. Bổ sung FR-05b: **xem luận giải Life map theo lĩnh vực + theo ngày/tuần/tháng/năm + chọn ngày bất kỳ (giới hạn -1 năm đến +2 năm); Free full, khác ở style**. Bổ sung rule (elicit): journal xóa là **hard delete**; PIN sai 3 lần khóa 3 tiếng, quên PIN re-auth đặt lại (FR-04.10/11); cửa sổ đổi phương án theo **timezone thiết bị**; hoàn Ask lỗi **trong 24h**; drop gói khóa profile theo thứ tự tạo mới nhất. Ảnh hưởng: §1.2, FR-03, FR-04, FR-05, FR-05b, FR-06, FR-08, FR-09, FR-13.

---



## 1. Định vị

> **Lifelight là app bói toán chiêm tinh Vệ đà (Jyotish)** — core là **Ask The Priest** (async + Letters). Journal là tính năng **phụ**.



### 1.1 Định vị một câu

Dành cho người trưởng thành 22–65 tuổi tìm **luận giải chiêm tinh Vedic cá nhân hóa**, **Lifelight** là **app bói toán có AI tư vấn** (`The Priest`) kết hợp lá số Life map, giúp user **đặt câu hỏi, nhận luận giải theo ngữ cảnh lá số và (tuỳ chọn) nhật ký** — khác app tử vi Tây phương một chiều nhờ độ sâu Jyotish, rectification giờ sinh và ba tầng style nội dung.

**Thứ tự giá trị cốt lõi:** (1) **Ask The Priest** → (2) **Life map & luận giải** → (3) **Monetization** → (4) **Journal** (hỗ trợ memory AI, không phải lý do chính để cài app). *Cảnh báo FR-10 → Phase 2.*

### 1.2 Hai trụ cột định vị

**Trụ A — Bói toán Vedic, không Tây phương.**  
Luận giải và Ask dựa trên chiêm tinh Vệ đà. User chọn **2 chiều độc lập** ở onboarding (B8a/B8b) và **Settings**:

| Chiều | Giá trị | Cap gói |
|:--|:--|:--|
| **Style (6)** — persona trình bày | `digital_soulmate` · `beginner_friendly` · `poetic_storyteller` · `classic_jyotishi` · `practical_coach` · `warm_friend` | **Mọi gói** — cả 6 |
| **Độ dài (3)** | `brief` · `balanced` · `deep` | Free: chỉ `brief`; Pro/Lifetime: cả 3 |

Chi tiết: [02-glossary.md](02-glossary.md#style-luận-giải-6).

**Trụ B — The Priest là mặt sản phẩm; Journal là bổ trợ.**  
Tab **Ask** / luồng hỏi–thư phong bì là **hero engagement** (không định vị chat realtime vì latency AI). Journal khóa PIN phục vụ user muốn ghi riêng tư và (opt-in) nuôi memory 30 ngày cho AI — **không** định vị là “app nhật ký có thêm chiêm tinh”. User chưa biết giờ sinh vẫn vào app qua Journal mode + rectification, nhưng mục tiêu cuối là mở **Life map + Ask**.

### 1.3 Mâu thuẫn định vị cần giải quyết

Persona muốn *“biết về mình”* — funnel bói toán hay đẩy trả tiền trước khi có câu trả lời. **Cách giải:** aha moment Free một lần (luận giải về chính user) + quota Ask Free 1 lượt/ngày → user **nếm** giá trị The Priest trước paywall.

### 1.4 Lifelight KHÔNG phải

- App tử vi cung hoàng đạo Tây phương.
- App nhật ký / diary làm sản phẩm chính.
- Feed dự đoán một chiều không có hỏi–đáp.
- App tương hợp kiểu % novelty (synastry = văn bản, không điểm số).
- Tư vấn y tế, tâm lý hay tài chính chuyên nghiệp — luôn disclaimer tham khảo.



### 1.5 Tư tưởng thiết kế (Design philosophy)

Thiết kế theo **concept medieval / thư viện cổ**, giao diện **glass UI** (kính mờ, chiều sâu lớp), đan xen motif:


| Yếu tố                                   | Mô tả                                                                                                |
| ---------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| **Không gian**                           | Medieval — không gian thư viện / đền, ánh sáng dịu, chiều sâu                                        |
| **Motif**                                | **Kính vỡ** (fractured glass panels), **cuộn giấy** (scroll / parchment cards), khung glass morphism |
| **Palette mặc định** | **Xanh · vàng · đen · trắng** — tông **muted** (không neon); vàng accent cho CTA/premium hint |
| **Glass UI**                             | Panel nội dung như tấm kính mờ trên nền texture tối; border subtle; blur nhẹ                         |
| **Typography & icon**                    | Serif/display gợi cổ cho heading; body sans dễ đọc; icon line mảnh                                   |


**Skin Vedic (style `classic_jyotishi`):**


| Yếu tố            | Mô tả                                                                                   |
| ----------------- | --------------------------------------------------------------------------------------- |
| **Concept**       | **Sen đèn Vedic** — motif đèn dầu / lotus lamp, gợi nghi lễ Ấn                          |
| **Palette Vệ đà** | **Vàng · hồng · đen · trắng** — muted; hồng/vàng ấm thay accent xanh của bản thường     |
| **Phạm vi đổi**   | Theme toàn app khi user chọn **`classic_jyotishi`** (Settings); cùng layout, khác token màu + motif sen đèn |


→ Chi tiết màn hình: [07-screen/](07-screen/) (nội bộ doc-rework). Token màu implement theo design system — PRD chỉ chốt concept.

---



## 2. Tóm tắt điều hành

Lifelight là app **bói toán Vedic** global (iOS + Android) cho người 22–65 tuổi. **Tính năng cốt lõi: Ask** `The Priest` — soạn thư tâm sự (≤500 ký tự), nhận trả lời qua Letters/phong bì (async, không chat realtime); quota ngày và (opt-in) memory journal 30 ngày. Bổ trợ: Life map, rectification giờ sinh, cảnh báo vận hạn (Pro → Phase 2), **journal khóa PIN** (phụ — không bắt buộc để Ask cơ bản).

Hai chế độ truy cập:

- **Journal mode** — chưa xác minh giờ sinh: vào app, rectification, journal tuỳ chọn; **Ask vẫn dùng được** trong giới hạn quota.
- **Life map mode** — sau rectification / giờ sinh chính xác: mở lá số, luận giải đầy đủ, cảnh báo Pro, Ask với ngữ cảnh lá số đầy đủ.

Mô hình kinh doanh: subscription + lifetime + `subscription`. Mục tiêu: **Ask engagement**, DAU/MAU, chuyển đổi Free→Pro.

---



## 3. Tiêu chí thành công



### 3.1 Tiêu chí kinh doanh

1. User hoàn thành onboarding và **gửi ≥1 thư Ask** hoặc xem aha moment trong phiên đầu.
2. User Free nhận aha moment + **1 lượt Ask/ngày** — đủ nếm The Priest.
3. User Pro có giá trị ngoài Ask: quota cao hơn, cảnh báo, style Vệ đà, (Phase 2: profile/synastry/lifestyle).
4. Đường Free→Pro đo được qua `ask_quota_exhausted`, paywall, `subscription_purchase` — xem [§4.7](#47-metrics--analytics).



### 3.2 Tiêu chí sản phẩm

1. User **gửi ≥1 câu hỏi The Priest** trong 7 ngày đầu sau onboarding (north-star engagement).
2. User không biết giờ sinh vẫn Ask + rectification — không drop onboarding.
3. `The Priest` trả lời với ngữ cảnh: Ask/Letters 30 ngày + (opt-in) journal + sự kiện.
4. User Pro nhận ≤2 push cảnh báo/tuần.
5. Journal opt-in bổ sung memory; **không bắt buộc** để dùng Ask cơ bản.



### 3.3 Tiêu chí vận hành

1. Dữ liệu sinh và journal lưu cloud có mã hóa.
2. Sản phẩm đáp ứng GDPR và CCPA ở phạm vi MVP.
3. Ask trả phí lỗi server/AI được hoàn quota Ask tự động.

---



## 4. Phạm vi sản phẩm



### 4.1 Phạm vi MVP (Phase 1 — 62 UC)

> Chi tiết UC: [§4.6](#46-use-case-theo-feature--độ-ưu-tiên) · Wave: [04-features/00-priority-matrix.md](04-features/00-priority-matrix.md)


| Wave     | Nhóm                             | Gồm                                                                       |
| -------- | -------------------------------- | ------------------------------------------------------------------------- |
| **1 P0** | **Core bói toán + monetization** | Auth, Onboarding, **Ask The Priest**, Rectification, Subscription/Wallet |
| **1 P0** | **Phụ**                          | Journal + PIN                                                             |
| **2 P0** | **Lá số & Home**                 | Life map luận giải, Home/Transit news, màn Sự nghiệp-Tài chính (FR-12)    |
| **2 P0** | **Synastry (rút gọn)**           | Tương hợp Love/Friendship/Partnership, profile nhẹ tái sử dụng — [CR-20260803](../change-requests/CR-20260803-synastry-feature.md) |


**Trong MVP:** iOS/Android · onboarding · dữ liệu sinh · rectification · **Ask The Priest** · life map · journal (phụ) · aha moment · FR-12 career/finance · **Synastry rút gọn (F11)** · IAP subscription/lifetime IAP.

**Không trong MVP (→ Phase 2):** **cảnh báo FR-10**, multi-profile **đầy đủ** (relation_tag, slot mua thêm), tab Lifestyle/phong thủy, chip gia đình/lifestyle, UI onboarding/rectify liên quan → [docs-phase2/00-readme.md](../docs-phase2/00-readme.md).

### 4.2 Phase 2 (còn 15 UC — deferred)

| Feature | FR | Nội dung |
|:--|:--|:|
| F09 Cảnh báo | FR-10 | Push vận hạn/sức khỏe, tab Cảnh báo, màn S-08 |
| F07 Gia đình (multi-profile đầy đủ) | FR-08 | Multi-profile slot 5/8, relation_tag bắt buộc, mua thêm slot — **Synastry (bản rút gọn) đã tách sang MVP §4.1, xem F11-synastry.md** |
| F11 Lifestyle *(docs-phase2)* | FR-11 | Tab lifestyle, gợi ý phong thủy/yoga |

> **Lưu ý naming (cần review):** `doc-rework/docs-phase2` dùng `F11` cho **Lifestyle**; `doc-mvp` (CR-20260803) dùng `F11` cho **Synastry** — hai namespace tách biệt (`doc-mvp/srs/04-features/` vs `docs-phase2/srs/04-features/`) nên không đụng file, nhưng dễ nhầm khi tra cứu chéo. Không đổi số Phase 2 trong CR này (ngoài phạm vi) — flag để BA/PM cân nhắc đổi số Phase 2 Lifestyle ở lần review kế tiếp.

→ Inventory: [docs-phase2/srs/14-usecase-from-object-phase2.csv](../docs-phase2/srs/14-usecase-from-object-phase2.csv)

### 4.3 Phạm vi tăng trưởng (Growth — chưa cam kết)

- Epic Chân dung bản thân · Tâm linh & ý nghĩa sống · Life-Timeline
- Panchang / Muhurta · Mantra / Remedy mở rộng · Học tập & trí tuệ · Con cái & sinh sản
- Referral, tặng subscription, khuyến mãi theo mùa, timeline phong phú hơn



### 4.4 Ngoài phạm vi (Out of scope)


| Hạng mục                                          | Ghi chú                        |
| ------------------------------------------------- | ------------------------------ |
| Thư viện ephemeris / Ayanamsa / logic engine core | Out of scope SRS — team engine |
| Nhà cung cấp LLM cụ thể                           | Quyết định kỹ thuật            |
| Chế độ offline                                    | Không MVP                      |
| E-commerce đá quý / sản phẩm vật lý               | PRD loại trừ                   |
| Family Sharing IAP                                | Không MVP                      |
| Trải nghiệm ưu tiên audio                         | Không MVP                      |
| App nhật ký standalone / export journal           | Không MVP                      |
| Tử vi Tây phương (cung hoàng đạo)                 | Không product                  |




### 4.5 Phạm vi triển khai (banner 2026-07-22)

FR-08/09/10/11 **deferred Phase 2**. **FR-12** và **FR-06 Ask** **MVP P0**. UI MVP: 5 chip domain — [06-domains-mvp.md](06-domains-mvp.md).

### 4.6 Use case theo Feature & độ ưu tiên

Nguồn inventory: [biz-flow/05-usecase-inventory.csv](../biz-flow/05-usecase-inventory.csv) · Rules: [15-usecase-rules.md](15-usecase-rules.md).  
**Priority:** `Must` = bắt buộc MVP · `Should` = nên có MVP · `Could` = có thể trễ · `P2` = Phase 2.

#### F06 — Ask The Priest · **P0 Wave 1 · CORE**


| UC_ID        | Tên                           | Priority |
| ------------ | ----------------------------- | -------- |
| UC-CHAT-C-01 | Gửi câu hỏi                   | Must     |
| UC-CHAT-W-01 | AI trả lời                    | Must     |
| UC-CHAT-W-02 | Đánh dấu lỗi AI               | Must     |
| UC-CHAT-W-03 | Hoàn lượt quota khi lỗi   | Must     |
| UC-CHAT-J-01 | Reset quota Ask hằng ngày    | Must     |
| UC-CHAT-J-02 | Nạp memory context 30 ngày    | Must     |
| UC-CHAT-S-01 | Xem lịch sử Ask / Letters 30 ngày      | Must     |
| UC-CHAT-V-01 | Trả lời theo ngữ cảnh account | Must     |
| UC-CHAT-V-02 | Tiếp tục Ask (out of MVP — hard stop)  | Must     |
| UC-CHAT-C-02 | Xem lại 1 lượt Ask           | Should   |
| UC-SAFE-V-01 | Xử lý câu hỏi khủng hoảng     | Must     |
| UC-SAFE-J-01 | Rate-limit chống lạm dụng     | Must     |




#### F01 — Auth · P0 W1


| UC_ID        | Tên           | Priority |
| ------------ | ------------- | -------- |
| UC-USER-C-01 | Đăng ký       | Must     |
| UC-USER-C-02 | Đăng nhập     | Must     |
| UC-USER-C-04 | Đăng xuất     | Must     |
| UC-USER-C-05 | Xóa tài khoản | Must     |




#### F02 — Onboarding & dữ liệu sinh · P0 W1


| UC_ID        | Tên                   | Priority |
| ------------ | --------------------- | -------- |
| UC-USER-C-03 | Hoàn thành onboarding | Must     |
| UC-BIRT-C-01 | Nhập dữ liệu sinh     | Must     |
| UC-BIRT-C-02 | Xem dữ liệu sinh      | Must     |
| UC-BIRT-V-01 | Tính life map         | Must     |
| UC-USER-W-01 | Vào Journal mode      | Must     |
| UC-USER-W-02 | Vào Life map mode     | Must     |
| UC-USER-V-01 | Aha moment Free 1 lần | Must     |
| UC-USER-J-01 | Reset trạng thái aha  | Must     |




#### F03 — Rectification · P0 W1


| UC_ID        | Tên                           | Priority |
| ------------ | ----------------------------- | -------- |
| UC-RECT-C-01 | Bắt đầu rectification         | Must     |
| UC-RECT-C-02 | Rectification lần 2+          | Must     |
| UC-RECT-W-01 | Gửi sự kiện và chạy           | Must     |
| UC-RECT-W-02 | Áp dụng phương án giờ sinh    | Must     |
| UC-RECT-V-01 | AI hỏi-đáp suy giờ sinh       | Must     |
| UC-RECT-W-03 | Bỏ qua phương án              | Should   |
| UC-RECT-W-04 | Đổi phương án (cửa sổ 2 ngày) | Should   |




#### F04 — Journal & PIN · P0 W1 · *phụ*


| UC_ID        | Tên                          | Priority |
| ------------ | ---------------------------- | -------- |
| UC-JOUR-C-01 | Tạo journal entry            | Must     |
| UC-JOUR-C-02 | Xem chi tiết                 | Must     |
| UC-JOUR-C-03 | Sửa entry                    | Must     |
| UC-JOUR-C-04 | Xóa entry (hard)             | Must     |
| UC-JOUR-S-01 | Xem danh sách                | Must     |
| UC-JOUR-W-01 | Đặt PIN (bắt buộc)           | Must     |
| UC-JOUR-W-02 | Mở khóa PIN mỗi session      | Must     |
| UC-JOUR-J-01 | Mã hóa khi lưu               | Must     |
| UC-JOUR-V-01 | Journal → memory AI (opt-in) | Must     |
| UC-JOUR-S-02 | Xem journal theo lịch        | Should   |
| UC-JOUR-W-03 | Đổi PIN                      | Should   |




#### F08 — Subscription & Wallet · P0 W1


| UC_ID        | Tên                         | Priority |
| ------------ | --------------------------- | -------- |
| UC-SUBS-C-01 | Mua Pro                     | Must     |
| UC-SUBS-C-02 | Mua Lifetime                | Must     |
| UC-SUBS-J-01 | Verify receipt IAP          | Must     |
| UC-SUBS-J-02 | Khôi phục entitlement       | Must     |
| UC-SUBS-W-02 | Drop gói khi hết hạn        | Must     |
| UC-USER-W-03 | Restore purchase            | Must     |
| UC-SUBS-W-01 | *(Deprecated)* Đổi style Pro ↔ Vệ đà | — | → UC-USER-C-06 |
| UC-USER-C-06 | Đổi tuỳ chọn luận giải (6 style + 3 độ dài) | Should |
| UC-SUBS-W-03 | Nâng Lifetime từ Pro        | Could    |




#### F05 — Life map luận giải · P0 W2


| UC_ID        | Tên                            | Priority |
| ------------ | ------------------------------ | -------- |
| UC-INTP-S-01 | Xem theo lĩnh vực              | Must     |
| UC-INTP-S-02 | Xem theo khung thời gian       | Must     |
| UC-INTP-V-01 | Sinh luận giải theo interpretation style | Must     |
| UC-INTP-S-03 | Chọn ngày bất kỳ               | Should   |
| UC-INTP-J-01 | Cập nhật transit/dasha         | Should   |




#### F10 — Home, Transit news & Sự nghiệp-Tài chính · P0 W2


| UC_ID        | Tên                                 | Priority |
| ------------ | ----------------------------------- | -------- |
| UC-LIFE-S-01 | Xem màn Sự nghiệp-Tài chính         | Should   |
| UC-LIFE-J-01 | Push cập nhật transit (N-CAREER-01) | Should   |
| UC-NOTI-J-01 | Gửi thông báo push/in-app           | Must     |


*(Aha moment UC-USER-V/J-01 liệt kê ở F02 — hero Home.)*

#### F11 — Synastry (bản rút gọn) · P0 W2 — [CR-20260803](../change-requests/CR-20260803-synastry-feature.md)


| UC_ID        | Tên                                            | Priority |
| ------------ | ----------------------------------------------- | -------- |
| UC-SYPR-C-01 | Tạo profile người khác (nhẹ, tái sử dụng)       | Must     |
| UC-SYPR-S-01 | Xem/chọn profile đã lưu                         | Must     |
| UC-SYNA-C-01 | Gửi yêu cầu synastry (chọn loại + trừ pool)     | Must     |
| UC-SYNA-W-01 | AI trả lời synastry (async, sealed)             | Must     |
| UC-SYNA-C-02 | Mở phong bì kết quả synastry                    | Must     |
| UC-SYNA-J-01 | Top-up pool +4 khi Pro yearly renew / Lifetime mốc năm | Must |
| UC-SYNA-W-02 | Khóa nội dung + profile khi drop Pro/Lifetime   | Must     |
| UC-SYNA-W-03 | Mở khóa lại toàn bộ khi mua lại Pro/Lifetime    | Must     |

#### Phase 2 — F09 Cảnh báo · **P2**


| UC_ID        | Tên                       | Priority |
| ------------ | ------------------------- | -------- |
| UC-ALER-W-01 | Sinh cảnh báo transit     | P2 Must  |
| UC-ALER-W-02 | Gửi push cảnh báo         | P2 Must  |
| UC-ALER-C-01 | Xem chi tiết cảnh báo     | P2 Must  |
| UC-ALER-J-01 | Giới hạn ≤2 push/tuần     | P2 Must  |
| UC-ALER-W-03 | Đánh dấu đã xem           | P2 Should |
| UC-ALER-S-01 | Lịch cảnh báo sắp tới     | P2 Should |
| UC-ALER-V-01 | Link cảnh báo → lifestyle | P2 Could  |


#### Phase 2 — F07 Gia đình (multi-profile đầy đủ) · **P2**


| UC_ID                       | Tên                  | Priority      |
| --------------------------- | -------------------- | ------------- |
| UC-PROF-C-01 … UC-PROF-J-01 | Multi-profile đầy đủ — relation_tag, slot 5/8, mua thêm slot (6 UC) | P2 Must |

> Synastry (bản rút gọn, `UC-SYNA-*` / `UC-SYPR-*`) đã chuyển sang **MVP F11** (§4.6 mục F11) — không còn ở Phase 2.




#### Phase 2 — F11 Lifestyle · **P2**


| UC_ID        | Tên                           | Priority  |
| ------------ | ----------------------------- | --------- |
| UC-LIFE-C-01 | Xem gợi ý lifestyle           | P2 Must   |
| UC-LIFE-V-01 | Cá nhân hóa lifestyle Pro     | P2 Should |




### 4.7 Metrics & Analytics

Tài liệu đầy đủ: **[10-event-tracking.md](10-event-tracking.md)** (5 sheet: events, funnel KPI, user properties, epic map, checklist).


| Mục                           | Link / nội dung                                                                                               |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------- |
| **Event catalog (44 events)** | [10-event-tracking.md § Sheet 1](10-event-tracking.md#sheet-1--event-tracking)                                |
| **Funnel KPI**                | [§ Sheet 2](10-event-tracking.md#sheet-2--funnel-kpis) — activation, Ask engagement, monetization, retention |
| **User properties**           | [§ Sheet 3](10-event-tracking.md#sheet-3--user-properties)                                                    |
| **Epic ↔ Event map**          | [§ Sheet 4](10-event-tracking.md#sheet-4--epic--event-map)                                                    |
| **Implementation checklist**  | [§ Sheet 5](10-event-tracking.md#sheet-5--implementation-checklist)                                           |


**KPI ưu tiên theo định vị Ask-first (async Letters):**


| KPI             | Event chính                                                         | Mục tiêu PRD                 |
| --------------- | ------------------------------------------------------------------- | ---------------------------- |
| Ask engagement | `ask_question_submit`, `ask_answer_received`                      | **North star** — câu hỏi/DAU |
| Ask conversion | `ask_quota_exhausted` → `ask_quota_exhausted_paywall` / `paywall_view` | Monetization Ask            |
| Activation      | `onboarding_complete`, `aha_moment_viewed`                          | Vào Life map + nếm giá trị   |
| Pro conversion  | `subscription_purchase` / `sign_up` (30d)                           | Free→Pro                     |
| Quality         | `ask_refund` / `ask_answer_received`                              | Hoàn lỗi AI thấp             |


Notifications: [10-notifications.md](10-notifications.md) · Permission/paywall: [09-permission-matrix.md](09-permission-matrix.md).

---



## 5. Hành trình người dùng



### Hành trình 1 — User mới chưa có giờ sinh chính xác

1. User tạo tài khoản và onboarding.
2. Vào `Journal mode` — **Ask The Priest vẫn mở** (quota Free).
3. Home CTA Rectification → mở Life map.
4. User có thể **Ask trước**, journal tuỳ chọn (phụ).
5. Rectification → áp dụng giờ sinh → Life map mode.



### Hành trình 2 — User mới đã có giờ sinh chính xác

1. Onboarding + life map.
2. Aha moment Free + **mở tab Ask** — hero CTA.
3. User Ask, xem luận giải Life map; journal nếu cần ghi riêng tư.



### Hành trình 3 — User Free chuyển sang Pro

1. Hết quota Ask (1/ngày) hoặc chạm cảnh báo/style sâu bị khóa.
2. Paywall → mua Pro/Lifetime.
3. Quota Ask 3–10/ngày, cảnh báo push, đổi skin Vệ đà.



### Hành trình 4 — Giữ chân hàng ngày (Ask-first)

1. User mở app → **Ask The Priest** hoặc đọc push cảnh báo (Pro).
2. Hỏi theo transit / mối quan tâm; opt-in journal nuôi memory.
3. Vòng lặp: Ask → mở thư (chuông) → (tuỳ chọn) journal → Ask sâu hơn.



### Hành trình 5 — Quan hệ & gia đình · **Phase 2**

> Deferred — [docs-phase2/00-readme.md](../docs-phase2/00-readme.md)

1. User Pro thêm hồ sơ phụ, synastry văn bản.
2. Không có trong MVP launch.

---



## 6. Yêu cầu miền nghiệp vụ



### 6.1 Miền tâm linh / chiêm tinh

1. Chiêm tinh Vedic là nền luận giải — user chọn **6 style** (trình bày) + **3 độ dài** tại onboarding và Settings; gói Free cap **độ dài** (`brief` only).
2. User chưa xác minh giờ sinh không nhận luận giải lá số đầy đủ.
3. Rectification là tính năng consumer hạng nhất, không phải quy trình hỗ trợ back-office.
4. Hướng dẫn sức khỏe và tài chính luôn là thông tin tham khảo, không phải tư vấn chuyên nghiệp.



### 6.2 Miền quyền riêng tư và tuân thủ

1. Ngày sinh, giờ sinh, nơi sinh và journal là dữ liệu cá nhân nhạy cảm.
2. Sản phẩm phải có consent qua T&C khi lưu dữ liệu sinh của bên thứ ba.
3. AI đọc journal phải opt-in.
4. Sản phẩm đáp ứng GDPR và CCPA ở phạm vi MVP.

---



## 7. Đổi mới và khác biệt cạnh tranh

- **Bói toán Vedic + AI Ask (thư tâm sự)** — The Priest là mặt sản phẩm, không feed một chiều.
- **Rectification consumer** — giải drop-off “không biết giờ sinh”.
- **6 style × 3 độ dài luận giải** — user chọn onboarding B8a/B8b + Settings; Free: mọi style, chỉ ngắn gọn (+ skin sen đèn cho `classic_jyotishi`).
- **Memory 30 ngày** — Ask + (opt-in) journal; journal không bắt buộc.
- **subscription Pro/Lifetime với hard limits** — quota Ask + trả theo lượt.
- **Medieval glass UI** — khác biệt visual so app tử vi generic.

---



## 8. Yêu cầu theo loại dự án



### Yêu cầu sản phẩm mobile

1. Hỗ trợ iOS và Android ở MVP.
2. Dùng kênh thông báo native cho cảnh báo chủ động.
3. Hỗ trợ IAP cho subscription, lifetime và bundle (out of MVP).
4. Giữ entitlement gắn tài khoản qua cài lại app / đổi máy.

---



## 9. Yêu cầu chức năng (FR)

**Core (P0):** FR-06 Ask · FR-02/03 Onboarding & Rectification · FR-05b Life map · FR-13 Monetization.  
**Phụ trợ:** FR-04/05 Journal · **Phase 2:** FR-08/09/10/11.

### FR-01 Tài khoản và chế độ truy cập

1. User tạo tài khoản và đăng nhập trên mobile (Apple/Google/Email). Đăng ký bằng Email dùng mật khẩu theo **chuẩn chung**: tối thiểu 8 ký tự gồm chữ hoa, chữ thường và số.
2. User chưa xác minh giờ sinh vào `Journal mode`.
3. User đã xác minh giờ sinh vào `Life map mode`.
4. Hệ thống giữ quyền truy cập journal bất kể trạng thái mở khóa chiêm tinh.



### FR-02 Onboarding và dữ liệu sinh

1. User nhập nơi sinh bằng tìm kiếm thành phố có autocomplete.
2. Hệ thống suy timezone tự động từ địa điểm chọn.
3. User không được skip onboarding.
4. User không sửa dữ liệu sinh sau khi hoàn thành onboarding.
5. User chọn đúng một trong 7 mối quan tâm để nhắm aha moment Free.



### FR-03 Rectification

1. User bắt đầu rectification từ Home.
2. User nhập sự kiện đời sống cho rectification hỗ trợ AI.
3. Hệ thống trả về nhiều phương án giờ sinh.
4. User tự chọn có áp dụng phương án đề xuất hay không.
5. Lần rectification đầu miễn phí.
6. Các lần sau tiêu quota re-rect.
7. Hệ thống không lưu lịch sử phiên bản giờ sinh cho user xem.
8. User được **đổi sang phương án giờ sinh khác miễn phí** (chọn lại trong các phương án đã trả về) trong **cửa sổ 2 ngày**: ngày áp dụng phương án đầu tiên là **ngày 0**, miễn phí đến hết **ngày 2 theo lịch** (ngày 0, 1, 2).
9. Sau cửa sổ 2 ngày, muốn đổi phương án phải **chạy rectification lại** (tiêu quota re-rect theo FR-03.6); không đổi trực tiếp được nữa. Cửa sổ 2 ngày tính theo **timezone thiết bị** của user.
10. Engine **dò giờ sinh trong một cửa sổ tối đa 4 tiếng**, nằm trong **range thời gian giới hạn** do screening/user chỉ định (buổi sinh / khoảng giờ đã nhớ / ± quanh giờ nghi Case 2) — **không** quét cả 24 giờ trong ngày.
11. Phiên hỏi đáp: **tối thiểu 3 câu**, **tối đa 14 câu** (gồm form cố định + Q&A động).



### FR-04 Journal *(tính năng phụ — hỗ trợ memory AI opt-in)*

1. User tạo entry journal chỉ dạng text.
2. Hệ thống tự gắn timestamp cho mỗi entry.
3. User không backdate entry sang ngày sự kiện khác.
4. User sửa và xóa entry cũ. **Xóa là hard delete** — xóa vĩnh viễn, không khôi phục.
5. Journal sắp xếp mới nhất trước.
6. MVP không có tag, tìm kiếm từ khóa hoặc export.
7. Journal chỉ thuộc chủ tài khoản, không gắn hồ sơ người khác.
8. Journal **bắt buộc có mã khóa PIN 6 chữ số**: user phải đặt mã khi lần đầu vào tab Journal.
9. Hệ thống **yêu cầu nhập mã cho mỗi session** khi mở tab Journal (không nhớ mã qua session).
10. **Sai PIN 3 lần liên tiếp → khóa tab Journal trong 3 tiếng.**
11. **Quên PIN:** user xác thực lại bằng đăng nhập account, sau đó đặt PIN mới (không khôi phục PIN cũ).



### FR-05 Journal mode

1. User chưa xác minh giờ sinh chỉ dùng Journal và Rectification.
2. User Journal mode không truy cập luận giải life map, aha moment hay tính năng chiêm tinh khác.
3. Home hiển thị CTA cố định hoàn thành rectification để mở life map.
4. Entry journal trước rectification giữ nguyên sau khi mở khóa.
5. Nếu user bật AI đọc journal, hệ thống có thể dùng entry trước rectification để cá nhân hóa sau mở khóa.



### FR-05b Xem luận giải Life map (theo lĩnh vực & thời gian)

1. Trong Life map mode, user xem luận giải chia **theo lĩnh vực** dựa trên danh sách mối quan tâm (sức khỏe, sự nghiệp, tài chính, tình yêu/đối tác, gia đình, phong thủy/lifestyle, tâm linh...).
2. User xem luận giải **theo khung thời gian**: ngày, tuần, tháng, năm.
3. User **chọn một ngày bất kỳ** trên lịch để xem luận giải cho ngày đó, giới hạn trong khoảng **từ 1 năm trước đến 2 năm sau** ngày hiện tại.
4. Mọi user trong Life map mode xem được **đầy đủ lĩnh vực và mọi khung thời gian** — không khóa theo gói.
5. Khác biệt gói **chỉ ở độ dài khả dụng**: Free mọi **6 style** nhưng chỉ `brief`; Pro/Lifetime mở thêm `balanced`/`deep`. User chọn tại onboarding **B8a/B8b** và **Settings** (FR-05b.5, FR-13.5).
6. Luận giải theo thời gian dựa trên chu kỳ Vedic (dasha/transit) của life map user; có thể liên kết sang cảnh báo (FR-10) và lifestyle (FR-11).
7. **Timezone tính transit / “hôm nay” / biên ngày trên lịch = timezone thiết bị** của user (không dùng timezone nơi sinh cho bước này).



### FR-06 Ask AI The Priest *(CORE — tính năng trung tâm sản phẩm)*

1. User soạn **thư tâm sự** (text) tối đa **500** ký tự.
2. Một thư hợp lệ + một câu trả lời AI = một lượt Ask.
3. Thư Ask tiếp theo tính lượt mới.
4. Hệ thống từ chối nội dung sai cấu trúc và nhắc format đúng.
5. AI tự suy luận câu hỏi về bản thân hay hồ sơ đã lưu.
6. Lịch sử Ask / Letters xem được 30 ngày, chia theo ngày.
7. Free: 1 lượt miễn phí/ngày.
8. Pro: 3 lượt miễn phí/ngày.

8b. Lifetime: 10 lượt miễn phí/ngày.
9. Quota reset 00:00 giờ local.
10. Hết quota miễn phí → nâng Pro/Lifetime hoặc đợi reset ngày.
11. Lỗi AI/server sau khi trừ lượt → hoàn lượt quota tự động, **trong vòng 24 giờ** kể từ khi lỗi.
12. Ask **async** — không định vị chat realtime; trả lời giao qua **chuông header** + màn Letters (phong bì sealed → mở mới đọc).
13. Khi AI generate xong: **Push + In-app** (N-ASK-05/06) báo thư mới; deep link Letters; **không** lộ nội dung thư trên push.

### FR-07 Ngữ cảnh AI và an toàn

1. AI dùng lịch sử Ask / Letters, journal và sự kiện đã lưu làm memory tối đa 30 ngày.
2. Đọc journal cần opt-in rõ ràng.
3. Hệ thống cho phép report câu trả lời AI.
4. Hệ thống rate-limit abuse.
5. Với khủng hoảng nhạy cảm ngoài chiêm tinh, AI trả lời chung chung và hướng tới chuyên gia.



### FR-08 Multi-profile *(đầy đủ — Phase 2 deferred)*

> Bản **đầy đủ** (relation_tag bắt buộc, slot mua thêm) deferred Phase 2. Profile **nhẹ** phục vụ Synastry MVP → xem FR-09.2 dưới.

1. User Pro thêm tối đa 5 hồ sơ phụ mặc định; user Lifetime tối đa 8 hồ sơ phụ.
2. Mỗi hồ sơ phụ bắt buộc đủ ngày-giờ-nơi sinh.
3. User gắn tag quan hệ cố định khi tạo hồ sơ.
4. User xác nhận dữ liệu trước khi lưu.
5. MVP không cho xóa hồ sơ đã lưu.
6. Slot đã dùng không thu hồi.
7. User mua thêm slot bằng subscription.



### FR-09 Synastry (bản rút gọn) *(MVP Wave 2 — [CR-20260803](../change-requests/CR-20260803-synastry-feature.md))*

> Thay thế toàn bộ FR-09 cũ (Pro 1/ngày·2/tháng, Lifetime 1/ngày·6/tháng) bằng model **pool turn dùng chung/tài khoản**.

1. User tạo tối đa profile người khác theo gói: **Free 1, Pro 4, Lifetime 4** — profile **nhẹ** (ngày-giờ-nơi sinh, không bắt buộc relation_tag), lưu lại và tái sử dụng nhiều lần, không cho xóa/sửa sau khi tạo (kế thừa nguyên tắc FR-08.5).
2. Quota là **pool turn dùng chung toàn tài khoản** (không theo profile, không theo loại tương hợp): **Free 1 turn tổng** (không renew — Free không có chu kỳ mua), **Pro 4 turn tổng, Lifetime 4 turn tổng** (ngang Pro).
3. Pool dùng tự do cho bất kỳ tổ hợp profile × loại tương hợp (Love/Friendship/Partnership) nào — ví dụ 3 turn cho 3 loại với 1 người + 1 turn Love với người khác.
4. **Top-up:** chỉ khi Pro **yearly** renew hoặc Lifetime tới **mốc năm** kể từ ngày mua → cộng dồn **+4** vào turn còn lại, **không có trần tích lũy**. Pro **tháng** renew hằng tháng **không** top-up.
5. Kết quả synastry là văn bản chi tiết theo style × length (giống Ask The Priest), không có điểm %; giao qua **async + phong bì sealed** (mirror ASK_TURN), **tracking riêng** — không trừ quota Ask.
6. Free: 1 lượt synastry nhưng nội dung câu trả lời **bị ẩn bớt** (teaser + CTA nâng cấp) — không phải hard block hoàn toàn.
7. Pro thường và Pro Vệ đà **ngang quyền synastry** (cùng pool, cùng cap profile).
8. Hết Pro/Lifetime (drop) → hạ Free ngay: khóa **nội dung** synastry đã có (ẩn, giữ dữ liệu) + giới hạn truy cập profile về 1 (khóa profile tạo mới nhất trước, giống rule PROFILE hiện có). Mua lại Pro/Lifetime → mở khóa lại **toàn bộ** ngay lập tức.



### FR-10 Cảnh báo và lịch *(Phase 2 — deferred 2026-07-22)*

1. User Pro nhận cảnh báo vận hạn/sức khỏe chủ động.
2. Cảnh báo áp dụng cho bản thân và hồ sơ người thân đã lưu.
3. Tối đa 2 push cảnh báo/tuần.
4. Push chỉ chứa nội dung tóm tắt.
5. Bấm push mở màn cảnh báo riêng, không mở thẳng Ask.
6. Xem chi tiết cảnh báo miễn phí, không tốn quota Ask.
7. MVP không cho tắt cảnh báo vận hạn/sức khỏe.
8. User xem lịch cảnh báo cho các mốc sắp tới.



### FR-11 Nội dung Lifestyle

1. Có tab Lifestyle riêng.
2. Free xem gợi ý chung.
3. Pro xem gợi ý cá nhân hóa từ life map.
4. Gợi ý yoga chỉ dạng danh sách text ở MVP.
5. Gợi ý lifestyle có thể liên kết từ cảnh báo sức khỏe/vận hạn.
6. Nguồn nội dung lifestyle phải được chuyên gia Jyotish duyệt trước khi AI dùng.



### FR-12 Sự nghiệp và tài chính

1. Sự nghiệp và tài chính trên một màn gộp.
2. Sản phẩm có thể đẩy cập nhật định kỳ theo transit cho màn này.
3. Hệ thống có thể tự động thông báo sự nghiệp/tài chính khi điều kiện liên quan thay đổi.



### FR-13 Monetization

1. User mua bundle (out of MVP) qua IAP.
2. out of MVP scope — out of MVP scope.
3. entitlement snapshot hiển thị trên header.
4. User mua Pro theo tháng, năm hoặc lifetime — **một SKU Pro**, không tách style lúc mua.
5. Gói lifetime tách SKU riêng (quota cao hơn Pro); **tuỳ chọn luận giải** (style + độ dài) do user chọn tại Settings.
6. Tuỳ chọn luận giải **độc lập subscription** — chọn onboarding B8a/B8b + Settings, apply ngay, không IAP (FR-13.5).
7. Gói `Lifetime` có hạn mức cao hơn Pro: 10 lượt Ask/ngày, 8 hồ sơ phụ, 6 synastry/tháng.
8. Subscription hết hạn → hạ Free ngay; cap **độ dài** về `brief` (giữ style) + thông báo.
9. Aha moment Free một lần gắn tài khoản, không reset khi cài lại app.



### FR-14 Thông báo, consent và pháp lý

1. Hiển thị disclaimer lúc onboarding và trong T&C.
2. Hiển thị disclaimer riêng cho hướng dẫn tài chính.
3. Lưu xác nhận consent dữ liệu bên thứ ba qua T&C.



### FR-15 Hook sẵn sàng cho epic tăng trưởng

1. Giữ entry journal cho ghim timeline tương lai.
2. Giữ cấu trúc tài khoản/hồ sơ cho epic chân dung bản thân, tâm linh, Muhurta.
3. Giữ cấu trúc gói và entitlement cho module Pro-only và upsell Pro/Lifetime.

---



## 10. Yêu cầu phi chức năng (NFR)



### NFR-01 Bảo mật và quyền riêng tư

1. Mã hóa journal và dữ liệu sinh khi lưu cloud.
2. Bắt buộc opt-in trước khi dùng journal cho cá nhân hóa AI.
3. Dữ liệu hồ sơ bên thứ ba cùng mô hình bảo mật với user chính.



### NFR-02 Khả dụng và phục hồi

1. Hoàn quota Ask tự động khi lỗi AI/server sau khi đã trừ lượt.
2. Giữ entitlement qua cài lại/đổi máy nhờ lưu theo tài khoản.



### NFR-03 Hiệu năng

1. Điều hướng Home→tính năng tương tác trên mobile mà không cần offline.
2. Màn chi tiết push không tính quota.



### NFR-04 Tuân thủ

1. Đáp ứng yêu cầu vận hành GDPR và CCPA.
2. Hiển thị disclaimer pháp lý trước hoặc tại điểm dùng hướng dẫn sức khỏe/tài chính nhạy cảm.



### NFR-05 Lưu trữ dữ liệu

1. Giữ lịch sử Ask / Letters 30 ngày cho ngữ cảnh AI và xem lại.
2. Giữ journal đến khi user xóa.

---



## 11. Giả định và hạng mục mở



### Giả định đã chốt

- Giờ sinh chính xác bắt buộc để mở khóa chiêm tinh.
- Journal mode là fallback thay cho giờ trưa tạm.
- Engine tính toán và luận giải core đã tồn tại ngoài PRD này.



### Hạng mục mở

- Số sự kiện tối thiểu cho rectification
- Định dạng và độ chính xác nhập giờ sinh
- Dạng hiển thị life map (nếu có)
- Giá bundle (out of MVP), slot lá số thêm, chi tiết timeline premium
- Nhà cung cấp LLM và kiểm soát chi phí
- Phạm vi và thứ tự triển khai các epic tăng trưởng

---



## 12. Khuyến nghị phát hành

Triển khai MVP **Ask-first**, theo wave [§4.1](#41-phạm-vi-mvp-phase-1--62-uc):

1. **Wave 1 (P0)** — Auth, Onboarding, **F06 Ask The Priest**, Rectification, Monetization, Journal (phụ).
2. **Wave 2 (P0)** — Life map luận giải, Home/Transit, FR-12 career/finance, **F11 Synastry (bản rút gọn)**.
3. **Phase 2** — Cảnh báo, Gia đình (multi-profile đầy đủ), Lifestyle (sau khi MVP ổn định Ask + conversion).

Tab bar MVP: **Home · Life map · Ask · Journal · Synastry** (5 tab) — Ask là điểm đến retention chính, Synastry là điểm monetization bổ sung. Design token: [§1.5](#15-tư-tưởng-thiết-kế-design-philosophy).

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Thêm FR-09 Synastry (bản rút gọn, pool turn dùng chung) vào MVP Wave 2; viết lại FR-08/09, §4.1/4.2/4.6, §12 tab bar | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |