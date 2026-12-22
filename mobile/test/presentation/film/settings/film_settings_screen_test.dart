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
    FilmReadingVoice? saved;
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        autoRebuild: false,
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FilmSettingsScreen(
            voice: FilmReadingVoice.en,
            lineStyle: FilmLineStyle.blue,
            onVoiceChanged: (voice, _) async => saved = voice,
            onStyleChanged: (_) async {},
          ),
        ),
      ),
    );
    final change = find.byKey(FilmKey.preferenceChange);
    Finder option(String id) => find.byKey(FilmKey.preferenceOption(id));
    Future<void> open(Key key) async {
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
      final route = ModalRoute.of(tester.element(change))!;
      expect(route.barrierDismissible, isTrue);
      expect(find.byKey(FilmKey.preferenceBackdrop), findsOneWidget);
      final sheet = find.byKey(FilmKey.preferenceSheet);
      final decoration =
          tester.widget<DecoratedBox>(sheet).decoration as BoxDecoration;
      final border = decoration.border! as Border;
      expect(border.top.width, greaterThan(0));
      expect(border.left, BorderSide.none);
      expect(border.right, BorderSide.none);
      expect(border.bottom, BorderSide.none);
      expect(
        tester.getBottomLeft(sheet),
        Offset(0, tester.view.physicalSize.height),
      );
      expect(tester.getSize(sheet).width, tester.view.physicalSize.width);
    }

    await open(FilmKey.settingsStyle);
    expect(tester.getCenter(option('blue')).dx, 195);
    await tester.tapAt(const Offset(195, 130));
    await tester.pumpAndSettle();
    expect(change, findsNothing);

    await open(FilmKey.settingsVoice);
    expect(tester.getCenter(option('en')).dx, 195);
    expect(option('es'), findsNothing);
    expect(option('vi'), findsNothing);
    await tester.drag(
      find.byKey(FilmKey.preferenceCarousel),
      const Offset(-130, 0),
    );
    await tester.pumpAndSettle();
    final isabella = option('en-isabella');
    expect(tester.widget<Semantics>(isabella).properties.selected, isTrue);
    tester.view.physicalSize = const Size(320, 600);
    await tester.pumpAndSettle();
    expect(tester.getCenter(isabella).dx, closeTo(160, 1));
    expect(tester.widget<Semantics>(isabella).properties.selected, isTrue);
    expect(change.hitTestable(), findsOneWidget);
    await tester.tap(change);
    await tester.pumpAndSettle();
    expect(saved?.speaker, 1);
    expect(saved?.locale, 'en');
    expect(saved?.displayName, 'Iris');
    expect(saved?.name, 'en-isabella');
    expect(change, findsNothing);

    await open(FilmKey.settingsVoice);
    expect(tester.widget<Semantics>(isabella).properties.selected, isTrue);
    await tester.tapAt(const Offset(160, 100));
    await tester.pumpAndSettle();
    expect(change, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
