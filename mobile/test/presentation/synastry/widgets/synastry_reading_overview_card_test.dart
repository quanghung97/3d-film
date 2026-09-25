import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_overview_card.dart';

/// F-07a synastry overview section (Figma `431:8206`): the Lagna
/// (Ascendant) comparison headline/supporting line, bound to
/// [SynastryLagnaComparison] and the resolved partner name.
void main() {
  testWidgets('renders the fixture\'s real signs and partner name, never '
      'the Figma sample', (tester) async {
    await _pump(tester, _differingSigns, partnerName: 'Hoang');

    expect(find.byKey(SynastryKey.readingOverviewLabel), findsOneWidget);

    final headline = tester
        .widget<Text>(find.byKey(SynastryKey.readingOverviewHeadline))
        .data!;
    expect(headline, contains('Leo'));
    expect(headline, contains('Scorpio'));
    expect(headline, contains('Hoang'));
    expect(
      headline,
      isNot(contains('Sư Tử')),
      reason: 'must never render the Figma sample sign',
    );

    final supportingLine = tester
        .widget<Text>(find.byKey(SynastryKey.readingOverviewSupportingLine))
        .data!;
    expect(supportingLine, contains('Hoang'));
    expect(
      supportingLine,
      isNot(contains('Minh Anh')),
      reason: 'must never render the Figma sample partner name',
    );
  });

  testWidgets('a differing lagna sign shows the lord relationship label', (
    tester,
  ) async {
    await _pump(tester, _differingSigns, partnerName: 'Hoang');

    final supportingLine = tester
        .widget<Text>(find.byKey(SynastryKey.readingOverviewSupportingLine))
        .data!;

    expect(supportingLine, contains('Friendly lords'));
  });

  testWidgets('a same lagna sign shows the same-sign label instead of a '
      'lord relationship', (tester) async {
    await _pump(tester, _sameSign, partnerName: 'Hoang');

    final supportingLine = tester
        .widget<Text>(find.byKey(SynastryKey.readingOverviewSupportingLine))
        .data!;

    expect(supportingLine, contains('Same Ascendant sign'));
    expect(
      supportingLine,
      isNot(contains('Friendly lords')),
      reason: 'sameSign must not fall through to the lord relationship label',
    );
  });

  testWidgets('the label, headline and supporting line stay dark on the '
      'light DialogBg surface', (tester) async {
    await _pump(tester, _differingSigns, partnerName: 'Hoang');

    final label = tester.widget<Text>(
      find.byKey(SynastryKey.readingOverviewLabel),
    );
    final headline = tester.widget<Text>(
      find.byKey(SynastryKey.readingOverviewHeadline),
    );
    final supportingLine = tester.widget<Text>(
      find.byKey(SynastryKey.readingOverviewSupportingLine),
    );

    for (final text in [label, headline, supportingLine]) {
      expect(
        text.style!.color!.computeLuminance(),
        lessThan(0.3),
        reason: 'DialogBg is a light surface, so its text has to be dark',
      );
    }
  });

  testWidgets('a long partner name does not overflow the card', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(
      tester,
      _differingSigns,
      partnerName:
          'A very long partner name meant to stress the headline '
          'and supporting line width inside this narrow card',
    );

    expect(tester.takeException(), isNull);
  });
}

const _differingSigns = SynastryLagnaComparison(
  signA: 'Leo',
  signB: 'Scorpio',
  sameSign: false,
  lordRelationship: SynastryLordRelationship.friend,
);

const _sameSign = SynastryLagnaComparison(
  signA: 'Leo',
  signB: 'Leo',
  sameSign: true,
  lordRelationship: SynastryLordRelationship.same,
);

Future<void> _pump(
  WidgetTester tester,
  SynastryLagnaComparison lagnaComparison, {
  required String partnerName,
}) async {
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
        home: Scaffold(
          body: SynastryReadingOverviewCard(
            lagnaComparison: lagnaComparison,
            partnerName: partnerName,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
