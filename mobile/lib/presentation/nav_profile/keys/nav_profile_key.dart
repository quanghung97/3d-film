import 'package:flutter/foundation.dart';

/// Widget test keys for the `nav_profile` feature. One key utility per
/// feature — see `.agents/rules/testing.md`.
abstract final class NavProfileKey {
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
}
