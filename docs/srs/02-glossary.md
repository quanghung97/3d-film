---
type: glossary
name: glossary
status: draft
dependencies: []
---

# Glossary — Lifelight MVP

> Thuật ngữ domain Jyotish đầy đủ: [glossary.txt](../../glossary.txt) · [concepts_mapping.md](../../concepts_mapping.md). Dưới đây là thuật ngữ nghiệp vụ sản phẩm.

| Thuật ngữ | Nghĩa |
|---|---|
| **The Priest** | AI guide luận giải; user **Ask** (async) — câu trả lời giao qua Letters / phong bì (không chat realtime). Memory 30 ngày (Ask + journal + sự kiện). |
| **Journal mode** | Chế độ cho user chưa xác minh giờ sinh; chỉ dùng journal + rectification. |
| **Life map mode** | Chế độ mở khóa sau rectification/giờ sinh chính xác; xem luận giải chiêm tinh. |
| **Rectification** | Tìm lại giờ sinh chính xác qua AI hỏi-đáp để mở Life map. |
| **Aha moment** | *(Đã thay thế, xem [F10](../04-features/F10-home-layout-transit-news.md))* khái niệm cũ — nay là **Summary** hiển thị lần đầu vào Home Life map mode. |
| **Summary** | Tổng quan lá số hôm nay (tổng hợp **5 lĩnh vực MVP**), hero lần đầu vào Home; từ lần 2 lùi thành tab đầu. Mọi tier đều xem được. |
| **Transit news** | Tin tức chiêm tinh theo transit, **nội dung global** (1 nguồn chung mọi user); hệ thống lấy entry mới nhất theo `published_at`. Là hero Home từ lần vào thứ 2 trở đi, và luôn hiển thị ở Home Journal mode. |
| **Pro thường / Pro Vệ đà** | *(Legacy gói)* — subscription Pro **không còn** gắn style; xem **Interpretation style** + **Interpretation length**. |
| **Ask** | Tab soạn **thư tâm sự** (≤500 ký tự) gửi The Priest (S-03-01). Không stream trả lời tại chỗ. |
| **Letters / phong bì** | Inbox S-03-02 từ chuông header; mỗi answer sealed trong envelope cổ đến khi user mở. |
| **Interpretation style** | **6** persona trình bày luận giải & Ask — user chọn onboarding **B8a** và **Settings**. |
| **Interpretation length** | **3** mức độ dài nội dung — user chọn onboarding **B8b** (ngay sau style) và **Settings**. |
| **Style luận giải (6)** | `digital_soulmate` · `beginner_friendly` · `poetic_storyteller` · `classic_jyotishi` · `practical_coach` · `warm_friend` — xem bảng §Style. |
| **Độ dài luận giải (3)** | `brief` · `balanced` · `deep` — xem bảng §Độ dài. |
| **Synastry** | Luận giải quan hệ dạng văn bản, không có điểm %. |
| **Interpretation** | Luận giải Life map theo `domain` × khung thời gian × **`interpretation_style`** × **`interpretation_length`**. Free: summary + 1 lĩnh vực; Pro: summary + 5 lĩnh vực MVP. |

---

## Style luận giải (6)

User chọn **`preferred_interpretation_style`** tại onboarding **B8a** và đổi tại **Settings → Tuỳ chọn luận giải**. **Mọi gói** (kể cả Free) được chọn **cả 6 style** — gói chỉ cap **độ dài**, không cap style.

| Enum | Tên UI | Trình bày | Skin |
|:--|:--|:--|:--|
| `digital_soulmate` | Digital Soulmate | Đồng hành tinh thần — gần gũi, chiêm nghiệm cá nhân sâu | Mặc định |
| `beginner_friendly` | Beginner Friendly | Ngôn ngữ dễ hiểu, không thuật ngữ; giải thích từ đầu | Mặc định *(default)* |
| `poetic_storyteller` | Poetic Storyteller | Kể chuyện, ẩn dụ, văn học — cảm xúc & hình ảnh | Mặc định |
| `classic_jyotishi` | Classic Jyotishi | Thuật ngữ Jyotish truyền thống, khung Vedic đầy đủ | **Sen đèn** |
| `practical_coach` | Practical Coach | Thực tế, hướng hành động & lời khuyên cụ thể | Mặc định |
| `warm_friend` | Warm Friend | Ấm áp, đồng cảm — như người bạn tin cậy | Mặc định |

---

## Độ dài luận giải (3)

User chọn **`preferred_interpretation_length`** tại onboarding **B8b** (bước ngay sau B8a) và đổi tại **Settings**.

| Enum | Tên UI | Mô tả | Gói |
|:--|:--|:--|:--|
| `brief` | Ngắn gọn | ~150 từ; điểm chính, dễ quét | **Free + Pro** |
| `balanced` | Cân bằng | ~300 từ; vừa đủ chi tiết | **Pro/Lifetime** *(Free 🔒)* |
| `deep` | Sâu | ~600+ từ; phân tích đầy đủ | **Pro/Lifetime** *(Free 🔒)* |

**Mặc định:** Free → `brief`; Pro/Lifetime → `balanced`.

---

## Quy tắc kết hợp

- Cùng engine dữ liệu (dasha/transit); khác **prompt/render** theo `(style × length)`.
- **Free:** mọi style + chỉ `brief`; chọn `balanced`/`deep` → 🔒 hint Pro (giữ `brief` hoặc mở paywall).
- **Pro/Lifetime:** mọi style × mọi độ dài.
- Ask The Priest dùng **cùng** `preferred_interpretation_style` + `preferred_interpretation_length` với Life map.
- Style `classic_jyotishi` → kích hoạt **skin sen đèn Vedic** (theme toàn app).
- Đổi style/độ dài **apply ngay** — không IAP.
- Drop Pro → Free: cap độ dài về `brief` (giữ style user đã chọn).
