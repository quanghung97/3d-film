import 'package:json_annotation/json_annotation.dart';

/// The seven languages enabled for an explicit application/account choice.
enum AppLanguageChoice {
  @JsonValue('en')
  en('en'),
  @JsonValue('es')
  es('es'),
  @JsonValue('fr')
  fr('fr'),
  @JsonValue('zh')
  zh('zh'),
  @JsonValue('ja')
  ja('ja'),
  @JsonValue('ko')
  ko('ko'),
  @JsonValue('vi')
  vi('vi');

  const AppLanguageChoice(this.code);

  /// Existing UI and historical user snapshots retain this language code.
  final String code;

  /// Converts the legacy UI preference once, before entering typed sync.
  static AppLanguageChoice? fromCode(String code) {
    for (final choice in values) {
      if (choice.code == code) return choice;
    }
    return null;
  }
}
