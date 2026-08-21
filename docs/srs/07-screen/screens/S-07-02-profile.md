---
type: screen
name: S-07-02-profile
status: draft
dependencies:
  - ../../04-features/F01-auth.md
  - ../../04-features/F02-onboarding-birth-data.md
  - ./S-07-01-settings.md
  - ./S-06-01-paywall.md
---

# S-07-02 — Profile (Hồ sơ)

## Purpose

Màn **hồ sơ tài khoản** (self): xem thông tin đã lưu, trạng thái gói, lối vào **Settings**. Không phải multi-profile Phase 2.

## Route / Screen ID

| Thuộc tính | Giá trị |
|:--|:--|
| Screen ID | `S-07-02` |
| Auth | Required |
| Entry | **Avatar / icon Profile** trên header (global, mọi tab) |
| Back | Pop về màn trước |

## Layout

1. **Header card** — avatar (initials), tên hiển thị, badge gói (Free / Pro / Lifetime)
2. **Dữ liệu sinh** (read-only) — UC-BIRT-C-02
3. **Gói hiện tại** — tóm tắt entitlement + CTA nâng cấp / Settings
4. **Lối tắt** — Cài đặt (S-07-01), Restore purchase

## Controls

| Control | Loại | Hành vi | UC |
|:--|:--|:--|:--|
| Avatar / tên | Read-only | Tên từ onboarding; không đổi tại đây (đổi trong Settings nếu có) | — |
| Badge gói | Chip | Free / Pro / Lifetime | UC-SUBS-J-02 |
| Ngày sinh | Read-only | Từ `BIRTH_DATA` | UC-BIRT-C-02 |
| Nơi sinh + timezone | Read-only | Immutable sau onboarding (FR-02.4) | UC-BIRT-C-02 |
| Giờ sinh | Read-only | Hiển thị nếu đã xác minh; Journal mode → “Chưa xác minh” + CTA Rectification | UC-BIRT-C-02 |
| Access mode | Label | Journal mode / Life map mode | — |
| Nút Cài đặt | Navigation | → **S-07-01 Settings** | — |
| Nút Nâng cấp | Button | → S-06-01 (nếu Free/Pro) | UC-SUBS-C-01 |
| Restore | Text button | Restore IAP | UC-USER-W-03 |

## Behaviors

- **Không** cho sửa ngày/nơi/giờ sinh sau onboarding — chỉ xem (FR-02.4).
- Journal mode: giờ sinh trống hoặc chưa Applied → CTA “Xác minh giờ sinh” → S-02-01.
- Đổi style / PIN / ngôn ngữ / xóa account → qua **S-07-01**, không nhân đôi control trên Profile.
- Multi-profile (hồ sơ phụ) → Phase 2 — không hiện trên màn này.

## API

| Method | Path | Mô tả |
|:--|:--|:--|
| GET | `/users/me` | Profile + entitlement snapshot |
| GET | `/users/me/birth-data` | Dữ liệu sinh self (read-only) |

## Events

| Event | Trigger |
|:--|:--|
| `profile_view` | Mở S-07-02 |
| `settings_open_from_profile` | Tap Cài đặt |
