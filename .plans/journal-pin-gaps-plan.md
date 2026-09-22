---
status: complete
feature: Journal PIN — vá 10 khoảng trống docs↔code (mục 2–11)
date: 2026-09-22
worktree: mobile/.claude/worktrees/journal-pin-gaps (branch `worktree-journal-pin-gaps`, base `develop` @ 8ab65bb)
related:
  - docs/srs/03-user-stories/04-journal-pin.md
  - docs/srs/04-features/F04-journal.md
  - docs/srs/07-screen/screens/S-07-01-settings.md
  - docs/design/flow-g-journal-figma-audit.md
  - docs/specs/planning/journal-flow-g/journal-2026-09-21-plan.md
---

# Journal PIN — Plan vá khoảng trống (mục 2–11)

**Mục 1 (D-3: "mỗi session" vs sliding idle 15 phút) được loại khỏi plan này theo yêu cầu.**
Hệ quả: mọi mục dưới đây **giữ nguyên** semantics `journalPinUnlockedUntil` hiện tại. Mục 3
và mục 4 có chạm vào vùng đó nhưng **không đổi** hằng số/ngữ nghĩa — chỉ xử lý lỗi và đường dẫn.

## Quyết định đã chốt với user

| # | Quyết định |
|---|---|
| D-A | **Mục 2**: re-auth chứng minh bằng `users.journal_reauth_at` stamp ở `AuthService.social()`, cửa sổ 5 phút, **one-shot** (dùng xong xoá). Không đổi contract của `POST /journal/pin/reset`. |
| D-E | **Mục 8**: chọn **hướng B** — công nhận lazy-set, sửa docs (user chốt 2026-09-22). Mục 8 thành task docs-only. |
| D-F | **Mục 5.10**: thêm `journal_ai_optin` vào `/auth/me` response (user chốt 2026-09-22), 1 field additive. |
| D-B | **Mục 4**: làm đủ UC-JOUR-W-03 — `PATCH /journal/pin` (`currentPin`/`newPin`/`confirmNewPin`) + sheet đổi PIN ở Profile. Docs ghi `PUT`, repo dùng `PATCH` → sửa docs theo code. |
| D-C | **Mục 5**: `PATCH /journal/ai-optin` đổi từ toggle mù → nhận body `{enabled: boolean}` (idempotent). Giữ path, sửa docs S-07-01 cho khớp. |
| D-D | **Mục 9**: dựng `lib/core/analytics/` (interface + Firebase impl + fake) và bắn đủ 7 event journal. |

## Ràng buộc chung

- **Docs là git submodule** (`docs` @ `3686f8e`, remote không còn ref đó → `git submodule update` fail
  trong worktree này). Mọi task sửa docs vì thế phải chạy ở **checkout chính**
  `/Volumes/SSD/Projects/lifelight/docs`, commit riêng trong submodule đó. Plan sẽ nêu rõ mỗi lần.
- Backend: đọc `backend/AGENTS.md` + load skill theo bảng mapping **trước** khi sửa file tương ứng
  (`backend-module-conventions`, `backend-input-validation`, `backend-error-handling`,
  `backend-testing-conventions`, `database-schema-management`, `backend-database-access`).
- Mobile: đọc `mobile/AGENTS.md` + `.agents/rules/testing.md` (**test-first bắt buộc, RED trước**),
  `.agents/rules/ui-verification.md` cho mọi task có UI, `.agents/rules/repository-context.md`.
  Mọi widget lookup dùng `find.byKey`; key mới đi vào `nav_journal_key.dart` / key util của feature sở hữu.
- Không sửa file generated (`*.g.dart`, `*.freezed.dart`); chạy `build_runner` thay vì gõ tay.
- Thứ tự thực thi: **2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 → 11**. Mục 2 và 4 đều đụng
  `journal.service.ts` + `wire-golden.json`; làm 2 trước để 4 rebase lên contract đã ổn định.

---

## Mục 2 — `resetPin` bắt buộc chứng minh re-auth  🔴 P0 · `[BE]`  ✅ **XONG** (2026-09-22)

**Đã verify:** `npm test` 1228 pass / 0 fail · `npm run test:e2e -- journal` 15/15 ·
`npx tsc --noEmit` sạch · migration up→down→up trên DB thật · `flutter analyze` sạch ·
`flutter test test/presentation/nav_journal/bloc/ journal_pin/` 22/22.
Migration: `Migration20260922022545_AddUserJournalReauthAt`.

**Vấn đề:** `journal.service.ts:75` `resetPin()` chỉ cần access token hợp lệ → ai cầm token là đặt
được PIN mới mà không cần biết PIN cũ. Lớp PIN chỉ còn hiệu lực trên client.

**Skills phải load:** `backend-module-conventions`, `database-schema-management`,
`backend-error-handling`, `backend-testing-conventions`.

### Tasks

| # | Việc | File |
|---|---|---|
| 2.1 | **Test-first (RED)**: spec cho `resetPin()` — (a) không có `journalReauthAt` → ném AUTH-003 `reauth_required`; (b) stamp quá 5 phút → ném; (c) stamp trong 5 phút → thành công **và** `journalReauthAt` bị xoá sau đó; (d) gọi lần 2 ngay lập tức → ném (one-shot). Thêm spec `AuthService.social()` stamp `journalReauthAt`; và spec `refresh()` **không** stamp. | `backend/test/modules/journal/services/journal.service.spec.ts`, `backend/test/modules/auth/…auth.service.spec.ts` |
| 2.2 | Thêm cột entity | `backend/src/modules/users/entities/user.entity.ts` — `journalReauthAt?: Date;` + property `{ type: 'Date', fieldName: 'journal_reauth_at', nullable: true }`. Doc comment nêu rõ: one-shot proof-of-reauth, chỉ `social()` set, chỉ `resetPin()` consume. |
| 2.3 | Migration | `backend/src/migrations/Migration<ts>_AddUserJournalReauthAt.ts` — `alter table "users" add "journal_reauth_at" timestamptz null;`, `down()` drop. Nullable, không backfill. |
| 2.4 | Hằng số | `backend/src/modules/journal/constants/journal.constants.ts` — `JOURNAL_REAUTH_WINDOW_MS = 5 * 60 * 1000` + comment lý do chọn 5 phút. |
| 2.5 | Stamp ở `social()` | `backend/src/modules/auth/services/auth.service.ts:~241` — ngay cạnh chỗ clear `journalPinLockedUntil` (cùng một nhánh đã chứng minh IdP token tươi): `owner.journalReauthAt = now; shouldFlush = true;`. **Không** đụng `refresh():474` — comment SEC ở đó vẫn đúng và phải giữ nguyên. |
| 2.6 | Gate ở `resetPin()` | `backend/src/modules/journal/services/journal.service.ts:75` — đặt gate **sau** `requireUser()` và **sau** `isLocked()` check (giữ thứ tự lock-trước hiện có), **trước** `pin !== confirmPin`. Ném `AppException('AUTH-003', 403, { reason: 'reauth_required' })`. Khi pass: `user.journalReauthAt = undefined` trong **cùng** `flush()` với việc ghi hash mới. |
| 2.7 | Wire-golden | `backend/test/modules/journal/journal.e2e-spec.ts` + `contracts/journal/wire-golden.json` — thêm key `reauthRequiredError`, capture body 403 thật. |
| 2.8 | Mobile đọc mã mới | `mobile/lib/…/journal_gate_bloc.dart` `_submitPin()` — nhánh `isReset` gặp `AUTH-003 reason=reauth_required` phải quay về `JournalGateReauth(error: 'reauth_expired')`, **không** rơi vào `JournalGateNeedSetPin` (sẽ loop vô hạn vì user không bao giờ reset được). Test bloc kèm theo. ARB: `journalReauthExpiredError` (en+vi). |

