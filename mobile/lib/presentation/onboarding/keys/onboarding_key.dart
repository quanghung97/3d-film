import 'package:flutter/foundation.dart';

/// Stable widget keys for the onboarding profile step.
abstract final class OnboardingKey {
  static const screen = ValueKey<String>('onboarding.screen');
  static const languageScreen = ValueKey<String>('onboarding.languageScreen');
  static const languageTitle = ValueKey<String>('onboarding.languageTitle');
  static const languageContinue = ValueKey<String>(
    'onboarding.languageContinue',
  );
  static const languageScroll = ValueKey<String>('onboarding.languageScroll');
  static ValueKey<String> languageOption(String code) =>
      ValueKey<String>('onboarding.languageOption.$code');
  static ValueKey<String> languageSelected(String code) =>
      ValueKey<String>('onboarding.languageSelected.$code');
  static const carousel = ValueKey<String>('onboarding.carousel');
  static const carouselBackground = ValueKey<String>(
    'onboarding.carouselBackground',
  );
  static const carouselIndicator = ValueKey<String>(
    'onboarding.carouselIndicator',
  );
  static const captureBoundary = ValueKey<String>('onboarding.captureBoundary');
  static const locationPermission = ValueKey<String>(
    'onboarding.locationPermission',
  );
  static const locationTitle = ValueKey<String>('onboarding.locationTitle');
  static const locationDescription = ValueKey<String>(
    'onboarding.locationDescription',
  );
  static const locationAllow = ValueKey<String>('onboarding.locationAllow');
  static const locationSkip = ValueKey<String>('onboarding.locationSkip');
  static const locationIllustration = ValueKey<String>(
    'onboarding.locationIllustration',
  );
  static const locationSettingsDialog = ValueKey<String>(
    'onboarding.locationSettingsDialog',
  );
  static const locationSettingsTitle = ValueKey<String>(
    'onboarding.locationSettingsTitle',
  );
  static const locationSettingsDescription = ValueKey<String>(
    'onboarding.locationSettingsDescription',
  );
  static const locationSettingsOpen = ValueKey<String>(
    'onboarding.locationSettingsOpen',
  );
  static const locationSettingsDismiss = ValueKey<String>(
    'onboarding.locationSettingsDismiss',
  );
  static const carouselContinueButton = ValueKey<String>(
    'onboarding.carouselContinueButton',
  );
  static const carouselSkipLabel = ValueKey<String>(
    'onboarding.carouselSkipLabel',
  );
  static const carouselContinueLabel = ValueKey<String>(
    'onboarding.carouselContinueLabel',
  );
  static const carouselSkipButton = ValueKey<String>(
    'onboarding.carouselSkipButton',
  );

  static ValueKey<String> carouselIndicatorDot(int index) =>
      ValueKey<String>('onboarding.carouselIndicatorDot.$index');

  static ValueKey<String> carouselArtwork(int index) =>
      ValueKey<String>('onboarding.carouselArtwork.$index');

  static ValueKey<String> carouselVideoReady(int index) =>
      ValueKey<String>('onboarding.carouselVideoReady.$index');

  static ValueKey<String> carouselArtworkFade(int index) =>
      ValueKey<String>('onboarding.carouselArtworkFade.$index');

  static ValueKey<String> carouselTitle(int index) =>
      ValueKey<String>('onboarding.carouselTitle.$index');

  static ValueKey<String> carouselDescription(int index) =>
      ValueKey<String>('onboarding.carouselDescription.$index');

  static const interestsCard = ValueKey<String>('onboarding.interestsCard');
  static const interestsDescription = ValueKey<String>(
    'onboarding.interestsDescription',
  );
  static const interestsDivider = ValueKey<String>(
    'onboarding.interestsDivider',
  );
  static const interestsPrompt = ValueKey<String>('onboarding.interestsPrompt');
  static const interestsCatalog = ValueKey<String>(
    'onboarding.interestsCatalog',
  );

  static ValueKey<String> interestLabel(String value) =>
      ValueKey<String>('onboarding.interestLabel.$value');

  static ValueKey<String> interestOption(String value) =>
      ValueKey<String>('onboarding.interestOption.$value');

  static const readingVoiceScrollView = ValueKey<String>(
    'onboarding.readingVoiceScrollView',
  );

