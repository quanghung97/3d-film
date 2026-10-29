import 'package:flutter/material.dart';

/// Application-wide values shared by more than one feature.
abstract final class AppConstants {
  /// Languages currently enabled in the app, in picker order.
  static const supportedLanguageCodes = [
    'en',
    'es',
    'fr',
    'zh',
    'ja',
    'ko',
    'vi',
  ];

  /// English uses US conventions; Chinese uses the simplified Mandarin catalog.
  static const supportedLocales = [
    Locale('en', 'US'),
    Locale('es'),
    Locale('fr'),
    Locale('zh'),
    Locale('ja'),
    Locale('ko'),
    Locale('vi'),
  ];

  /// Number of steps in the astrology onboarding flow.
  static const int onboardingTotalSteps = 8;

  /// One-based physical page number for the profile page.
  static const int onboardingProfilePhysicalPage = 1;

  /// One-based physical page number for the birthdate page.
  static const int onboardingBirthDatePhysicalPage = 2;

  /// One-based physical page number for the birthplace page.
  static const int onboardingAddressPhysicalPage = 3;

  /// One-based physical page number for the birth-time knowledge page.
  static const int onboardingBirthTimePhysicalPage = 4;

  /// One-based physical page number for the birth-time picker page.
  static const int onboardingBirthTimePickerPhysicalPage = 5;

  /// One-based physical page number for the interests page.
  static const int onboardingInterestsPhysicalPage = 6;

  /// One-based physical page number for the reading-voice page.
  static const int onboardingReadingVoicePhysicalPage = 7;

  /// One-based physical page number for the reading-length page.
  static const int onboardingReadingLengthPhysicalPage = 8;

  /// One-based physical page number for the consent page.
  static const int onboardingConsentPhysicalPage = 9;

  /// One-based number of the profile step in the onboarding flow.
  static const int onboardingProfileStep = 1;

  /// One-based number of the birthdate step in the onboarding flow.
  static const int onboardingBirthDateStep = 2;

  /// One-based number of the birthplace step in the onboarding flow.
  static const int onboardingAddressStep = 3;

  /// One-based number of the exact birth-time step in the onboarding flow.
  static const int onboardingBirthTimeStep = 4;

  /// One-based number of the exact birth-time picker step in the onboarding flow.
  static const int onboardingBirthTimePickerStep = 5;

  /// One-based number of the interests step in the onboarding flow.
  static const int onboardingInterestsStep = 6;

  /// Semantic progress step shown by the reading-voice page.
  static const int onboardingReadingVoiceStep = 6;

  /// Semantic progress step shown by the reading-length page.
  static const int onboardingReadingLengthStep = 7;

  /// One-based number shown on the consent page.
  static const int onboardingConsentStep = 8;

  /// Maps each physical page to its explicitly displayed semantic progress.
  static const Map<int, int> onboardingSemanticStepByPhysicalPage = {
    onboardingProfilePhysicalPage: onboardingProfileStep,
    onboardingBirthDatePhysicalPage: onboardingBirthDateStep,
    onboardingAddressPhysicalPage: onboardingAddressStep,
    onboardingBirthTimePhysicalPage: onboardingBirthTimeStep,
    onboardingBirthTimePickerPhysicalPage: onboardingBirthTimePickerStep,
    onboardingInterestsPhysicalPage: onboardingInterestsStep,
    onboardingReadingVoicePhysicalPage: onboardingReadingVoiceStep,
    onboardingReadingLengthPhysicalPage: onboardingReadingLengthStep,
    onboardingConsentPhysicalPage: onboardingConsentStep,
  };

  /// Converts a zero-based [PageView] index to a one-based physical page.
  static int onboardingPhysicalPageForIndex(int index) => index + 1;

  /// Converts a one-based physical page to its zero-based [PageView] index.
  static int onboardingPageIndexForPhysicalPage(int physicalPage) =>
      physicalPage - 1;

  /// Returns the semantic progress step assigned to a physical page.
  static int onboardingSemanticStepForPhysicalPage(int physicalPage) =>
      onboardingSemanticStepByPhysicalPage[physicalPage]!;

  /// Design fixture used as the initial date shown by the birthdate picker.
  static final DateTime onboardingDefaultBirthDate = DateTime(1996, 7, 16);

  /// Design fixture used as the initial time shown by the birth-time picker.
  static const TimeOfDay onboardingDefaultBirthTime = TimeOfDay(
    hour: 16,
    minute: 0,
  );

  /// Default IANA timezone used until platform timezone detection is wired.
  static const String onboardingDefaultTimezone = 'Asia/Ho_Chi_Minh';

  static const String privacyPolicyLink =
      'https://geniport.com/astara/privacy/';
  static const String termsOfServiceLink = 'https://geniport.com/terms/';

  /// Version of the terms and calculation-disclaimer text the onboarding
  /// consent page presents, reported as `consent_version`
  /// (`10-event-tracking.md` Sheet 1 #5 / Sheet 3).
  ///
  /// The backend's consent submission carries only the two acknowledgement
  /// flags, so no server-issued version exists to echo. Bump this whenever the
  /// displayed consent copy changes materially, so analytics can tell which
  /// wording a cohort accepted.
  static const String consentVersion = '1.0.0';

  //* PIN SETUP
  /// Max number of the PIN setup
  static const int pinSetupMaxLength = 6;

  /// Wrong journal-PIN attempts allowed before the 3-hour lockout.
  ///
  /// Mirrors the backend's `JOURNAL_PIN_MAX_WRONG_ATTEMPTS`; the server owns
  /// the counter, so this is only used to turn its `attemptsLeft` back into a
  /// "how many have failed so far" for analytics.
  static const int journalPinMaxWrongAttempts = 3;

  /// How often an open journal visit renews its server lease.
  ///
  /// The backend expires a lease after 60 idle minutes
  /// (`JOURNAL_UNLOCK_IDLE_MS`), and reading the list does not renew it once
  /// the user stops issuing requests — so a visit left open in the foreground
  /// would be refused mid-read without this. Comfortably shorter than the
  /// server window so a single dropped renewal cannot expire the lease.
  static const Duration journalKeepaliveInterval = Duration(minutes: 5);

  //* PROFILE
  // Profile avtar size
  static const double profileAvatarSize = 48;

  /// Height of the input bar in the conversation detail screen.
  static const double intputBarHeight = 104;
}
