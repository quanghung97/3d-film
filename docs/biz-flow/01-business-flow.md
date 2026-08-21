---
type: flow
name: business-flow
status: draft
---

> Business Flow **độc lập** (migrate từ BusinessFlow/business-flow-lifelight.md).

# Business Flow (BPMN) — Lifelight MVP

**Version:** 1.1.0
**Author:** Phuongdt1
**Last Updated:** 2026-08-03 (thêm BF-09 Synastry — [CR-20260803](../change-requests/CR-20260803-synastry-feature.md))
**Description:** Sơ đồ quy trình nghiệp vụ (BPMN Mermaid) cho các luồng chính MVP. Map F01–F11 (trừ F09 Cảnh báo/BF-05 → Phase 2) — xem [06-conventions.md](../srs/06-conventions.md) § Feature ↔ Business Flow.

> Actor/Lane: **User** · **The Priest (AI)** · **System** · **IAP Store**. Mỗi nhánh có end riêng.

---

## BF-00 — Auth (đăng ký / đăng nhập / quản lý tài khoản) · F01

```mermaid
flowchart TD
    A[1. Mở app — chưa session] --> B{2. Apple / Google / Email?}
    B --> C[3. Xác thực OAuth hoặc email]
    C --> D{Tài khoản mới?}
    D -->|Có| E[4a. Tạo USER + wallet]
    E --> F([→ BF-01 Onboarding])
    D -->|Không| G[4b. Load entitlement + access_mode]
    G --> H{Đã onboarding?}
    H -->|Chưa| F
    H -->|Rồi| I([→ Home / Core loop])
    C -->|Lỗi| J([AUTH-005 — không tạo account])
```

> Đăng xuất / xóa tài khoản: Cài đặt — không nằm luồng activation.

---

## BF-01 — Onboarding & phân nhánh Journal/Life map · F02

*(Sau BF-00 — user đã có session.)*

```mermaid
flowchart TD
    FE[1. Giải thích tính năng] --> PL[2. Giới thiệu gói + mua Pro tùy chọn<br/>paywall chỉ nói Pro 2 style]
    PL --> B[3. Nhập tên + giới tính + xu hướng TD]
    B --> C[4. Nhập nơi sinh<br/>autocomplete + timezone]
    C --> Q{5. Có biết chắc<br/>giờ sinh không?}
    Q -->|Có| D[6. Nhập ngày + giờ sinh]
    Q -->|Không| DJ[6'. Nhập ngày sinh<br/>auto Journal mode]
    D --> F[7. Chọn mối quan tâm]
    DJ --> F
    F --> G[8. Chấp nhận T&C + disclaimer]
    G --> H2{Có giờ sinh?}
    H2 -->|Có| H[9a. Tính life map]
    H2 -->|Không| L2[9b. Vào Journal mode]
    H --> P[10. Đặt PIN journal]
    L2 --> P
    P --> I([→ Home — BF-08 nếu Life map])
```

## BF-02 — Rectification mở khóa Life map · F03

```mermaid
flowchart TD
    A[1. Bấm Rectification tại Home] --> B{2. Lần đầu?}
    B -->|Có| C[3. Miễn phí]
    B -->|Không| D{3b. Đủ subscription?}
    D -->|Không| E([Paywall: nâng Pro/Lifetime])
    D -->|Có| F[4. trừ quota re-rect]
    C --> G[5. Nhập sự kiện đời sống + Q&A]
    F --> G
    G --> G1{5a. ≥3 câu & có range?}
    G1 -->|Không| G2([Chặn Gửi — bổ sung])
    G1 -->|Có| H[6. AI dò ≤4h ⊂ range<br/>3–14 câu → nhiều phương án]
    H --> I{7. User chọn?}
    I -->|Áp dụng| J[8. Mở khóa Life map<br/>set ngày 0, giữ journal cũ]
    J --> K([Life map mode])
    J --> M{9. Đổi phương án?}
    M -->|Trong 2 ngày từ ngày 0| H2[9a. Chọn lại phương án<br/>MIỄN PHÍ]
    M -->|Sau 2 ngày| N[9b. Phải rectify lại<br/>trừ quota re-rect]
    H2 --> K
    N --> A
    I -->|Bỏ qua| L([Vẫn Journal mode])
```

