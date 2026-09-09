# Task Structure Examples

Full worked examples for the Task Structure section of SKILL.md. Load this file only when writing the actual task blocks of a Single-layer or Full-stack plan.

## Single-task template

````markdown
### Task N [BE]: [Component/Feature Name]

**Outcome:** [Concrete behavior delivered by this task]

**Files:**

- Create: `backend/exact/path/to/file.go`
- Modify: `backend/exact/path/to/existing.go:123-145`
- Test: `backend/exact/path/to/test.go`

**References:** PRD `PRD-3`, API Contract `/login`, CodeGraph note `[query summary]`

**Test first:**

- [ ] Add `TestSpecificBehavior` covering [observable behavior and important inputs].
- [ ] Run `go test -run TestSpecificBehavior ./exact/path` and confirm it fails for the missing behavior, not a setup error.

**Implement:**

- [ ] Add `[function/type/handler names]` in the owned files.
- [ ] Follow existing `[package/module]` patterns for dependency injection and errors.
- [ ] Do not change `[explicit out-of-scope files/behavior]`.

**Verify:**

- [ ] Run `go test ./exact/path/...`; expected PASS.
- [ ] Run any contract or integration check required by the referenced artifact.

**Commit:**

Commit changes locally within the subrepo first, then update the root orchestration repository:

```bash
# 1. Commit inside the subrepo
cd backend
git add exact/path/to/file.go exact/path/to/test.go
git commit -m "feat: add specific backend logic"
cd ..

# 2. Update root repository (if root tracks subrepos)
git add backend
git commit -m "chore(root): update backend reference"
```
````

## Merged task shape

One shared contract, per-sub-component Test-first/Implement pairs (see "Size tasks at feature boundaries" in SKILL.md). A frontend screen slice: the store, components, and API client all serve one screen and none has an external contract of its own, so they belong in one `[FE]` task:

````markdown
### Task N [FE]: Post List screen

**Outcome:** Post list screen renders paginated posts from the API, with loading/empty/error states.

**Files:**

- Create: `frontend/.../posts/PostList.tsx`, `frontend/.../posts/postStore.ts`, `frontend/.../posts/postApi.ts`
- Test: matching `*.test.tsx` / `*.test.ts` for each

**References:** API Contract `GET /posts` (response shape), PRD `PRD-4`

**Test first — postApi:**

- [ ] `fetchPosts(page)` maps the API envelope to `Post[]`; non-2xx → typed error.

**Test first — postStore:**

- [ ] Initial load sets `loading`, then `posts` on success, `error` on failure.

**Test first — PostList:**

- [ ] Renders skeleton while loading, empty-state when zero posts, rows when populated.

**Implement:**

- [ ] `postApi.fetchPosts` calls the shared HTTP client; no ad-hoc fetch.
- [ ] `postStore` follows existing store patterns for async state.
- [ ] `PostList` consumes the store; no data fetching in the component.

**Verify:** `yarn test posts/` PASS.

**Commit:** `feat(posts): post list screen with store and API client`
````

## Merged task shape — backend event/queue feature

Queue config, producer, and consumer/worker exist only to deliver one event feature, so they merge under one `[BE]` task instead of a "producer" task and a separate "worker" task (see "Size tasks at feature boundaries" in SKILL.md):

````markdown
### Task N [BE]: Email notification queue

**Outcome:** User signup publishes an email-notification event to SQS; a worker consumes it and sends the welcome email.

**Files:**

- Create: `backend/queue/emailNotificationQueue.go`, `backend/worker/emailNotificationWorker.go`
- Modify: `backend/service/userService.go:80-95` (publish after signup commit)
- Test: `backend/queue/emailNotificationQueue_test.go`, `backend/worker/emailNotificationWorker_test.go`

**References:** API Contract `SQS EmailNotification` (event schema), PRD `PRD-7`

**Test first — publish:**

- [ ] `PublishEmailNotification(user)` enqueues a message matching the `EmailNotification` schema; publish failure does not roll back user creation.

