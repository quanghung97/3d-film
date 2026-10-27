# Astara — migration app identity và product IDs

Cập nhật: 2026-10-27. Người dùng xác nhận app chưa submit store. Tài liệu này thay thế toàn bộ checklist trước đó.

## 1. Source đã chuyển sang Astara

| Concern | Giá trị mới |
| --- | --- |
| Android applicationId/namespace | `com.geniport.astara` |
| Android activity | `com.geniport.astara.MainActivity` |
| iOS Runner Debug/Release/Profile | `com.geniport.astara` |
| iOS RunnerTests | `com.geniport.astara.RunnerTests` |
| Native display name, app title, copy EN/VI | Astara |
| Dart package/import | `astara`, `package:astara/` |
| Root widget | `AstaraApp` |
| Local Markdown package | `packages/astara_markdown`, `package:astara_markdown/` |
| Renderer public classes | `AstaraMarkdown*` |
| Apple/canonical monthly product | `com.geniport.astara.monthly` |
| Apple/canonical annual product | `com.geniport.astara.annual` |
| Google subscription product | `com.geniport.astara.pro.subscription` |
| Google monthly base plan | `astara-pro-monthly` |
| Google annual base plan | `astara-pro-annual` |

Đã cập nhật mobile product enums/serialization, backend allowlist/mapping, ORM constraints và payment fixtures. Generated Dart được tạo bằng gen-l10n/build_runner. Không tự sửa Firebase-generated IDs thành những registration chưa tồn tại.

## 2. Firebase — bắt buộc trước build/runtime verification

1. Chọn Firebase project thực tế cho Astara. Có thể giữ project đang dùng để giữ hạ tầng; nếu muốn tên/project ID Astara hoàn toàn, tạo Firebase project mới thật. Không sửa project ID trong source rồi coi như đã tạo project.
2. Firebase Console → Project settings → Add app → Android → package `com.geniport.astara`.
3. Thêm SHA-1/SHA-256 debug, release/upload key; sau khi bật Play App Signing, thêm fingerprint **app signing key** từ Play Console.
4. Download config mới → `mobile/android/app/google-services.json`.
5. Add app → iOS → bundle `com.geniport.astara`; điền numeric Store ID khi có.
6. Download config → `mobile/ios/Runner/GoogleService-Info.plist`, kiểm tra membership Runner trong Xcode.
7. Từ mobile, với Firebase/FlutterFire CLI đã cài và login:

   ```bash
   flutterfire configure \
     --project=<ACTUAL_FIREBASE_PROJECT_ID> \
     --platforms=android,ios \
     --android-package-name=com.geniport.astara \
     --ios-bundle-id=com.geniport.astara
   ```

8. Review `lib/firebase_options.dart`, native JSON/plist, `firebase.json` nếu được tạo: cùng project, app IDs đúng registration mới, iosBundleId đúng.
9. Firebase → Cloud Messaging → cấu hình APNs cho iOS app mới. Key cấp team có thể tái sử dụng nếu quyền hợp lệ; certificate gắn app khác không dùng cho topic mới.
10. Nếu dùng App Check/API key restrictions: đăng ký app và fingerprints/bundle mới; không bỏ enforcement/restrictions để né lỗi.
11. Kiểm tra Analytics, Crashlytics và FCM trên binary mới.

**Hiện tại:** config Firebase vẫn thuộc registration trước; chưa có config Astara thật. Android Google Services không thể match package mới với JSON cũ. Không coi app là release-ready.

## 3. Apple Developer và App Store Connect

1. Developer portal → Identifiers → tạo Explicit App ID `com.geniport.astara`.
2. Bật Push Notifications và Sign in with Apple; cấu hình thêm capabilities chỉ khi dùng thực tế.
3. Tạo development/distribution provisioning profile mới hoặc cho Xcode automatic signing tạo đúng App ID/team.
4. Mở `ios/Runner.xcworkspace` → Runner → Signing & Capabilities, kiểm tra cả Debug/Release/Profile.
5. App Store Connect → tạo/chọn record Astara đúng bundle; nếu record cũ chưa upload build và vẫn cho phép sửa bundle thì kiểm tra khả năng cập nhật trong console. Ghi numeric Apple ID riêng.
6. Tạo subscription group và hai products:
   - `com.geniport.astara.monthly`
   - `com.geniport.astara.annual`
7. Điền duration, giá, localization, review metadata; thiết lập sandbox tester/TestFlight.
8. Cấu hình App Store Server Notifications V2 sandbox/production đến webhook backend thực tế.
9. Kiểm tra quyền App Store Server API key với record mới; không tự xoay key nếu key hiện tại đủ quyền.
10. Kiểm tra entitlement thực tế của archive theo provisioning; không chỉ thay `aps-environment` trong source.

## 4. Google Play và billing

