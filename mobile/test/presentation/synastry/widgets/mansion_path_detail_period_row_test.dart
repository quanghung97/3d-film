import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/mansions_path_detail_sheet.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';
import '../../../support/markdown_contrast.dart';
import '../../../visual/ui_evidence_capture.dart';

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
  setUpAll(() async {
    await loadUiEvidenceFonts();
    if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
      final loader = FontLoader('packages/lifelight_markdown/JetBrainsMono')
        ..addFont(
          File(
            'packages/lifelight_markdown/lib/fonts/JetBrainsMono-Regular.ttf',
          ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
        );
      await loader.load();
    }
  });

  testWidgets('localizes all six rulers in marker and year sheets', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final yearView in [false, true]) {
      for (final locale in const [Locale('vi'), Locale('en'), Locale('vi')]) {
        await _pump(
          tester,
          meaning: _vietnameseMeaning,
          locale: locale,
          yearView: yearView,
        );
        final l10n = await AppLocalizations.delegate.load(locale);
        final rulers = tester.widget<Text>(
          find.byKey(SynastryKey.readingDashaSheetLords(_date)),
        );
        expect(
          rulers.textSpan!.toPlainText(),
          'A: ${l10n.synastryDashaLevelMajor}: ${l10n.astrologyPlanetJupiter} - '
          '${l10n.synastryDashaLevelSub}: ${l10n.astrologyPlanetVenus} - '
          '${l10n.synastryDashaLevelSubSub}: ${l10n.astrologyPlanetMercury}\n'
          'B: ${l10n.synastryDashaLevelMajor}: ${l10n.astrologyPlanetSaturn} - '
          '${l10n.synastryDashaLevelSub}: ${l10n.astrologyPlanetMars} - '
          '${l10n.synastryDashaLevelSubSub}: ${l10n.astrologyPlanetVenus}',
        );
        expect(tester.takeException(), isNull);
        if (locale.languageCode == 'vi') {
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              SynastryKey.readingDashaSheetEvidence,
              screen: 'synastry-journey',
              state: yearView ? 'localized-year' : 'localized-marker',
              locale: 'vi',
              theme: 'western',
            ),
          );
        }
      }
    }
  });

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

  testWidgets(
    'renders formatted meaning before the event details in both sheet views',
    (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const source =
          '**Clear requests** help both of you.\n\n- Listen with *care*.\n- Make time for [a conversation](https://example.com).';
      for (final yearView in [false, true]) {
        await _pump(tester, meaning: source, yearView: yearView);
        final renderer = find.byKey(
          SynastryKey.readingDashaSheetMeaningMarkdown(_date),
        );
        expect(renderer, findsOneWidget);
        expect(tester.widget<LifelightMarkdown>(renderer).data, source);
        final event = find.byKey(
          SynastryKey.readingDashaSheetEvent(
            _date,
            '2027-01-02T00:00:00Z',
            kind: 'ingress',
            planet: 'Jupiter',
          ),
        );
        expect(tester.widget<Text>(event).data, 'A separate transit event.');
        expect(
          tester.getBottomLeft(renderer).dy,
          lessThan(tester.getTopLeft(event).dy),
        );
        expectMarkdownContrast(
          tester,
          SynastryKey.readingDashaSheetMeaningMarkdown(_date),
          background: const Color(0xFFF7DEB6),
          expectedTokens: const ['Clear requests', 'care', 'a conversation'],
        );
        expect(tester.takeException(), isNull);
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            SynastryKey.readingDashaSheetEvidence,
            screen: 'mansions-path-detail',
            state: yearView
                ? 'year-markdown-meaning'
                : 'marker-markdown-meaning',
            locale: 'en',
            theme: 'western',
          ),
        );
      }
    },
  );

  testWidgets('updated meaning changes from Markdown back to literal text', (
    tester,
  ) async {
    await _pump(tester, meaning: '**Shared focus**');
    expect(
      find.byKey(SynastryKey.readingDashaSheetMeaningMarkdown(_date)),
      findsOneWidget,
    );
    const prose = r'Keep file_name, a $5 budget, and everyday punctuation.';
    await _pump(tester, meaning: prose);
    expect(
      find.byKey(SynastryKey.readingDashaSheetMeaningMarkdown(_date)),
      findsNothing,
    );
    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingDashaSheetMeaning(_date)))
          .data,
      prose,
    );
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

  for (final size in [
    const Size(320, 720),
    const Size(390, 844),
    const Size(844, 390),
    const Size(768, 1024),
  ]) {
    testWidgets('long Markdown meaning scrolls without overflow at $size', (
      tester,
    ) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final source = List.filled(
        8,
        '**Lắng nghe** và chia sẻ với *sự quan tâm*.',
      ).join('\n\n');
      await _pump(
        tester,
        meaning: source,
        locale: const Locale('vi'),
        textScale: size.height < 500 ? 1 : 1.8,
      );
      final renderer = find.byKey(
        SynastryKey.readingDashaSheetMeaningMarkdown(_date),
      );
      expect(renderer, findsOneWidget);
      expect(tester.getRect(renderer).right, lessThanOrEqualTo(size.width));
      final event = find.byKey(
        SynastryKey.readingDashaSheetEvent(
          _date,
          '2027-01-02T00:00:00Z',
          kind: 'ingress',
          planet: 'Jupiter',
        ),
      );
      await tester.ensureVisible(event);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(event).dy, lessThanOrEqualTo(size.height));
      expect(tester.takeException(), isNull);
      if (size.width == 320) {
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            SynastryKey.readingDashaSheetEvidence,
            screen: 'mansions-path-detail',
            state: 'markdown-large-text-scrolled',
            locale: 'vi',
            theme: 'western',
          ),
        );
      }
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
            SynastryKey.readingDashaSheetEvidence,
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
  bool yearView = false,
}) async {
  final point = SynastryDashaPoint(
    startDate: _date,
    endDate: '2027-03-31',
    representativeDate: _date,
    mahaLordA: AstrologyPlanet.jupiter,
    antarLordA: AstrologyPlanet.venus,
    pratyantarLordA: AstrologyPlanet.mercury,
    mahaLordB: AstrologyPlanet.saturn,
    antarLordB: AstrologyPlanet.mars,
    pratyantarLordB: AstrologyPlanet.venus,
    tag: SynastryDashaTag.supportive,
    score: 0.8,
    meaning: meaning,
    events: const [
      SynastryDashaEvent(
        kind: SynastryDashaEventKind.ingress,
        planet: 'Jupiter',
        occursAtUtc: '2027-01-02T00:00:00Z',
        detail: 'A separate transit event.',
      ),
    ],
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
          key: SynastryKey.readingDashaSheetEvidence,
          child: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: MansionsPathDetailSheet(
                timeline: timeline,
                points: yearView ? null : [point],
                year: yearView ? 2027 : null,
                onClose: () {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
    final context = tester.element(
      find.byKey(SynastryKey.readingDashaDetailSheet),
    );
    await tester.runAsync(
      () => Future.wait([
        precacheImage(
          Assets.images.notificationDetailParchmentBackground.provider(),
          context,
        ),
        precacheImage(
          Assets.images.notificationDetailRibbonBanner.provider(),
          context,
        ),
        precacheImage(
          Assets.images.synastry.imageSynastryDashaSupportive.provider(),
          context,
        ),
      ]),
    );
    await tester.pumpAndSettle();
  }
}
