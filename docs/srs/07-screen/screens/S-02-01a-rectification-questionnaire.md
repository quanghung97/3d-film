---
type: screen
name: S-02-01a-rectification-questionnaire
status: draft
dependencies:
  - ./S-02-01-rectification.md
  - ../../04-features/F03-rectification.md
---

# S-02-01a — Bộ câu hỏi Rectification (dò lại giờ sinh)

## Purpose

Thu thập input cho The Priest để trả về `proposed_times[]`. Bộ câu hỏi bám theo phương pháp dò giờ (xem `guide-rectify.txt`):

1. **Ngoại hình & linh hồn cung mọc** → suy ra Lagna / Nakshatra AC / Pada AC.
2. **Câu chuyện & mốc sự kiện đời** → ướm timing vào 2-3 bản đồ sao ứng viên.

> **MVP không hỏi Signature gia đình** (Nhóm 2) — câu hỏi bố/mẹ/anh chị em → [Phase 2](../../../docs-phase2/srs/07-screen/ui-cut-domains-onboarding-rectify.md).

## Route / Screen ID

- Screen ID: `S-02-01a`
- Entry: `S-02-01` (Form sự kiện đời sống)
- Auth: required

## Luồng hỏi

- **Bước A — Screening (Nhóm 0):** phân loại Case 1 (không nhớ giờ) vs Case 2 (biết giờ, nghi đầu/cuối cung) → xác định **range thời gian giới hạn**.
- **Bước B — Form cố định:** chọn câu trong ngân hàng (Nhóm 0/1/3); không bắt buộc trả hết mọi dòng.
- **Bước C — Q&A động (The Priest):** làm rõ mâu thuẫn, ướm 2–3 bản đồ sao — **không** hỏi Nhóm 2 gia đình trong MVP.

### Giới hạn phiên (chốt)

| Rule | Giá trị |
|:--|:--|
| Số câu / phiên | **Tối thiểu 3 · tối đa 14** (form cố định + Q&A động cộng dồn) |
| Cửa sổ dò giờ | **≤ 4 tiếng** |
| Range chứa cửa sổ | Buổi sinh / khoảng giờ đã nhớ / ± quanh giờ nghi (Case 2) — **không** quét cả 24h |

> Mỗi câu hỏi (mọi nhóm) đều có thêm **1 ô ghi chú free text tùy chọn, tối đa 250 ký tự**.

## Nhóm 0 — Screening

| # | Câu hỏi | Kiểu | Ghi chú thêm (free text ≤250) | Bắt buộc |
|---|---|---|---|:---:|
| 0.1 | Bạn có **biết giờ sinh** của mình không? | Biết chính xác · Chỉ biết khoảng giờ · Không biết | ⬜ | ✅ |
| 0.2 | Nếu chỉ biết khoảng: bạn sinh vào **buổi nào**? | Rạng sáng · Sáng · Trưa · Chiều · Tối · Đêm khuya | ⬜ | ⬜ |

## Nhóm 1 — Ngoại hình & linh hồn cung mọc (AC / Nakshatra / Pada)

| # | Câu hỏi | Kiểu | Ghi chú thêm (free text ≤250) | Bắt buộc |
|---|---|---|---|:---:|
| 1.1 | **Vóc dáng** tổng thể? | Cao gầy · Trung bình · Chắc đậm · Nhỏ nhắn | ⬜ | ✅ |
| 1.2 | **Khuôn mặt** thường được nhận xét? | Tròn phúc hậu · Góc cạnh sắc nét · Thanh tú cân đối · Dài | ⬜ | ✅ |
| 1.3 | Đặc điểm dễ nhận ra nhất trên gương mặt? | Text ngắn | ⬜ | ⬜ |
| 1.4 | Ấn tượng đầu tiên người lạ có về bạn? | Ấm áp · Nghiêm nghị · Bí ẩn · Năng động · Điềm tĩnh | ⬜ | ✅ |
| 1.5 | Khi vào phòng đông người, bạn thường? | Nổi bật ngay · Quan sát lặng lẽ · Hòa vào tự nhiên | ⬜ | ⬜ |
| 1.6 | Bản chất bên trong gần nhất với? | Chiến binh · Người nuôi dưỡng · Nhà tư tưởng · Nghệ sĩ · Ẩn sĩ | ⬜ | ⬜ |