### Rủi ro cần chặn

- **Rủi ro A — khoá chính user hợp lệ.** Luồng mobile hiện tại là `social()` → `loginWithSocial()` →
  so sánh id → `resetPin()`. Nếu bước so-sánh-id hoặc `save(session)` chậm, 5 phút vẫn thừa. Nhưng
  nếu user **bỏ giữa chừng** rồi quay lại sau 6 phút thì phải re-auth lại — đó là hành vi đúng, và
  2.8 là thứ làm nó không thành deadlock.
- **Rủi ro B — one-shot làm hỏng retry.** Nếu `resetPin()` fail vì `pin_mismatch` **sau** khi đã
  consume stamp thì user mất quyền retry. → **Bắt buộc:** chỉ xoá `journalReauthAt` trên đường
  **thành công**, đặt sau mọi validation. Có test riêng cho case này (2.1e: mismatch → stamp còn nguyên).
- Không đổi `AUTH-003` message i18n (đang là "Onboarding has already been completed") — mã này vốn
  đã đa nghĩa theo `backend-business-error-codes.md:50`. Ghi nhận ở mục 11; không mở rộng phạm vi.

**Verify:** `cd backend && npm test -- journal`, `npm test -- auth`, `npm run test:e2e -- journal --runInBand`,
`npx tsc --noEmit`, migration up→down→up trên DB sạch, `npm run db:schema:dump` rỗng.
`cd mobile && flutter test test/presentation/nav_journal/bloc/`.

---

## Mục 3 — List/Calendar xử lý idle re-lock  🟠 P1 · `[MOBILE]`  ✅ **XONG** (2026-09-22)

**Đã verify:** `flutter analyze` sạch · `flutter test test/presentation/nav_journal/journal_list/`
26 pass / 3 fail (baseline 12/7 — 3 fail còn lại là lỗi card D-2 có sẵn, không liên quan) ·
`nav_journal/` 70 pass / 10 fail (baseline 56/14 — không thêm fail mới nào) ·
compose suite 14/4 **y hệt trước và sau** → việc trích `_requiresUnlock` không đổi hành vi.

**Xác nhận concern của plan:** `_requiresUnlock` của compose **đúng là có 2 nhánh**
(`AUTH-013` **và** `VAL-001 journal_pin_required`). Đã trích nguyên vẹn sang
`lib/domain/journal/journal_unlock_failure.dart` (extension `requiresJournalUnlock`),
không thu hẹp điều kiện. Có test riêng cho nhánh `VAL-001`.

**Phát hiện thêm (đã sửa, 1 dòng):** `_ChronicleBody` dùng biến `l10n` **toàn cục**
(`core/i18n/l10n.dart` → `rootNavigatorKey.currentCtx!`), null trong mọi widget test →
đây là nguyên nhân 7 test journal_list fail sẵn. Đổi sang `AppLocalizations.of(context)!`
như chính màn cha đang làm; 4 test có sẵn xanh trở lại nhờ đó.

---

## Mục 3b — Dọn 14 test journal fail sẵn (regression của `4977e1f`)  ✅ **XONG** (2026-09-22)

User yêu cầu sửa hết. Toàn bộ 14 fail trong `nav_journal` đều là regression từ commit
`4977e1f "feat: update journal CRUD"` (code đổi, test không đổi theo). Bốn nhóm:

| Nhóm | Nguyên nhân | Cách sửa |
|---|---|---|
| A (5 test) | `l10n` **toàn cục** gọi trong widget (`journal_compose_screen.dart:155,159`, `journal_detail_header.dart:89`) → `rootNavigatorKey.currentCtx!` null trong test | Đổi sang `AppLocalizations.of(context)!`; `OverlayEntry` builder có context riêng nên dùng được |
| B (1 test) | Guard "body rỗng" bị chuyển từ bloc lên màn hình → bloc mất invariant | Trả guard về `_onSaveRequested`: bloc sở hữu invariant, mọi caller đều bị chặn |
| C (3 test) | `4977e1f` **gộp** `JournalEntryCalendarCard` vào `JournalEntryListCard`; D-2 (không title) và Q-15 (có title + fallback) mâu thuẫn trên **cùng một** widget | **User chốt**: title ở mọi nơi + fallback dòng đầu `body`. Thêm getter `_heading`; cập nhật test D-2 đã cũ, ghi rõ D-2 bị supersede |
| D (5 test) | Thiếu `JournalListBloc` trong harness (màn detail/compose giờ gọi `refreshed()` sau save/delete); menu overflow chen giữa nút "more" và modal xoá; `pumpAndSettle` treo vì spinner vô hạn | Cấp đủ bloc trong harness; thêm key `detailDeleteMenuItem`; dùng bounded pump như spec kế bên |

**Kết quả:** `nav_journal` **80/80 pass** (baseline 56 pass / 14 fail).
Toàn bộ mobile: **1072 pass / 17 fail** (baseline 1046/31) — `comm` xác nhận 17 fail còn lại là
**tập con** của 31 fail gốc, **không phát sinh fail mới nào**.

---

## Mục 3c — Dọn nốt 17 fail ngoài journal + merge `develop`  ✅ **XONG** (2026-09-22)

**Merge `c09955a "fix: update pin flow"` từ develop.** 3 conflict:
- `app_scaffold` — lấy bản develop (bỏ AppBarWrapper trùng **và** khôi phục `showGlowSpot`;
  tôi đã sửa trùng lặp giống vậy nhưng làm mất glow spot).
- `journal_gate_bloc` — giữ **cả hai**: develop đổi `error` từ `String` → `ApiException`;
  nhánh reauth của Mục 2 nay truyền thẳng exception AUTH-003 thay vì sentinel `'reauth_expired'`.
