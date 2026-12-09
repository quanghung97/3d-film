import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/film/film_preferences.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/settings/film_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Film pickers match the design and keep selection on resize', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        autoRebuild: false,
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FilmSettingsScreen(
            voice: FilmReadingVoice.es,
            lineStyle: FilmLineStyle.blue,
            onVoiceChanged: (_, _) async {},
            onStyleChanged: (_) async {},
          ),
        ),
      ),
    );
    final change = find.byKey(FilmKey.preferenceChange);
    final page = find.byKey(FilmKey.preferenceCarousel);
    Finder option(String id) => find.byKey(FilmKey.preferenceOption(id));
    Future<void> open(Key key) async {
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
      final route = ModalRoute.of(tester.element(change))!;
      expect(route.barrierColor, Colors.transparent);
    }

    await open(FilmKey.settingsStyle);
    expect(tester.getTopLeft(change), const Offset(38, 758));
    expect(tester.getCenter(option('blue')).dx, 195);
    expect(tester.getCenter(option('white')).dx, 355);
    await tester.tap(find.byKey(FilmKey.preferenceClose));
    await tester.pumpAndSettle();

    await open(FilmKey.settingsVoice);
    expect(tester.getCenter(option('es')).dx, 195);
    expect(tester.getCenter(option('en')).dx, 379);
    await tester.drag(page, const Offset(125, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<Semantics>(option('vi')).properties.selected, isTrue);
    tester.view.physicalSize = const Size(320, 600);
    await tester.pumpAndSettle();
    expect(tester.getCenter(option('vi')).dx, closeTo(160, 1));
    expect(tester.widget<Semantics>(option('vi')).properties.selected, isTrue);
    expect(change.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
