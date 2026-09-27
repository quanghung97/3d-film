import 'package:json_annotation/json_annotation.dart';

/// Languages accepted by the Conversation generation contract.
enum ConversationLanguage {
  @JsonValue('en')
  en('en'),
  @JsonValue('vi')
  vi('vi'),
  @JsonValue('es')
  es('es'),
  @JsonValue('zh')
  zh('zh'),
  @JsonValue('fr')
  fr('fr'),
  @JsonValue('de')
  de('de'),
  @JsonValue('pt')
  pt('pt'),
  @JsonValue('ja')
  ja('ja'),
  @JsonValue('ko')
  ko('ko'),
  @JsonValue('ru')
  ru('ru'),
  @JsonValue('it')
  it('it'),
  @JsonValue('ar')
  ar('ar'),
  @JsonValue('hi')
  hi('hi'),
  @JsonValue('th')
  th('th'),
  @JsonValue('id')
  id('id'),
  @JsonValue('nl')
  nl('nl'),
  @JsonValue('pl')
  pl('pl'),
  @JsonValue('tr')
  tr('tr');

  const ConversationLanguage(this.wireValue);

  /// Exact ISO language code used by the backend and local cache.
  final String wireValue;

  /// Parses a persisted wire value or rejects the corrupt cache record.
  static ConversationLanguage fromWireValue(String value) {
    for (final language in values) {
      if (language.wireValue == value) return language;
    }
    throw FormatException('Unknown Conversation language: $value');
  }
}