  static ValueKey<String> readingVoiceOption(String value) =>
      ValueKey<String>('onboarding.readingVoiceOption.$value');

  static ValueKey<String> readingVoiceLock(String value) =>
      ValueKey<String>('onboarding.readingVoiceLock.$value');

  static ValueKey<String> readingVoiceTitle(String value) =>
      ValueKey<String>('onboarding.readingVoiceTitle.$value');

  static ValueKey<String> readingVoiceDescription(String value) =>
      ValueKey<String>('onboarding.readingVoiceDescription.$value');

  static ValueKey<String> readingVoiceSelectionIndicator(String value) =>
      ValueKey<String>('onboarding.readingVoiceSelectionIndicator.$value');

  static const readingLengthList = ValueKey<String>(
    'onboarding.readingLengthList',
  );

  static ValueKey<String> readingLengthOption(String value) =>
      ValueKey<String>('onboarding.readingLengthOption.$value');

  static ValueKey<String> readingLengthTitle(String value) =>
      ValueKey<String>('onboarding.readingLengthTitle.$value');

  static ValueKey<String> readingLengthDescription(String value) =>
      ValueKey<String>('onboarding.readingLengthDescription.$value');

  static ValueKey<String> readingLengthSelectionIndicator(String value) =>
      ValueKey<String>('onboarding.readingLengthSelectionIndicator.$value');

  static ValueKey<String> readingLengthProLabel(String value) =>
      ValueKey<String>('onboarding.readingLengthProLabel.$value');

  static ValueKey<String> readingLengthLock(String value) =>
      ValueKey<String>('onboarding.readingLengthLock.$value');