- `journal_pin_forgot_view` — theo khuôn `displayError(l10n)` của develop, nhưng case reauth
  match theo `code` + `meta.reason` (nếu để `displayError` lo thì rơi vào copy AUTH-003 chung
  chung, đọc như lỗi onboarding/entitlement).

**Nguyên nhân 17 fail** (tất cả đều là regression `4977e1f`, không phải lỗi sản phẩm):

| Nhóm | Nguyên nhân | Cách sửa |
|---|---|---|
| `app_typography` (1) | `text4` dùng `height: 1.1.h` — `height` là **tỉ lệ không đơn vị**, không phải kích thước, nên `.h` scale theo chiều cao màn hình → 1.1 thành **0.78**. Là style **duy nhất** trong 24 style dùng `.h` | Trả về `height: 1` như mọi base style; line-height thiết kế nằm ở `text4Intrinsic` |
| `app_calendar_month` (4) | Nhãn thứ chuyển từ hardcode sang ARB → widget cần `AppLocalizations`, harness không cấp delegate | Thêm `localizationsDelegates`/`supportedLocales` |
| `app_calendar_day_cell` (1) | Key gắn lên `SizedBox` **luôn tồn tại** (chỗ giữ layout), nên "không có marker" không thể test được | Chuyển key lên chính ảnh ngôi sao |
| `app_scaffold` (2) | `AppBarWrapper` **render 2 lần** — bug UI thật, mọi màn dùng AppScaffold đều bị | Đã sửa qua merge develop |
| `home_screen` (3) | Shell đọc `JournalListBloc` từ **widget tree** (không phải DI); `PreferencesSection` đọc `UserProfileBloc` từ DI | Cấp đủ cả hai; `fetchMe` trả giá trị thay vì throw (UnimplementedError lọt qua `on ApiException`) |
| `conversation_*` (3) + `rectification_*` (3) | Kỳ vọng wire cũ: request nay có `mode`/`readingVoice`/`readingLength`. `mode` là **bắt buộc** ở `CreateConversationDto` | Cập nhật kỳ vọng theo contract BE |

**Kết quả cuối:** toàn bộ mobile **1090 pass / 0 fail** (baseline nhánh 1046/31) ·
`flutter analyze` sạch · backend 1228 pass / 0 fail · `tsc` sạch.

**Vấn đề:** `JournalListBloc` có 4 khối `on ApiException catch` (`:97, :156, :187, :215`) chỉ
`emit(failure)`. `journal_list_screen.dart` `_ChronicleBody` gặp `isFailure` → `SizedBox.shrink()`
→ **màn trắng câm**. Đang xem list, idle 15 phút, refresh → mất sạch UI, không lối thoát.

**Skills phải load:** `flutter-write-bloc-state`, `flutter-configure-routing`,
`flutter-add-widget-test`, `.agents/rules/testing.md`.

### Tasks

| # | Việc | File |
|---|---|---|
| 3.1 | **Test-first (RED)**: bloc test — `getEntries`/`getCalendarMonth`/day-entries ném `AUTH-013` → state có `unlockRequired: true`; ném lỗi khác → `failure` + `error` như cũ. Widget test — `unlockRequired` → push `Routes.journalPin`; `failure` (lỗi thường) → hiện khối lỗi + nút thử lại, **không** phải màn trắng. | `test/presentation/nav_journal/journal_list/` |
| 3.2 | State thêm `unlockRequired` | `journal_list_state.dart` — mirror đúng `JournalComposeState.unlockRequired` (bool, default false) + `copyWith`. |
| 3.3 | Bloc: tách nhận diện re-lock | `journal_list_bloc.dart` — helper `_requiresUnlock(ApiException)` **dùng chung** với compose. Compose đang có bản riêng ở `journal_compose_bloc.dart:148` → **trích ra** `lib/domain/journal/journal_unlock_failure.dart` (hoặc extension trên `ApiException`) và cho cả hai bloc dùng, tránh hai định nghĩa trôi dạt. Cả 4 catch block set `unlockRequired: true` thay vì `failure`. |
| 3.4 | Event `unlockAcknowledged` | `journal_list_event.dart` + handler — clear cờ và **re-dispatch** load của đúng phần đã fail (list / calendar / day). Không reload mù cả ba. |
| 3.5 | Screen: listener push PIN | `journal_list_screen.dart` — `BlocListener` với `listenWhen: !prev.unlockRequired && cur.unlockRequired`, theo đúng pattern `journal_compose_screen.dart:191`. Sau `await context.push(Routes.journalPin)` → `add(unlockAcknowledged())`. |
| 3.6 | Xoá màn trắng | `_ChronicleBody` — nhánh cuối `return const SizedBox.shrink()` thay bằng widget lỗi có key `NavJournalKey.listError` + `listRetryButton`. Áp dụng tương tự cho `JournalCalendarView` (calendarError, dayEntriesError hiện cũng không render gì). |
| 3.7 | Keys mới | `nav_journal_key.dart` — `listError`, `listRetryButton`, `calendarError`, `calendarRetryButton`. |
| 3.8 | ARB | `journalLoadFailedMessage`, `journalRetryCta` (en+vi). |

**Concern cần user biết:** đây là task duy nhất trong plan sửa **bug đang ship**. `_requiresUnlock`
hiện tại của compose (`:148`) chỉ check `journalUnlockRequired`; cần đọc đủ thân hàm khi trích ra
để không thu hẹp điều kiện (nó có thể còn nhánh `VAL-001 journal_pin_required`).

**Verify:** `flutter test test/presentation/nav_journal/journal_list/`,
`flutter test test/presentation/nav_journal/`, `flutter analyze`.

---

## Mục 4 — Đổi mã PIN (UC-JOUR-W-03)  🟠 P1 · `[BE]` + `[MOBILE]`  ✅ **XONG** (2026-09-22)

**Đã verify:** backend `npm test` 1237 pass / 0 fail · `npm run test:e2e -- journal` 16/16 ·
`npx tsc --noEmit` sạch · `db:schema:dump` không có drift bảng `users` (mục này **không** thêm cột —
dùng lại counter sẵn có) · mobile `flutter analyze` sạch · `flutter test` **1104 pass / 0 fail**.

**Quyết định của user (2026-09-22):**
- **4.11** → mở rộng `_onForgotPinRequested` chấp nhận thêm `JournalGateUnlocked`. Vẫn **từ chối**
  khi đang ở `needSetPin`/`confirmPin` (luồng forgot **kết thúc** ở set-PIN, chấp nhận ở đó sẽ
  loop). Backend vẫn đòi re-auth tươi (Mục 2) nên nới chỗ này không làm yếu bảo mật.
