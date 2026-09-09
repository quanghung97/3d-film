import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/home/home_screen.dart';
import 'package:lifelight/presentation/home/keys/home_key.dart';

void main() {
  testWidgets('localizes the Home screen copy', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(HomeKey.title)).data,
      'Trang chủ',
    );
    expect(
      tester.widget<Text>(find.byKey(HomeKey.viewPaywallLabel)).data,
      'Xem gói Premium',
    );
    expect(tester.takeException(), isNull);
  });
}
