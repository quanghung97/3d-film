---
type: onboarding
name: onboarding-flow
status: draft
dependencies:
  - ../srs/04-features/F02-onboarding-birth-data.md
  - ../srs/01-overview.md
---

# Onboarding Flow — Lifelight MVP

> Tài liệu bắt buộc PREFLIGHT #1. File **độc lập** — đủ microcopy, control, ràng buộc (migrate từ onboarding-flow-content).

**Version:** 1.1.0
**Author:** Phuongdt1
**Last Updated:** 2026-07-02
**Nguồn:** [01-overview.md](../srs/01-overview.md) §5, FR-01/02/13/14 · [BF-00 Auth + BF-01 Onboarding](01-business-flow.md) · [user journey §0](03-user-journey.md) · [rule UC-USER-C-03, UC-BIRT-C-01](../srs/15-usecase-rules.md)

> Tài liệu bắt buộc #1 của PREFLIGHT GATE. Nội dung từng bước onboarding từ lần mở app đầu tiên đến khi vào core loop (Journal mode hoặc Life map mode). **Không được skip** toàn luồng (FR-02.3).
>
> **v1.4 (2026-07-22):** **6 style + 3 độ dài** — hai chiều tách riêng; B8a style, **B8b độ dài**; Free: mọi style, chỉ `brief`.
> **v1.3 (2026-07-22):** Style luận giải — user chọn B8a + Settings; tách khỏi mua Pro.
> **v1.2 (2026-07-22):** thêm **xu hướng tính dục** (tùy chọn) ở B4 cùng giới tính.
> **v1.1:** thêm giới tính; màn "có biết giờ sinh?"; carousel tính năng; giới thiệu gói Pro tùy chọn (không chọn style lúc mua).

---

## 1. Tổng quan luồng

```mermaid
flowchart TD
    W[B0. Welcome] --> A[B1. Đăng ký/Đăng nhập]
    A --> FEAT[B2. Giải thích tính năng]
    FEAT --> PLAN[B3. Giới thiệu gói + mua Pro tùy chọn]
    PLAN --> INFO[B4. Nhập hồ sơ: tên, giới tính, xu hướng TD]
    INFO --> C[B5. Nhập nơi sinh]
    C --> Q{B6. Bạn có biết chắc giờ sinh không?}
    Q -->|Có| D[B7. Nhập ngày & giờ sinh]
    Q -->|Không| DJ[B7'. Nhập ngày sinh]
    D --> E[B8. Chọn mối quan tâm ưu tiên]
    DJ --> E
    E --> ST[B8a. Chọn style luận giải]
    ST --> LEN[B8b. Chọn độ dài luận giải]
    LEN --> F[B9. T&C + Disclaimer]
    F --> G{Có giờ sinh chính xác?}
    G -->|Có| H[B10a. Tính life map → Aha moment]
    G -->|Không| I[B10b. Auto vào Journal mode]
    H --> J[B11. Đặt PIN journal]
    I --> J
    J --> K([Core loop])
```

## 2. Nội dung từng bước

### B0 — Welcome
- **Mục tiêu:** giới thiệu định vị "app nhật ký đời sống + chiêm tinh Vệ đà — không phải app bói toán".
- **Nội dung:** slide mở đầu ngắn về giá trị cốt lõi.
- **CTA:** "Bắt đầu".

### B1 — Đăng ký / Đăng nhập
- **Mục tiêu:** tạo/đăng nhập tài khoản (FR-01.1).
- **Lựa chọn:** Apple · Google · Email (mật khẩu chuẩn chung ≥8 ký tự, hoa+thường+số).
- **Ghi chú:** user cũ → Home; user mới → tiếp tục onboarding.

### B2 — Giải thích tính năng (carousel)
- **Mục tiêu:** cho user hiểu sản phẩm làm được gì trước khi cam kết. Mỗi tính năng một slide:
  1. **Nhật ký (Journal)** — ghi lại sự kiện, cảm xúc đời sống; riêng tư, có khóa PIN.
  2. **The Priest (Ask)** — gửi câu hỏi, nhận thư (phong bì) khi AI trả lời xong; ngữ cảnh 30 ngày. *Không phải chat realtime.*
  3. **Life map** — xem luận giải theo 5 lĩnh vực (sức khỏe, sự nghiệp, tài chính, tình yêu, tâm linh) và theo ngày/tuần/tháng/năm.
  4. **Rectification** — tìm lại giờ sinh chính xác qua hỏi-đáp AI để mở khóa Life map.
