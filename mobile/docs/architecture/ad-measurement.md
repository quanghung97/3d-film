# Ad measurement

Astara uses Firebase for Google Ads conversions, Meta App Events for registration and billing conversions, and AdServices for Apple Ads install attribution. TikTok is wired for trial and purchase events and is off by default. Mobile SDKs start with collection disabled. The Meta and TikTok conversion adapters receive no receipt, email, account ID, or chart data.

| Entry point | Responsibility |
| --- | --- |
| `lib/core/analytics/ads_consent_service.dart` — `AdsConsentService` | Reads the device preference, resolves the store country, and applies Firebase Consent Mode and Meta collection gates. |
| `lib/app/app.dart` — `AstaraApp` | Exposes the existing consent notifier to Login and Profile through `ChangeNotifierProvider.value`, keeping it alive across route changes. Displays the regional choice once per process and requests iOS ATT when measurement is permitted. |
| `lib/presentation/nav_profile/widgets/legals_section.dart` — `LegalsSection` | Opens the same choice from Profile so the user can grant or withdraw permission. |
| `lib/core/analytics/firebase_analytics_service.dart` — `logEvent`, `logAppStoreTransaction` | Gates existing events before enqueuing. The verified trial start uses the existing persistent claim; StoreKit 2 uses Firebase's transaction API. |
| `lib/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart` — `_onPurchaseUpdated` | Reports new, verified, non-restore conversions. Ads purchases additionally require an explicit paid/trial flag from the API and a valid Store transaction ID, price and currency. |
| `lib/core/analytics/ads_conversion_reporter.dart` — `AdsConversionReporter` | Sends consented Meta registration and nonfinancial onboarding/paywall/checkout funnel events. Mirrors verified `StartTrial` and `Purchase` (or dedicated sandbox events) to Meta and eligible TikTok builds with an opaque event ID and a device-local claim. |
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

An explicit refusal takes precedence over the storefront. The automatic measurement consent sheet is shown only for a known EEA, UK or Switzerland storefront with no stored choice. Other known storefronts use the existing default permission without a prompt. An unavailable or unknown storefront stays closed silently and is retried on resume; Profile still allows a user to change their choice manually in any region. iOS requires ATT authorization for advertiser ID collection, Firebase ad-data consent and TikTok measurement. Firebase analytics and Meta SKAN measurement remain subject to the stored/region choice even if ATT is denied. TikTok additionally requires an explicit app grant, an enabled build, and complete app-specific configuration; it does not initialize otherwise. The ATT prompt is separate from Facebook Login. The patched login plugin can be initialized for a user-requested login without enabling measurement.

**Google Ads:** Link Astara's Firebase/GA4 property to Google Ads. Import
`first_open`, `sign_up` and `start_trial` as needed, plus the paid event
for each platform (`in_app_purchase` for verified StoreKit 2, `purchase` for
the app-reported purchase path). Use one primary paid conversion per platform
when Firebase records both automatic and app-reported events.

**Meta:** Both vendored Flutter bridges (App Events and Facebook Login) share
native Meta SDK **19.0.0 on iOS** and **19.1.0 on Android**. The existing Dart
plugin APIs, app-specific credentials and login flow are retained. Automatic
app/IAP event logging stays disabled on both platforms because the SDK cannot
see verified purchase environment. Existing manual
activation and consented conversion events remain; Android automatic session
logging is no longer enabled. Keep automatic in-app purchase logging disabled
in Meta Events Manager. Use Astara's own app IDs to verify events.

**iOS SKAN:** Meta owns SKAdNetwork conversion values, using the same three
Meta/Google network identifiers as Otia and Astrology. `Runner/Info.plist`
starts with `FacebookSKAdNetworkReportEnabled=false`, and `AppDelegate` clears
any persisted grant before SDK initialization. `AdsConsentService` enables
`Settings.shared.isSKAdNetworkReportEnabled` through the vendored Meta plugin
before `activateApp`, only while regional measurement permission is allowed.
`metaMeasurementAllowed` opens after the SDK settings have been applied, even
if ATT is denied; verified registration, trial and purchase events feed Meta's
conversion rules under this gate. Advertiser ID collection remains disabled
without ATT authorization, Firebase ad-data consent and TikTok keep their
existing ATT gate, and Facebook Login uses Limited Login without ATT. Withdrawing measurement
permission disables the reporter and blocks new conversions; withdrawing ATT
alone disables IDFA collection without closing consented SKAN measurement.
Initializing Facebook for login alone does not open the reporter.
`GOOGLE_ANALYTICS_REGISTRATION_WITH_AD_NETWORK_ENABLED=false` leaves Meta as the
single native SKAN registration/conversion owner while Firebase still records
its consented analytics and Google Ads conversion events. In the vendor
consoles, remove any competing active GA4 SKAN conversion-value schema and
configure Astara's Meta schema with the priorities below, including SKAN 4
coarse values/windows. Console configuration and real Apple postback delivery
require separate verification.

