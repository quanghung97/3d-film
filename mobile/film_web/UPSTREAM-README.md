# Astara · bản tương tác (từ phim v8)

Bầu trời lá số 3D bấm được: bấm vào hành tinh, một trong 12 nhà trên vành, hoặc một đường góc chiếu thì máy bay tới và đọc nội dung. Video xuất ra vẫn đúng kịch bản v8. Bản tương tác đọc được nhiều hơn phim.

## Chạy

```sh
cd Astara/remotion/astara-chartfilm/interactive
npm install
node scripts/prep-assets.mjs   # một lần: giọng/clip/texture của v8 → public/ (cần ffmpeg)
npm run dev                    # http://localhost:5173 (thêm ?debug để hiện fps)
npm run build                  # bản tĩnh trong dist/ (~160 MB, phần lớn là 3 video)
```

`dist/` là site tĩnh với `base: "./"`, nên đặt ở thư mục con nào cũng chạy. Host phải phục vụ được file `.mp4` và hỗ trợ Range request (mọi static host phổ biến đều có).

## Kiến trúc

- **Dùng lại code phim, không viết lại.** App import thẳng `../src/fullfilm/*` (Scene, camera, Overlay, Links, ZodiacRing…). Gói `remotion` được thay bằng [src/shims/remotion.tsx](src/shims/remotion.tsx), chỉ gồm `interpolate`/`Easing` (hàm thuần lấy từ remotion) cộng `staticFile` và `useDelayRender` rỗng. Frame do app tự tính, nên hình của đoạn phim giống v8.
- **Ba loại bài đọc** ([src/content.ts](src/content.ts)):
  - `film`: phát lại đoạn shot v8 tương ứng (hình, chữ, giọng, SFX) và thêm phụ đề CC.
  - `card`: 12 nhà, 16 góc chiếu và 9 bài "Going deeper". Chỉ có trong bản tương tác. Nội dung nằm ở [content/cards.en.json](content/cards.en.json), viết lại bằng tiếng Anh từ catalog của Hưng (`story-knowledge.js`, `authored-content-data.js`, luật Drishti trong `story-domains.js`) cùng dữ kiện trong `full.json`.
  - `video`: đoạn mở, đoạn kết và cả phim, phát từ file render v8.
- **Máy quay** ([src/cam.ts](src/cam.ts), [src/engine.ts](src/engine.ts)):
  - Khi khám phá, máy chạy quỹ đạo có giảm chấn (kéo để xoay, cuộn để zoom).
  - Khi bấm, máy bay từ đúng pose đang thấy tới khung của shot, theo cung tròn như v8. Đường bay dùng `seedFlyFrom()` trong `camera.ts` của phim. Phim không gọi hàm này nên kết quả render không đổi.
  - Riêng cảnh Trụ cột (S27) nằm ở không gian khác, nên chuyển vào bằng màn chìm xanh đêm như trong phim.
- **Chọn đối tượng** ([src/project.ts](src/project.ts)): chọn theo toạ độ màn hình.
  - Hành tinh: điểm chiếu gần nhất.
  - Nhà: giao điểm của tia với mặt phẳng vành, đổi ra kinh độ rồi ra nhà whole-sign.
  - Góc chiếu: khoảng cách tới đường cong đã chiếu lên màn hình.
- **Âm thanh** ([src/audio.ts](src/audio.ts)): Web Audio lên lịch theo trục thời gian của bài đọc. Phát, dừng và tua đều gọi lại `schedule(t)` nên tiếng luôn khớp hình. Danh sách SFX dùng chung với phim qua `../src/fullfilm/sfx.ts`.
- **Mượn kiến trúc tương tác từ demo của Hưng, không mượn hình ảnh:**
  - Các trạng thái Tổng quan → Đọc → quay về, phím Esc.
  - Chữ chạy theo giọng đọc.
  - Đổi đích từ pose đang xem.
  - Danh sách ẩn cho bàn phím/trình đọc màn hình.
  - Tôn trọng `prefers-reduced-motion`.

## Sửa nội dung thẻ

Sửa `content/cards.en.json`, rồi chạy `node scripts/gen-vo.mjs` (Kokoro `af_heart`, offline). Script chỉ sinh lại những thẻ có lời đã đổi. Dùng `--only id1,id2` để sinh riêng vài thẻ, `--force` để sinh lại tất cả.

## Bố cục ngang / dọc

- Bố cục được tự chọn theo hướng màn hình: màn hình dọc (điện thoại) dùng **9:16 (1080×1920)**, màn hình ngang dùng 16:9.
- Ép một bố cục cố định bằng `?layout=portrait` hoặc `?layout=landscape`.
- Bản dọc:
  - Vật thể căn giữa ở nửa trên, chữ ở nửa dưới.
  - Vuốt để xoay, chụm hai ngón để zoom.
  - Video phim v8 (16:9) phát ở giữa khung, nền là chính video đó phóng to và làm mờ.
- Bản dọc chỉnh máy qua `FRAMING` trong `src/fullfilm/camera.ts`. Phim dùng giá trị mặc định nên render không đổi.

## Phím

`Space` phát/dừng · `←/→` bài trước/sau · `Esc` quay lại bầu trời.
