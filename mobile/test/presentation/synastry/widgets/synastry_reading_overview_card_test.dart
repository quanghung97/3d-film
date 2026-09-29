import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_overview_card.dart';

import '../support/synastry_auth_bloc.dart';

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

  testWidgets('renders the narrative inside the overview card', (tester) async {
    await _pump(
      tester,
      _differingSigns,
      partnerName: 'Hoang',
      resultText: 'A settled reading paragraph.',
    );

    expect(
      find.descendant(
        of: find.byKey(SynastryKey.readingOverviewCard),
        matching: find.byKey(SynastryKey.readingNarrative),
      ),
      findsOneWidget,
      reason: 'Figma hosts the narrative inside this parchment card',
    );
  });

  testWidgets('the narrative body stays dark on the light parchment card', (
    tester,
  ) async {
    await _pump(
      tester,
      _differingSigns,
      partnerName: 'Hoang',
      resultText: 'A settled reading paragraph.',
    );

    final markdown = tester.widget<AppStreamingMarkdownV2>(
      find.byKey(SynastryKey.readingNarrative),
    );
    final body = markdown.bodyStyle?.color;

    expect(body, isNotNull);
    expect(
      body!.computeLuminance(),
      lessThan(0.3),
      reason:
          'the parchment surface needs dark text, the inverse of the tab '
          'ground the dark narrative surface renders on',
    );
  });

  testWidgets('a settled reading shows resultText when not streaming', (
    tester,
  ) async {
    await _pumpStreaming(
      tester,
      _differingSigns,
      partnerName: 'Hoang',
      resultText: 'The settled full narrative.',
    );

    final markdown = tester.widget<AppStreamingMarkdownV2>(
      find.byKey(SynastryKey.readingNarrative),
    );

    expect(markdown.text, 'The settled full narrative.');
  });

  testWidgets('a live stream shows streamedText while still streaming', (
    tester,
  ) async {
    await _pumpStreaming(
      tester,
      _differingSigns,
      partnerName: 'Hoang',
      resultText: 'The eventual settled narrative.',
      streamedText: 'Partial live delta',
      isStreaming: true,
    );

    final markdown = tester.widget<AppStreamingMarkdownV2>(
      find.byKey(SynastryKey.readingNarrative),
    );

    expect(markdown.text, 'Partial live delta');
  });

  testWidgets('a dropped stream falls back to the settled resultText, not the '
      'stale partial stream', (tester) async {
    await _pumpStreaming(
      tester,
      _differingSigns,
      partnerName: 'Hoang',
      resultText: 'The settled full narrative.',
      streamedText: 'Partial text left over from before the drop',
    );

    final markdown = tester.widget<AppStreamingMarkdownV2>(
      find.byKey(SynastryKey.readingNarrative),
    );

    expect(markdown.text, 'The settled full narrative.');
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

  testWidgets('the streaming indicator is legible on the light parchment', (
    tester,
  ) async {
    // `AppStreamingMarkdownV2` defaults `indicatorColor` to
    // `text.base.white`, which is right for the dark narrative surface and
    // invisible on this card's parchment. `home_life_map_domain_content.dart`
    // — the same SSE-into-parchment pattern — passes `text.onPrimary` for
    // exactly this reason.
    await _pumpStreaming(
      tester,
      _differingSigns,
      partnerName: 'Hoang',
      streamedText: 'The reading is still arriving',
      isStreaming: true,
    );

    final markdown = tester.widget<AppStreamingMarkdownV2>(
      find.byKey(SynastryKey.readingNarrative),
    );

    expect(
      markdown.indicatorColor,
      isNotNull,
      reason: 'the default white indicator is invisible on parchment',
    );
    expect(
      markdown.indicatorColor!.computeLuminance(),
      lessThan(0.5),
      reason: 'the dots must be dark on this light surface',
    );
  });

  testWidgets('the corner sparkle never overlaps the narrative text', (
    tester,
  ) async {
    // Figma sizes this card to its fixed sample (358x345) and lets the
    // sparkle hang off the bottom edge. A real narrative makes the card
    // taller, and the sparkle is pinned to whatever the bottom becomes — so
    // without reserved space it drifts up behind the streamed text. The home
    // LifeMap card, the same SSE-into-parchment pattern, reserves
    // `bottom: 104.h` for exactly this reason.
    // The real screen hosts this card inside a scroll view, where it is free
    // to grow with its narrative. A bare `Scaffold` body would instead clamp
    // it to the viewport and overflow, which would test the harness rather
    // than the card.
    await _pumpUnbounded(
      tester,
      _differingSigns,
      partnerName: 'Hoang',
      resultText: List.generate(
        12,
        (i) => 'Sentence $i of a long settled compatibility narrative.',
      ).join(' '),
    );

    final sparkle = tester.getRect(
      find.byKey(SynastryKey.readingOverviewSparkle),
    );
    final narrative = tester.getRect(find.byKey(SynastryKey.readingNarrative));

    expect(
      sparkle.top,
      greaterThanOrEqualTo(narrative.bottom),
      reason: 'the sparkle must sit below the narrative, not behind its tail',
    );
  });
}

const _differingSigns = SynastryLagnaComparison(
  signA: ZodiacSign.leo,
  signB: ZodiacSign.scorpio,
  sameSign: false,
  lordRelationship: SynastryLordRelationship.friend,
);

const _sameSign = SynastryLagnaComparison(
  signA: ZodiacSign.leo,
  signB: ZodiacSign.leo,
  sameSign: true,
  lordRelationship: SynastryLordRelationship.same,
);

Future<void> _pump(
  WidgetTester tester,
  SynastryLagnaComparison lagnaComparison, {
  required String partnerName,
  String? resultText,
}) async {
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
          home: Scaffold(
            body: SynastryReadingOverviewCard(
              lagnaComparison: lagnaComparison,
              partnerName: partnerName,
              mode: AstrologyMode.western,
              resultText: resultText,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Like [_pump], but for `isStreaming: true` scenarios: [AppStreamingMarkdownV2]
/// runs a repeating caret/dots animation while streaming, so a bounded
/// `pump()` is used instead of `pumpAndSettle()`, which would never settle.
Future<void> _pumpStreaming(
  WidgetTester tester,
  SynastryLagnaComparison lagnaComparison, {
  required String partnerName,
  String? resultText,
  String? streamedText,
  bool isStreaming = false,
}) async {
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
          home: Scaffold(
            body: SynastryReadingOverviewCard(
              lagnaComparison: lagnaComparison,
              partnerName: partnerName,
              mode: AstrologyMode.western,
              resultText: resultText,
              streamedText: streamedText,
              isStreaming: isStreaming,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// Mounts the card the way the reading screen does — inside a scroll view, so
/// it can take its natural height instead of being clamped to the viewport.
Future<void> _pumpUnbounded(
  WidgetTester tester,
  SynastryLagnaComparison lagnaComparison, {
  required String partnerName,
  String? resultText,
}) async {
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
          home: Scaffold(
            body: SingleChildScrollView(
              child: SynastryReadingOverviewCard(
                lagnaComparison: lagnaComparison,
                partnerName: partnerName,
                mode: AstrologyMode.western,
                resultText: resultText,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
