import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/core/i18n/l10n.dart';

/// Holds the active application language for runtime-only consumers.
@lazySingleton
class AppLanguageManager {
  /// Resolves the device's preferred supported language, falling back to English.
  static String get defaultLanguageCode => basicLocaleListResolution(
    WidgetsBinding.instance.platformDispatcher.locales,
    AppLocalizations.supportedLocales,
  ).languageCode;

  String _languageCode = defaultLanguageCode;
  int _contentRevision = 0;

  /// Cache revalidation epoch for explicit language changes, not restoration.
  int get contentRevision => _contentRevision;

  /// Invalidates localized API freshness while retaining language cache entries.
  void invalidateContent() => _contentRevision++;

  /// The active language code used by backend request interceptors.
  String get languageCode => _languageCode;

  /// Updates the in-memory language selected by the app-level Bloc listener.
  void updateLanguage(String languageCode) {
    _languageCode = languageCode;
  }

  static const supportedLanguages = ['en', 'vi'];

  static String mapLanguageCodeToName(String code) {
    switch (code) {
      case 'vi':
        return l10n.settingsLanguageOptionVietnamese;
      case 'en':
        return l10n.settingsLanguageOptionEnglish;
      default:
        return l10n.settingsLanguageOptionEnglish;
    }
  }

  static String mapLanguageCodeToIcon(String code) {
    switch (code) {
      case 'vi':
        return '🇻🇳';
      case 'en':
      default:
        return '🇺🇸';
    }
  }
}
