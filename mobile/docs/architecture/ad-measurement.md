# Ad measurement

Astara measures campaigns through Google Ads linked to its existing Firebase project, Meta App Events, and an optional TikTok App Events SDK. Mobile SDKs start with collection disabled. The feature sends no receipt, email, account ID, or chart data to the Meta and TikTok conversion adapters.

| Entry point | Responsibility |
| --- | --- |
| `lib/core/analytics/ads_consent_service.dart` — `AdsConsentService` | Reads the device preference, resolves the store country, and applies Firebase Consent Mode and Meta collection gates. |
| `lib/app/app.dart` — `AstaraApp` | Exposes the existing consent notifier to Login and Profile through `ChangeNotifierProvider.value`, keeping it alive across route changes. Displays the regional choice once per process and requests iOS ATT when measurement is permitted. |
| `lib/presentation/nav_profile/widgets/legals_section.dart` — `LegalsSection` | Opens the same choice from Profile so the user can grant or withdraw permission. |
| `lib/core/analytics/firebase_analytics_service.dart` — `logEvent`, `logAppStoreTransaction` | Gates existing events before enqueuing. The verified trial start uses the existing persistent claim; StoreKit 2 uses Firebase's transaction API. |
| `lib/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart` — `_onPurchaseUpdated` | Reports new, verified, non-restore conversions. Ads purchases additionally require an explicit paid/trial flag from the API and a valid Store transaction ID, price and currency. |
| `lib/core/analytics/ads_conversion_reporter.dart` — `AdsConversionReporter` | Mirrors verified `StartTrial` and `Purchase` to Meta and eligible TikTok builds with an opaque event ID and a device-local claim. |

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

For release setup, link the Astara Firebase property to the Astara Google Ads account and import the intended verified conversion events. Use one purchase conversion as a primary action where automatic and app-reported Firebase events can both exist. Test Meta and Google with Astara's own app IDs and dashboards. To enable TikTok, configure `TIKTOK_ADS_ENABLED`, `TIKTOK_ANDROID_APP_ID`, `TIKTOK_ANDROID_SDK_TOKEN`, `TIKTOK_IOS_APP_ID`, `TIKTOK_IOS_APP_STORE_ID`, and `TIKTOK_IOS_SDK_TOKEN` for the applicable platforms; use only SDK tokens intended for shipping in a mobile app. Configure SKAN and release disclosures for the enabled providers before rollout. Backend renewal exports, server access tokens, and dashboard changes are outside this mobile integration.
