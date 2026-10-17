import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_overview_card.dart';

import '../../../support/markdown_contrast.dart';
import '../support/synastry_auth_bloc.dart';
import '../support/synastry_markdown_fixture.dart';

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

  testWidgets('sits directly on the tab ground, with no card surface', (
    tester,
  ) async {
    await _pump(tester, _differingSigns, partnerName: 'Hoang');

    // Figma `2174:29798` carries no fill or stroke: the overview reads
    // straight off the dark screen ground rather than a parchment card.
    expect(find.byKey(AppDialogBgKey.surface), findsNothing);
  });

  testWidgets('the label, headline and supporting line bind to the '
      'dark-surface white token', (tester) async {
    await _pump(tester, _differingSigns, partnerName: 'Hoang');

    final colors = AppTheme.western.extension<AppColors>()!;
    final label = tester.widget<Text>(
      find.byKey(SynastryKey.readingOverviewLabel),
    );
    final headline = tester.widget<Text>(
      find.byKey(SynastryKey.readingOverviewHeadline),
    );
    final supportingLine = tester.widget<Text>(
      find.byKey(SynastryKey.readingOverviewSupportingLine),
    );

    // Figma `2174:29800`/`2174:29802` bind this block to `tx-base-white`.
    for (final text in [label, headline, supportingLine]) {
      expect(text.style!.color, colors.text.base.white);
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

  testWidgets('the narrative body binds to the dark-surface white token', (
    tester,
  ) async {
    await _pump(
      tester,
      _differingSigns,
      partnerName: 'Hoang',
      resultText: 'A settled reading paragraph.',
    );

    final colors = AppTheme.western.extension<AppColors>()!;
    final markdown = tester.widget<AppStreamingMarkdownV2>(
      find.byKey(SynastryKey.readingNarrative),
    );

    // Figma `2174:29802`: the narrative runs on the tab ground now, so it
    // takes `tx-base-white` at 140% line height.
    expect(markdown.bodyStyle?.color, colors.text.base.white);
  });

  testWidgets('overview renders readable links and quotes on its dark ground', (
    tester,
  ) async {
    await _pump(
      tester,
      _differingSigns,
      partnerName: 'Hoang',
      resultText: synastryContrastMarkdown,
    );
    final root = find.byKey(SynastryKey.readingNarrative);
    expect(root, findsOneWidget);
    final context = tester.element(root);
    expect(Theme.of(context).brightness, Brightness.light);
    expectMarkdownContrast(
      tester,
      SynastryKey.readingNarrative,
      background: context.appColors.bg.scaffold,
      expectedTokens: synastryContrastVisibleText,
    );
    expect(tester.takeException(), isNull);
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

  for (final isPro in [false, true]) {
    for (final isStreaming in [false, true]) {
      testWidgets(
        '${isPro ? 'Pro' : 'free preview'} ${isStreaming ? 'streaming' : 'settled'} '
        'overview Markdown aligns to start without changing centered headings',
        (tester) async {
          const text =
              '**Shared rhythm**\n\nA short line and a longer line about listening '
              'with *care*.\n\n**Room to grow**\n\nKeep making time for each other.';
          await _pumpStreaming(
            tester,
            _differingSigns,
            partnerName: 'Hoang',
            resultText: text,
            streamedText: isStreaming ? text : null,
            isStreaming: isStreaming,
            isPro: isPro,
          );
          await tester.pump(const Duration(milliseconds: 100));

          final narrative = tester.widget<AppStreamingMarkdownV2>(
            find.byKey(SynastryKey.readingNarrative),
          );
          expect(narrative.textAlign, TextAlign.start);
          expect(narrative.isStreaming, isPro && isStreaming);
          final blurred = find.byKey(SynastryKey.readingBlurredNarrative);
          if (isPro) {
            expect(blurred, findsNothing);
          } else {
            expect(
              tester.widget<AppStreamingMarkdownV2>(blurred).textAlign,
              TextAlign.start,
            );
          }
          for (final key in [
            SynastryKey.readingOverviewLabel,
            SynastryKey.readingOverviewHeadline,
            SynastryKey.readingOverviewSupportingLine,
          ]) {
            expect(
              tester.widget<Text>(find.byKey(key)).textAlign,
              TextAlign.center,
            );
          }
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }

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

  testWidgets('the streaming indicator is legible on the dark ground', (
    tester,
  ) async {
    // The narrative now renders on the tab's own dark ground, so the dots
    // take the same light token as the body text rather than the dark one
    // the retired parchment card needed.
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
      AppTheme.western.extension<AppColors>()!.text.base.white,
    );
  });

  testWidgets('no longer hosts the corner sparkle', (tester) async {
    // In the new layout the sparkle is a standalone centred ornament
    // between the conjunctions section and this one (Figma `2174:29797`,
    // a sibling of `2174:29798`), not an ornament pinned inside a card.
    await _pump(
      tester,
      _differingSigns,
      partnerName: 'Hoang',
      resultText: 'A settled reading paragraph.',
    );

    expect(find.byKey(SynastryKey.readingOverviewSparkle), findsNothing);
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
            backgroundColor: AppTheme.western
                .extension<AppColors>()!
                .bg
                .scaffold,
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
  bool isPro = false,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => BlocProvider<AuthBloc>(
        create: (_) => SynastryAuthBloc(
          user: UserEntity(
            id: 'synastry-test-user',
            isNewUser: false,
            hasCompletedOnboarding: true,
            language: 'en',
            plan: isPro ? PaymentPlan.pro : PaymentPlan.free,
          ),
        ),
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