- *(Slides Cảnh báo (F09), Multi-profile, Synastry, Lifestyle → [docs-phase2](../docs-phase2/srs/07-screen/ui-cut-domains-onboarding-rectify.md).)*
- **CTA:** "Tiếp tục".

### B3 — Giới thiệu gói + Mua Pro (tùy chọn)
- **Mục tiêu:** giới thiệu mô hình gói và cho **mua Pro ngay trong onboarding** nếu user muốn.
- **Nội dung paywall:** giới thiệu **Free vs Pro** ở mức tổng quát:
  - **Free** — Nhật ký, Life map cơ bản, 1 lượt Ask/ngày, **6 style** luận giải nhưng chỉ độ dài **ngắn gọn**.
  - **Pro** — mở thêm độ dài **cân bằng/sâu**, quota Ask cao hơn. *(Style & độ dài chọn ở B8a/B8b / Settings — **không** chọn lúc mua. Cảnh báo → Phase 2.)*
- **QUAN TRỌNG:** paywall onboarding **không** có segmented control chọn style; tránh trùng B8a.
- **Control:** nút "Dùng Free" (bỏ qua) · nút "Nâng cấp Pro" (mở IAP).
- **Ghi chú:** mua Pro ở đây đi qua verify receipt như UC-SUBS-C-01; không bắt buộc, có thể mua sau.

### B4 — Nhập hồ sơ (tên, giới tính, xu hướng tính dục)
- **Mục tiêu:** thu thập hồ sơ cơ bản — cá nhân hóa The Priest (FR-07).
- **Control:**
  - ô nhập **tên hiển thị** (bắt buộc);
  - chọn **giới tính** (Nam / Nữ / Khác / Không muốn nêu — **tùy chọn**);
  - chọn **xu hướng tính dục** (Dị tính / Đồng tính / Song tính / Queer / Khác / Không muốn nêu — **tùy chọn**).
- **Microcopy:** "Cho The Priest biết đôi chút về bạn — bạn có thể bỏ qua nếu chưa muốn nêu."

### B5 — Nhập nơi sinh
- **Mục tiêu:** thu thập nơi sinh, suy timezone (FR-02.1/2).
- **Control:** ô tìm kiếm thành phố autocomplete; timezone tự suy (read-only).

### B6 — Bạn có biết chắc chắn giờ sinh không?
- **Mục tiêu:** phân nhánh sớm giữa Life map (có giờ sinh) và Journal mode (không chắc).
- **Control:** 2 lựa chọn lớn:
  - **"Có, tôi biết chính xác"** → sang B7 nhập giờ sinh.
  - **"Không chắc / không biết"** → **auto chuyển hướng Journal mode**: sang B7' (chỉ nhập ngày sinh), sau onboarding vào Journal mode với CTA rectification.
- **Microcopy:** "Giờ sinh chính xác giúp mở khóa Life map. Nếu chưa chắc, bạn vẫn bắt đầu được với Nhật ký và tìm lại giờ sinh sau."

### B7 — (Có giờ sinh) Nhập ngày & giờ sinh
- **Control:** date picker + time picker (bắt buộc cả hai).
- **Kết quả:** birth_time_known=true → nhánh Life map.

### B7' — (Không chắc giờ sinh) Nhập ngày sinh
- **Control:** date picker (giờ sinh bỏ trống).
- **Kết quả:** birth_time_known=false → **auto Journal mode**.

### B8 — Chọn mối quan tâm ưu tiên
- **Mục tiêu:** nhắm aha moment Free (FR-02.5).
- **Control:** chip mối quan tâm (**5 lĩnh vực MVP**): vận hạn & sức khỏe · người yêu/đối tác · sự nghiệp · tài chính · tâm linh / khám phá bản thân. Chọn **1 ưu tiên nhất**. *(Gia đình, phong thủy/yoga → Phase 2.)*
- **Microcopy:** "Điều gì bạn muốn hiểu rõ nhất về chính mình lúc này?"

### B8a — Chọn style luận giải (6)

