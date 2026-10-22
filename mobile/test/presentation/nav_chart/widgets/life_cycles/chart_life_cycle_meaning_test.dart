import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycles_section.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

import '../../../../support/fake_lifemap_chart_repository.dart';
import '../../../../support/markdown_contrast.dart';
import '../../../../visual/ui_evidence_capture.dart';

ChartLifePeriod _period({
  Map<String, String>? meaning,
  int start = 2020,
  List<ChartLifePeriod> children = const [],
}) => ChartLifePeriod(
  planet: AstrologyPlanet.venus,
  start: DateTime.utc(start),
  end: DateTime.utc(start + 10),
  meaning: meaning,
  children: children,
);

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('plain meaning is literal text above the compact Priest action', (
    tester,
  ) async {
    _viewport(tester);
    const prose = 'A steady rhythm costs \$5. Keep file_name and punctuation!';
    await _pumpMajor(
      tester,
      _harness([
        _period(meaning: {'en': prose}),
      ]),
    );
    await tester.pumpAndSettle();
    await _prepareCapture(tester);
    expect(find.byKey(ChartKey.cycleMeaningText), findsOneWidget);
    expect(_plain(tester), prose);
    expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsNothing);
    expect(
      tester.getBottomLeft(find.byKey(ChartKey.cycleMeaning)).dy,
      lessThan(tester.getTopLeft(find.byKey(ChartKey.cycleAskPriest)).dy),
    );
    final action = tester.getRect(find.byKey(ChartKey.cycleAskPriest));
    expect(action.center.dx, closeTo(195, .5));
    expect(action.width, lessThan(390));
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        ChartKey.cyclesEvidence,
        screen: 'chart-cycles',
        state: 'plain-meaning-single-period-both-arrows-hidden',
        locale: 'en',
        theme: 'western',
      ),
    );
  });

  for (final source in [
    '**Focus** and *rest*',
    '# Focus\n\nA useful paragraph.',
    '> Focus with a [reference](https://example.com).',
    '- Focus\n- Rest',
    '`Focus`\n\n```text\nRest\n```',
    '| Focus | Rest |\n| --- | --- |\n| Now | Later |',
    r'Focus with \(x + y\) and [1].',
    '~~Focus~~ and <u>rest</u>',
  ]) {
    testWidgets('supported formatted meaning uses dark Markdown: $source', (
      tester,
    ) async {
      _viewport(tester);
      await _pumpMajor(
        tester,
        _harness([
          _period(meaning: {'en': source}),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsOneWidget);
      expect(
        tester
            .widget<LifelightMarkdown>(
              find.byKey(ChartKey.cycleMeaningMarkdown),
            )
            .data,
        source,
      );
      expect(find.byKey(ChartKey.cycleMeaningText), findsNothing);
      final context = tester.element(find.byKey(ChartKey.cycleMeaning));
      expectMarkdownContrast(
        tester,
        ChartKey.cycleMeaningMarkdown,
        background: context.appColors.bg.scaffold,
        expectedTokens: const ['Focus'],
      );
      expect(tester.takeException(), isNull);
      if (source == '**Focus** and *rest*') {
        await _prepareCapture(tester);
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            ChartKey.cyclesEvidence,
            screen: 'chart-cycles',
            state: 'markdown-meaning-single-period-both-arrows-hidden',
            locale: 'en',
            theme: 'western',
          ),
        );
      }
    });
  }

  for (final meaning in <Map<String, String>?>[
    null,
    {},
    {'en': ''},
    {'en': ' \n '},
  ]) {
    testWidgets('absent or blank meaning leaves no extra section: $meaning', (
      tester,
    ) async {
      _viewport(tester);
      await _pumpMajor(tester, _harness([_period(meaning: meaning)]));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cycleMeaning), findsNothing);
      expect(find.byKey(ChartKey.cycleAskPriest), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(ChartKey.cycleAskPriest)).dy -
            tester.getBottomLeft(find.byKey(ChartKey.cycleSummary)).dy,
        closeTo(18, .01),
      );
    });
  }

  testWidgets(
    'meaning follows live page motion and endpoint arrows before settling',
    (tester) async {
      _viewport(tester);
      await _pumpMajor(
        tester,
        _harness([
          _period(meaning: {'en': 'First meaning.'}),
          _period(start: 2030, meaning: {'en': 'Second meaning.'}),
        ]),
      );
      await tester.pumpAndSettle();
      await _prepareCapture(tester);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          ChartKey.cyclesEvidence,
          screen: 'life-cycles',
          state: 'after-live-description-before-swipe',
          locale: 'en',
          theme: 'western',
        ),
      );
      final meaningStart = tester.getTopLeft(find.byKey(ChartKey.cycleMeaning));
      final datesStart = tester.getTopLeft(
        find.byKey(ChartKey.cycleSummaryDates),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(ChartKey.cyclesTimeline)),
      );
      await gesture.moveBy(const Offset(-20, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();
      expect(_plain(tester), 'First meaning.');
      final meaningDelta =
          tester.getTopLeft(find.byKey(ChartKey.cycleMeaning)).dx -
          meaningStart.dx;
      expect(meaningDelta, lessThan(0));
      expect(
        meaningDelta,
        closeTo(
          tester.getTopLeft(find.byKey(ChartKey.cycleSummaryDates)).dx -
              datesStart.dx,
          .01,
        ),
      );
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          ChartKey.cyclesEvidence,
          screen: 'life-cycles',
          state: 'after-live-description-mid-swipe',
          locale: 'en',
          theme: 'western',
        ),
      );
      await gesture.moveBy(const Offset(-70, 0));
      await tester.pump();
      expect(_plain(tester), 'Second meaning.');
      expect(find.byKey(ChartKey.cyclePrevious), findsOneWidget);
      expect(find.byKey(ChartKey.cycleNext), findsNothing);
      await gesture.moveBy(const Offset(130, 0));
      await tester.pump();
      expect(_plain(tester), 'First meaning.');
      expect(find.byKey(ChartKey.cyclePrevious), findsNothing);
      expect(find.byKey(ChartKey.cycleNext), findsOneWidget);
      await gesture.moveBy(const Offset(-190, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_plain(tester), 'Second meaning.');
      expect(find.byKey(ChartKey.cycleNext), findsNothing);
    },
  );

  testWidgets('live description geometry adapts on the same mounted resize', (
    tester,
  ) async {
    _viewport(tester);
    await _pumpMajor(
      tester,
      _harness([
        _period(meaning: {'en': 'First meaning.'}),
        _period(start: 2030, meaning: {'en': 'Second meaning.'}),
      ]),
    );
    await tester.pumpAndSettle();
    for (final size in [
      const Size(320, 640),
      const Size(844, 390),
      const Size(1024, 768),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(_plain(tester), 'First meaning.');
      final context = tester.element(find.byKey(ChartKey.cycleMeaning));
      expect(
        tester.getTopLeft(find.byKey(ChartKey.cycleMeaning)).dy -
            tester.getBottomLeft(find.byKey(ChartKey.cycleSummary)).dy,
        closeTo(context.h(18), .01),
      );
      final start = tester.getTopLeft(find.byKey(ChartKey.cycleMeaning));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(ChartKey.cyclesTimeline)),
      );
      await gesture.moveBy(const Offset(-20, 0));
      await tester.pump();
      await gesture.moveBy(Offset(-size.width / 8, 0));
      await tester.pump();
      final page = tester
          .widget<PageView>(find.byKey(ChartKey.cyclesTimeline))
          .controller!
          .page!;
      expect(
        tester.getTopLeft(find.byKey(ChartKey.cycleMeaning)).dx - start.dx,
        closeTo(-context.w(24) * page, .01),
      );
      await gesture.moveBy(Offset(size.width / 8, 0));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  for (final formatted in [false, true]) {
    testWidgets(
      'meaning is centered and inset during both swipe directions formatted=$formatted',
      (tester) async {
        _viewport(tester);
        final text = formatted ? '**Centered** meaning.' : 'Centered meaning.';
        await _pumpMajor(
          tester,
          _harness([
            for (final start in [2010, 2020, 2030])
              _period(start: start, meaning: {'en': text}),
          ]),
        );
        await tester.pumpAndSettle();
        await _prepareCapture(tester);
        final key = formatted
            ? ChartKey.cycleMeaningMarkdown
            : ChartKey.cycleMeaningText;
        final finder = find.byKey(key);
        if (formatted) {
          expect(
            tester.widget<LifelightMarkdown>(finder).textAlign,
            TextAlign.center,
          );
        } else {
          expect(tester.widget<Text>(finder).textAlign, TextAlign.center);
        }
        final viewport = tester.getRect(find.byKey(ChartKey.cyclesTimeline));
        void expectRenderedTextCentered() {
          final paragraphs = <RenderParagraph>[];
          void visit(RenderObject object) {
            if (object is RenderParagraph) paragraphs.add(object);
            object.visitChildren(visit);
          }

          visit(tester.renderObject(finder));
          expect(paragraphs, isNotEmpty);
          for (final paragraph in paragraphs) {
            final boxes = paragraph.getBoxesForSelection(
              TextSelection(
                baseOffset: 0,
                extentOffset: paragraph.text.toPlainText().length,
              ),
            );
            expect(boxes, isNotEmpty);
            final inkLeft = boxes
                .map((box) => box.left)
                .reduce((a, b) => a < b ? a : b);
            final inkRight = boxes
                .map((box) => box.right)
                .reduce((a, b) => a > b ? a : b);
            final inkCenter = paragraph
                .localToGlobal(Offset((inkLeft + inkRight) / 2, 0))
                .dx;
            expect(inkCenter, closeTo(tester.getCenter(finder).dx, 1));
          }
        }

        expectRenderedTextCentered();
        void expectInset() {
          final rect = tester.getRect(finder);
          expect(rect.left, greaterThanOrEqualTo(viewport.left + 12.w - .01));
          expect(rect.right, lessThanOrEqualTo(viewport.right - 12.w + .01));
        }

        expect(tester.getCenter(finder).dx, closeTo(viewport.center.dx, .01));
        expectInset();
        for (final direction in [-1.0, 1.0]) {
          final gesture = await tester.startGesture(
            tester.getCenter(find.byKey(ChartKey.cyclesTimeline)),
          );
          await gesture.moveBy(Offset(20 * direction, 0));
          await tester.pump();
          await gesture.moveBy(Offset(65 * direction, 0));
          await tester.pump();
          expectInset();
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              ChartKey.cyclesEvidence,
              screen: 'life-cycles',
              state:
                  'after-centered-${formatted ? 'markdown' : 'plain'}-${direction < 0 ? 'left' : 'right'}-swipe',
              locale: 'en',
              theme: 'western',
            ),
          );
          await gesture.moveBy(Offset(-65 * direction, 0));
          await tester.pump();
          await gesture.up();
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final source in [
    List.filled(12, 'A long centered explanation remains readable.').join(' '),
    '- **Centered** list item\n- Another centered item',
  ]) {
    testWidgets(
      'long or list meaning stays inset through either drag: ${source.substring(0, 10)}',
      (tester) async {
        _viewport(tester);
        await _pumpMajor(
          tester,
          _harness([
            for (final start in [2010, 2020, 2030])
              _period(start: start, meaning: {'en': source}),
          ]),
        );
        await tester.pumpAndSettle();
        final key = source.startsWith('-')
            ? ChartKey.cycleMeaningMarkdown
            : ChartKey.cycleMeaningText;
        final finder = find.byKey(key);
        final viewport = tester.getRect(find.byKey(ChartKey.cyclesTimeline));
        for (final direction in [-1.0, 1.0]) {
          final gesture = await tester.startGesture(
            tester.getCenter(find.byKey(ChartKey.cyclesTimeline)),
          );
          await gesture.moveBy(Offset(20 * direction, 0));
          await tester.pump();
          await gesture.moveBy(Offset(95 * direction, 0));
          await tester.pump();
          final rect = tester.getRect(finder);
          expect(rect.left, greaterThan(viewport.left));
          expect(rect.right, lessThan(viewport.right));
          if (source.startsWith('-')) {
            final paragraphs = <RenderParagraph>[];
            void visit(RenderObject object) {
              if (object is RenderParagraph) paragraphs.add(object);
              object.visitChildren(visit);
            }

            visit(tester.renderObject(finder));
            expect(paragraphs, isNotEmpty);
            for (final paragraph in paragraphs) {
              expect(paragraph.textAlign, TextAlign.center);
            }
          }
          await gesture.moveBy(Offset(-95 * direction, 0));
          await tester.pump();
          await gesture.up();
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('multiblock Vietnamese meaning centers every rendered paragraph', (
    tester,
  ) async {
    _viewport(tester, size: const Size(430, 932));
    const source =
        '**Định hướng của chu kỳ**\n\nDành thời gian cho những lựa chọn có ý nghĩa.\n\n- Lắng nghe nhu cầu của bạn.\n- Giữ nhịp sinh hoạt phù hợp.';
    await _pumpMajor(
      tester,
      _harness([
        _period(meaning: {'vi': source}),
      ], locale: const Locale('vi')),
    );
    await tester.pumpAndSettle();
    await _prepareCapture(tester);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        ChartKey.cyclesEvidence,
        screen: 'life-cycles',
        state: 'after-centered-multiblock-vietnamese',
        locale: 'vi',
        theme: 'western',
      ),
    );
    final finder = find.byKey(ChartKey.cycleMeaningMarkdown);
    final paragraphs = <RenderParagraph>[];
    void visit(RenderObject object) {
      if (object is RenderParagraph) paragraphs.add(object);
      object.visitChildren(visit);
    }

    visit(tester.renderObject(finder));
    final center = tester.getCenter(finder).dx;
    expect(paragraphs.length, greaterThan(1));
    for (final paragraph in paragraphs) {
      final plain = paragraph.text.toPlainText();
      for (final line in [
        'Định hướng của chu kỳ',
        'Dành thời gian cho những lựa chọn có ý nghĩa.',
        'Lắng nghe nhu cầu của bạn.',
        'Giữ nhịp sinh hoạt phù hợp.',
      ]) {
        final start = plain.indexOf(line);
        if (start < 0) continue;
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: start + line.length),
        );
        expect(boxes, isNotEmpty);
        final left = boxes
            .map((box) => box.left)
            .reduce((a, b) => a < b ? a : b);
        final right = boxes
            .map((box) => box.right)
            .reduce((a, b) => a > b ? a : b);
        expect(paragraph.textAlign, TextAlign.center, reason: line);
        if (line == 'Định hướng của chu kỳ') {
          expect(
            paragraph.localToGlobal(Offset((left + right) / 2, 0)).dx,
            closeTo(center, 1),
            reason: line,
          );
        }
        // List text is centered within its content box, beside the marker.
        if (line.startsWith('Lắng') || line.startsWith('Giữ')) {
          expect(
            (left + right) / 2,
            closeTo(paragraph.size.width / 2, paragraph.text.style!.fontSize!),
            reason: line,
          );
        }
      }
    }
  });

  testWidgets('UI locale wins when both translations are returned', (
    tester,
  ) async {
    _viewport(tester);
    final items = [
      _period(meaning: {'en': 'English meaning.', 'vi': 'Ý nghĩa tiếng Việt.'}),
    ];
    final repository = FakeLifeMapChartRepository(
      chart: WesternPartnerChartResult(lifePeriods: items),
    );
    await _pumpMajor(tester, _harness(items, repository: repository));
    await tester.pumpAndSettle();
    expect(_plain(tester), 'English meaning.');
    await _pumpMajor(
      tester,
      _harness(items, repository: repository, locale: const Locale('vi')),
    );
    await tester.pumpAndSettle();
    expect(_plain(tester), 'Ý nghĩa tiếng Việt.');
    expect(
      tester.widget<Text>(find.byKey(ChartKey.cycleSummaryYears)).data,
      '2020–2030',
    );
  });

  for (final locale in [const Locale('en'), const Locale('vi')]) {
    testWidgets(
      'missing ${locale.languageCode} meaning hides other-language text',
      (tester) async {
        _viewport(tester);
        final otherLanguage = locale.languageCode == 'en' ? 'vi' : 'en';
        await _pumpMajor(
          tester,
          _harness([
            _period(meaning: {otherLanguage: 'Wrong-language meaning.'}),
          ], locale: locale),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(ChartKey.cycleMeaning), findsNothing);
        expect(find.byKey(ChartKey.cycleMeaningText), findsNothing);
        expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsNothing);
        expect(find.byKey(ChartKey.cycleAskPriest), findsOneWidget);
        await _prepareCapture(tester);
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            ChartKey.cyclesEvidence,
            screen: 'chart-cycles',
            state: 'after-missing-current-language-meaning-hidden',
            locale: locale.languageCode,
            theme: 'western',
          ),
        );
      },
    );
  }

  testWidgets(
    'blank current-language meaning does not expose another language',
    (tester) async {
      _viewport(tester);
      await _pumpMajor(
        tester,
        _harness([
          _period(meaning: {'en': ' \n ', 'vi': 'Wrong-language meaning.'}),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cycleMeaning), findsNothing);
      expect(find.byKey(ChartKey.cycleAskPriest), findsOneWidget);
    },
  );

  testWidgets('Markdown meaning remains readable with the Vedic app theme', (
    tester,
  ) async {
    _viewport(tester);
    await _pumpMajor(
      tester,
      _harness(
        [
          _period(meaning: {'vi': '**Chú tâm** và nghỉ ngơi.'}),
        ],
        locale: const Locale('vi'),
        vedicTheme: true,
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byKey(ChartKey.cycleMeaning));
    expectMarkdownContrast(
      tester,
      ChartKey.cycleMeaningMarkdown,
      background: context.appColors.bg.scaffold,
      expectedTokens: const ['Chú tâm', 'nghỉ ngơi'],
    );
  });

  testWidgets('refresh replaces meaning for the same stable period identity', (
    tester,
  ) async {
    _viewport(tester);
    final repository = FakeLifeMapChartRepository(
      chart: WesternPartnerChartResult(
        lifePeriods: [
          _period(meaning: {'en': '**Original** meaning.'}),
        ],
      ),
    );
    await _pumpMajor(tester, _harness(const [], repository: repository));
    await tester.pumpAndSettle();
    final bloc = tester
        .element(find.byKey(ChartKey.cyclesSection))
        .read<LifeMapChartBloc>();
    repository.chart = WesternPartnerChartResult(
      lifePeriods: [
        _period(meaning: {'en': 'Updated plain meaning.'}),
      ],
    );
    bloc.add(const LifeMapChartEvent.refreshed());
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cycleMeaningText), findsOneWidget);
    expect(_plain(tester), 'Updated plain meaning.');
    expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(ChartKey.cycleSummaryYears)).data,
      '2020–2030',
    );
  });

  testWidgets(
    'settled period and tier selection replace rather than leak meaning',
    (tester) async {
      _viewport(tester);
      final major = _period(
        meaning: {'en': '**Major** focus.'},
        children: [
          _period(meaning: {'en': 'Sub-period focus.'}),
        ],
      );
      final repository =
          FakeLifeMapChartRepository(
              chart: VedicPartnerChartResult(
                lifePeriods: [major, _period(start: 2030)],
              ),
            )
            ..minorPeriods = [
              _period(meaning: {'en': '**Minor** focus.'}),
            ];
      await _pumpMajor(tester, _harness([major], repository: repository));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsOneWidget);
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cycleMeaning), findsNothing);
      await tester.tap(find.byKey(ChartKey.cyclePrevious));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
      await tester.pumpAndSettle();
      expect(_plain(tester), 'Sub-period focus.');
      await tester.tap(find.byKey(ChartKey.cycleTab('praty')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<LifelightMarkdown>(
              find.byKey(ChartKey.cycleMeaningMarkdown),
            )
            .data,
        '**Minor** focus.',
      );
      await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<LifelightMarkdown>(
              find.byKey(ChartKey.cycleMeaningMarkdown),
            )
            .data,
        '**Major** focus.',
      );
      expect(repository.minorRequests, hasLength(1));
    },
  );

  for (final size in [
    const Size(320, 640),
    const Size(390, 844),
    const Size(844, 390),
    const Size(1024, 768),
  ]) {
    testWidgets('long Markdown fits ${size.width} at large text scale', (
      tester,
    ) async {
      _viewport(tester, size: size);
      final content = List.filled(
        8,
        'Giữ **chú tâm**, lắng nghe và quan sát nhịp sống.',
      ).join('\n\n');
      await _pumpMajor(
        tester,
        _harness(
          [
            _period(meaning: {'vi': content}),
          ],
          locale: const Locale('vi'),
          textScaler: const TextScaler.linear(1.8),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsOneWidget);
      expect(
        tester.getSize(find.byKey(ChartKey.cycleMeaning)).width,
        lessThanOrEqualTo(size.width),
      );
      await tester.ensureVisible(find.byKey(ChartKey.cycleAskPriest));
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(find.byKey(ChartKey.cycleAskPriest)).dy,
        lessThanOrEqualTo(size.height),
      );
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _pumpMajor(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
}

Future<void> _prepareCapture(WidgetTester tester) async {
  if (!const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) return;
  final context = tester.element(find.byKey(ChartKey.cyclesSection));
  await tester.runAsync(
    () => Future.wait([
      precacheImage(
        Assets.images.imageJournalButtonOrnateBg.provider(),
        context,
      ),
      for (final asset in Assets.images.transitOrbit.values)
        precacheImage(asset.provider(), context),
      precacheImage(
        Assets.images.lifeCycles.centerHaloBackground.provider(),
        context,
      ),
      precacheImage(
        Assets.images.lifeCycles.centerHaloGlow.provider(),
        context,
      ),
      precacheImage(Assets.images.lifeCycles.sideHalo.provider(), context),
    ]),
  );
  await tester.pumpAndSettle();
}

String _plain(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(ChartKey.cycleMeaningText)).data!;

Widget _harness(
  List<ChartLifePeriod> periods, {
  FakeLifeMapChartRepository? repository,
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
  bool vedicTheme = false,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  minTextAdapt: true,
  autoRebuild: false,
  builder: (_, _) => MaterialApp(
    theme: vedicTheme ? AppTheme.vedic : AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: Scaffold(
          backgroundColor: context.appColors.bg.scaffold,
          body: RepaintBoundary(
            key: ChartKey.cyclesEvidence,
            child: ColoredBox(
              color: context.appColors.bg.scaffold,
              child: SingleChildScrollView(
                child: ChartLifeCyclesSection(
                  createChartBloc: () => LifeMapChartBloc(
                    repository ??
                        FakeLifeMapChartRepository(
                          chart: WesternPartnerChartResult(
                            lifePeriods: periods,
                          ),
                        ),
                  ),
                  now: () => DateTime(2026, 6, 15),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void _viewport(WidgetTester tester, {Size size = const Size(390, 844)}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
