# Ad measurement

Astara uses Firebase for Google Ads conversions, Meta App Events for registration and billing conversions, and AdServices for Apple Ads install attribution. TikTok is wired for trial and purchase events and is off by default. Mobile SDKs start with collection disabled. The Meta and TikTok conversion adapters receive no receipt, email, account ID, or chart data.

| Entry point | Responsibility |
| --- | --- |
| `lib/core/analytics/ads_consent_service.dart` — `AdsConsentService` | Reads the device preference, resolves the store country, and applies Firebase Consent Mode and Meta collection gates. |
| `lib/app/app.dart` — `AstaraApp` | Exposes the existing consent notifier to Login and Profile through `ChangeNotifierProvider.value`, keeping it alive across route changes. Displays the regional choice once per process and requests iOS ATT when measurement is permitted. |
| `lib/presentation/nav_profile/widgets/legals_section.dart` — `LegalsSection` | Opens the same choice from Profile so the user can grant or withdraw permission. |
| `lib/core/analytics/firebase_analytics_service.dart` — `logEvent`, `logAppStoreTransaction` | Gates existing events before enqueuing. The verified trial start uses the existing persistent claim; StoreKit 2 uses Firebase's transaction API. |
| `lib/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart` — `_onPurchaseUpdated` | Reports new, verified, non-restore conversions. Ads purchases additionally require an explicit paid/trial flag from the API and a valid Store transaction ID, price and currency. |
| `lib/core/analytics/ads_conversion_reporter.dart:22` — `AdsConversionReporter` | Sends `CompleteRegistration` to Meta after successful account creation. Mirrors verified `StartTrial` and `Purchase` to Meta and eligible TikTok builds with an opaque event ID and a device-local claim. |
| `lib/core/analytics/apple_ads_attribution.dart:33` — `AppleAdsAttribution.attach` | Waits for regional measurement permission and a signed-in account. Uploads an AdServices token only while that session remains current. |
| `ios/Runner/AppDelegate.swift:48` — `AAAttribution.attributionToken` | Reads the Apple token off the main thread. |

```mermaid
sequenceDiagram
    participant Native as App startup
    participant Gate as AdsConsentService
    participant SDK as Firebase and ad SDKs
    participant Paywall as PaywallBloc
    participant API as Astara payments API
    Native->>SDK: Start with measurement disabled
    Native->>Gate: Read choice and resolve storefront
    Gate->>SDK: Apply consent and iOS ATT status
    Paywall->>API: Verify Store purchase
    API-->>Paywall: Return verified subscription state
    Paywall->>Gate: Check measurement permission
    Gate-->>Paywall: Current permission
    Paywall->>SDK: Enqueue eligible trial or paid purchase once locally
```

An explicit refusal takes precedence over the storefront. EEA, UK, Switzerland and unavailable storefronts require a choice. iOS permits ad data and third-party ad SDK measurement only with ATT. Firebase analytics remains subject to the stored/region choice. TikTok additionally requires an explicit app grant, an enabled build, and complete app-specific configuration; it does not initialize otherwise. The ATT prompt is separate from Facebook Login. The patched login plugin can be initialized for a user-requested login without enabling measurement.

**Google Ads:** Link Astara's Firebase/GA4 property to Google Ads. Import
`first_open`, `sign_up` and `start_trial` as needed, plus the paid event
for each platform (`in_app_purchase` for verified StoreKit 2, `purchase` for
the app-reported purchase path). Use one primary paid conversion per platform
when Firebase records both automatic and app-reported events.

**Meta:** Android SDK session logging and automatic flushing are enabled only
while ad measurement is allowed. Disable automatic in-app purchase logging in
Meta Events Manager before rollout to avoid counting the same purchase twice.
Use Astara's own app IDs to verify events in Meta Events Manager.

**Apple Ads:** The client can attribute an install with ATT denied if regional
measurement is allowed. The backend saves the first definitive paid or organic
result for the install. The app retries on a later eligible resume if the
exchange fails. Apply the backend migration before releasing the iOS build.

**TikTok:** Keep `TIKTOK_ADS_ENABLED` off until rollout. To enable it later,
configure `TIKTOK_ANDROID_APP_ID`, `TIKTOK_ANDROID_SDK_TOKEN`,
`TIKTOK_IOS_APP_ID`, `TIKTOK_IOS_APP_STORE_ID` and `TIKTOK_IOS_SDK_TOKEN`
as applicable. Use only SDK tokens intended for shipping in a mobile app.
