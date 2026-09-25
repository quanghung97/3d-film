import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_panel.dart';

/// F-07b Ashta Koota panel (Figma `461:9640`): one parchment card holding
/// every factor as a compact [SynastryReadingKootaRow], straight off
/// [SynastryAshtaKoota.scores].
void main() {
  testWidgets('is framed by AppDialogBg, the light parchment surface', (
    tester,
  ) async {
    await _pump(tester, [_bhakoot]);

    expect(find.byKey(SynastryKey.readingKootaPanel), findsOneWidget);
    expect(find.byKey(AppDialogBgKey.surface), findsOneWidget);
  });

  testWidgets('renders one row per factor in the fixture, not a hardcoded '
      'sample', (tester) async {
    await _pump(tester, [_bhakoot, _yoni]);

    expect(find.byKey(SynastryKey.readingKootaRow('Bhakoot')), findsOneWidget);
    expect(find.byKey(SynastryKey.readingKootaRow('Yoni')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaRowScore('Bhakoot')))
          .data,
      '5/7',
    );
  });

  testWidgets('a long factor list does not overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(tester, [
      _bhakoot,
      _yoni,
      const SynastryKootaScore(
        factor: 'Nadi',
        score: 8,
        maxScore: 8,
        detail: 'Full Nadi match',
      ),
      const SynastryKootaScore(
        factor: 'Varna',
        score: 1,
        maxScore: 1,
        detail: 'Varna match',
      ),
      const SynastryKootaScore(
        factor: 'Vashya',
        score: 2,
        maxScore: 2,
        detail: 'Vashya match',
      ),
      const SynastryKootaScore(
        factor: 'Tara',
        score: 3,
        maxScore: 3,
        detail: 'Tara match',
      ),
      const SynastryKootaScore(
        factor: 'Graha Maitri',
        score: 5,
        maxScore: 5,
        detail: 'Graha Maitri match',
      ),
      const SynastryKootaScore(
        factor: 'Gana',
        score: 6,
        maxScore: 6,
        detail: 'Gana match',
      ),
    ]);

    expect(tester.takeException(), isNull);
  });
}

const _bhakoot = SynastryKootaScore(
  factor: 'Bhakoot',
  score: 5,
  maxScore: 7,
  detail: 'Compatible Bhakoot placement',
);

const _yoni = SynastryKootaScore(
  factor: 'Yoni',
  score: 4,
  maxScore: 4,
  detail: 'Perfect Yoni match',
);

Future<void> _pump(WidgetTester tester, List<SynastryKootaScore> scores) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SynastryReadingKootaPanel(scores: scores)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