  static const title = ValueKey<String>('onboarding.title');
  static const stepLabel = ValueKey<String>('onboarding.stepLabel');
  static const profileCard = ValueKey<String>('onboarding.profileCard');
  static const nameField = ValueKey<String>('onboarding.nameField');
  static const pageView = ValueKey<String>('onboarding.pageView');
  static const continueButton = ValueKey<String>('onboarding.continueButton');
  static const continueError = ValueKey<String>('onboarding.continueError');
  static const consentCard = ValueKey<String>('onboarding.consentCard');
  static const consentDescription = ValueKey<String>(
    'onboarding.consentDescription',
  );
  static const consentCheckbox = ValueKey<String>('onboarding.consentCheckbox');
  static const consentAcknowledgement = ValueKey<String>(
    'onboarding.consentAcknowledgement',
  );
  static const consentTerms = ValueKey<String>('onboarding.consentTerms');
  static const consentTermsLink = ValueKey<String>(
    'onboarding.consentTermsLink',
  );
  static const consentTermsGradient = ValueKey<String>(
    'onboarding.consentTermsGradient',
  );
  static const consentPrivacyLink = ValueKey<String>(
    'onboarding.consentPrivacyLink',
  );
  static const consentPrivacyGradient = ValueKey<String>(
    'onboarding.consentPrivacyGradient',
  );
  static const completionError = ValueKey<String>('onboarding.completionError');
  static const birthDateCard = ValueKey<String>('onboarding.birthDateCard');
  static const birthDateDatePicker = ValueKey<String>(
    'onboarding.birthDateDatePicker',
  );
  static const birthDateDayWheel = ValueKey<String>(
    'onboarding.birthDateDayWheel',
  );
  static const birthDateDayValue = ValueKey<String>(
    'onboarding.birthDateDayValue',
  );
  static const birthDateMonthWheel = ValueKey<String>(
    'onboarding.birthDateMonthWheel',
  );
  static const birthDateYearWheel = ValueKey<String>(
    'onboarding.birthDateYearWheel',
  );
  static const birthDateMonthValue = ValueKey<String>(
    'onboarding.birthDateMonthValue',
  );
  static const birthDateYearValue = ValueKey<String>(
    'onboarding.birthDateYearValue',
  );
  static const birthDateCardTitle = ValueKey<String>(
    'onboarding.birthDateCardTitle',
  );
  static const addressCard = ValueKey<String>('onboarding.addressCard');
  static const addressLabel = ValueKey<String>('onboarding.addressLabel');
  static const addressSearchField = ValueKey<String>(
    'onboarding.addressSearchField',
  );
  static const addressResults = ValueKey<String>('onboarding.addressResults');
  static const addressResultsList = ValueKey<String>(
    'onboarding.addressResultsList',
  );
  static const addressSearchLoading = ValueKey<String>(
    'onboarding.addressSearchLoading',
  );
  static const addressSearchEmpty = ValueKey<String>(
    'onboarding.addressSearchEmpty',
  );
  static const addressSearchError = ValueKey<String>(
    'onboarding.addressSearchError',
  );
  static const birthTimeCard = ValueKey<String>('onboarding.birthTimeCard');
  static const birthTimeYesOption = ValueKey<String>(
    'onboarding.birthTimeYesOption',
  );
  static const birthTimeYesBackground = ValueKey<String>(
    'onboarding.birthTimeYesBackground',
  );
  static const birthTimeYesTitle = ValueKey<String>(
    'onboarding.birthTimeYesTitle',
  );
  static const birthTimeYesDescription = ValueKey<String>(
    'onboarding.birthTimeYesDescription',
  );
  static const birthTimeNoOption = ValueKey<String>(
    'onboarding.birthTimeNoOption',
  );
  static const birthTimeNoBackground = ValueKey<String>(
    'onboarding.birthTimeNoBackground',
  );
  static const birthTimeUnknownTitle = ValueKey<String>(
    'onboarding.birthTimeUnknownTitle',
  );
  static const birthTimeUnknownDescription = ValueKey<String>(
    'onboarding.birthTimeUnknownDescription',
  );
  static const birthTimePickerCard = ValueKey<String>(
    'onboarding.birthTimePickerCard',
  );
  static const birthTimePickerEyebrow = ValueKey<String>(
    'onboarding.birthTimePickerEyebrow',
  );
  static const birthTimePickerDescription = ValueKey<String>(
    'onboarding.birthTimePickerDescription',
  );
  static const birthTimePickerHourWheel = ValueKey<String>(
    'onboarding.birthTimePickerHourWheel',
  );
  static const birthTimePickerHourValue = ValueKey<String>(
    'onboarding.birthTimePickerHourValue',
  );
  static const birthTimePickerMinuteWheel = ValueKey<String>(
    'onboarding.birthTimePickerMinuteWheel',
  );
  static const birthTimePickerMinuteValue = ValueKey<String>(
    'onboarding.birthTimePickerMinuteValue',
  );
  static const birthTimePickerAmOption = ValueKey<String>(
    'onboarding.birthTimePickerAmOption',
  );
  static const birthTimePickerPmOption = ValueKey<String>(
    'onboarding.birthTimePickerPmOption',
  );
  static const birthTimePickerUnknownChip = ValueKey<String>(
    'onboarding.birthTimePickerUnknownChip',
  );
  static const birthTimePickerUnknownTitle = ValueKey<String>(
    'onboarding.birthTimePickerUnknownTitle',
  );
  static const birthTimePickerUnknownDescription = ValueKey<String>(
    'onboarding.birthTimePickerUnknownDescription',
  );
  static const unknownTimeDialog = ValueKey<String>(
    'onboarding.unknownTimeDialog',
  );
  static const unknownTimeDialogTitle = ValueKey<String>(
    'onboarding.unknownTimeDialogTitle',
  );
  static const unknownTimeDialogDescription = ValueKey<String>(
    'onboarding.unknownTimeDialogDescription',
  );
  static const unknownTimeAgree = ValueKey<String>(
    'onboarding.unknownTimeAgree',
  );
  static const unknownTimeCancel = ValueKey<String>(
    'onboarding.unknownTimeCancel',
  );
  static const unknownTimeBody = ValueKey<String>('onboarding.unknownTimeBody');
  static const journalModeToast = ValueKey<String>(
    'onboarding.journalModeToast',
  );

  static ValueKey<String> genderOption(String value) =>
      ValueKey<String>('onboarding.genderOption.$value');

  static ValueKey<String> genderOptionSemantics(String value) =>
      ValueKey<String>('onboarding.genderOptionSemantics.$value');

  static ValueKey<String> addressResult(int placeId) =>
      ValueKey<String>('onboarding.addressResult.$placeId');
  static ValueKey<String> addressResultLabel(int placeId) =>
      ValueKey<String>('onboarding.addressResultLabel.$placeId');
  static ValueKey<String> addressResultSelect(int placeId) =>
      ValueKey<String>('onboarding.addressResultSelect.$placeId');
}
