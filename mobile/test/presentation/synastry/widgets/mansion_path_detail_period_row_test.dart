import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/mansions_path_detail_sheet.dart';
import '../../../visual/ui_evidence_capture.dart';

const _captureBoundary = ValueKey<String>('synastryTimelineMeaning.evidence');
const _date = '2027-01-01';
const _englishMeaning =
    'With Mercury for A and Venus for B, their friendly link can help clear '
    'requests turn into care that is understood. The charts support Mercury '
    'in A and Venus in B, which may help translate intentions into consistent '
    'responses; overall, expressing needs and agreeing on a response may be easier.';
const _vietnameseMeaning =
    'Sao Thủy của A hợp với Sao Kim của B, nên hai bạn có thể nói rõ mong '
    'muốn và đáp lại sự quan tâm. Lá số nâng đỡ Sao Thủy của A và Sao Kim '
    'của B, giúp thiện chí dễ thành hành động đều đặn; nhìn chung hai bạn '
    'dễ phối hợp hơn.';

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('shows the exact server explanation below its period', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, meaning: _englishMeaning);

    final meaning = find.byKey(SynastryKey.readingDashaSheetMeaning(_date));
    expect(meaning, findsOneWidget);
    expect(tester.widget<Text>(meaning).data, _englishMeaning);
    expect(
      tester.getTopLeft(meaning).dy,
      greaterThan(
        tester
            .getBottomLeft(
              find.byKey(SynastryKey.readingDashaSheetPoint(_date)),
            )
            .dy,
      ),
    );
    expect(tester.getSemantics(meaning).label, _englishMeaning);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  for (final meaning in [null, '', ' \n\t ']) {
    testWidgets('hides an unavailable explanation ($meaning)', (tester) async {
      await _pump(tester, meaning: meaning);

      expect(
        find.byKey(SynastryKey.readingDashaSheetMeaning(_date)),
        findsNothing,
      );
      expect(
        find.byKey(SynastryKey.readingDashaSheetPoint(_date)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final (size, locale, textScale, meaning) in const [
    (Size(390, 844), Locale('en'), 1.0, _englishMeaning),
    (Size(320, 720), Locale('vi'), 1.5, _vietnameseMeaning),
    (Size(844, 390), Locale('en'), 1.0, _englishMeaning),
    (Size(768, 1024), Locale('vi'), 1.3, _vietnameseMeaning),
  ]) {
    testWidgets('wraps the localized explanation at $size and $textScale', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(
        tester,
        meaning: meaning,
        locale: locale,
        textScale: textScale,
      );

      final explanation = find.byKey(
        SynastryKey.readingDashaSheetMeaning(_date),
      );
      expect(explanation, findsOneWidget);
      final text = tester.widget<Text>(explanation);
      expect(text.data, meaning);
      expect(text.maxLines, isNull);
      expect(text.overflow, isNull);
      final bounds = tester.getRect(explanation);
      expect(bounds.left, greaterThanOrEqualTo(0));
      expect(bounds.right, lessThanOrEqualTo(size.width));
      expect(bounds.height, greaterThan(text.style!.fontSize! * textScale));
      expect(tester.takeException(), isNull);

      if (size.width <= 390) {
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            _captureBoundary,
            screen: 'mansions-path-detail',
            state: textScale > 1 ? 'meaning-large-text' : 'meaning',
            locale: locale.languageCode,
            theme: 'western',
          ),
        );
      }
    });
  }
}

Future<void> _pump(
  WidgetTester tester, {
  required String? meaning,
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  final point = SynastryDashaPoint(
    startDate: _date,
    endDate: '2027-03-31',
    representativeDate: _date,
    mahaLordA: 'Jupiter',
    antarLordA: 'Venus',
    pratyantarLordA: 'Mercury',
    mahaLordB: 'Saturn',
    antarLordB: 'Mars',
    pratyantarLordB: 'Venus',
    tag: SynastryDashaTag.supportive,
    score: 0.8,
    meaning: meaning,
    signals: const SynastryDashaSignals(
      relationship: '1',
      strength: '1',
      varga: '0',
    ),
  );
  final timeline = SynastryDashaTimeline(
    windowPreset: SynastryWindowPreset.threeYears,
    granularity: SynastryDashaGranularity.year,
    anchorDate: _date,
    from: '2026-01-01',
    to: '2028-01-01',
    points: [point],
  );
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: RepaintBoundary(
          key: _captureBoundary,
          child: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: MansionsPathDetailSheet(
                timeline: timeline,
                points: [point],
                onClose: () {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