## BF-03 — Ask The Priest (async + Letters phong bì) · F06

```mermaid
flowchart TD
    A[1. User Ask — thư tâm sự ≤500 ký tự<br/>S-03-01] --> B{2. Đúng cấu trúc?}
    B -->|Không| C([Từ chối, nhắc format<br/>KHÔNG trừ lượt])
    B -->|Có| D{3. Còn quota ngày?}
    D -->|Có| E[4. Trừ 1 lượt]
    D -->|Không| F{4b. Đủ subscription?}
    F -->|Không| G([Paywall gói (S-06-01)])
    F -->|Có| H[4c. trừ quota re-rect]
    E --> I[5. 202 Pending — toast đã gửi<br/>list Đang chờ]
    H --> I
    I --> J[6. AI async + memory 30 ngày]
    J --> K{7. AI/server lỗi?}
    K -->|Có| L[8. hoàn lượt quota]
    L --> M([Toast đã hoàn])
    K -->|Không| N[8b. Answered + sealed<br/>badge chuông +1]
    N --> N2[8c. N-ASK-05 Push + N-ASK-06 In-app]
    N2 --> O[9. User bấm chuông / deep link → S-03-02]
    O --> P[10. Mở phong bì thư cổ]
    P --> Q([Đọc answer — không trừ thêm])
```

## BF-04 — Mua gói & chuyển tier (Free→Pro, drop, đổi style) · F08

```mermaid
flowchart TD
    A[1. User chạm giá trị bị khóa] --> B[2. Mở Paywall]
    B --> C{3. Chọn gói}
    C -->|Pro tháng/năm| D[4. Mua qua IAP]
    C -->|Lifetime| D
    D --> E[5. Store verify receipt]
    E -->|OK| F[6. Cấp entitlement ngay]
    F --> G([Dùng tính năng Pro/Lifetime])
    E -->|Fail| H([Báo lỗi, không đổi gói])
    G -.hết hạn.-> I[7. System hạ Free ngay<br/>giữ dữ liệu; cap style nếu cần]
    I --> J([Free mode - drop gói])
    G -.đổi prefs.-> K[8. Settings / B8a-B8b<br/>6 style × 3 độ dài]
    K --> G
```

## BF-06 — Journal (khóa PIN bắt buộc) & Lịch · F04

```mermaid
flowchart TD
    A[1. User mở tab Journal] --> B{2. Đã đặt PIN?}
    B -->|Chưa| C[3. Đặt mã PIN<br/>bắt buộc lần đầu]
    B -->|Rồi| D[3b. Nhập PIN<br/>mỗi session]
    C --> E[4. Vào Journal]
    D --> F{4b. PIN đúng?}
    F -->|Sai| D
    F -->|Đúng| E
    E --> G[5. Tạo/Sửa/Xóa entry<br/>timestamp tự động, không backdate]
    E --> H[6. Xem lịch journal/sự kiện]
    G --> Z([Ghi JOURNAL_ENTRY, cập nhật CALENDAR_DAY])
    H --> Z
```

## BF-07 — Xem luận giải Life map (theo lĩnh vực & thời gian) · F05

```mermaid
flowchart TD
    A[1. User mở Life map] --> B[2. Chọn lĩnh vực MVP<br/>sức khỏe/sự nghiệp/tài chính/tình yêu/tâm linh]
    B --> C[3. Chọn khung thời gian<br/>ngày/tuần/tháng/năm]
    C --> D{4. Chọn ngày cụ thể?}
    D -->|Chọn ngày bất kỳ trên lịch| E[5. Xem luận giải ngày đó]
    D -->|Khung mặc định| F[5b. Xem luận giải khung đã chọn]
    E --> G[6. Hiển thị nội dung theo style<br/>Free ngắn / Pro sâu / Vệ đà thuật ngữ]
    F --> G
    G --> K([Kết thúc xem])
```

