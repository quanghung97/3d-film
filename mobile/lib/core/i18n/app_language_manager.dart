import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/constants/app_constants.dart';
import 'package:astara/core/i18n/l10n.dart';

/// Holds the active application language for runtime-only consumers.
@lazySingleton
class AppLanguageManager {
  /// Resolves the device's preferred supported language, falling back to English.
  static String get defaultLanguageCode {
    final locales = WidgetsBinding.instance.platformDispatcher.locales;
    final code = locales.isEmpty ? 'en' : locales.first.languageCode;
    return supportedLanguages.contains(code) ? code : 'en';
  }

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

  static const supportedLanguages = AppConstants.supportedLanguageCodes;

  static const nativeLanguageNames = {
    'de': 'Deutsch',
    'es': 'Español',
    'fr': 'Français',
    'hi': 'हिन्दी',
    'ja': '日本語',
    'ko': '한국어',
    'nl': 'Nederlands',
    'pl': 'Polski',
    'pt': 'Português',
    'ru': 'Русский',
    'th': 'ไทย',
    'tr': 'Türkçe',
    'zh': '中文',
    'it': 'Italiano',
    'ar': 'العربية',
    'id': 'Bahasa Indonesia',
  };

  static String mapLanguageCodeToName(String code) {
    switch (code) {
      case 'vi':
        return l10n.settingsLanguageOptionVietnamese;
      case 'en':
        return l10n.settingsLanguageOptionEnglish;
      default:
        return nativeLanguageNames[code] ?? l10n.settingsLanguageOptionEnglish;
    }
  }
}