1. Tạo listing Astara cho package `com.geniport.astara`; package của listing khác không đổi được thành package mới.
2. Thiết lập Play App Signing/upload key và CI signing. Không bắt buộc tạo keystore mới chỉ vì đổi package.
3. Tạo subscription product `com.geniport.astara.pro.subscription`.
4. Tạo auto-renew base plans `astara-pro-monthly` và `astara-pro-annual`, duration/giá/availability tương ứng; cấu hình offers nếu dùng.
5. Cấp Android Publisher service account quyền với app mới; bật Android Publisher API trong Cloud project.
6. Cấu hình RTDN/PubSub cho listing mới và quyền publish của Google Play. Giữ xác thực OIDC push backend.
7. Thêm license testers/internal track, upload AAB và test purchase, cancel, pending, restore, change-plan, expiry/refund/webhook.
8. Không tạo Google products theo tên Apple nếu đang dùng mô hình một subscription + hai base plans ở source.

## 5. Google OAuth

1. Google Cloud → Credentials → tạo Android OAuth client theo package mới và SHA-1 của từng signing key cần dùng.
2. Tạo/kiểm tra iOS OAuth client cho bundle mới.
3. Sau download plist mới, lấy reversed client ID:

   ```bash
   plutil -extract REVERSED_CLIENT_ID raw -o - ios/Runner/GoogleService-Info.plist
   ```

4. Cập nhật Google scheme `com.googleusercontent.apps.…` trong `ios/Runner/Info.plist`; không xóa Facebook scheme.
5. `lib/core/config/app_config.dart` hiện hardcode Web OAuth client trong `googleServerClientId`. Nếu đổi Web client/project, cập nhật hằng này và backend `GOOGLE_CLIENT_ID` cùng lúc. Giá trị backend này là **Web client audience**, không phải bundle ID.
6. Không chạy `scripts/bootstrap/google_signin.sh` hiện tại để lấy plist tự động: có lệnh `plutil -extract` thiếu `-o -`, có thể ghi đè plist. Dùng bước thủ công ở trên; script chưa được sửa trong phạm vi này.
7. Kiểm tra Google login trên iOS, Android debug và Play internal release.

## 6. Apple/Facebook login

### Apple

1. Bật Sign in with Apple trên App ID mới; kiểm tra primary/grouping nếu có account test hiện tại.
2. Backend `APPLE_CLIENT_ID` khớp audience token: native iOS thường là `com.geniport.astara`; web dùng Services ID theo cấu hình thực tế.
3. Kiểm tra association/quyền của key; nếu có web flow, cập nhật Services ID, domain, return URL thật.
4. Test login, account linking và revoke/delete-account. App chưa submit không đồng nghĩa DB dev không có account test.

### Facebook

1. Meta app → Android platform: package `com.geniport.astara`, activity `com.geniport.astara.MainActivity`.
2. Thêm debug/release/Play signing key hashes.
3. iOS platform: bundle mới và numeric Store ID khi có.
4. Nếu dùng cùng Meta app, giữ numeric App ID, secret và `fb<APP_ID>` scheme; nếu tạo Meta app Astara mới, đồng bộ native resources/Info.plist và backend credentials.
5. Kiểm tra display name trên dashboard, permissions/testers/live mode và login.

## 7. Backend environment và DB

| Cấu hình | Giá trị/hành động |
| --- | --- |
| `APPLE_BUNDLE_ID` | `com.geniport.astara` |
| `APPLE_APP_STORE_APPLE_ID` | Numeric App Store Connect ID mới |
| `APPLE_CLIENT_ID` | Audience Apple thực tế, thường bundle mới với native iOS |
| `GOOGLE_PACKAGE_NAME` | `com.geniport.astara` |
| `GOOGLE_CLIENT_ID` | Web OAuth client tương ứng mobile |
| `FIREBASE_CREDENTIALS_BASE64` | Đổi nếu chuyển Firebase project/credential; không nhầm Play SA |
| `GOOGLE_SERVICE_ACCOUNT_JSON_BASE64` | Service account có quyền Play app Astara |
| `GOOGLE_RTDN_OIDC_AUDIENCE` | Audience endpoint push thực tế, không phải package ID |
| Apple API/sign-in team/key/private-key env | Kiểm tra quyền; chỉ đổi khi đổi key/team/app association |
| Meta app ID/secret | Chỉ đổi khi thay Meta app |
| `PAYMENT_ENVIRONMENT` | sandbox khi test, production khi phát hành đúng cấu hình |

1. Cập nhật secret manager/deployment từng môi trường; chưa sửa file env chứa bí mật trong lượt này.
2. Migration mới được scaffold bằng npm script: `backend/src/migrations/Migration20261027090552.ts`.
3. Up: drop hai product check constraints, đổi subscription product refs và plans JSON sang namespace mới, tạo lại constraints Astara. Down đảo ngược. Không viết lại migration lịch sử.
4. Backup DB dev, dùng DB disposable kiểm tra up/down và constraint/data integrity trước deployment. Từ backend:

   ```bash
   npm run db:migration:pending
   npm run db:migration:up
   # Chỉ chạy rollback trên DB disposable và xác nhận migration cuối là migration này:
   npm run db:migration:down
   npm run db:migration:up
   ```