- **Mục tiêu:** user chọn **cách trình bày** (tone, thuật ngữ) — tách khỏi độ dài (FR-05b.5).
- **Control:** danh sách **6 style** (card + mô tả ngắn) — xem [glossary §Style](../../srs/02-glossary.md#style-luận-giải-6).
- **Mặc định:** `beginner_friendly` nếu user không chọn.
- **Microcopy:** "Bạn muốn The Priest nói chuyện với bạn theo cách nào?"
- **Ghi chú:** lưu `USER.preferred_interpretation_style`; **mọi gói** chọn được cả 6 style.

### B8b — Chọn độ dài luận giải (3)

- **Mục tiêu:** user chọn **mức độ dài** nội dung — ngay sau style (FR-05b.5).
- **Control:** segmented **3 độ dài**: Ngắn gọn (`brief`) · Cân bằng (`balanced`) · Sâu (`deep`).
- **Cap gói:** Free — `balanced`/`deep` hiện 🔒 + "Cần Pro"; mặc định/chọn được `brief`. Pro/Lifetime — cả 3.
- **Mặc định:** Free → `brief`; Pro/Lifetime → `balanced`.
- **Microcopy:** "Bạn muốn mỗi luận giải dài bao nhiêu?"
- **Ghi chú:** lưu `USER.preferred_interpretation_length`; đổi sau tại **Settings** (S-07-01).

### B9 — T&C + Disclaimer
- **Control:** checkbox chấp nhận Điều khoản & Chính sách; disclaimer chung + disclaimer tài chính riêng (FR-14.1/2).
- **Bắt buộc:** tick mới tiếp tục.

### B10a — (Có giờ sinh) Tính life map → Aha moment
- **Nội dung:** loading "Đang lập bản đồ sao của bạn…" → aha moment Free về **chính user**, nhắm mối quan tâm B8 (FR-13.8).
- **CTA:** "Khám phá Life map".

### B10b — (Không giờ sinh) Auto vào Journal mode
- **Nội dung:** vào Journal mode với CTA cố định "Tìm lại giờ sinh (Rectification)" (FR-01.2, FR-05).

### B11 — Đặt PIN journal (bắt buộc)
- **Control:** nhập PIN **6 chữ số** (2 lần xác nhận) (FR-04.8).
- **Microcopy:** "Đặt mã 6 số để bảo vệ nhật ký. Bạn sẽ nhập mã này mỗi khi mở Nhật ký."

## 3. Ràng buộc & Quy tắc onboarding

| # | Quy tắc | Nguồn |
|---|---|---|
| 1 | Không được skip toàn luồng onboarding | FR-02.3 |
| 2 | Nơi sinh + ngày sinh bắt buộc; giờ sinh tùy nhánh B6 | FR-02.1, FR-01 |
| 3 | **Màn B6 hỏi có biết giờ sinh; "không chắc" → auto Journal mode** | FR-01.2, FR-05 |
| 4 | Chọn 1 mối quan tâm ưu tiên | FR-02.5 |
| 5 | Bắt buộc tick T&C + disclaimer | FR-14.1/2 |
| 6 | Dữ liệu sinh **immutable** sau onboarding | FR-02.4 |
| 7 | Aha moment phát **một lần**, gắn account | FR-13.8 |
| 8 | Bắt buộc đặt PIN 6 số cho journal | FR-04.8 |
| 9 | **Paywall onboarding không chọn style/độ dài** — chỉ Free vs Pro; prefs ở B8a/B8b / Settings | FR-13.5 |
| 10 | **B8a: 6 style** — mọi gói chọn được; mặc định `beginner_friendly` | FR-05b.5 |
| 11 | **B8b: 3 độ dài** — Free chỉ `brief`; Pro mở `balanced`/`deep` | FR-05b.5, FR-13.5 |
| 12 | Giới tính & xu hướng tính dục **tùy chọn** ở B4 | F02 REQ-ONBD-003 |

## 4. Trạng thái ghi nhận sau onboarding

Sau B11, hệ thống đã ghi (UC-USER-C-03, UC-BIRT-C-01):
- `USER` (display_name, **gender**, **sexual_orientation**, **preferred_interpretation_style**, **preferred_interpretation_length**, preferred_language, onboarding_completed=true, journal_pin_hash)
- `USER_ONBOARDING` (entry_mode, selected_interest, birth_time_known, tos_accepted, finance_disclaimer_shown)
- `BIRTH_DATA` (immutable), `INTEREST`, `CONSENT`
- `access_mode` = life_map (B7) hoặc journal (B7')
- (Nếu mua Pro ở B3) `SUBSCRIPTION` + `ENTITLEMENT`
- (Nếu life map) `LIFE_MAP` + `AHA_MOMENT`
