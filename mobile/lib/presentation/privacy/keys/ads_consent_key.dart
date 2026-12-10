import 'package:flutter/foundation.dart';

abstract final class AdsConsentKey {
  static const dialog = ValueKey('adsConsent.dialog');
  static const close = ValueKey('adsConsent.close');
  static const allow = ValueKey('adsConsent.allow');
  static const decline = ValueKey('adsConsent.decline');
  static const settings = ValueKey('adsConsent.settings');
}