5. **Chưa chạy migration vào DB**; chưa xác minh rollback hay data integrity bằng Postgres thật. Không có thao tác reset/xóa DB.
6. Product contract breaking so với binary cũ: triển khai backend/mobile/DB đồng bộ. Snapshot/receipt lịch sử không được coi là store receipt Astara chỉ bằng đổi chuỗi DB.

## 8. Local setup, domain và tools

1. Cập nhật local `mobile/.env.setup`: `APP_NAME=Astara`, `ANDROID_APPLICATION_ID=com.geniport.astara`, `IOS_BUNDLE_ID=com.geniport.astara`, Firebase project thật. Template đã đổi; file secret/local không tự sửa.
2. API/domain/privacy URL hiện dùng hạ tầng thực tế. Muốn domain Astara hoàn toàn phải provision DNS/TLS/backend/privacy page rồi mới đổi URLs; không tự thay sang endpoint chưa tồn tại.
3. Update CI/distribution dashboards, upload record, signing/provisioning secrets, Google/Firebase/Meta display names thủ công.
4. Repo checkout hiện vẫn nằm dưới thư mục workspace có tên lịch sử; chưa rename folder đang được IDE/session sử dụng. `lifelight.iml` đã chuyển tên Astara nếu tồn tại. Không rename đường dẫn workspace hay remote Git tự động.
5. Nếu dùng Universal/App Links: cập nhật `assetlinks.json` với package + SHA-256 mới và AASA với `TEAM_ID.com.geniport.astara`.
6. Brand artwork/logo/video là binary riêng: chưa tạo asset Astara mới; nếu asset có chữ cũ cần design asset mới, không thể sửa nội dung hình/video bằng đổi Dart package.

## 9. Build và smoke checklist

Sau hoàn tất Firebase/signing/env, chạy từ mobile, thay URL placeholder bằng endpoint thật có `/api/v1`:

```bash
fvm flutter pub get
fvm flutter gen-l10n
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter analyze
fvm flutter test
fvm flutter build apk --debug --dart-define=BASE_URL=<ACTUAL_API_URL>
fvm flutter build ios --debug --no-codesign --dart-define=BASE_URL=<ACTUAL_API_URL>
fvm flutter build appbundle --release --dart-define=BASE_URL=<ACTUAL_API_URL>
fvm flutter build ipa --release --dart-define=BASE_URL=<ACTUAL_API_URL>
```

Kiểm tra package/bundle trong artifact thực tế. Fresh install → EN/VI brand, Google/Apple/Facebook auth, account data, push ở foreground/background/terminated, analytics/crash reporting, purchase/restore/change-plan/webhook. Kiểm tra TestFlight/Play internal track trước production.

## 10. Verification thực tế

- PASS: native identifiers mọi Runner/RunnerTests config, Android namespace/activity path, plist lint.
- Branding regression RED trước implementation; GREEN EN/VI sau đổi.
- Focused branding/app composition/Markdown: **26 tests pass**.
- Mobile analysis sau rebrand và sau product regeneration: **No issues found**.
- Full mobile suite trước product update: **3114 pass, 50 fail**; không coi full suite pass. Sau product/architecture-import update: focused branding/architecture/IAP/payment **37 pass, 2 fail**, còn failure-boundary architecture checks. Chưa xác minh baseline độc lập để kết luận lỗi có sẵn.
- Backend build: **pass**. Payment tests: **264 pass, 1 fail**; Apple adapter test mong active nhưng nhận expired. Không thay logic thanh toán để né lỗi test ngoài phạm vi.
- Codegen thành công nhưng báo DI dependency-registration warnings; gen-l10n báo 14 untranslated VI messages. Chưa sửa các vấn đề này ngoài rebrand.
- DTD instance IDE gần nhất không có app kết nối để hot reload/restart; package/native identity đổi yêu cầu full rebuild.
- BLOCKED/CHƯA CHẠY: Firebase registration mới, signed native builds, DB migration up/down, login/push/payment runtime.
- Visual evidence workspace: `.ui-workspace/astara-rebrand/`. **Chưa capture/inspect screenshot Astara mới**, chưa xác minh visual; không dùng binary cũ làm bằng chứng.

## 11. Concern → skill → quyết định

- Native identity → `flutter-config-app-flavor` → Gradle, activity, Xcode configurations/template; không thêm flavor.
- Source imports/naming → `flutter-apply-code-conventions` → package astara và renderer nội bộ, không chỉnh generated output thủ công.
- Visible copy → `mobile:flutter-setup-localization` → ARB EN/VI + gen-l10n; giữ locale/state wiring.
- Products → `api-contract-management` → đồng bộ mobile/backend allowlist/mapping/fixtures.
- DB → `database-schema-management`, backend module conventions → migration mới reversible, không rewrite applied history; DB execution chưa verified.
- Backend đã đọc local AGENTS và module/common/testing convention skills; giữ nguyên folder layout của payment module.