- **Lockout** → **dùng chung một counter** với `unlock()`. Đã trích nhánh đếm-sai thành
  `registerWrongPin(user, reason)`; nếu tách riêng attacker có 6 lượt thay vì 3. Có test riêng:
  2 lần sai `unlock` + 1 lần sai `changePin` = khoá.

**Thứ tự kiểm tra trong `changePin()`** (quan trọng, có test cho từng bước):
`requireUser` → chưa có hash → VAL-001 → `isLocked` → AUTH-004 (**không** so hash — tránh rò rỉ
1 bit/request khi đang khoá) → so `currentPin` → sai thì `registerWrongPin` → `newPin===confirmNewPin`
(sau bước trên, để lỗi gõ nhầm ô xác nhận không dùng được để dò PIN cũ, và **không** tốn lượt) →
ghi hash mới, reset counter, **không đụng** `journalPinUnlockedUntil` (S-07-01 §4a).

**Sheet đổi PIN:** 3 bước **tuần tự trên một sheet** (bàn phím số chỉ nhập được 1 trường tại một
thời điểm → 3 ô cùng lúc sẽ có 2 ô chết). Sai xác nhận → chỉ nhập lại cặp new/confirm; sai PIN hiện
tại → về bước 1 và xoá sạch. Khoá → đóng sheet, đẩy sang `Routes.journalPin` (countdown sống ở đó,
không dựng countdown thứ hai).

**Vấn đề:** `profile_screen.dart:180` `_onJournalPinPressed` là `// TODO` rỗng — row "Journal
Security PIN / Change PIN" đang hiển thị nhưng **bấm không làm gì**. Backend không có endpoint nào
nhận PIN cũ (`setPin()` ném `journal_pin_already_set`).

**Skills:** BE — `backend-module-conventions`, `backend-input-validation`, `backend-error-handling`,
`backend-rate-limiting` (xem 4.4), `backend-testing-conventions`. MOBILE — `flutter-compose-ui-widgets`,
`flutter-write-bloc-state`, `flutter-freezed-json-retrofit`, `flutter-build-data-layer`,
`flutter-setup-localization`, `flutter-add-widget-test`, `.agents/rules/ui-verification.md`.

### Backend

| # | Việc | File |
|---|---|---|
| 4.1 | **Test-first (RED)**: PIN cũ đúng → hash đổi, `journalPinUnlockedUntil` **giữ nguyên** (S-07-01 §4a: "session vẫn unlocked"); PIN cũ sai → VAL-001 `wrong_current_pin` **và** `journalPinWrongAttempts` tăng; sai lần thứ 3 → AUTH-004 + set `journalPinLockedUntil`; đang locked → AUTH-004 ngay, không so hash; `newPin !== confirmNewPin` → VAL-001 `pin_mismatch`; chưa có hash → VAL-001 `journal_pin_required`. | `backend/test/modules/journal/services/journal.service.spec.ts` + `controllers/` |
| 4.2 | DTO | `backend/src/modules/journal/dto/change-pin.dto.ts` — `currentPin`/`newPin`/`confirmNewPin`, cả ba `@Matches(JOURNAL_PIN_REGEX)`. Export ở `dto/index.ts`. |
| 4.3 | Service `changePin()` | `journal.service.ts` — thứ tự bắt buộc: `requireUser` → `!journalPinHash` → VAL-001 → `isLocked()` → AUTH-004 → so `currentPin` (sai: **tái dùng đúng nhánh đếm của `unlock()`**) → `newPin===confirmNewPin` → ghi hash mới, reset `journalPinWrongAttempts=0`, **không đụng** `journalPinUnlockedUntil`. |
| 4.4 | **Chống brute-force**: `changePin` là đường thứ hai đoán PIN. Bắt buộc dùng chung counter `journalPinWrongAttempts` + cùng `JOURNAL_PIN_LOCK_DURATION_MS` với `unlock()` — nếu tách counter riêng thì attacker có 6 lượt thay vì 3. Trích nhánh đếm-sai của `unlock()` thành private helper `registerWrongPin(user)` để hai chỗ không lệch. | `journal.service.ts` |
| 4.5 | Route | `journal.controller.ts` — `@Patch('pin')` (docs ghi `PUT`, repo không dùng PUT ở đâu → theo repo, sửa docs ở mục 11). Swagger 200/400/401/423. |
| 4.6 | Wire-golden | thêm `changePinRequest`, `wrongCurrentPinError`. |

### Mobile

| # | Việc | File |
|---|---|---|
| 4.7 | **Test-first (RED)**: bloc test `JournalChangePinBloc` (3 bước nhập, mismatch, wrong-current, locked→điều hướng); widget test sheet (3 ô, nút Lưu disabled tới khi đủ, link "Quên mã PIN?"); repository test parse từ wire-golden. | `test/presentation/nav_profile/…`, `test/data/journal/` |
| 4.8 | Data layer | `journal_api.dart` `@PATCH('/journal/pin')`; request model `change_pin_request.dart` (freezed+json, doc comment từng field theo `rules.md`); `IJournalRepository.changePin(...)` + impl. `build_runner`. |
| 4.9 | Sheet UI | `lib/presentation/nav_profile/journal_change_pin/` — theo `feature-folder-structure-rule`. Dùng `AppBottomSheet.show` (pattern `_onLanguagePressed`), `AppPinIndicator` + `AppPinKeyboard` có sẵn (không dựng PIN widget mới). 3 bước tuần tự trên **một** sheet, không 3 ô cùng lúc — bàn phím số chỉ nhập được một trường. |
| 4.10 | Nối row | `profile_screen.dart:180` — thay TODO bằng mở sheet. |
| 4.11 | "Quên mã PIN?" | Link trong sheet → đóng sheet → `context.push(Routes.journalPin)` với gate đang ở trạng thái cần forgot. **Concern:** `JournalGateBloc._onForgotPinRequested` chỉ chấp nhận khi state là `needUnlock`/`locked`; vào từ Profile lúc session đang unlocked thì state là `unlocked` → bấm không ăn. Cần thêm nhánh cho phép, hoặc entry-point riêng. Quyết định lúc implement, ghi rõ trong report. |
| 4.12 | Keys + ARB | Key util của `nav_profile`; ~8 key ARB en+vi. |

**Verify BE:** `npm test -- journal`, `npm run test:e2e -- journal --runInBand`, `npx tsc --noEmit`.
**Verify MOBILE:** `flutter test test/presentation/nav_profile/`, `test/data/journal/`, `flutter analyze`.

---

## Mục 5 — AI opt-in: endpoint idempotent + UI + consent  🟠 P1 · `[BE]` + `[MOBILE]`  ✅ **XONG** (2026-09-22)

**Đã verify:** backend 1240 pass / 0 fail · e2e journal 16/16 · `tsc` sạch ·
mobile `flutter analyze` sạch · `flutter test` **1107 pass / 0 fail**.