> *Liên kết lifestyle / cảnh báo (F09) → Phase 2.*

> **Lưu ý phân quyền:** mọi user Life map xem full lĩnh vực + mọi khung thời gian; Free/Pro chỉ khác **độ sâu nội dung (style)**, không khóa bề mặt.

> **BF-05 / F09 (Cảnh báo)** — deferred Phase 2 → [docs-phase2](../docs-phase2/00-readme.md).

## BF-09 — Synastry (profile nhẹ + pool turn + Letters phong bì) · F11

> Mirror BF-03 Ask — async, tracking pool riêng, không trừ quota Ask. Xem [CR-20260803](../change-requests/CR-20260803-synastry-feature.md).

```mermaid
flowchart TD
    A[1. User mở tab Synastry — S-10-01] --> B{2. Đã có profile?}
    B -->|Chưa| C[3. Nhập ngày-giờ-nơi sinh người khác]
    C --> D[4. Xác nhận & lưu profile<br/>còn cap Free 1 / Pro,Lifetime 4]
    B -->|Rồi| E[3b. Chọn profile đã lưu / thêm mới]
    D --> F[5. Chọn loại tương hợp<br/>Love / Friendship / Partnership]
    E --> F
    F --> G{6. Còn turn trong pool?}
    G -->|Không| H([Paywall: nâng Pro/Lifetime<br/>hoặc đợi top-up renew năm])
    G -->|Có| I[7. Trừ 1 turn pool<br/>202 Pending]
    I --> J[8. AI async — luận giải tương hợp]
    J --> K{9. AI/server lỗi?}
    K -->|Có| L[10. Hoàn turn vào pool]
    L --> M([Toast đã hoàn])
    K -->|Không| N[10b. Answered + sealed<br/>badge riêng biệt với Ask]
    N --> N2[10c. N-SYNA-05 Push + N-SYNA-06 In-app]
    N2 --> O[11. User bấm chuông / deep link → S-10-02]
    O --> P[12. Mở phong bì thư cổ]
    P --> Q{13. Free?}
    Q -->|Có| R([Nội dung ẩn bớt + CTA nâng cấp])
    Q -->|Không| S([Đọc result_text đầy đủ])
```

> **Drop Pro/Lifetime → Free:** khóa nội dung mọi synastry đã có + giới hạn profile về 1 (khóa mới nhất trước) — giữ dữ liệu, không xóa. **Mua lại Pro/Lifetime:** mở khóa lại toàn bộ ngay lập tức.

## BF-08 — Home: Summary, Transit news & tab lĩnh vực · F10

```mermaid
flowchart TD
    A[1. User mở tab Home] --> B{2. access_mode?}
    B -->|journal| C[3a. Hiển thị Transit news global<br/>S-01-01]
    B -->|life_map| D{3b. life_map_home_visited?}
    D -->|false — lần đầu| E[4a. Hero = Summary<br/>GET /interpretations?domain=summary]
    E --> F[5. Set life_map_home_visited=true]
    F --> G[6. Hàng tab 6 tab<br/>Summary + 5 lĩnh vực MVP]
    D -->|true — từ lần 2| H[4b. Hero = Transit news<br/>GET /transit-news/latest]
    H --> G
    G --> I{7. User bấm tab?}
    I -->|Free + tab khóa| J([Paywall S-06-01])
    I -->|Tab mở khóa| K([S-04-01 Life map])
    C --> L{Transit news empty?}
    L -->|Có| M([Ẩn hero — không lỗi])
    L -->|Không| N([Hiển thị tin mới nhất])
```

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Thêm BF-09 Synastry (mirror BF-03 Ask) — profile nhẹ, pool turn, sealed envelope, drop/re-unlock | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |

