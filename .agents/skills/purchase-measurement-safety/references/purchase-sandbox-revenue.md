# Instructions: prevent test purchases from contributing revenue

Copy this instruction into any project that uses Apple App Store, Google Play, subscriptions, analytics or advertising attribution. Treat it as a permanent project rule. Apply it to every existing and future purchase/event path on the client and backend, including automatic SDK tracking and provider dashboards.

## Required behavior

- A real production purchase may produce the normal purchase/conversion event with the verified monetary value and currency.
- A verified sandbox, TestFlight, license tester, StoreKit local test or other non-production purchase **must use a separate custom event**. Never call a standard purchase/revenue API, include a monetary value or currency, or send zero as a substitute. A test trial uses a separate sandbox trial event too.
- If the transaction environment is unknown, missing, unsupported or inconsistent, do not emit a production conversion or revenue. Purchase verification, entitlement, native acknowledgement and restore must continue independently of attribution.
- Do not classify transactions using the app's debug/release mode, flavor, backend URL/environment, price, order prefix, device type, or an unverified client flag. Test purchases can occur in the production app against the production backend.

| Destination | Verified test purchase | Verified test trial |
|---|---|---|
| Firebase / Google Analytics (GA4) | `purchase_sandbox` | `trial_start_sandbox` |
| Google Ads | Import neither as a purchase/revenue conversion | Import neither as a production trial conversion |
| Meta App Events | `PurchaseSandbox` | `StartTrialSandbox` |
| TikTok App Events | `PurchaseSandbox` | `StartTrialSandbox` |
| Other SDKs, webhooks or server transports | Dedicated custom sandbox event | Dedicated custom sandbox trial event |

Sandbox payloads may contain only nonfinancial metadata, such as `product_id`, `plan_type`, or an appropriately hashed transaction ID used for deduplication. Omit `value`, `valueToSum`, `amount`, `price`, `currency`, `revenue`, monetary item fields, and their provider-specific equivalents entirely. Never transmit purchase tokens, signed JWS, receipts or secrets to analytics providers.

## 1. Classify from verified provider evidence

Use a trusted backend verification result whenever available.

**Apple StoreKit 2**

1. Obtain the signed transaction JWS from StoreKit 2. On the backend verify its Apple signature, bundle/application identity and applicable environment with Apple's official server library.
2. Read the authenticated `environment` claim: `Production` → `production`; `Sandbox` → `sandbox`. Treat verified Xcode/local test environments as non-production. TestFlight and App Review transactions can be sandbox even when the app is a release build.
3. If the app supports an older backend that successfully verifies the exact JWS but does not return the environment, the client may decode its verified payload for compatibility. Do not use an unverified JWS to authorize tracking. Conflicting verified environment indicators must suppress production conversion.

**Google Play Billing**

1. Verify the opaque purchase token server-side using the appropriate Google Play Android Publisher API. For subscriptions use `purchases.subscriptionsv2.get`, with the correct package name and product/base plan validation.
2. The verified `SubscriptionPurchaseV2.testPurchase` object is present for license tester purchases, including tests against the live app. Map its presence to `sandbox`; a valid provider response without that object is `production`. For one-time products, use the corresponding verified product purchase response's documented test purchase indicator.
3. Do not attempt to infer test status from the opaque token or app build. If the backend cannot provide verified environment information for a Google transaction, suppress its purchase conversion rather than assume production.

Return transaction-specific verification metadata, separate from the effective entitlement. For example, add a backward-compatible response property:

```json
{
  "verifiedPurchaseEnvironment": "sandbox"
}
```

`verifiedPurchaseEnvironment` is `production` or `sandbox`; missing or unrecognized values mean unknown. It describes **this verified proof**, not the user's current subscription, backend deployment, or subsequent restored entitlement. Do not let a rejected proof return a production environment merely because the user already has active rights.

References: [Apple transaction environment](https://developer.apple.com/documentation/appstoreserverapi/environment), [Google Play SubscriptionPurchaseV2](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.subscriptionsv2#SubscriptionPurchaseV2).

## 2. Centralize conversion routing

Make a single verified-transaction path the owner of purchase attribution. Every SDK adapter receives this classification; avoid independent guesses in UI screens, native SDK wrappers or webhooks.

```typescript
// Pseudocode: validate the exact proof first, then complete/acknowledge it.
const verified = await verifyPurchaseWithStore(proof);
await completeVerifiedTransaction(verified);
if (!verified.isNewPurchase || !verified.hasMatchingEntitlement) return;
if (!verified.environment || verified.environment === 'unknown') return;

if (verified.environment === 'sandbox') {
  emitSandboxEvent(verified.isTrial ? 'trial_start_sandbox' : 'purchase_sandbox', {
    plan_type: verified.planType,
  });
  // Meta and TikTok adapters map to their custom event names. No monetary args.
  return;
}
if (verified.environment === 'production') {
  emitExistingProductionConversion(verified);
}
```

This is schematic; use the project's verified purchase and entitlement contracts. The implementation must respect user consent, ATT, analytics settings and SDK availability. Verify that the active plan corresponds to the proof, deduplicate transaction callbacks (including retries across relaunch when possible), and never count an ordinary restore as a new purchase. A purchase sheet opened before verification may log a nonfinancial initiation event, but it is not a confirmed purchase or revenue conversion.

Keep legitimate production attribution behavior intact; do not introduce duplicate automatic/manual purchase events. If production paid events include price and currency, use the Store-confirmed monetary data rather than a hardcoded value. Do not turn a free trial into a paid purchase event.

## 3. Audit every SDK and external conversion configuration

- **Firebase / GA4:** Send sandbox custom events with nonfinancial parameters only. Never call `logPurchase`, `logInAppPurchase`, `logTransaction`, a standard `purchase` / `in_app_purchase` event, or Measurement Protocol purchase with a test proof. Google's [automatically collected events reference](https://support.google.com/analytics/answer/9234069?hl=en) says Analytics ignores invalid, test and sandbox in-app purchases. Keep this provider filtering; do not duplicate automatically collected production events. Follow the [Firebase StoreKit 2 measurement guide](https://firebase.google.com/docs/analytics/measure-in-app-purchases) and gate manual StoreKit 2 transaction measurement on verified production.
- **Google Ads:** Audit GA4 imports, direct conversion APIs, offline conversions and server-side tag managers. Only actual production purchase/trial events should be configured as the relevant production conversion. Never import, mark or assign a default monetary value to sandbox events as a revenue conversion.
- **Meta:** Disable automatic IAP/app event logging where supported and appropriate to the SDK integration. On a verified sandbox transaction call the custom `logEvent` API with `PurchaseSandbox` or `StartTrialSandbox` and no `valueToSum`, amount or currency. Never route this through `logPurchase` or standard trial events. In Events Manager keep sandbox events out of revenue/ROAS optimization and production conversion mappings.
- **TikTok:** Disable automatic payment/IAP tracking in both native SDK configurations (e.g. `disablePaymentTracking` on iOS, `disableAutoIapTrack` on Android; confirm APIs in the installed SDK). Use custom `PurchaseSandbox` / `StartTrialSandbox` without value/currency and keep them out of production conversion targets. Do not enable an SDK or override a user's privacy choice just to log tests.
- **Other providers:** Audit advertising SDKs, MMPs, subscription platforms, backend webhooks, data warehouse/BI exports, server-side conversions and delayed retries. Disable or filter automatic purchase reporting before sending revenue. If an SDK cannot safely distinguish test transactions or omit monetary fields, suppress its test purchase conversion. Review provider documentation for automatic event behavior and for new integrations.

Separate event names alone are insufficient if a dashboard maps a custom sandbox event to a paid conversion or gives it a default monetary value. Deploy and configure such mappings only within the project's authorized scope, and verify the actual dashboards.

## 4. Acceptance tests and rollout

Use mocked Store/provider responses before real Store transactions. Verify exact event names and payload keys at the SDK or transport boundary, not just the method-call count.

| Scenario | Expected |
|---|---|
| Apple production paid transaction / Google production paid transaction | Normal existing production attribution only; legitimate Store value/currency preserved |
| Apple TestFlight sandbox / Google license tester paid transaction | Custom sandbox purchase only; no monetary fields, no standard purchase call |
| Sandbox free trial | Custom sandbox trial only; no monetary fields, no normal trial conversion |
| Production free trial | Existing production trial flow; no false paid-purchase event |
| Missing/invalid/conflicting environment | No production conversion or revenue; verified entitlement independent |
| Failed verification, duplicate callback, ordinary restore | No new conversion |
| Consent unavailable or withdrawn | No tracking that violates the existing consent policy |
| Old backend missing the environment | Verified Apple JWS compatibility only; unknown Google environment suppresses conversion |

Run the affected backend and mobile tests, static analysis, code generation and applicable native builds. Deploy the backward-compatible backend response before the updated mobile release. Check real Apple Sandbox/TestFlight and Google Play license test transactions in the providers' debug/test views; confirm that no test purchase adds revenue or enters a production optimization conversion. Report any unchecked platform or dashboards explicitly.

## 5. Make this a permanent development rule

Add a mandatory repository instruction (for example `AGENTS.md` plus `.agents/skills/purchase-measurement-safety/SKILL.md`) requiring the above workflow for every purchase, subscription, trial, revenue, advertising attribution or new analytics integration. Keep the SDK adapters and backend verification contract aligned with it. Do not allow a new event path to bypass the verified environment gate.