**Quyết định của user (2026-09-22):**
- **Dialog N-LEGAL-02** → dùng lại `AppDialogWrapper.showOrnamentalDialog` (như journal success
  modal), copy lấy **nguyên văn** từ `srs/10-notifications.md`. ⚠️ **DESIGN-PENDING**: Flow G
  **chưa có** frame Figma cho dialog này (audit D-9). Đã ghi TODO trong
  `journal_ai_optin_consent_content.dart` — khi có design, chỉ spacing/artwork đổi, luồng giữ nguyên.
- **Giữ `assertUnlocked()`** cho `/journal/ai-optin`. Consent **về nội dung journal** nên phải bị
  gate sau quyền truy cập journal — đúng lý do endpoint nằm ở module journal chứ không phải users.
  Profile bắt `AUTH-013` → đẩy sang `Routes.journalPin`, cùng pattern với list/compose.
- **5.10** → thêm `journal_ai_optin` vào `/user/me` (D-F). Test guard projection đã cập nhật: chỉ
  `journalPinHash` mới là bí mật, cờ consent thì không.

**Đổi từ toggle mù → idempotent:** `toggleAiOptin()` → `setAiOptin(userId, {enabled})`. Toggle mù
lệch trạng thái ngay khi hai thiết bị (hoặc một request retry) thao tác trên view cũ — và consent
đúng là cờ **không bao giờ** được phép rơi vào giá trị ngược với điều user chọn. Có test idempotent
(bật 2 lần vẫn bật) và test thiếu `enabled` → 400.

**UI:** `SettingsTile` thêm biến thể `switchValue`/`onSwitchChanged`/`switchKey` (additive — 10
consumer hiện có không đổi). Switch **không tự lật**: nó render từ user đã lưu, nên chỉ nhúc nhích
sau khi backend chấp nhận → huỷ dialog hoặc API lỗi đều không cần animation rollback.

**Vấn đề:** REQ-JOUR-003 là **Must**. BE có `PATCH /journal/ai-optin` và
`conversation-generation.service.ts:438` đã đọc cờ, nhưng `toggleAiOptin()` **không xuất hiện ở
màn nào** trên mobile (chỉ trong test mock). Dialog consent N-LEGAL-02 chưa có.

**Skills:** BE — `backend-input-validation`, `backend-module-conventions`, `backend-testing-conventions`.
MOBILE — `flutter-compose-ui-widgets`, `flutter-write-bloc-state`, `flutter-setup-localization`,
`flutter-add-widget-test`, `.agents/rules/ui-verification.md`.

### Backend (breaking có chủ ý, chưa consumer nào gọi)

| # | Việc | File |
|---|---|---|
| 5.1 | **Test-first (RED)**: `{enabled:true}` hai lần liên tiếp → vẫn `true` (idempotent); `{enabled:false}` → `false`; thiếu `enabled` → 400. | `test/modules/journal/` |
| 5.2 | DTO `SetAiOptinDto` `{ @IsBoolean() enabled: boolean }` | `dto/set-ai-optin.dto.ts` + barrel |
| 5.3 | `setAiOptin(userId, dto)` thay `toggleAiOptin(userId)` | `journal.service.ts:316` — giữ `assertUnlocked()` (consent về journal chỉ sửa được khi journal mở; đây là lý do **không** chuyển sang `users` module). |
| 5.4 | Controller nhận `@Body()` | `journal.controller.ts:165` |

### Mobile

| # | Việc | File |
|---|---|---|
| 5.5 | **Test-first (RED)**: bật lần đầu → hiện dialog N-LEGAL-02, chỉ gọi API khi user đồng ý; huỷ dialog → toggle bật lại về off, **không** gọi API; tắt → gọi thẳng, không dialog; API fail → toggle rollback. | `test/presentation/nav_profile/` |
| 5.6 | `IJournalRepository.toggleAiOptin()` → `setAiOptin(bool enabled)`; api + models | `lib/data/journal/`, `lib/domain/journal/` |
| 5.7 | `SettingsTile` **chưa hỗ trợ trailing switch** (chỉ có `showChevron`/`showPro`). Thêm biến thể `trailing`/`switchValue` — đây là widget dùng chung, phải kiểm mọi consumer hiện có trước khi đổi signature. | `lib/common/widgets/setting_card/setting_tile.dart` |
| 5.8 | Row trong section "Nhật ký & quyền riêng tư" | `lib/presentation/nav_profile/widgets/preferences_section.dart` |
| 5.9 | Dialog N-LEGAL-02 — dùng `AppDialogWrapper.showOrnamentalDialog` như journal success modal | `nav_profile/widgets/` |
| 5.10 | Nguồn giá trị hiện tại của cờ | **Concern:** `/auth/me` **không** trả `journal_ai_optin` (đã kiểm: không có trong DTO user nào). Toggle sẽ không biết trạng thái ban đầu. Hai lựa chọn: (a) thêm field vào user response BE (đúng hơn, thêm việc), (b) coi mặc định `false` và chỉ phản ánh sau lần đặt đầu (sai sau khi cài lại app). **Đề xuất (a)** — 1 field additive, không breaking. Cần user xác nhận nếu muốn tránh đụng `/auth/me`. |

**Verify:** `npm test -- journal`; `flutter test test/presentation/nav_profile/ test/data/journal/`, `flutter analyze`.

---

## Mục 6 — `attemptsLeft` khi nhập sai PIN  🟡 P2 · `[BE]` + `[MOBILE]`  ✅ **XONG** (2026-09-22)

**Đã verify:** backend 1242 pass / 0 fail · e2e journal 16/16 · `tsc` sạch ·
mobile `flutter analyze` sạch · `flutter test` **1112 pass / 0 fail**.

**Đặt ở `registerWrongPin()`** (helper dùng chung từ Mục 4) → `unlock()` **và** `changePin()`
cùng có countdown mà không phải sửa hai chỗ. Nếu để riêng thì số hiển thị ở Profile có thể
mâu thuẫn với số ở gate — cùng một budget mà hai con số khác nhau.

**Không gửi `attemptsLeft: 0`:** lần sai thứ 3 **là** lockout, ném AUTH-004 kèm `lockedUntil`.
`attemptsLeft: 0` sẽ tự mâu thuẫn — không còn lượt nào để "còn lại". Mobile getter trả `null`
nghĩa là "không có countdown để hiện", **không** phải "hết lượt"; có doc comment nói rõ.

**Bug `copyWith` nuốt `meta` (plan §3.0.2) đã được sửa từ trước** — vẫn thêm test regression
(`attemptsLeft survives copyWith`) vì đó là lỗi câm: getter rỗng trông như "backend không gửi".