### Meta SKAN funnel (Astara)

The GA4 event registry and purchase verification contract are unchanged. These
additional **Meta-only** signals use the existing measurement consent gate on
both platforms. They contain no monetary value or currency.

| Meta standard event | Astara trigger | Parameters |
| --- | --- | --- |
| Complete Tutorial (`fb_mobile_tutorial_completion`) | `OnboardingBloc` records a local pending milestone only after the backend final session succeeds. `ScreenViewTracker` reports the first painted Chart/Home; `FirebaseAnalyticsService` consumes the milestone once (including if consent is denied) before sending. Existing installs without a pending milestone are not counted. | None |
| View Content (`fb_mobile_content_view`) | Existing `paywall_view`, once per `PaywallBloc`/opened paywall; catalog loads do not count. | None |
| Initiate Checkout (`fb_mobile_initiated_checkout`) | Valid selected product and accepted new purchase attempt, just before Store `buy()`; repeated taps in flight, restore and existing-subscription plan changes do not count. | `fb_content_id` = approved Store product ID |
| Start Trial / Purchase | Existing exact, production-verified purchase path below. | Existing verified metadata; only Purchase carries valid value and currency. |

On iOS, even if ATT is denied, these funnel events follow regional measurement
consent; advertiser ID collection is independently capped by native ATT (also
on iOS 14–16). On Android the same nonfinancial events use the existing ad
measurement gate. Consent withdrawal blocks new calls, and the tutorial marker
is consumed at actual entry rather than replayed after a later grant.

**Dashboard/TestFlight handoff:** Upload a new Astara release IPA to App Store
Connect/TestFlight, install it on a real iPhone, and check these events in
Astara's Meta Events Manager → Test Events. Under Settings → Apple's
SKAdNetwork → Configure Events → Customize, choose **Use Facebook SDK to Manage
SKAdNetwork** when the SDK is recognized. Suggested priority: Purchase > Start
Trial > Initiate Checkout > View Content > Complete Tutorial; coarse high =
Purchase, medium = Start Trial, low = the three funnel milestones. Do not
include sandbox custom events in production schema or revenue optimization.
Android uses Meta App Events (no SKAN). This is an Astara-specific setup, not
Coloria/Lumina credentials, trial duration or business events. The repo does
not change dashboard mappings or upload a release.

**Apple Ads:** The client can attribute an install with ATT denied if regional
measurement is allowed. The backend saves the first definitive paid or organic
result for the install. The app retries on a later eligible resume if the
exchange fails. Apply the backend migration before releasing the iOS build.

**TikTok:** Keep `TIKTOK_ADS_ENABLED` off until rollout. To enable it later,
configure `TIKTOK_ANDROID_APP_ID`, `TIKTOK_ANDROID_SDK_TOKEN`,
`TIKTOK_IOS_APP_ID`, `TIKTOK_IOS_APP_STORE_ID` and `TIKTOK_IOS_SDK_TOKEN`
as applicable. Use only SDK tokens intended for shipping in a mobile app.


## Verified purchase attribution

`PaywallBloc` completes the native transaction and applies the independent
entitlement result before routing attribution. A conversion requires matching
active Store subscription, explicit trial state, provider-verified environment
and proof-specific identity. Unknowns, failed proofs, mismatches and ordinary
restores send no purchase conversion. For legacy Apple servers only, a
successfully verified matching JWS may supply missing metadata; opaque Google
tokens never do. Explicit unknown or conflicting metadata suppresses attribution.

| Store environment | Firebase / GA4 | Meta and TikTok |
| --- | --- | --- |
| Production paid | Existing `purchase` or verified StoreKit `logTransaction` | `Purchase` with valid Store price/currency |
| Production trial | `start_trial` | `StartTrial` |
| Sandbox paid | `purchase_sandbox` | `PurchaseSandbox` |
| Sandbox trial | `trial_start_sandbox` | `StartTrialSandbox` |

Sandbox events contain only opaque event identity, product and nonfinancial
plan metadata. Firebase and the ad adapters claim conversion identities before
SDK enqueue, across relaunch with retained secure storage. Production Apple
native transaction identity must match the backend digest. Android/Google
payer events keep Firebase's existing automatic test-purchase filtering and
existing app-reported production conversion; in GA4/Google Ads ensure only
one paid conversion is primary per platform. TikTok iOS `disablePaymentTracking`
and Android `disableAutoIapTrack` remain configured. No backend ad conversion
transport was found in the payment/webhook path.

Rollout: deploy the backward-compatible backend response before mobile. In
GA4/Google Ads, Meta Events Manager and TikTok Events Manager keep custom
sandbox events outside paid/trial production conversions, revenue/default-value
mappings and SKAN schema targets. Verify real TestFlight/Sandbox and license
tester events in provider debug views; these dashboard and real Store checks
are separate from mocked tests and native builds.
