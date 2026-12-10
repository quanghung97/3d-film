# Mobile

Flutter app (hello world / counter starter). Phiên bản Flutter được pin qua **fvm** trong [`.fvmrc`](.fvmrc) (channel `stable`, hiện là Flutter 3.47.2).

> Luôn chạy lệnh Flutter qua `fvm flutter ...` (không gọi `flutter` trực tiếp) để dùng đúng version đã pin.

## Yêu cầu

- [fvm](https://fvm.app/) đã cài (`fvm --version`)
- Flutter version đã pin đã được tải về:

  ```bash
  fvm install
  ```

- Để chạy trên iOS: Xcode + iOS Simulator (macOS)

## Bootstrap dự án mới (fork)

Đổi bundle/application id, tên app, icon/splash, và `.env` từ project base sang app thật:

```bash
cp .env.setup.example .env.setup   # điền giá trị thật
bash scripts/bootstrap.sh
```

Biến bắt buộc trong `.env.setup`:

| Biến | Ý nghĩa |
| ------ | --------- |
| `APP_NAME` | Tên hiển thị (Android label, iOS display name) |
| `ANDROID_APPLICATION_ID` | `applicationId`/`namespace` Android, vd `com.acme.myapp` |
| `IOS_BUNDLE_ID` | `PRODUCT_BUNDLE_IDENTIFIER` iOS |

Biến tùy chọn:

| Biến | Ý nghĩa |
| ------ | --------- |
| `FIREBASE_PROJECT_ID` | Chạy `flutterfire configure`; nếu chưa tồn tại và `FIREBASE_CREATE_IF_MISSING` khác `false`, tự tạo project mới với id này |
| `FIREBASE_PROJECT_NAME` | Display name khi tạo Firebase project mới — bắt buộc nếu `FIREBASE_CREATE_IF_MISSING` khác `false` và `FIREBASE_PROJECT_ID` chưa tồn tại |
| `FIREBASE_CREATE_IF_MISSING` | `false` để bắt buộc `FIREBASE_PROJECT_ID` phải tồn tại sẵn (bootstrap sẽ lỗi thay vì tự tạo). Mặc định `true` |
| `BASE_API_URL` | Override `AppConfig.baseUrl` |
| `GOOGLE_SERVER_CLIENT_ID` | `google_sign_in` serverClientId |
| `FACEBOOK_APP_ID` | Meta/Facebook App ID dạng số; tự cấu hình Android resource/Manifest và iOS `Info.plist` + URL scheme `fb<APP_ID>` |
| `APP_ICON_PATH` | Ghi đè `image_path`/`adaptive_icon_foreground` trong [`flutter_launcher_icons.yaml`](flutter_launcher_icons.yaml) |
| `SPLASH_IMAGE_PATH` | Ghi đè `background_image` trong [`flutter_native_splash.yaml`](flutter_native_splash.yaml) |
| `SPLASH_ANDROID12_IMAGE_PATH` | Ghi đè `android_12.image` |
| `SPLASH_ANDROID12_COLOR` | Ghi đè `android_12.color`, dạng `#RRGGBB` |

`bash scripts/bootstrap.sh` chạy lần lượt các bước dưới `scripts/bootstrap/` — mỗi bước cũng là script độc lập, tự đọc `.env.setup` và chạy lại riêng lẻ được nếu một bước lỗi:

| Script | Việc làm |
| -------- | ---------- |
| `android_identity.sh` | `applicationId`/`namespace`, Manifest label, di chuyển `MainActivity` sang package mới |
| `ios_identity.sh` | `PRODUCT_BUNDLE_IDENTIFIER`, `CFBundleDisplayName` |
| `facebook.sh` | Nếu `FACEBOOK_APP_ID` có giá trị: cấu hình Facebook App ID cho Android và iOS, gồm URL scheme iOS |
| `write_dotenv.sh` | Ghi `.env` runtime (`flutter_dotenv`) |
| `firebase.sh` | `flutterfire configure` (bỏ qua nếu `FIREBASE_PROJECT_ID` trống); tự tạo project qua `firebase projects:create` nếu chưa tồn tại và `FIREBASE_CREATE_IF_MISSING` khác `false` |
| `codegen.sh` | `flutter pub get` + `build_runner` |
| `icon_splash.sh` | Điền `APP_ICON_PATH`/`SPLASH_*` vào `flutter_launcher_icons.yaml`/`flutter_native_splash.yaml`, rồi tự chạy `dart run flutter_launcher_icons` + `dart run flutter_native_splash:create` |

Toàn bộ idempotent — chạy lại được, nhưng mỗi lần sẽ ghi đè giá trị đang quản lý, nên review diff trước khi commit. Nếu asset icon/splash chưa tồn tại ở đường dẫn khai báo, `icon_splash.sh` chỉ warn (không dừng bootstrap) — thêm asset thật rồi chạy lại riêng bước đó: `bash scripts/bootstrap/icon_splash.sh`.

**Không tự động làm** (làm thủ công sau):

- Đổi package Dart (`name: mobile` trong `pubspec.yaml` + toàn bộ import `package:mobile/...`) — dùng rename-package refactor của IDE.
- Hoàn tất cấu hình trên console của Google/Meta/Apple, các credential còn lại và capability/signing tương ứng. Facebook App ID + iOS URL scheme đã được bootstrap quản lý khi điền `FACEBOOK_APP_ID`.
- CI: cấu hình Firebase Application Default Credentials.

## Chạy bản release lên iPhone

Build release trỏ vào backend dev (`BASE_URL=https://api-astara-dev.geniport.com/api/v1`, giống cấu hình `DEBUG - DEV` trong `.vscode/launch.json` ở thư mục gốc repo), rồi cài và mở app trên iPhone 14 Pro Max "Hoàng":

```bash
bash scripts/run_release_ios.sh
```

- Máy được chọn theo UDID `00008120-001E618E02C0C01E` chứ không theo tên. Muốn chạy lên máy khác thì sửa `DEVICE_NAME`/`DEVICE_ID` trong [`scripts/run_release_ios.sh`](scripts/run_release_ios.sh); lấy UDID bằng `fvm flutter devices`.
- iPhone phải mở khóa, bật Developer Mode và cắm cáp (hoặc cùng mạng với wireless debugging).
- `BASE_URL` được compile vào binary qua `--dart-define` (đọc ở `lib/core/config/app_config.dart`), nên muốn đổi backend thì phải build lại.
- Tắt màu log: `NO_COLOR=1 bash scripts/run_release_ios.sh`.

## Hướng dẫn xử lý các TODO của template

Dùng lệnh sau để rà lại TODO trước khi bắt đầu; khi thay thế xong một phần,
xóa marker tương ứng để danh sách luôn phản ánh đúng việc còn lại:

```bash
rg -n '\bTODO\b' lib android
```

### `TODO(replace-api)` — thay placeholder backend

1. Khi chạy app, truyền `BASE_URL` trỏ tới backend (ví dụ
   `http://127.0.0.1:3005/api/v1`) qua `--dart-define`; đây là giá trị mà
   [`AppConfig.baseUrl`](lib/core/config/app_config.dart) đọc. `BASE_API_URL`
   trong `.env.setup` chỉ được dùng bởi bootstrap để ghi `.env` runtime.
2. Social auth đã được nối với contract thật `POST /api/v1/auth/social`: request
   gửi `provider`, `id_token`, `language` và `timezone` tùy chọn; response được
   map từ JWT envelope gồm `user` và `entitlement` trong
   [`auth_session_response.dart`](lib/data/auth/models/responses/auth_session_response.dart).
   Khi contract thay đổi, cập nhật mapping/error handling trong
   [`auth_repository_impl.dart`](lib/data/auth/repositories/auth_repository_impl.dart).
3. Gọi endpoint logout thật thay cho local-only logout khi backend cung cấp.
4. Gửi/refresh FCM token tại
   [`push_notification_service.dart`](lib/core/notifications/push_notification_service.dart)
   qua device-token endpoint thật.
5. Khi IAP thật được bật, gửi `receiptData` từ
   [`paywall_bloc.dart`](lib/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart)
   tới backend để verify; chỉ cấp entitlement sau khi backend xác nhận.
6. Sau khi đổi Freezed/JSON/Retrofit model, chạy:

   ```bash
   fvm dart run build_runner build --delete-conflicting-outputs
   fvm flutter analyze
   fvm flutter test
   ```

### `TODO(replace-store-ids)` — bật in-app purchase thật

1. Tạo product/subscription trên App Store Connect và Play Console, dùng cùng
   ID hoặc mapping theo platform; thay các ID/giá mock trong
   [`iap_product_enum.dart`](lib/core/iap/iap_product_enum.dart). Giá hiển thị
   nên lấy từ store response thay vì hardcode, sau đó map catalog thật sang
   [`PlanEntity`](lib/domain/paywall/entities/plan_entity.dart).
2. Thêm và cấu hình package IAP, viết implementation thật của
   [`IIapService`](lib/core/iap/i_iap_service.dart) để load product, purchase,
   restore và phát purchase updates. Giữ
   [`MockIapService`](lib/core/iap/mock_iap_service.dart) cho test/fake nếu còn
   hữu ích.
3. Đổi registration duy nhất tại
   [`iap_module.dart`](lib/core/iap/iap_module.dart), chạy build runner để cập
   nhật Injectable, rồi cập nhật fixture/test. `PaywallBloc` không cần đổi
   shape nếu implementation giữ đúng interface.
4. Thay copy/benefit placeholder trong
   [`paywall_screen.dart`](lib/presentation/paywall/paywall_screen.dart) và
   catalog mock liên quan; nối receipt verification theo phần
   `TODO(replace-api)` ở trên.

### TODO Android mặc định

- `Specify your own unique Application ID` trong
  [`android/app/build.gradle.kts`](android/app/build.gradle.kts) được xử lý bởi
  `ANDROID_APPLICATION_ID` khi chạy bootstrap.
- `Add your own signing config for the release build` vẫn phải làm thủ công:
  tạo upload keystore, giữ secret ngoài Git, khai báo `key.properties`/biến CI,
  tạo `signingConfigs.release`, rồi đổi `buildTypes.release.signingConfig` khỏi
  debug key. Kiểm tra bằng:

  ```bash
  fvm flutter build appbundle --release
  ```

## Triển khai section từ Figma

Skill [figma-mcp](.agents/skills/figma-mcp/SKILL.md) đọc `FIGMA_API_KEY`
từ `.env.dev` cạnh `pubspec.yaml` của package mobile để fetch node qua Figma
REST API; nếu file/key thiếu hoặc rỗng thì đọc khai báo `FIGMA_API_KEY` trong
`~/.zshrc` (ví dụ `export FIGMA_API_KEY="..."`). Chỉ đọc giá trị literal, không
source/chạy lệnh trong `.zshrc`. Với checkout này là `./.env.dev`; khi nằm trong monorepo là
`mobile/.env.dev`. File này phải được Git ignore và không được bundle vào app.

Khi giao tính năng, cung cấp link Figma và mô tả các section/state cần triển khai.
Ví dụ: “Implement section thông tin sản phẩm và nút mua tại [link node Figma],
khớp design 100%; báo cáo node và component tương ứng cho từng section.”

Skill phải tạo `.ui-workspace/<feature>/reports/implementation_report.md` theo
[mẫu report](.agents/skills/figma-mcp/references/section-handoff.md), gồm:

- Section/state → link và ID node Figma → file/widget Flutter.
- Instance → main component/component set → variant và overrides.
- Quyết định tái sử dụng, mở rộng hoặc tạo component; component mới có link
  design trong Dart doc comment.
- Ảnh Figma, ảnh app, diff từng section, kết quả kiểm tra và sai lệch còn lại.

Tái sử dụng khi component code khớp instance trong design; nếu chưa có component
phù hợp thì tạo mới theo cấu trúc dự án. Mục tiêu là khớp toàn bộ section được
giao. Chỉ xác nhận pixel identity khi diff không còn pixel sai khác ở tolerance 0
trong điều kiện capture đã ghi; mức ≤1% pixel sai khác sau khi áp dụng tolerance
không đồng nghĩa khớp 100%.
Khi thay đổi Flutter, chạy `fvm flutter analyze` và `fvm flutter test`.

Khi ghép các section trong code, đặt comment ngay trước mỗi widget theo format
`//* <Section Name> Section: <short description>`. Tên section khớp với report;
mô tả ngắn gọn vai trò của section:

```dart
children: [
  //* Arrange Class Section: Configure the class schedule.
  const ArrangeClassSection(),
  10.verticalSpace,
  //* Session Section: Display the sessions in this class.
  const SessionSection(),
],
```

Khoảng cách lấy theo design; `10.verticalSpace` chỉ là ví dụ.

## Localization

Keep **The Priest** as the character's proper name in every language. Translate
the words around it, while preserving the spelling and capitalization of the name.

## Generate design tokens

Place exported Figma token JSON files in the matching theme folder:

```text
tool/figma_tokens/
├── input_light/
└── input_dark/
```

Then run:

```bash
python3 .agents/skills/figma-mcp/scripts/convert_figma_tokens.py
```

Light and dark color tokens must use the same paths. Shared tokens such as
spacing and radius must have the same values in both folders. Both folders must
contain JSON; otherwise generation stops without changing existing output.
Generated files under `lib/core/design_system/**/generated/` must not be edited
manually.

The design-system font families are **Font Normal = IBM Plex Mono** and **Font Serif = Lora**.
Use the shared typography styles so the app keeps following these tokens.

The command also generates
`tool/figma_tokens/generated/figma_token_manifest.json`, used by the Figma
workflow to map `boundVariables` to Dart APIs such as
`appColors.text.txBaseWhite`.

## Kiểm tra bộ skill

Trong Python environment đã cài dependencies từ
`.agents/skills/figma-mcp/scripts/requirements.txt`, chạy tại package root:

```bash
python3 scripts/check_skills.py
python3 -m unittest discover -s .agents/skills/figma-mcp/tests -v
```

Dùng Dart từ SDK đã pin cho test converter CLI. Xem
[quy trình validation](.agents/rules/skill-verification.md) để phân biệt kiểm tra
tooling với nghiệm thu Flutter/Figma thực tế.