## Nhóm 3 — Câu chuyện & mốc sự kiện đời (quan trọng nhất)

Mỗi mục nhập **sự kiện + năm** để ướm vào đại vận (Mahadasha) của từng khung giờ ứng viên.

| # | Câu hỏi | Kiểu | Ghi chú thêm (free text ≤250) | Bắt buộc |
|---|---|---|---|:---:|
| 3.1 | **Sự kiện lớn thay đổi cuộc đời** + năm? | Sự kiện + năm | ⬜ | ✅ |
| 3.2 | **Bước ngoặt sự nghiệp/học vấn** + năm? | Sự kiện + năm | ⬜ | ✅ |
| 3.3 | **Kết hôn / mối quan hệ nghiêm túc** + năm? | Sự kiện + năm | ⬜ | ⬜ |
| 3.4 | **Chuyển nơi ở / ra nước ngoài** + năm? | Sự kiện + năm | ⬜ | ⬜ |
| 3.5 | **Biến cố sức khỏe / mất mát** lớn + năm? | Sự kiện + năm | ⬜ | ⬜ |
| 3.6 | **Giai đoạn khủng hoảng** nhất, khoảng năm nào? | Khoảng thời gian | ⬜ | ⬜ |
| 3.7 | Điều gì khiến cuộc đời bạn **khác biệt**? | Text tự do | ⬜ | ⬜ |

## Controls

| Control | Hành vi |
|---|---|
| Progress stepper | A → B → C; hiển thị **số câu đã hỏi / 14** |
| Nút "Thêm sự kiện" | Nhiều mốc Nhóm 3 (vẫn trong trần 14 câu) |
| Nút "Gửi cho The Priest" | Enable khi **≥ 3 câu** + có range → `POST /rectification/sessions` |
| Ô hỏi-đáp Q&A động | The Priest hỏi thêm khi **tổng < 14** (MVP: không Nhóm 2) |

## Behaviors

- **≥ 3 câu** đã trả lời → enable submit; **< 3** → disable.
- Đạt **14 câu** → khóa Q&A động thêm; cho submit / chuyển Processing.
- Submit → `POST /rectification/sessions` (F03); engine dò trong **cửa sổ ≤ 4h** ⊂ range screening.
- Lần 2+ hết quota → S-06-01 (paywall).
- Submit thành công → trả `proposed_times[]` (mỗi điểm nằm trong cửa sổ 4h) → màn danh sách phương án (S-02-01).
- Nếu AI phát hiện mâu thuẫn → hỏi thêm (Bước C) **chỉ khi** tổng câu < 14.

## Validation

| Rule | Mô tả | Xử lý |
|---|---|---|
| V-01 | Tổng câu đã trả lời **< 3** | Disable submit |
| V-01b | Tổng câu đã hỏi **≥ 14** | Không hỏi thêm; cho submit |
| V-02 | Mốc sự kiện Nhóm 3 nhập năm không hợp lệ (tương lai / trước năm sinh) | Cảnh báo inline |
| V-03 | Chọn "Biết chính xác" (0.1) | Ẩn 0.2; range = ± quanh giờ nghi (Case 2), vẫn cắt cửa sổ ≤4h |
| V-04 | Ô ghi chú free text vượt 250 ký tự | Chặn nhập / cảnh báo counter |
| V-05 | Chưa có range giới hạn (thiếu 0.1/0.2 hoặc giờ nghi) | Chặn submit — bắt screening |