**Dùng lại kênh `error.meta`** có sẵn (dựng cho `lockedUntil` ở PR3), không thêm kênh mới.
Golden `wrongPinError` (mới) + `wrongCurrentPinError` (cập nhật) đều chụp từ response thật.

**Vấn đề:** `unlock()` trả VAL-001 `{reason:'wrong_pin'}` không kèm số lượt còn lại. User bị khoá
3h mà không có cảnh báo nào trước đó. R-01 nói rõ "giảm lượt thử".

| # | Việc | File |
|---|---|---|
| 6.1 | **Test-first (RED)**: sai lần 1 → `meta.attemptsLeft === 2`; lần 2 → `1`; lần 3 → AUTH-004 (không còn `attemptsLeft`). | `test/modules/journal/` |
| 6.2 | BE: thêm `attemptsLeft: MAX - attempts` vào args của VAL-001 `wrong_pin` ở `journal.service.ts:131`. Cơ chế `error.meta` đã tồn tại (dựng ở PR3 cho `lockedUntil`) — **tái dùng**, không thêm kênh mới. Áp dụng cho cả `changePin()` của mục 4 nếu mục 4 đã xong. | `journal.service.ts` |
| 6.3 | Wire-golden `wrongPinError` với `meta.attemptsLeft`. | `contracts/journal/wire-golden.json` |
| 6.4 | Mobile: `ApiException.attemptsLeft` getter cạnh `lockedUntil` (`api_exception.dart:223`). **Lưu ý bug đã biết:** `copyWith` từng nuốt `meta` (plan §3.0.2) → test riêng cho getter mới sau `copyWith`. | `lib/core/network/api_exception.dart` |
| 6.5 | `JournalGateNeedUnlock` mang `attemptsLeft`; view hiện "Còn N lần thử" dưới ô PIN. ARB `journalPinAttemptsLeft` với placeholder plural (en+vi). | `journal_gate_state.dart`, `journal_pin_entry_view.dart`, ARB |

**Concern bảo mật:** tiết lộ số lượt còn lại giúp attacker biết chính xác khi nào bị khoá. Với PIN
6 số + khoá 3h thì lợi ích UX vượt rủi ro, và SRS yêu cầu. Ghi nhận, không chặn.

**Verify:** `npm test -- journal`, `npm run test:e2e -- journal --runInBand`;
`flutter test test/core/network/ test/presentation/nav_journal/`, `flutter analyze`.

---

## Mục 7 — Calendar trả `hasEvent`  🟡 P2 · `[BE]` + `[MOBILE]`  ✅ **PHẦN A XONG** (2026-09-22)

**Đã verify:** backend 1244 pass / 0 fail · e2e journal 16/16 · `tsc` sạch ·
mobile `flutter analyze` sạch · `flutter test` **1114 pass / 0 fail**.

**Phần A đã làm:** bỏ filter cứng `hasJournal: true` → `$or: [{hasJournal:true},{hasEvent:true}]`;
`CalendarDayDto` trả thêm `hasEvent`; golden `calendarMonth` cập nhật. **Không** thêm `hasAlert`
(F09 Phase 2 — giữ comment "ERD parity" ở entity). Có test chặn việc nới filter thành "trả mọi row":
ngày không mang marker nào vẫn bị loại.

**Phần B vẫn CHƯA làm (nợ đã biết, đã verify lại lần nữa):** `rg hasEvent src/` không có chỗ nào
ghi — `calendar_days.has_event` và `life_events.calendar_day_id` đều không có producer. Nên
`hasEvent` **luôn `false`** trên thực tế. Đã ghi rõ trong doc comment của DTO + service, không để
field vắng mặt ngụ ý sai.

**7.4 — parse nhưng CHƯA render (user chốt 2026-09-22):** Figma `341:10344` chỉ có marker sao cho
journal, **không có** design cho marker event. `JournalCalendarDay.hasEvent` đã parse từ wire; day
cell chưa vẽ gì thêm. Có widget test ghim quyết định này (`an event-only day draws no marker yet`)
— khi có design, test đó **phải fail** và được thay bằng assertion marker thật. Đó là điểm của nó:
giữ khoảng trống ở trạng thái nhìn thấy được, không phải quên.

**Vấn đề:** UC-JOUR-S-02 yêu cầu "journal + alerts + events **trên cùng trục**". `CalendarDay`
entity **có** `hasEvent`/`hasAlert`, nhưng `getCalendarMonth()` filter cứng `hasJournal: true` và
DTO chỉ trả `{day, hasJournal}`.

**Phát hiện chặn phạm vi (đã verify):** `life_events.calendar_day_id` là nullable và **không code
nào populate nó** — comment ngay trong `life-event.entity.ts` nói rõ "no code in this module
populates it". `calendar_days.has_event` cũng **không nơi nào ghi `true`**. Nghĩa là trả `hasEvent`
bây giờ sẽ luôn `false`.

→ **Phạm vi mục 7 chia hai, chỉ làm phần A:**

**Phần A (làm):** mở contract cho đúng, không giả vờ có dữ liệu.
| # | Việc |
|---|---|
| 7.1 | **Test-first**: calendar trả cả ngày chỉ có `hasEvent=true` (không journal); DTO có đủ 2 field. |
| 7.2 | BE: bỏ filter cứng `hasJournal: true` → `$or: [{hasJournal:true},{hasEvent:true}]`; `CalendarDayDto` thêm `hasEvent`. **Không** thêm `hasAlert` (F09 Phase 2 — giữ nguyên comment "ERD parity" ở entity). |
| 7.3 | Wire-golden `calendarMonth` cập nhật. |
| 7.4 | Mobile: `JournalCalendarDay` thêm `hasEvent`; `AppCalendarDayCell` nhận `hasEvent` và vẽ marker thứ hai. **Concern:** Figma `341:10344` chỉ có marker sao cho journal — **chưa có** design cho marker event. Cần ảnh/quyết định design trước khi vẽ. Nếu chưa có: parse field nhưng **chưa render**, ghi rõ là chờ design. |

**Phần B (KHÔNG làm — ghi vào docs như nợ đã biết):** populate `calendar_days.has_event` và
`life_events.calendar_day_id` từ rectification. Đó là thay đổi trong `rectification` module, ngoài
phạm vi journal, và cần quyết định upsert CalendarDay từ module khác.

**Verify:** `npm test -- journal`, e2e; `flutter test test/presentation/nav_journal/ test/common/widgets/`, `flutter analyze`.

---

## Mục 8 — Onboarding B11 đặt PIN  🟠 P1 · `[BE]` + `[MOBILE]` + `[DOCS]`

**Vấn đề:** ≥4 file biz-flow mô tả bước B11 "bắt buộc đặt PIN 6 số" trong onboarding, và §4 ghi sau
B11 user đã có `journal_pin_hash`. Thực tế `OnboardingCheckpoint` có 8 giá trị, **không có** `pin`
(cả hai phía). PIN được đặt lazy ở lần đầu vào tab Journal.

