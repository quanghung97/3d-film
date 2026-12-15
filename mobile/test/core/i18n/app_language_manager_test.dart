import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/i18n/app_language_manager.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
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

  test('starts with the device locale and stores updates only in memory', () {
    binding.platformDispatcher.localesTestValue = [const Locale('vi')];
    addTearDown(binding.platformDispatcher.clearLocalesTestValue);
    final manager = AppLanguageManager();

    expect(manager.languageCode, 'vi');
    manager.updateLanguage('en');
    expect(manager.languageCode, 'en');
    expect(AppLanguageManager().languageCode, 'vi');
  });

  test('defaults to English for an unsupported device locale', () {
    binding.platformDispatcher.localesTestValue = [const Locale('sv')];
    addTearDown(binding.platformDispatcher.clearLocalesTestValue);
    expect(AppLanguageManager().languageCode, 'en');
  });
}
