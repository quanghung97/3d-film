import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';

void main() {
  test(
    'content invalidation is explicit and preserves the selected language',
    () {
      final manager = AppLanguageManager();
      expect(manager.contentRevision, 0);

      manager.updateLanguage('en');
      expect(manager.contentRevision, 0);

      manager.invalidateContent();
      expect(manager.contentRevision, 1);
      expect(manager.languageCode, 'en');

      manager.updateLanguage('vi');
      manager.invalidateContent();
      expect(manager.contentRevision, 2);
      expect(manager.languageCode, 'vi');
    },
  );

  test('defaults to Vietnamese and stores updates only in memory', () {
    final manager = AppLanguageManager();

    expect(manager.languageCode, 'vi');

    manager.updateLanguage('vi');

    expect(manager.languageCode, 'vi');
  });
}
