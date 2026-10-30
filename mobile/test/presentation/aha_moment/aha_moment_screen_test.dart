import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/aha_moment/aha_moment_screen.dart';
import 'package:astara/presentation/aha_moment/keys/aha_moment_key.dart';
import 'package:astara/presentation/onboarding/widgets/onboarding_page_indicator.dart';
import 'package:astara_markdown/astara_markdown.dart';

import 'package:astara/common/widgets/shimmer/app_shimmer.dart';
import '../../support/markdown_contrast.dart';
import '../../visual/ui_evidence_capture.dart';

const _signatures = [
  OnboardingSignature(
    id: 'career',
    insight:
        '## Your working life\n\n**Strengths**\n- Your **focus** helps.\n\n**Challenges**\n- Make room for rest.',
    question: 'How can I balance my goals?',
  ),
  OnboardingSignature(
    id: 'relationships',
    insight: 'You bring care to relationships.\nTake your time.',
    question: 'How do I connect with others?',
  ),
];

const _markdownEvidence = ValueKey<String>('ahaMoment.markdownEvidence');

void main() {
  setUpAll(() async {
    await loadUiEvidenceFonts();
    if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
      final loader = FontLoader('packages/astara_markdown/JetBrainsMono')
        ..addFont(
          File(
            'packages/astara_markdown/lib/fonts/JetBrainsMono-Regular.ttf',
          ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
        );
      await loader.load();
    }
  });

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('Continue advances slides before leaving the reading', (
    tester,
  ) async {
    var exits = 0;
    await tester.pumpWidget(
      _harness(
        onContinue: () async {
          exits++;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AhaMomentKey.continueButton));
    await tester.pumpAndSettle();
    expect(exits, 0);
    expect(
      find.byKey(AhaMomentKey.signatureCard('relationships')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(AhaMomentKey.continueButton));
    await tester.pumpAndSettle();
    expect(exits, 1);
  });

  testWidgets(
    'loading and unavailable reading preserve Continue and safe retry',
    (tester) async {
      var retries = 0;
      await tester.pumpWidget(_harness(signatures: const [], loading: true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester.widget(find.byKey(AhaMomentKey.loading)),
        isA<AppShimmerV2>(),
      );
      final shimmerSize = tester.getSize(find.byKey(AhaMomentKey.loading));
      expect(shimmerSize.width, greaterThan(0));
      expect(shimmerSize.height, greaterThan(0));
      expect(find.byKey(AhaMomentKey.continueButton), findsOneWidget);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _markdownEvidence,
          screen: 'first-glimpse',
          state: 'loading',
          locale: 'en',
          theme: 'western',
        ),
      );
      await tester.pumpWidget(
        _harness(
          signatures: const [],
          onRetry: () async {
            retries++;
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AhaMomentKey.emptyState), findsOneWidget);
      await tester.tap(find.byKey(AhaMomentKey.retryButton));
      expect(retries, 1);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _markdownEvidence,
          screen: 'first-glimpse',
          state: 'unavailable-retry',
          locale: 'en',
          theme: 'western',
        ),
      );
    },
  );

  testWidgets('renders response Markdown without the related question', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(AhaMomentKey.title)).data,
      'Your First Glimpse',
    );
    expect(
      tester
          .widget<Text>(find.byKey(AhaMomentKey.signatureTitle('career')))
          .data,
      'Your working life',
    );
    final content = tester.widget<AstaraMarkdown>(
      find.byKey(AhaMomentKey.signatureContent('career')),
    );
    expect(content.data, contains('**Strengths**'));
    expect(content.data, contains('**focus**'));
    expect(find.byKey(AhaMomentKey.signatureQuestion('career')), findsNothing);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _markdownEvidence,
        screen: 'first-glimpse',
        state: 'answer-only',
        locale: 'en',
        theme: 'western',
      ),
    );
  });

  testWidgets('nested Markdown remains dark ink on the parchment card', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        signatures: const [
          OnboardingSignature(
            id: 'contrast',
            insight:
                '## Your working life\n\n'
                'A [clear **direction**](https://example.com) and `focus`.\n\n'
                '> A _steady_ pace.\n\n'
                '| Theme | Practice |\n| --- | --- |\n| Care | **Rest** |',
            question: 'How can I make room for rest?',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    for (final background in [
      const Color(0xFFF7DEB6),
      const Color(0xFFF5E9D6),
    ]) {
      expectMarkdownContrast(
        tester,
        AhaMomentKey.signatureContent('contrast'),
        background: background,
        expectedTokens: const ['direction', 'focus', 'steady', 'Theme', 'Rest'],
      );
    }
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _markdownEvidence,
        screen: 'aha-signature',
        state: 'nested-markdown-parchment',
        locale: 'en',
        theme: 'western',
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('waits indefinitely for Continue and ignores duplicate taps', (
    tester,
  ) async {
    var completed = 0;
    final pending = Completer<void>();
    await tester.pumpWidget(
      _harness(
        signatures: [_signatures.first],
        onContinue: () {
          completed++;
          return pending.future;
        },
      ),
    );
    await tester.pump(const Duration(seconds: 4));
    expect(completed, 0);
    expect(find.byKey(AhaMomentKey.continueButton), findsOneWidget);
    await tester.tap(find.byKey(AhaMomentKey.continueButton));
    await tester.tap(find.byKey(AhaMomentKey.continueButton));
    await tester.pump();
    expect(completed, 1);
    pending.complete();
    await tester.pumpAndSettle();
  });

  testWidgets(
    'swipes cards in response order and renders plain text without Markdown',
    (tester) async {
      await tester.pumpWidget(_harness());
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(AhaMomentKey.carousel),
        const Offset(-400, 0),
      );
      await tester.pumpAndSettle();
      final content = tester.widget<Text>(
        find.byKey(AhaMomentKey.signatureContent('relationships')),
      );
      expect(content.data, _signatures.last.insight);
      expect(
        find.byKey(AhaMomentKey.signatureQuestion('relationships')),
        findsNothing,
      );
      expect(find.byKey(AhaMomentKey.continueButton), findsOneWidget);
    },
  );

  testWidgets('cards fill the available height for short and long content', (
    tester,
  ) async {
    final long = OnboardingSignature(
      id: 'long',
      insight: List.filled(80, 'A longer insight paragraph.').join('\n\n'),
      question: 'What can I learn?',
    );
    await tester.pumpWidget(_harness(signatures: [_signatures.last, long]));
    await tester.pumpAndSettle();

    final carousel = tester.getRect(find.byKey(AhaMomentKey.carousel));
    final shortCard = tester.getRect(
      find.byKey(AhaMomentKey.signatureCard('relationships')),
    );
    final continueBefore = tester.getRect(
      find.byKey(AhaMomentKey.continueButton),
    );
    expect(shortCard.height, closeTo(carousel.height - 40, 0.01));
    expect(shortCard.top, closeTo(carousel.top + 16, 0.01));

    await tester.drag(find.byKey(AhaMomentKey.carousel), const Offset(-400, 0));
    await tester.pumpAndSettle();
    final longCard = tester.getRect(
      find.byKey(AhaMomentKey.signatureCard('long')),
    );
    expect(longCard.height, closeTo(carousel.height - 40, 0.01));
    expect(
      tester.getRect(find.byKey(AhaMomentKey.continueButton)),
      continueBefore,
    );
    await tester.drag(
      find.byKey(AhaMomentKey.signatureScroll('long')),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AhaMomentKey.signatureQuestion('long')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('page indicator follows swipes in both directions', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    final indicator = find.byKey(AhaMomentKey.pageIndicator);
    final initial = tester.widget<OnboardingPageIndicator>(indicator);
    expect(initial.pageCount, 2);
    expect(initial.currentPage, 0);
    final continueBefore = tester.getRect(
      find.byKey(AhaMomentKey.continueButton),
    );

    await tester.drag(find.byKey(AhaMomentKey.carousel), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<OnboardingPageIndicator>(indicator).currentPage, 1);
    expect(
      tester.getRect(find.byKey(AhaMomentKey.continueButton)),
      continueBefore,
    );

    await tester.drag(find.byKey(AhaMomentKey.carousel), const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<OnboardingPageIndicator>(indicator).currentPage, 0);
  });

  for (final signatures in [
    const <OnboardingSignature>[],
    [_signatures.first],
  ]) {
    testWidgets('hides page indicator with ${signatures.length} cards', (
      tester,
    ) async {
      await tester.pumpWidget(_harness(signatures: signatures));
      await tester.pumpAndSettle();
      expect(find.byKey(AhaMomentKey.pageIndicator), findsNothing);
    });
  }

  testWidgets(
    'empty response has localized feedback rather than invented reading',
    (tester) async {
      await tester.pumpWidget(_harness(signatures: const []));
      await tester.pumpAndSettle();
      expect(find.byKey(AhaMomentKey.emptyState), findsOneWidget);
      expect(find.byKey(AhaMomentKey.content), findsNothing);
      expect(find.byKey(AhaMomentKey.continueButton), findsOneWidget);
    },
  );

  for (final insight in [
    '## A topic\n\nA plain paragraph.',
    'A **bold** observation.',
    '- A list item',
    '[A useful idea](https://example.com)',
    'A literal asterisk * without a pair.',
    'A plain account_name and 2 * 3 calculation.',
  ]) {
    testWidgets('selects the renderer for $insight', (tester) async {
      await tester.pumpWidget(
        _harness(
          signatures: [
            OnboardingSignature(
              id: 'format',
              insight: insight,
              question: 'What matters?',
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      final finder = find.byKey(AhaMomentKey.signatureContent('format'));
      if (insight.startsWith('A **') ||
          insight.startsWith('- ') ||
          insight.startsWith('[')) {
        expect(tester.widget(finder), isA<AstaraMarkdown>());
      } else {
        expect(tester.widget(finder), isA<Text>());
      }
    });
  }

  for (final size in [
    const Size(320, 568),
    const Size(844, 390),
    const Size(768, 1024),
  ]) {
    testWidgets(
      'long content stays scrollable with reachable Continue at $size',
      (tester) async {
        tester.view.physicalSize = size;
        final signature = OnboardingSignature(
          id: 'long',
          insight: List.filled(30, 'Long insight paragraph.').join('\n\n'),
          question: 'What can I learn?',
        );
        await tester.pumpWidget(
          _harness(
            signatures: [signature],
            textScaler: const TextScaler.linear(1.8),
            locale: const Locale('vi'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.drag(
          find.byKey(AhaMomentKey.signatureScroll('long')),
          const Offset(0, -400),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(AhaMomentKey.signatureQuestion('long')),
          findsNothing,
        );
        expect(
          find.byKey(AhaMomentKey.continueButton).hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Widget _harness({
  List<OnboardingSignature> signatures = _signatures,
  Future<void> Function()? onContinue,
  Future<void> Function()? onRetry,
  bool loading = false,
  TextScaler textScaler = TextScaler.noScaling,
  Locale locale = const Locale('en'),
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  minTextAdapt: true,
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: child!,
    ),
    home: RepaintBoundary(
      key: _markdownEvidence,
      child: AhaMomentScreen(
        signatures: signatures,
        loading: loading,
        onRetry: onRetry,
        onContinue: onContinue ?? () async {},
      ),
    ),
  ),
);