**Test first — worker:**

- [ ] Worker consuming a valid message calls `EmailSender.SendWelcome`; a malformed message is sent to the DLQ, not retried indefinitely.

**Implement:**

- [ ] Add `PublishEmailNotification` in `emailNotificationQueue.go`; called from `userService.go` after commit.
- [ ] Add `emailNotificationWorker.go` consumer loop with idempotent handling (dedupe by `user.ID`).
- [ ] Do not change unrelated queues or the signup HTTP response shape.

**Verify:**

- [ ] Run `go test ./backend/queue/... ./backend/worker/...`; expected PASS.
- [ ] Run local SQS integration check (`infra/localstack`) confirming a published message is consumed and the email send is invoked once.

**Commit:** `feat(notifications): email notification queue with producer and worker`
````

## Merged task shape — mobile platform/async feature

Token registration, notification handling, and tap-to-navigate exist only to deliver push notifications, so they merge under one `[MOBILE]` task instead of a registration task, a handler task, and a navigation task:

````markdown
### Task N [MOBILE]: Push notification handling

**Outcome:** App registers for push notifications, displays incoming notifications, and navigates to the relevant screen on tap.

**Files:**

- Create: `mobile/lib/notifications/pushTokenRegistrar.dart`, `mobile/lib/notifications/notificationHandler.dart`
- Modify: `mobile/lib/app.dart:40-55` (wire handler on startup)
- Create: `mobile/lib/presentation/notifications/keys/notifications_key.dart` (shared key utility)
- Test: `mobile/test/notifications/pushTokenRegistrar_test.dart`, `mobile/test/notifications/notificationHandler_test.dart`, `mobile/test/notifications/notification_badge_test.dart`
- Integration test: `mobile/integration_test/notification_navigation_test.dart`

**References:** API Contract `POST /devices/register` (token payload), PRD `PRD-9`

**Test first — registration:**

- [ ] `PushTokenRegistrar.register()` sends the device token to `/devices/register` on app start and on token refresh.

**Test first — handler:**

- [ ] Foreground notification updates in-app badge state; tapping a background notification navigates to the screen named in the payload's `route` field.

**Test first — UI and user flow:**

- [ ] Before implementing UI, add widget tests for unread badge state and the notification entry action; use `find.byKey` with constants from `notifications_key.dart`.
- [ ] Add an integration test that delivers a controlled notification event through the app's notification boundary, taps the keyed in-app action, and verifies the keyed destination screen; unknown routes go home. This covers app behavior, not native notification shade automation.
- [ ] From `mobile/`, run `flutter test test/notifications/` and `flutter test integration_test/notification_navigation_test.dart -d <device-id>` with the repository's required flavor/defines and deterministic test backend. Replace the device placeholder with an actual target from `flutter devices` in the executable plan. Confirm assertion failures for the missing behavior before UI implementation; repair harness/compile failures first. Minimal key declarations and non-behavioral scaffolding may make tests compile, but do not implement behavior before RED.

**Implement:**

- [ ] Define all notification lookup keys in `lib/presentation/notifications/keys/notifications_key.dart`; import the same utility in production and tests, attach keys to badge/action/destination widgets, and use stable domain-ID key factories for repeated items.
- [ ] `pushTokenRegistrar.dart` calls the shared API client; no ad-hoc HTTP.
- [ ] `notificationHandler.dart` maps payload `route` to existing navigator routes; unknown routes fall back to home.
- [ ] Do not change unrelated navigation or badge logic.

**Verify:**

- [ ] From `mobile/`, run `flutter test test/notifications/`, the configured integration command above, and `flutter analyze`; expected PASS.
- [ ] Supplement automated app-flow coverage with an actual-device check of permission prompts, foreground/background/terminated delivery, and native notification taps; record platform/device results. Missing device/backend prerequisites block verification; retain tests and report the blocker.

**Commit:** `feat(notifications): push notification registration and tap-to-navigate`
````
