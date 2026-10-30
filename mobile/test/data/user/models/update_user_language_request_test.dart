import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/constants/app_constants.dart';
import 'package:astara/data/user/models/update_user_language_request.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';

void main() {
  test(
    'active account choices exactly match the application locale catalog',
    () {
      expect(
        AppLanguageChoice.values.map((choice) => choice.code).toList(),
        AppConstants.supportedLanguageCodes,
      );
      expect(
        AppLanguageChoice.values.map((choice) => choice.code).toList(),
        AppConstants.supportedLocales
            .map((locale) => locale.languageCode)
            .toList(),
      );
      expect(AppLanguageChoice.fromCode('de'), isNull);
    },
  );
  for (final invalid in <Map<String, dynamic>>[
    {},
    {'language': null},
    {'language': 'de'},
    {
      'language': ['en'],
    },
  ]) {
    test('rejects malformed language body $invalid', () {
      expect(
        () => UpdateUserLanguageRequest.fromJson(invalid),
        throwsA(isNotNull),
      );
    });
  }
  for (final choice in AppLanguageChoice.values) {
    test('serializes only the required ${choice.code} account language', () {
      expect(UpdateUserLanguageRequest(language: choice).toJson(), {
        'language': choice.code,
      });
      expect(AppLanguageChoice.fromCode(choice.code), choice);
      expect(
        UpdateUserLanguageRequest.fromJson({'language': choice.code}).language,
        choice,
      );
    });
  }
}