**Đây là mục cần user quyết** — hai hướng loại trừ nhau, khối lượng chênh nhau nhiều:

- **Hướng A — làm B11 thật:** thêm checkpoint `journalPin` vào enum BE+FE, màn onboarding mới sau
  consent, gọi `POST /journal/pin`. Đụng `onboarding` module (đã ổn định, có
  `onboarding-profile-enums.md` mô tả), đụng router/carousel/progress mapping
  (`onboardingSemanticStepForPhysicalPage`), và **đổi thứ tự checkpoint** — rủi ro cho user đang
  onboarding dở.
- **Hướng B — công nhận lazy-set, sửa docs:** giữ code, sửa `04-onboarding-flow.md` (B11 + rule #8 + §4),
  `01-business-flow.md`, `02-user-flow.md`, `03-user-journey.md` để mô tả "PIN đặt ở lần đầu vào tab
  Journal", và ghi vào `F04-journal.md` rằng UC-JOUR-W-01 thoả bằng lazy gate.

**Đề xuất: hướng B.** Lazy-set thoả đúng ý định của UC-JOUR-W-01 ("không cho dùng journal nếu chưa
đặt PIN" — gate hiện tại làm đúng việc đó), trong khi hướng A bắt user đặt PIN cho một tính năng họ
chưa thấy, giữa luồng onboarding đã đo đạc. Nhưng đây là quyết định sản phẩm — **sẽ hỏi trước khi làm**.

Nếu chọn B thì mục 8 là task **docs-only** (chạy ở checkout chính, submodule `docs`).

---

## Mục 9 — Analytics: 7 event journal  🟡 P2 · `[MOBILE]`  ✅ **XONG** (2026-09-22)

**Đã verify:** `flutter analyze` sạch · `flutter test` **1123 pass / 0 fail**.

`lib/core/analytics/`: `IAnalyticsService` + `FirebaseAnalyticsService`
(`@LazySingleton(as:)`, theo pattern `SecureStore`) + `NoopAnalyticsService`; hằng số tên event/param
ở `analytics_events.dart`. Test dùng `FakeAnalyticsService` ghi lại call.

**Concern 1 — `fail_count`:** giải bằng Mục 6. Counter sống **server-side**, nên suy ngược từ
`attemptsLeft`: `journalPinMaxWrongAttempts - attemptsLeft`. Tự đếm ở client sẽ reset khi restart
→ báo thiếu. Response khoá (AUTH-004) không kèm `attemptsLeft` → **bỏ hẳn** param thay vì đoán 0.

**Concern 2 — quyền riêng tư:** chỉ gửi `entry_id` (uuid). Có **2 test riêng** khẳng định không có
mảnh nội dung nào (title/body) và **không có PIN** lọt vào params.

**Analytics không được làm hỏng thứ nó đo:** `FirebaseAnalyticsService.logEvent` nuốt lỗi của
chính nó (in debug khi `kDebugMode`), và mọi call site đều `unawaited` — một lần log lỗi không
được phép làm fail việc unlock PIN hay lưu entry.

`journal_pin_set` **chỉ** bắn khi đặt lần đầu, **không** bắn khi reset — reset là thay PIN của user
đã activate rồi, tính vào Activation KPI sẽ thổi phồng số liệu.

**Vấn đề:** `firebase_analytics: ^12.5.0` có trong `pubspec.yaml` nhưng `rg FirebaseAnalytics lib/`
= **0 kết quả**. Repo chưa có analytics service nào. `10-event-tracking.md:86` dùng
`journal_pin_set` làm KPI Activation.

**Skills:** `flutter-wire-injectable-di`, `injectable-di-pattern-rule`, `bloc-patterns`,
`.agents/rules/testing.md`.

| # | Việc | File |
|---|---|---|
| 9.1 | **Test-first (RED)**: fake analytics ghi lại call; bloc test khẳng định đúng tên event + đúng params ở đúng transition. Không test Firebase thật. | `test/core/analytics/`, `test/presentation/nav_journal/` |
| 9.2 | `IAnalyticsService` + `FirebaseAnalyticsService` (`@LazySingleton(as: IAnalyticsService)`) + `NoopAnalyticsService` cho test. Theo pattern `SecureStore` (`@LazySingleton(as: SecureStore)`). `Firebase.initializeApp` đã có ở `main.dart:26` → không cần bootstrap thêm. | `lib/core/analytics/` |
| 9.3 | Hằng số tên event + param, một chỗ | `lib/core/analytics/analytics_events.dart` |
| 9.4 | Bắn 7 event | `journal_pin_set` (`_submitPin` success, `isReset=false`), `journal_unlock` `{success, fail_count}` (`_submitUnlock` cả 2 nhánh), `journal_locked_3h` (`_startLockCountdown`), `journal_entry_create`/`update` `{entry_id}` (`JournalComposeBloc._onSaveRequested`), `journal_entry_delete` (`_onDeleteRequested`), `ai_journal_opt_in_change` `{opt_in}` (mục 5) |

**Concern 1 — `fail_count`:** spec đòi số lần fail, mà counter sống **server-side**. Nếu mục 6 đã
xong thì lấy từ `attemptsLeft`; nếu chưa, bloc phải tự đếm trong phiên (reset khi rời màn → sai sau
restart). → **làm mục 6 trước mục 9** (đã phản ánh trong thứ tự).

**Concern 2 — quyền riêng tư:** tuyệt đối không đưa `entry_id` kèm bất kỳ mảnh nội dung nào, và
không log PIN/số lượt dưới dạng khác. `entry_id` là uuid, chấp nhận được.

**Verify:** `flutter test test/core/analytics/ test/presentation/nav_journal/`, `flutter analyze`.

---

## Mục 10 — Notification route journal  🟡 P2 · `[MOBILE]` + `[DOCS]`  ✅ **XONG** (2026-09-22)

**Đã verify:** `flutter analyze` sạch · `flutter test` **1125 pass / 0 fail**.

**Giải quyết concern 10.2 (đích đến):** journal là **tab** trong `HomePageView`, không phải route
độc lập. Đã thêm `Routes.journalTab = '/journal'` → `_homeRoute(initialIndex: journal.index)`,
**đúng khuôn `Routes.conversationList`** vốn đã làm y hệt cho tab Ask. Không cần đụng
`HomePageControllerCubit` từ bên ngoài — `HomePageView` đã nhận `initialIndex`.
`Routes.journalPin` là **gate**, không phải đích đến, nên không dùng ở đây.

Có test khẳng định route **thật sự** mở đúng tab (assert `PageView.controller.page`), không chỉ
so hằng số route với nhau — so hằng số thì đổi tên constant vẫn pass mà app vẫn sai.

**Vấn đề:** `notification_route_mapper.dart:59` map `practiceReminder → null` với comment "No
journal (S-05-01) route exists yet" — comment **đã lỗi thời** từ PR4/PR7 (`Routes.journalPin`,
`journalCompose`, `journalDetail` đều tồn tại). `docs/architecture/notification-center.md:173,190`
cũng còn ghi vậy.

| # | Việc | File |
|---|---|---|
| 10.1 | **Test-first (RED)**: `practiceReminder` → `Routes.home` (tab journal), không phải `null`. | `test/presentation/notification/notification_route_mapper_test.dart` |
| 10.2 | Map `practiceReminder`. **Concern đích đến:** journal là một **tab** trong `HomePageView` (PageView index), không phải route độc lập. `Routes.journalPin` là gate, không phải nơi user muốn đến. Đúng nhất là điều hướng về `Routes.home` rồi `HomePageControllerCubit.selectPage(journal.index)` — cần `locationFor()` trả gì đó biểu diễn được điều này, hoặc xử lý riêng trong `follow()`. Quyết định lúc implement, ghi rõ. |
| 10.3 | Gỡ comment lỗi thời (chỉ phần journal; synastry/inspirational vẫn đúng). |
| 10.4 | `[DOCS]` cập nhật `notification-center.md:173,190`. |

**Verify:** `flutter test test/presentation/notification/`, `flutter analyze`.

---

## Mục 11 — Dọn docs + kiến trúc doc  🔵 P3 · `[DOCS]`

**Toàn bộ chạy ở checkout chính `/Volumes/SSD/Projects/lifelight/docs` (submodule).**

| # | Sửa | File |
|---|---|---|
| 11.1 | `PUT /journal/pin` → `POST /journal/pin` (set) + `PATCH /journal/pin` (change, mục 4); `PUT /journal/entries/{id}` → `PATCH /journal/entries/:id` | `04-journal-pin.md:86,89` |
| 11.2 | R-06/R-07 bị **trùng mã** (mỗi mã dùng 2 lần) → đánh lại R-06…R-09 | `04-journal-pin.md:99-108` |
| 11.3 | REQ-JOUR-01 bị dùng lại 4 lần cho 4 UC khác nhau → đánh lại số | `F04-journal.md` |
| 11.4 | Thêm **AUTH-013** (thiếu ở cả ba catalog) | `08-error-catalog.md`, `08b-error-message-catalog.md`, `backend-business-error-codes.md` |
| 11.5 | Thêm `AUTH-003 reason=reauth_required` (mục 2) và ghi nhận AUTH-003 hiện đa nghĩa | `backend-business-error-codes.md` |
| 11.6 | AUTH-004 message: ghi nhận `meta.lockedUntil` + countdown; VAL-001 `wrong_pin` ghi `meta.attemptsLeft` (mục 6) | `08b-error-message-catalog.md:39` |
| 11.7 | S-07-01 §3: `PATCH /users/me/preferences {journal_ai_optin}` → `PATCH /journal/ai-optin {enabled}` (mục 5) | `S-07-01-settings.md:86` |
| 11.8 | S-07-01 §4a: `PUT /journal/pin {current_pin,new_pin}` → `PATCH /journal/pin {currentPin,newPin,confirmNewPin}` | `S-07-01-settings.md:110` |
| 11.9 | Audit §2.2 R-06 ghi "`UpdateJournalEntryDto` chỉ có `body`" — **stale**, đã có `title` từ Q-14 | `flow-g-journal-figma-audit.md` |
| 11.10 | Ghi nợ Phần B của mục 7 (`has_event` chưa ai ghi) và mục 8 (nếu chọn hướng B) | `F04-journal.md` hoặc CR mới |
| 11.11 | **Tạo `docs/architecture/journal-pin-flow.md`** — flow chưa có doc kiến trúc nào dù đã qua PR1–PR7. Dùng skill `documenting-feature-flow` (`/document-flow journal-pin`): mermaid sequence gate→unlock→CRUD, bảng entry-point, ER + state diagram. Viết **sau cùng** để phản ánh code đã sửa. | `docs/architecture/` |

---

## Tổng kết verify cuối

```bash
# backend (từ backend/)
npm run test -- journal && npm run test -- auth
npm run test:e2e -- journal --runInBand
npx tsc --noEmit && npm run lint
# migration: up → down → up trên DB sạch, rồi
npm run db:schema:dump   # phải rỗng

# mobile (từ mobile/)
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter test integration_test/journal_flow_journey_test.dart -d <device-id>
```

Gate trước khi tuyên bố xong: chạy `verification-before-completion` — có output thật rồi mới khẳng định.

## Kết quả cuối (2026-09-22)

**Toàn bộ mục 2–11 đã xong.** Verify lần cuối:
- backend: `npm test` **1244 pass / 0 fail**, `npm run test:e2e -- journal` **16/16**, `tsc` sạch
- mobile: `flutter analyze` sạch, `flutter test` **1125 pass / 0 fail**
  (điểm xuất phát của nhánh: 1046 pass / **31 fail**)

**Nợ kỹ thuật còn lại — đã ghi vào docs, KHÔNG âm thầm bỏ qua:**
1. **Mục 7 Phần B** — `calendar_days.has_event` không có producer; cần CR ở module `rectification`.
2. **Dialog N-LEGAL-02 thiếu design Figma** (audit D-9) — đã dựng bằng ornamental dialog + copy SRS,
   có TODO trong code.
3. **Marker `hasEvent` trên day-cell thiếu design** — parse rồi, chưa vẽ, có test ghim.
4. **`AUTH-009…012/014` thiếu trong `backend-business-error-codes.md`** — ngoài phạm vi journal.
5. **`AUTH-003` đa nghĩa**, message i18n sai cho nhánh journal — client phải đọc `meta.reason`.
6. **Pop khỏi route PIN bị re-push một lần** (`journal_shell_screen.dart:47`) — có test ghim; nếu
   user thấy nháy màn thì cần xem lại.

## Câu hỏi còn treo (sẽ hỏi đúng lúc, không chặn khởi động)

1. ~~**Mục 8**: hướng A hay B?~~ → **đã chốt: hướng B** (D-E).
2. ~~**Mục 5.10**: có thêm `journal_ai_optin` vào `/auth/me` không?~~ → **đã chốt: có** (D-F).
3. **Mục 7.4**: có design cho marker `hasEvent` trên day-cell chưa? — nếu không, parse mà chưa render.
4. **Mục 4.11**: "Quên mã PIN?" từ Profile khi session đang unlocked — cần mở rộng
   `_onForgotPinRequested` hay dựng entry-point riêng? — quyết định lúc implement.
