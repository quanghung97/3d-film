import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/domain/synastry/entities/enums/koota_factor_enum.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_panel.dart';

import '../support/synastry_auth_bloc.dart';

/// F-07b Ashta Koota panel (Figma `2174:29853`): every factor as a compact
/// [SynastryReadingKootaRow] on the tab's own dark ground, straight off
/// [SynastryAshtaKoota.scores].
void main() {
  testWidgets('sits directly on the tab ground, with no card surface', (
    tester,
  ) async {
    await _pump(tester, [_bhakoot]);

    expect(find.byKey(SynastryKey.readingKootaPanel), findsOneWidget);
    // Figma `2174:29853` carries no fill or stroke: the rows read straight
    // off the dark screen ground rather than a parchment card.
    expect(find.byKey(AppDialogBgKey.surface), findsNothing);
  });

  testWidgets('renders one row per factor in the fixture, not a hardcoded '
      'sample', (tester) async {
    await _pump(tester, [_bhakoot, _yoni]);

    expect(find.byKey(SynastryKey.readingKootaRow('bhakoot')), findsOneWidget);
    expect(find.byKey(SynastryKey.readingKootaRow('yoni')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaRowScore('bhakoot')))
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
        vedicFactor: KootaFactorEnum.nadi,
        score: 8,
        maxScore: 8,
        detail: 'Full Nadi match',
      ),
      const SynastryKootaScore(
        vedicFactor: KootaFactorEnum.varna,
        score: 1,
        maxScore: 1,
        detail: 'Varna match',
      ),
      const SynastryKootaScore(
        vedicFactor: KootaFactorEnum.vashya,
        score: 2,
        maxScore: 2,
        detail: 'Vashya match',
      ),
      const SynastryKootaScore(
        vedicFactor: KootaFactorEnum.tara,
        score: 3,
        maxScore: 3,
        detail: 'Tara match',
      ),
      const SynastryKootaScore(
        vedicFactor: KootaFactorEnum.grahaMaitri,
        score: 5,
        maxScore: 5,
        detail: 'Graha Maitri match',
      ),
      const SynastryKootaScore(
        vedicFactor: KootaFactorEnum.gana,
        score: 6,
        maxScore: 6,
        detail: 'Gana match',
      ),
    ]);

    expect(tester.takeException(), isNull);
  });
}

const _bhakoot = SynastryKootaScore(
  vedicFactor: KootaFactorEnum.bhakoot,
  score: 5,
  maxScore: 7,
  detail: 'Compatible Bhakoot placement',
);

const _yoni = SynastryKootaScore(
  vedicFactor: KootaFactorEnum.yoni,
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
      builder: (_, _) => BlocProvider<AuthBloc>(
        create: (_) => SynastryAuthBloc(),
        child: MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SynastryReadingKootaPanel(scores: scores)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
