import 'package:flutter/foundation.dart';

/// Widget test keys for the `nav_profile` feature. One key utility per
/// feature — see `.agents/rules/testing.md`.
abstract final class NavProfileKey {
  static const back = ValueKey<String>('profile.back');
  static const scrollView = ValueKey<String>('profile.scrollView');
  static const evidence = ValueKey<String>('profile.evidence');
  static const avatar = ValueKey<String>('profile.avatar');
  static const readingVoiceTitle = ValueKey<String>(
    'profile.readingVoiceTitle',
  );
  static const subscriptionTitle = ValueKey<String>(
    'profile.subscriptionTitle',
  );
  static const termsTitle = ValueKey<String>('profile.termsTitle');

  static const readingVoiceCapture = ValueKey<String>(
    'profile.readingVoiceCapture',
  );
  static const readingVoiceScrollView = ValueKey<String>(
    'profile.readingVoiceScrollView',
  );
  static ValueKey<String> readingVoiceOption(String voice) =>
      ValueKey<String>('profile.readingVoiceOption.$voice');
  static ValueKey<String> readingVoiceLock(String voice) =>
      ValueKey<String>('profile.readingVoiceLock.$voice');

  static const logoutTile = ValueKey<String>('profile.logoutTile');
  static const logoutDialog = ValueKey<String>('profile.logoutDialog');
  static const logoutClose = ValueKey<String>('profile.logoutClose');
  static const logoutStay = ValueKey<String>('profile.logoutStay');
  static const deleteAccountClose = ValueKey<String>(
    'profile.deleteAccountClose',
  );
  static const logoutConfirm = ValueKey<String>('profile.logoutConfirm');
  // -- language preference -------------------------------------------------
  static const languagePreferenceTile = ValueKey<String>(
    'profile.languagePreferenceTile',
  );
  static const languageSheet = ValueKey<String>('profile.languageSheet');
  static const languageSheetTitle = ValueKey<String>(
    'profile.languageSheetTitle',
  );
  static const languageScrollView = ValueKey<String>(
    'profile.languageScrollView',
  );

  static ValueKey<String> languageOption(String code) =>
      ValueKey<String>('profile.languageOption.$code');

  static ValueKey<String> languageSurface(String code) =>
      ValueKey<String>('profile.languageSurface.$code');

  static ValueKey<String> languageFlag(String code) =>
      ValueKey<String>('profile.languageFlag.$code');

  static ValueKey<String> languageLabel(String code) =>
      ValueKey<String>('profile.languageLabel.$code');

  static ValueKey<String> languageSelectionIndicator(String code) =>
      ValueKey<String>('profile.languageSelectionIndicator.$code');

  // -- astrology system preference ------------------------------------------
  static const astrologySystemTile = ValueKey<String>(
    'profile.astrologySystemTile',
  );
  static const astrologySystemSubtitle = ValueKey<String>(
    'profile.astrologySystemSubtitle',
  );
  static const astrologySystemSheet = ValueKey<String>(
    'profile.astrologySystemSheet',
  );
  static const astrologyWesternOption = ValueKey<String>(
    'profile.astrologyWesternOption',
  );
  static const astrologyWesternSurface = ValueKey<String>(
    'profile.astrologyWesternSurface',
  );
  static const astrologyWesternTitle = ValueKey<String>(
    'profile.astrologyWesternTitle',
  );
  static const astrologyVedicOption = ValueKey<String>(
    'profile.astrologyVedicOption',
  );
  static const astrologyVedicSurface = ValueKey<String>(
    'profile.astrologyVedicSurface',
  );
  static const astrologyVedicOverlay = ValueKey<String>(
    'profile.astrologyVedicOverlay',
  );
  static const astrologyVedicLock = ValueKey<String>(
    'profile.astrologyVedicLock',
  );
  static const astrologyVedicTitle = ValueKey<String>(
    'profile.astrologyVedicTitle',
  );

