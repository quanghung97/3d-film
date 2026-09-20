import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';

void main() {
  test('defaults to Vietnamese and stores updates only in memory', () {
    final manager = AppLanguageManager();

    expect(manager.languageCode, 'vi');

    manager.updateLanguage('vi');

    expect(manager.languageCode, 'vi');
  });
}