  // -- notification permission ---------------------------------------------
  static const notificationOption = ValueKey<String>(
    'profile.notificationOption',
  );
  static const notificationSwitch = ValueKey<String>(
    'profile.notificationSwitch',
  );
  static const notificationStatus = ValueKey<String>(
    'profile.notificationStatus',
  );
  static const notificationSettingsDialog = ValueKey<String>(
    'profile.notificationSettingsDialog',
  );
  static const notificationSettingsOpen = ValueKey<String>(
    'profile.notificationSettingsOpen',
  );
  static const journalPinDescription = ValueKey<String>(
    'profile.journalPinDescription',
  );
  static const journalPinTile = ValueKey<String>('profile.journalPinTile');

  // -- change journal PIN (UC-JOUR-W-03) ------------------------------------
  static const changePinScreen = ValueKey<String>('profile.changePinScreen');
  static const changePinBackButton = ValueKey<String>(
    'profile.changePinBackButton',
  );
  static const changePinTitle = ValueKey<String>('profile.changePinTitle');
  static const changePinDescription = ValueKey<String>(
    'profile.changePinDescription',
  );
  static const changePinHint = ValueKey<String>('profile.changePinHint');
  static const changePinLocked = ValueKey<String>('profile.changePinLocked');
  static const changePinLockedCountdown = ValueKey<String>(
    'profile.changePinLockedCountdown',
  );
  static const changePinLockedBackHome = ValueKey<String>(
    'profile.changePinLockedBackHome',
  );
  static const changePinLockedForgot = ValueKey<String>(
    'profile.changePinLockedForgot',
  );
  static const changePinSuccessModal = ValueKey<String>(
    'profile.changePinSuccessModal',
  );
  static const changePinSuccessCta = ValueKey<String>(
    'profile.changePinSuccessCta',
  );
  static const changePinIndicator = ValueKey<String>(
    'profile.changePinIndicator',
  );
  static const changePinKeypad = ValueKey<String>('profile.changePinKeypad');

  static ValueKey<String> changePinDigit(int d) =>
      ValueKey<String>('profile.changePinDigit.$d');

  static const changePinDelete = ValueKey<String>('profile.changePinDelete');
  static const changePinError = ValueKey<String>('profile.changePinError');
  static const changePinStatusError = ValueKey<String>(
    'profile.changePinStatusError',
  );
  static const changePinStatusRetry = ValueKey<String>(
    'profile.changePinStatusRetry',
  );
  static const changePinCloseButton = ValueKey<String>(
    'profile.changePinCloseButton',
  );

  // -- AI journal-read opt-in (REQ-JOUR-003, N-LEGAL-02) --------------------
  static const aiOptinSwitch = ValueKey<String>('profile.aiOptinSwitch');
  static const aiOptinConsentAccept = ValueKey<String>(
    'profile.aiOptinConsentAccept',
  );
  static const aiOptinConsentDecline = ValueKey<String>(
    'profile.aiOptinConsentDecline',
  );

  // -- settings list layout (Figma `2174:30437`) ----------------------------
  static const username = ValueKey<String>('profile.username');
  static const userEmail = ValueKey<String>('profile.userEmail');
  static const journalPinTitle = ValueKey<String>('profile.journalPinTitle');
  static const deleteAccountDialog = ValueKey<String>(
    'profile.deleteAccountDialog',
  );
  static const deleteAccountDialogTitle = ValueKey<String>(
    'profile.deleteAccountDialogTitle',
  );
  static const deleteAccountBodyScroll = ValueKey<String>(
    'profile.deleteAccountBodyScroll',
  );
  static const deleteAccountDescription = ValueKey<String>(
    'profile.deleteAccountDescription',
  );
  static const deleteAccountConfirm = ValueKey<String>(
    'profile.deleteAccountConfirm',
  );
  static const deleteAccountCancel = ValueKey<String>(
    'profile.deleteAccountCancel',
  );
  static const deleteAccountCapture = ValueKey<String>(
    'profile.deleteAccountCapture',
  );

  static const deleteAccountTitle = ValueKey<String>(
    'profile.deleteAccountTitle',
  );
  static const subscriptionSectionTitle = ValueKey<String>(
    'profile.subscriptionSectionTitle',
  );
  static const legalsSectionTitle = ValueKey<String>(
    'profile.legalsSectionTitle',
  );
  static const subscriptionDivider = ValueKey<String>(
    'profile.subscriptionDivider',
  );
  static const legalsDivider = ValueKey<String>('profile.legalsDivider');
}
