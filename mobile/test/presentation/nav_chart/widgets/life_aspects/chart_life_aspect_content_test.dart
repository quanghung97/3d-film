import 'package:astara/domain/auth/entities/access_mode.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:astara/core/theme/app_theme_assets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/common/scaffold/home_scaffold.dart';
import 'package:astara/common/widgets/app_blur_unlock_viewport.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:astara/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:astara/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/data/interpretation/apis/interpretation_api.dart';
import 'package:astara/data/interpretation/datasources/interpretation_stream_data_source.dart';
import 'package:astara/data/interpretation/repositories/interpretation_repository_impl.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/interpretation/entities/interpretation.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:astara/domain/interpretation/i_interpretation_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_content.dart';
import 'package:astara_markdown/astara_markdown.dart';

import 'package:astara/app/router/app_router.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_tabs.dart';

import '../../../../support/markdown_contrast.dart';
import '../../../../support/markdown_table_expectations.dart';
import '../../../../support/test_auth_bloc.dart';
import '../../../../visual/ui_evidence_capture.dart';

final _verifiedReader = UserEntity.empty().copyWith(
  accessMode: AccessMode.lifeMap,
  birthHour: 10,
  birthMinute: 30,
);

void main() {
  lifeMapTabSwitchTests();
  lifeAspectWaitingCopyJourneyTests();
  lifeMapStreamingIndicatorJourneyTests();
  lifeMapAnnualCacheJourneyTests();
  lifeAspectFreePreviewJourneyTests();
  _lifeAspectFreePreviewTests();
  blurUnlockJourneyTests();
  testWidgets('sets the reading on the night sky in the Figma body style', (
    tester,
  ) async {
    final bloc = InterpretationDeepDiveBloc(
      _FakeInterpretationRepository(
        content:
            '| Thời gian | Điều dễ nhận ra |\n| --- | --- |\n'
            '| Cuối tháng 10/2026 | Một chặng ấm. |',
      ),
      InterpretationDomain.summary,
      const NoopAnalyticsService(),
    )..add(InterpretationDeepDiveEvent.started(user: _verifiedReader));
    addTearDown(bloc.close);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.western,
          builder: (context, child) => BlocProvider<AuthBloc>(
            create: (_) => TestAuthBloc(user: _verifiedReader),
            child: child,
          ),
          home: Scaffold(
            body: BlocProvider.value(
              value: bloc,
              child: ChartLifeAspectContent(
                interpretationDeepDiveBloc: bloc,
                onRetry: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(ChartKey.lifeAspectContent), findsOneWidget);
    expect(
      find.byKey(AppDialogBgKey.surface),
      findsNothing,
      reason: 'Figma `2174:27435` sets the reading on the page, not a card',
    );

    final markdown = tester.widget<AstaraMarkdown>(
      find.byKey(AppStreamingMarkdownV2Key.body),
    );
    final style = markdown.styleSheet!;
    final bodyStyle = markdown.style!;
    final colors = AppTheme.western.extension<AppColors>()!;
    expect(markdown.textAlign, TextAlign.start);
    expect(bodyStyle.color, colors.text.base.whiteSecondary);
    final heading = style.heading!.levelTextStyles![2]!;
    expect(heading.fontSize, greaterThan(bodyStyle.fontSize!));
    expect(heading.fontSize, lessThan(bodyStyle.fontSize! * 1.1));
    expect(heading.fontWeight, FontWeight.w600);
    expect(style.blockQuote!.backgroundColor, isNull);
    expect(style.table!.headerBackground, colors.surface.assistantBubble);
    expect(style.table!.borderColor, colors.border.secondary);
    final samples = markdownTextSamples(
      tester,
      AppStreamingMarkdownV2Key.body,
      background: colors.bg.scaffold,
    );
    for (final label in ['Thời gian', 'Điều dễ nhận ra']) {
      expect(
        samples.singleWhere((sample) => sample.text == label).style.fontWeight,
        FontWeight.bold,
      );
    }
    expectMarkdownTablesFit(tester, AppStreamingMarkdownV2Key.body);
    final foreground = style.table!.headerTextStyle!.color!;
    final background = style.table!.headerBackground!;
    expect(
      (foreground.computeLuminance() + 0.05) /
          (background.computeLuminance() + 0.05),
      greaterThanOrEqualTo(4.5),
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('grows with long Markdown inside the tab scroll view', (
    tester,
  ) async {
    final bloc = InterpretationDeepDiveBloc(
      _FakeInterpretationRepository(longContent: true),
      InterpretationDomain.summary,
      const NoopAnalyticsService(),
    )..add(InterpretationDeepDiveEvent.started(user: _verifiedReader));
    addTearDown(bloc.close);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.western,
          builder: (context, child) => BlocProvider<AuthBloc>(
            create: (_) => TestAuthBloc(user: _verifiedReader),
            child: child,
          ),
          home: Scaffold(
            body: BlocProvider.value(
              value: bloc,
              child: SingleChildScrollView(
                child: ChartLifeAspectContent(
                  interpretationDeepDiveBloc: bloc,
                  onRetry: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final content = find.byKey(ChartKey.lifeAspectContent);
    expect(tester.getSize(content).height, greaterThan(3000));
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders the first interpretation delta before SSE completes', (
    tester,
  ) async {
    final streamController = StreamController<Uint8List>();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = _SseAdapter(streamController.stream);
    Object? transportError;
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          transportError = error;
          handler.next(error);
        },
      ),
    );
    final repository = InterpretationRepositoryImpl(
      InterpretationApi(dio),
      InterpretationStreamDataSource(dio),
      AppLanguageManager(),
    );
    final bloc = InterpretationDeepDiveBloc(
      repository,
      InterpretationDomain.summary,
      const NoopAnalyticsService(),
    )..add(InterpretationDeepDiveEvent.started(user: _verifiedReader));
    addTearDown(
      () => tester.runAsync(() async {
        dio.close(force: true);
        unawaited(streamController.close());
        await bloc.close().timeout(const Duration(seconds: 3));
      }),
    );

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.western,
          builder: (context, child) => BlocProvider<AuthBloc>(
            create: (_) => TestAuthBloc(user: _verifiedReader),
            child: child,
          ),
          home: Scaffold(
            body: BlocProvider.value(
              value: bloc,
              child: ChartLifeAspectContent(
                interpretationDeepDiveBloc: bloc,
                onRetry: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(AppStreamingMarkdownV2Key.waitingLabel), findsOneWidget);
    expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsOneWidget);

    streamController.add(
      Uint8List.fromList(
        utf8.encode(
          ': heartbeat\n\nid: 1\ndata: {"sequence":1,"kind":"text_delta",'
          '"content":"Streaming first chunk"}\n\n',
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(transportError, isNull);
    expect(bloc.state.isBusy, isTrue);
    expect(bloc.state.streamingContent, 'Streaming first chunk');
    for (
      var frame = 0;
      frame < 10 &&
          find.byKey(AppStreamingMarkdownV2Key.body).evaluate().isEmpty;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 33));
    }

    final partial = tester.widget<AstaraMarkdown>(
      find.byKey(AppStreamingMarkdownV2Key.body),
    );
    expect(partial.data, 'Streaming first chunk');
    expect(partial.isStreaming, isTrue);
    await tester.pump(const Duration(seconds: 2));

    final markdown = tester.widget<AstaraMarkdown>(
      find.byKey(AppStreamingMarkdownV2Key.body),
    );
    expect(markdown.data, contains('Streaming first chunk'));
    final body = find.byKey(AppStreamingMarkdownV2Key.body);
    final dots = find.byKey(AppStreamingMarkdownV2Key.caret);
    expect(dots, findsOneWidget);
    expect(
      tester.getTopLeft(dots).dx,
      lessThan(tester.getTopRight(body).dx - 40),
    );
    streamController.add(
      Uint8List.fromList(
        utf8.encode(
          'id: 2\ndata: {"sequence":2,"kind":"done","interpretation":{'
          '"domain":"summary","timeScope":"day","scopeDate":"2026-09-23",'
          '"mode":"western","interpretationStyle":"beginner_friendly",'
          '"interpretationLength":"brief","content":"Streaming first chunk",'
          '"generatedAt":"2026-09-23T00:00:00Z"}}\n\n',
        ),
      ),
    );
    unawaited(streamController.close());
    for (var frame = 0; frame < 30 && bloc.state.isBusy; frame++) {
      await tester.pump(const Duration(milliseconds: 33));
    }
    expect(bloc.state.isBusy, isFalse);
    await tester.pump();
    expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsNothing);
    expect(
      tester
          .widget<AstaraMarkdown>(find.byKey(AppStreamingMarkdownV2Key.body))
          .data,
      'Streaming first chunk',
    );
  });
}

const _visiblePreviewMarker = 'A steady rhythm supports your wellbeing';
const _hiddenPreviewMarker = 'PRIVATE_TAIL_BEYOND_THE_FREE_PREVIEW';

String _longPreviewMarkdown() =>
    '$_visiblePreviewMarker. '
    '${List.filled(100, 'Notice your energy before taking the next step, and leave room for rest.').join(' ')}'
    '\n\n## A deeper perspective\n\n'
    '- Keep one sustainable practice.\n'
    '- Make time to recover.\n\n'
    '> Your reading continues with a practical reflection.\n\n'
    '$_hiddenPreviewMarker';

String _bodyLines(int count) =>
    List.generate(count, (index) => 'Reading line ${index + 1}').join('  \n');

void _lifeAspectFreePreviewTests() {
  for (final domain in InterpretationDomain.onboardingValues) {
    testWidgets('Free selected ${domain.name} has a limited preview', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        final content = _longPreviewMarkdown();
        await _pumpPreview(
          tester,
          domain: domain,
          content: content,
          selectedInterest: domain,
        );

        final body = find.byKey(AppStreamingMarkdownV2Key.body);
        expect(
          body,
          findsOneWidget,
          reason: 'Keep one streaming Markdown body',
        );
        expect(tester.widget<AstaraMarkdown>(body).data, content);
        expect(find.byKey(ChartKey.lifeAspectPreview), findsOneWidget);
        expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsOneWidget);
        expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsOneWidget);
        final visibleSemantics = tester.getSemantics(
          find.byKey(ChartKey.lifeAspectPreviewSemantics),
        );
        expect(visibleSemantics.label, contains(_visiblePreviewMarker));
        expect(visibleSemantics.label, isNot(contains(_hiddenPreviewMarker)));
        final descendantLabels = <String>[];
        void collectLabels(SemanticsNode node) {
          descendantLabels.add(node.label);
          node.visitChildren((child) {
            collectLabels(child);
            return true;
          });
        }

        collectLabels(visibleSemantics);
        expect(
          descendantLabels.join(' '),
          isNot(contains(_hiddenPreviewMarker)),
        );
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });
  }

  for (final scenario in [
    (domain: InterpretationDomain.summary, plan: PaymentPlan.free),
    for (final domain in InterpretationDomain.values)
      (domain: domain, plan: PaymentPlan.pro),
  ]) {
    testWidgets(
      '${scenario.plan.name} ${scenario.domain.name} keeps full reading',
      (tester) async {
        final content = _longPreviewMarkdown();
        await _pumpPreview(
          tester,
          domain: scenario.domain,
          plan: scenario.plan,
          content: content,
          selectedInterest: InterpretationDomain.health,
        );
        final body = find.byKey(AppStreamingMarkdownV2Key.body);
        expect(body, findsOneWidget);
        expect(tester.widget<AstaraMarkdown>(body).data, content);
        expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsNothing);
        expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsNothing);
        await tester.ensureVisible(body);
        expect(tester.getSize(body).height, greaterThan(1500));
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final lines in [1, 30]) {
    testWidgets(
      'Free reading with $lines body lines has no blur or paywall CTA',
      (tester) async {
        final content = _bodyLines(lines);
        await _pumpPreview(tester, content: content);
        expect(
          tester
              .widget<AstaraMarkdown>(
                find.byKey(AppStreamingMarkdownV2Key.body),
              )
              .data,
          content,
        );
        expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsNothing);
        expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('every preview blur band covers the reading width', (
    tester,
  ) async {
    await _pumpPreview(tester, content: _longPreviewMarkdown());
    final root = tester.renderObject<RenderBox>(
      find.byKey(ChartKey.lifeAspectBlurredContent),
    );
    final filters = <RenderBackdropFilter>[];
    void collect(RenderObject node) {
      if (node is RenderBackdropFilter) filters.add(node);
      node.visitChildren(collect);
    }

    collect(root);
    final contentRect = tester.getRect(find.byKey(ChartKey.lifeAspectContent));
    final blurRect = tester.getRect(
      find.byKey(ChartKey.lifeAspectBlurredContent),
    );
    final bodyRect = tester.getRect(find.byKey(AppStreamingMarkdownV2Key.body));
    expect(blurRect.left, closeTo(contentRect.left, 0.001));
    expect(blurRect.right, closeTo(contentRect.right, 0.001));
    expect(bodyRect.left, greaterThan(contentRect.left));
    expect(bodyRect.right, lessThan(contentRect.right));
    expect(root.size.width, greaterThan(0));
    expect(filters, hasLength(5));
    final crown = find.byKey(ChartKey.lifeAspectUnlockIcon);
    expect(crown, findsOneWidget);
    expect(tester.getSize(crown), const Size(24, 24));
    final image = tester.widget<Image>(crown);
    expect(
      (image.image as AssetImage).assetName,
      'assets/images/chart/life_aspect_unlock_crown.webp',
    );
    expect(image.color, isNull);
    for (final filter in filters) {
      expect(filter.size.width, closeTo(root.size.width, 0.001));
      expect(filter.size.height, greaterThan(0));
      expect(filter.child!.size.width, closeTo(root.size.width, 0.001));
    }
    final tint = tester
        .widget<ColoredBox>(find.byKey(ChartKey.lifeAspectBlurTint))
        .color;
    expect(
      tint,
      tester
          .element(find.byKey(ChartKey.lifeAspectContent))
          .appColors
          .bg
          .scaffold
          .withValues(alpha: .18),
    );
    expect(tester.takeException(), isNull);
  });

  for (final scale in [1.0, 1.8]) {
    testWidgets(
      'preview ends at 30 rendered body-line heights at scale $scale',
      (tester) async {
        await _pumpPreview(
          tester,
          content: _longPreviewMarkdown(),
          textScaler: TextScaler.linear(scale),
        );
        final body = find.byKey(AppStreamingMarkdownV2Key.body);
        final markdown = tester.widget<AstaraMarkdown>(body);
        final style = markdown.style!;
        final lineHeight = TextPainter(
          text: TextSpan(text: 'A body line', style: style),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(tester.element(body)),
        )..layout(maxWidth: tester.getSize(body).width);
        final expectedHeight = lineHeight.preferredLineHeight * 30;
        lineHeight.dispose();
        final preview = find.byKey(ChartKey.lifeAspectPreview);
        final blurred = find.byKey(ChartKey.lifeAspectBlurredContent);
        expect(preview, findsOneWidget);
        expect(blurred, findsOneWidget);
        expect(tester.getRect(preview).height, closeTo(expectedHeight, 2));
        expect(
          tester.getRect(blurred).top,
          closeTo(tester.getRect(preview).bottom, 2),
        );
        expect(tester.getRect(blurred).height, greaterThan(0));
        final cta = find.byKey(ChartKey.lifeAspectUnlockButton);
        await tester.dragUntilVisible(
          blurred,
          find.byKey(ChartKey.lifeAspectScroll),
          const Offset(0, -250),
        );
        await _pumpFrames(tester);
        expect(
          tester.getRect(find.byKey(AppBottomNavKey.bar)).top -
              tester.getRect(cta).bottom,
          closeTo(24.h, .5),
        );
        expect(cta.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final scale in [1.0, 1.8]) {
    testWidgets(
      '31st body line leaves an unclipped unlock CTA at scale $scale',
      (tester) async {
        await _pumpPreview(
          tester,
          content: _bodyLines(31),
          textScaler: TextScaler.linear(scale),
        );
        final cta = find.byKey(ChartKey.lifeAspectUnlockButton);
        await tester.dragUntilVisible(
          find.byKey(ChartKey.lifeAspectBlurredContent),
          find.byKey(ChartKey.lifeAspectScroll),
          const Offset(0, -250),
        );
        await _pumpFrames(tester);
        expect(cta, findsOneWidget);
        final content = tester.getRect(find.byKey(ChartKey.lifeAspectContent));
        final button = tester.getRect(cta);
        expect(button.height, greaterThanOrEqualTo(44));
        expect(button.top, greaterThanOrEqualTo(0));
        expect(
          tester.getRect(find.byKey(AppBottomNavKey.bar)).top - button.bottom,
          closeTo(24.h, .5),
        );
        expect(button.left, greaterThanOrEqualTo(content.left));
        expect(button.right, lessThanOrEqualTo(content.right));
        expect(cta.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'AuthBloc Pro update reveals the mounted reading without refetch',
    (tester) async {
      final content = _longPreviewMarkdown();
      final harness = await _pumpPreview(tester, content: content);
      expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsOneWidget);
      expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsOneWidget);
      final requests = List.of(harness.repository.requests);
      harness.auth.add(
        AuthEvent.userUpdated(
          user: harness.auth.state.user!.copyWith(plan: PaymentPlan.pro),
        ),
      );
      await _pumpFrames(tester);
      expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsNothing);
      expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsNothing);
      expect(find.byKey(AppStreamingMarkdownV2Key.waitingLabel), findsNothing);
      expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsNothing);
      final body = find.byKey(AppStreamingMarkdownV2Key.body);
      expect(body, findsOneWidget);
      expect(tester.widget<AstaraMarkdown>(body).data, content);
      expect(harness.repository.requests, requests);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Free preview follows streaming growth, error and retry', (
    tester,
  ) async {
    final attempts = <StreamController<InterpretationStreamEvent>>[];
    final repository = _FakeInterpretationRepository()
      ..streamFactory = (_) {
        final attempt = StreamController<InterpretationStreamEvent>();
        attempts.add(attempt);
        return attempt.stream;
      };
    final harness = await _pumpPreview(tester, repository: repository);
    addTearDown(() async {
      for (final attempt in attempts) {
        await attempt.close();
      }
    });
    expect(find.byKey(AppStreamingMarkdownV2Key.waitingLabel), findsOneWidget);
    expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsNothing);

    attempts.single.add(
      const InterpretationTextDeltaStreamEvent(
        sequence: 1,
        content: 'A short beginning. ',
      ),
    );
    await _pumpFrames(tester);
    expect(find.byKey(AppStreamingMarkdownV2Key.body), findsOneWidget);
    expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsOneWidget);
    expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsNothing);

    attempts.single.add(
      InterpretationTextDeltaStreamEvent(sequence: 2, content: _bodyLines(31)),
    );
    for (
      var frame = 0;
      frame < 600 &&
          find.byKey(ChartKey.lifeAspectBlurredContent).evaluate().isEmpty;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 33));
    }
    expect(harness.bloc.state.isBusy, isTrue);
    expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsOneWidget);
    await _pumpFrames(tester);
    expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsOneWidget);
    expect(find.byKey(AppStreamingMarkdownV2Key.body), findsOneWidget);

    attempts.single.add(
      const InterpretationErrorStreamEvent(
        sequence: 3,
        code: 'temporary_failure',
      ),
    );
    await _pumpFrames(tester);
    expect(find.byKey(AppStreamingMarkdownV2Key.error), findsOneWidget);
    expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsNothing);
    expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsNothing);
    final retry = find.byKey(AppStreamingMarkdownV2Key.errorRetry);
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await _pumpFrames(tester);
    expect(repository.requests, [
      InterpretationDomain.health,
      InterpretationDomain.health,
    ]);
    expect(find.byKey(AppStreamingMarkdownV2Key.waitingLabel), findsOneWidget);
    attempts.last.add(
      InterpretationDoneStreamEvent(
        sequence: 1,
        interpretation: (await repository.getDeepDive(
          domain: InterpretationDomain.health,
          user: harness.auth.state.user!,
        )).copyWith(content: _longPreviewMarkdown()),
      ),
    );
    await _pumpFrames(tester);
    expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsOneWidget);
    expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

/// Shared locked-tab and direct-preview journeys for widget and device execution.
void lifeAspectFreePreviewJourneyTests({
  Future<void> Function(WidgetTester tester, String state)? capture,
}) {
  testWidgets(
    'locked Life Aspect opens paywall before selecting or requesting',
    (tester) async {
      final content = _longPreviewMarkdown();
      final harness = await _pumpPreview(
        tester,
        domain: InterpretationDomain.summary,
        content: content,
        withTabs: true,
      );
      final body = find.byKey(AppStreamingMarkdownV2Key.body);
      expect(tester.widget<AstaraMarkdown>(body).data, content);
      expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsNothing);
      await capture?.call(tester, 'summary-full');

      final selectedInterest = find.byKey(
        ChartKey.lifeAspectTab(InterpretationDomain.health.name),
      );
      await tester.ensureVisible(selectedInterest);
      await tester.tap(selectedInterest);
      await _pumpFrames(tester);
      expect(find.byKey(ChartKey.lifeAspectPaywallScreen), findsNothing);
      expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsOneWidget);
      expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsOneWidget);
      expect(tester.widget<AstaraMarkdown>(body).data, content);
      final selectedUnlock = find.byKey(ChartKey.lifeAspectUnlockButton);
      await tester.ensureVisible(selectedUnlock);
      await tester.pump();
      await capture?.call(tester, 'selected-interest-preview');
      final selectedRequests = List.of(harness.repository.requests);
      await tester.tap(selectedUnlock);
      await _pumpFrames(tester);
      expect(find.byKey(ChartKey.lifeAspectPaywallScreen), findsOneWidget);
      expect(harness.repository.requests, selectedRequests);
      harness.router.pop();
      await _pumpFrames(tester, frames: 20);
      expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsOneWidget);

      final summary = find.byKey(
        ChartKey.lifeAspectTab(InterpretationDomain.summary.name),
      );
      await tester.ensureVisible(summary);
      await tester.tap(summary);
      await _pumpFrames(tester);
      final requestsBeforePaywall = List.of(harness.repository.requests);
      expect(requestsBeforePaywall, [
        InterpretationDomain.summary,
        InterpretationDomain.health,
      ]);
      final career = find.byKey(
        ChartKey.lifeAspectTab(InterpretationDomain.career.name),
      );
      await tester.ensureVisible(career);
      await tester.tap(career);
      await _pumpFrames(tester);
      expect(find.byKey(ChartKey.lifeAspectPaywallScreen), findsOneWidget);
      expect(
        harness.repository.requests,
        requestsBeforePaywall,
        reason:
            'A locked tab must not request its reading before Pro is verified',
      );
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(AppStreamingMarkdownV2Key.body, skipOffstage: false),
            )
            .data,
        content,
      );

      harness.router.pop();
      await _pumpFrames(tester, frames: 20);
      expect(find.byKey(ChartKey.lifeAspectPaywallScreen), findsNothing);
      expect(harness.repository.requests, requestsBeforePaywall);
      expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsNothing);
      expect(tester.widget<AstaraMarkdown>(body).data, content);

      await tester.ensureVisible(career);
      await tester.tap(career);
      await _pumpFrames(tester);
      expect(find.byKey(ChartKey.lifeAspectPaywallScreen), findsOneWidget);
      expect(harness.repository.requests, requestsBeforePaywall);
      harness.auth.add(
        AuthEvent.userUpdated(
          user: harness.auth.state.user!.copyWith(plan: PaymentPlan.pro),
        ),
      );
      await _pumpFrames(tester);
      expect(harness.repository.requests, requestsBeforePaywall);
      harness.router.pop();
      await _pumpFrames(tester, frames: 20);
      expect(find.byKey(ChartKey.lifeAspectPaywallScreen), findsNothing);
      expect(harness.repository.requests, [
        ...requestsBeforePaywall,
        InterpretationDomain.career,
      ]);
      expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsNothing);
      expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsNothing);
      expect(tester.widget<AstaraMarkdown>(body).data, content);
      await capture?.call(tester, 'pro-full');

      final requestsBeforeDowngrade = List.of(harness.repository.requests);
      harness.auth.add(
        AuthEvent.userUpdated(
          user: harness.auth.state.user!.copyWith(plan: PaymentPlan.free),
        ),
      );
      await _pumpFrames(tester);
      expect(
        harness.repository.requests,
        requestsBeforeDowngrade,
        reason: 'Downgrade protects cached content without another request',
      );
      expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsOneWidget);
      expect(tester.widget<AstaraMarkdown>(body).data, content);
      final unlock = find.byKey(ChartKey.lifeAspectUnlockButton);
      await tester.ensureVisible(unlock);
      await tester.pump();
      await capture?.call(tester, 'nonselected-preview');
      await tester.tap(unlock);
      await _pumpFrames(tester);
      expect(find.byKey(ChartKey.lifeAspectPaywallScreen), findsOneWidget);
      expect(harness.repository.requests, requestsBeforeDowngrade);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'verified paywall result selects before delayed AuthBloc Pro update',
    (tester) async {
      final content = _longPreviewMarkdown();
      final harness = await _pumpPreview(
        tester,
        domain: InterpretationDomain.summary,
        content: content,
        withTabs: true,
      );
      final career = find.byKey(
        ChartKey.lifeAspectTab(InterpretationDomain.career.name),
      );
      await tester.ensureVisible(career);
      await tester.tap(career);
      await _pumpFrames(tester);
      expect(find.byKey(ChartKey.lifeAspectPaywallScreen), findsOneWidget);
      expect(harness.repository.requests, [InterpretationDomain.summary]);

      const snapshot = PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
      );
      harness.router.pop(
        const PaywallResult.verified(PaywallTrigger.ordinary, snapshot),
      );
      await _pumpFrames(tester, frames: 20);
      expect(find.byKey(ChartKey.lifeAspectPaywallScreen), findsNothing);
      expect(
        harness.auth.state.user!.plan,
        PaymentPlan.free,
        reason: 'AuthBloc persistence has not emitted the payment update yet',
      );
      expect(harness.repository.requests, [
        InterpretationDomain.summary,
        InterpretationDomain.career,
      ], reason: 'A verified Pro result must not lose the requested tab');

      harness.auth.add(
        AuthEvent.userUpdated(
          user: harness.auth.state.user!.copyWith(plan: PaymentPlan.pro),
        ),
      );
      await _pumpFrames(tester);
      expect(harness.repository.requests, [
        InterpretationDomain.summary,
        InterpretationDomain.career,
      ]);
      expect(find.byKey(ChartKey.lifeAspectBlurredContent), findsNothing);
      expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsNothing);
      expect(
        tester
            .widget<AstaraMarkdown>(find.byKey(AppStreamingMarkdownV2Key.body))
            .data,
        content,
      );
      expect(tester.takeException(), isNull);
    },
  );
}

void blurUnlockJourneyTests({
  Future<void> Function(WidgetTester tester, String state)? capture,
}) {
  testWidgets('unlock appears only at blur and stays 24.h above navigation', (
    tester,
  ) async {
    await _pumpPreview(
      tester,
      content: _longPreviewMarkdown(),
      leadingHeight: 700,
    );
    final unlock = find.byKey(ChartKey.lifeAspectUnlockButton);
    final scroll = find.byKey(ChartKey.lifeAspectScroll);
    final nav = find.byKey(AppBottomNavKey.bar);
    await capture?.call(tester, 'chart-before-blur');
    expect(unlock, findsNothing);

    await tester.drag(scroll, const Offset(0, -900));
    await _pumpFrames(tester);
    expect(unlock, findsOneWidget);
    final pinned = tester.getRect(unlock);
    expect(tester.getRect(nav).top - pinned.bottom, closeTo(24.h, .5));
    expect(unlock.hitTestable(), findsOneWidget);
    await capture?.call(tester, 'chart-at-blur');

    await tester.drag(scroll, const Offset(0, -300));
    await _pumpFrames(tester);
    expect(tester.getRect(unlock).top, closeTo(pinned.top, .5));
    await capture?.call(tester, 'chart-deeper-blur');

    await tester.drag(scroll, const Offset(0, 2200));
    await _pumpFrames(tester);
    expect(unlock, findsNothing);
    await capture?.call(tester, 'chart-back-to-clear');
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpFrames(WidgetTester tester, {int frames = 12}) async {
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 33));
  }
}

Future<
  ({
    TestAuthBloc auth,
    InterpretationDeepDiveBloc bloc,
    _FakeInterpretationRepository repository,
    GoRouter router,
  })
>
_pumpPreview(
  WidgetTester tester, {
  InterpretationDomain domain = InterpretationDomain.health,
  PaymentPlan plan = PaymentPlan.free,
  String? content,
  TextScaler textScaler = TextScaler.noScaling,
  _FakeInterpretationRepository? repository,
  bool withTabs = false,
  double leadingHeight = 0,
  InterpretationDomain selectedInterest = InterpretationDomain.career,
  Locale locale = const Locale('en'),
  Size viewport = const Size(390, 844),
}) async {
  if (tester.binding is AutomatedTestWidgetsFlutterBinding) {
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  final user = UserEntity.empty().copyWith(
    id: 'life-aspect-preview-reader',
    language: locale.languageCode,
    plan: plan,
    accessMode: AccessMode.lifeMap,
    birthHour: 10,
    birthMinute: 30,
    interests: [withTabs ? InterpretationDomain.health : selectedInterest],
  );
  final auth = TestAuthBloc(user: user);
  final readings =
      repository ?? _FakeInterpretationRepository(content: content);
  final blocs = <InterpretationDomain, InterpretationDeepDiveBloc>{};
  InterpretationDeepDiveBloc reading(InterpretationDomain selected) =>
      blocs.putIfAbsent(
        selected,
        () => InterpretationDeepDiveBloc(
          readings,
          selected,
          const NoopAnalyticsService(),
        ),
      );
  reading(domain).add(InterpretationDeepDiveEvent.started(user: user));
  var selected = domain;
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/reading',
    routes: [
      GoRoute(
        path: '/reading',
        builder: (context, state) => RepaintBoundary(
          key: ChartKey.lifeAspectWaitingEvidence,
          child: HomeScaffold(
            selectedIndex: AppBottomNavDestination.chart.index,
            onNavigationTap: (_) {},
            body: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: context.appThemeAssets.backgroundImage.provider(),
                  fit: BoxFit.cover,
                ),
              ),
              child: AppBlurUnlockViewport(
                child: SingleChildScrollView(
                  key: ChartKey.lifeAspectScroll,
                  child: StatefulBuilder(
                    builder: (context, setState) => Column(
                      children: [
                        SizedBox(height: leadingHeight),
                        if (withTabs)
                          ChartLifeAspectTabs(
                            currentDomain: selected,
                            onTabChanged: (next) {
                              setState(() => selected = next);
                              reading(next).add(
                                InterpretationDeepDiveEvent.started(user: user),
                              );
                            },
                          ),
                        ChartLifeAspectContent(
                          interpretationDeepDiveBloc: reading(selected),
                          onRetry: () => reading(selected).add(
                            InterpretationDeepDiveEvent.started(
                              user: user,
                              isRetry: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.paywall,
        builder: (context, state) =>
            const Scaffold(key: ChartKey.lifeAspectPaywallScreen),
      ),
    ],
  );
  addTearDown(() async {
    router.dispose();
    for (final bloc in blocs.values) {
      await bloc.close();
    }
    await auth.close();
  });
  await tester.pumpWidget(
    BlocProvider<AuthBloc>.value(
      value: auth,
      child: ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp.router(
          theme: AppTheme.western,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: textScaler),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await _pumpFrames(tester);
  return (
    auth: auth,
    bloc: reading(domain),
    repository: readings,
    router: router,
  );
}

final class _SseAdapter implements HttpClientAdapter {
  _SseAdapter(this.bytes);
  final Stream<Uint8List> bytes;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    expectSync(options.path, '/interpretations/stream');
    expectSync(options.queryParameters.containsKey('scope'), isFalse);
    expectSync(options.queryParameters.containsKey('date'), isFalse);
    return ResponseBody(
      bytes,
      200,
      headers: {
        Headers.contentTypeHeader: ['text/event-stream'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final class _FakeInterpretationRepository implements IInterpretationRepository {
  _FakeInterpretationRepository({this.longContent = false, this.content});

  final bool longContent;
  final String? content;
  final requests = <InterpretationDomain>[];
  Stream<InterpretationStreamEvent> Function(InterpretationDomain)?
  streamFactory;

  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) async => Interpretation(
    domain: domain,
    timeScope: InterpretationTimeScope.day,
    scopeDate: DateTime(2026, 9, 22),
    mode: AstrologyMode.western,
    interpretationStyle: ReadingVoiceEnum.beginnerFriendly,
    interpretationLength: ReadingDepthEnum.brief,
    content:
        content ??
        (longContent
            ? List.filled(
                100,
                '## Sức khỏe & Sinh lực\n\nA grounded **interpretation** for today.\n\n> A reminder to rest.\n\n',
              ).join()
            : 'Focus this day interpretation for the health domain.\n\n'
                  '> A grounded reminder for today.\n\n'
                  '## Sức khỏe & Sinh lực — Cái nhìn tổng thể\n\n'
                  'A grounded interpretation for today.'),
    generatedAt: DateTime(2026, 9, 22),
  );

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) {
    requests.add(domain);
    if (streamFactory != null) return streamFactory!(domain);
    return Stream.value(
      InterpretationDoneStreamEvent(
        sequence: 1,
        interpretation: Interpretation(
          domain: domain,
          timeScope: InterpretationTimeScope.day,
          scopeDate: DateTime(2026, 9, 22),
          mode: AstrologyMode.western,
          interpretationStyle: ReadingVoiceEnum.beginnerFriendly,
          interpretationLength: ReadingDepthEnum.brief,
          content:
              content ??
              (longContent
                  ? List.filled(
                      100,
                      '## Sức khỏe & Sinh lực\n\nA grounded **interpretation** for today.\n\n> A reminder to rest.\n\n',
                    ).join()
                  : 'Focus this day interpretation for the health domain.\n\n'
                        '> A grounded reminder for today.\n\n'
                        '## Sức khỏe & Sinh lực — Cái nhìn tổng thể\n\n'
                        'A grounded interpretation for today.'),
          generatedAt: DateTime(2026, 9, 22),
        ),
      ),
    );
  }
}

/// Shared cached-response journey through the real request and SSE adapters.
void lifeMapAnnualCacheJourneyTests() {
  testWidgets('Chart renders a cached domain reading without date filters', (
    tester,
  ) async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = _SseAdapter(
        Stream.value(
          Uint8List.fromList(
            utf8.encode(
              'id: 1\ndata: {"sequence":1,"kind":"done","interpretation":{'
              '"domain":"health","timeScope":"all_time","scopeDate":"2026-09-22",'
              '"mode":"western","interpretationStyle":"beginner_friendly",'
              '"interpretationLength":"brief","content":"Cached annual health reading",'
              '"generatedAt":"2026-09-22T08:00:00Z"}}\n\n',
            ),
          ),
        ),
      );
    final repository = InterpretationRepositoryImpl(
      InterpretationApi(dio),
      InterpretationStreamDataSource(dio),
      AppLanguageManager(),
    );
    final bloc = InterpretationDeepDiveBloc(
      repository,
      InterpretationDomain.health,
      const NoopAnalyticsService(),
    )..add(InterpretationDeepDiveEvent.started(user: _verifiedReader));
    addTearDown(
      () => tester.runAsync(() async {
        dio.close(force: true);
        await bloc.close().timeout(const Duration(seconds: 3));
      }),
    );
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.western,
          builder: (context, child) => BlocProvider<AuthBloc>(
            create: (_) => TestAuthBloc(user: _verifiedReader),
            child: child,
          ),
          home: Scaffold(
            body: ChartLifeAspectContent(
              interpretationDeepDiveBloc: bloc,
              onRetry: () {},
            ),
          ),
        ),
      ),
    );
    for (
      var frame = 0;
      frame < 90 && bloc.state.interpretation == null;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 33));
    }
    await tester.pumpAndSettle();
    expect(bloc.state.interpretation?.content, 'Cached annual health reading');
    expect(
      tester
          .widget<AstaraMarkdown>(find.byKey(AppStreamingMarkdownV2Key.body))
          .data,
      'Cached annual health reading',
    );
    expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

/// Shared topic-aware waiting journey for widget and device execution.
void lifeAspectWaitingCopyJourneyTests() {
  setUpAll(loadUiEvidenceFonts);

  for (final domain in InterpretationDomain.values) {
    for (final locale in ['vi', 'en']) {
      testWidgets('Life Aspects ${domain.name} rotates topic copy in $locale', (
        tester,
      ) async {
        final events = StreamController<InterpretationStreamEvent>();
        final repository = _FakeInterpretationRepository()
          ..streamFactory = (_) => events.stream;
        final harness = await _pumpPreview(
          tester,
          domain: domain,
          plan: PaymentPlan.pro,
          repository: repository,
          locale: Locale(locale),
          withTabs: true,
          viewport: const Size(320, 700),
          textScaler: const TextScaler.linear(1.5),
        );
        final label = find.byKey(AppStreamingMarkdownV2Key.waitingLabel);
        final l10n = AppLocalizations.of(tester.element(label))!;
        final expected = [
          l10n.chartReadingWaitingFocus(domain.name),
          l10n.chartReadingWaitingConnections(domain.name),
          l10n.chartReadingWaitingPreparing(domain.name),
        ];
        String copy() => tester.widget<Text>(label).textSpan!.toPlainText();
        final initial = copy();
        expect(expected.any(initial.contains), isTrue);
        expect(initial, isNot(contains('…')));
        expect(initial, isNot(contains('...')));
        expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsOneWidget);
        final seen = <String>{initial};
        for (var rotation = 0; rotation < expected.length; rotation++) {
          final previous = copy();
          for (var tick = 0; tick < 60 && copy() == previous; tick++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(copy(), isNot(previous));
          expect(expected.any(copy().contains), isTrue);
          if (seen.length < expected.length) expect(seen.add(copy()), isTrue);
        }
        expect(seen, hasLength(expected.length));
        expect(harness.repository.requests, [domain]);
        expect(find.byKey(ChartKey.lifeAspectUnlockButton), findsNothing);
        expect(tester.takeException(), isNull);
        if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
          final context = tester.element(
            find.byKey(ChartKey.lifeAspectContent),
          );
          await tester.runAsync(
            () => precacheImage(
              context.appThemeAssets.backgroundImage.provider(),
              context,
            ),
          );
          await tester.pump();
        }
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            ChartKey.lifeAspectWaitingEvidence,
            screen: 'cycles-life-aspects',
            state: '${domain.name}-waiting-large-text',
            locale: locale,
            theme: 'western',
          ),
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.runAsync(() async {
          await harness.bloc.close();
          await events.close();
        });
      });
    }
  }

  testWidgets(
    'Life Aspects resets waiting copy when switching the reading tab',
    (tester) async {
      final controllers = <StreamController<InterpretationStreamEvent>>[];
      final repository = _FakeInterpretationRepository()
        ..streamFactory = (_) {
          final controller = StreamController<InterpretationStreamEvent>();
          controllers.add(controller);
          return controller.stream;
        };
      await _pumpPreview(
        tester,
        domain: InterpretationDomain.summary,
        plan: PaymentPlan.pro,
        repository: repository,
        withTabs: true,
      );
      final label = find.byKey(AppStreamingMarkdownV2Key.waitingLabel);
      final first = tester.widget<Text>(label).textSpan!.toPlainText();
      await tester.tap(find.byKey(ChartKey.lifeAspectTab('health')));
      await _pumpFrames(tester);
      final l10n = AppLocalizations.of(tester.element(label))!;
      final healthCopy = tester.widget<Text>(label).textSpan!.toPlainText();
      expect(healthCopy, isNot(first));
      expect(
        [
          l10n.chartReadingWaitingFocus('health'),
          l10n.chartReadingWaitingConnections('health'),
          l10n.chartReadingWaitingPreparing('health'),
        ].any(healthCopy.contains),
        isTrue,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      for (final controller in controllers) {
        await controller.close();
      }
      expect(tester.takeException(), isNull);
    },
  );
}

/// Shared active-to-finished Life Map streaming journey for widget and device execution.
void lifeMapStreamingIndicatorJourneyTests() {
  testWidgets(
    'Life Map dots follow a streamed delta and disappear at completion',
    (tester) async {
      final events = StreamController<InterpretationStreamEvent>();
      final repository = _FakeInterpretationRepository()
        ..streamFactory = (_) => events.stream;
      final user = UserEntity.empty().copyWith(
        accessMode: AccessMode.lifeMap,
        birthHour: 10,
        birthMinute: 30,
      );
      final bloc = InterpretationDeepDiveBloc(
        repository,
        InterpretationDomain.summary,
        const NoopAnalyticsService(),
      )..add(InterpretationDeepDiveEvent.started(user: user));
      addTearDown(() async {
        await bloc.close();
        await events.close();
      });

      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.western,
            builder: (context, child) => BlocProvider<AuthBloc>(
              create: (_) => TestAuthBloc(user: _verifiedReader),
              child: child,
            ),
            home: Scaffold(
              body: BlocProvider.value(
                value: bloc,
                child: ChartLifeAspectContent(
                  interpretationDeepDiveBloc: bloc,
                  onRetry: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.byKey(AppStreamingMarkdownV2Key.waitingLabel),
        findsOneWidget,
      );

      final label = find.byKey(AppStreamingMarkdownV2Key.waitingLabel);
      final initialWaitingCopy = tester
          .widget<Text>(label)
          .textSpan!
          .toPlainText();
      await tester.pump(const Duration(seconds: 6));
      expect(
        tester.widget<Text>(label).textSpan!.toPlainText(),
        isNot(initialWaitingCopy),
      );

      events.add(
        const InterpretationTextDeltaStreamEvent(sequence: 1, content: 'Hello'),
      );
      for (
        var frame = 0;
        frame < 20 &&
            (find.byKey(AppStreamingMarkdownV2Key.body).evaluate().isEmpty ||
                tester
                        .widget<AstaraMarkdown>(
                          find.byKey(AppStreamingMarkdownV2Key.body),
                        )
                        .data !=
                    'Hello');
        frame++
      ) {
        await tester.pump(const Duration(milliseconds: 33));
      }
      await tester.pump(const Duration(milliseconds: 33));
      final body = find.byKey(AppStreamingMarkdownV2Key.body);
      final dots = find.byKey(AppStreamingMarkdownV2Key.caret);
      expect(tester.widget<AstaraMarkdown>(body).data, 'Hello');
      expect(dots, findsOneWidget);
      expect(
        tester.getTopLeft(dots).dx,
        lessThan(tester.getTopRight(body).dx - 40),
      );

      final completed = (await repository.getDeepDive(
        domain: InterpretationDomain.summary,
        user: user,
      )).copyWith(content: 'Hello');
      events.add(
        InterpretationDoneStreamEvent(sequence: 2, interpretation: completed),
      );
      for (var frame = 0; frame < 20 && bloc.state.isBusy; frame++) {
        await tester.pump(const Duration(milliseconds: 33));
      }
      await tester.pump();
      expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsNothing);
      expect(tester.widget<AstaraMarkdown>(body).data, 'Hello');
      expect(tester.takeException(), isNull);
    },
  );
}

/// Shared regression journey for widget and device execution.
void lifeMapTabSwitchTests() {
  testWidgets(
    'switching Life Map tabs keeps background readings and cached content',
    (tester) async {
      final user = UserEntity.empty().copyWith(
        accessMode: AccessMode.lifeMap,
        birthHour: 10,
        birthMinute: 30,
        interests: [InterpretationDomain.health],
      );
      final auth = TestAuthBloc(user: user);
      final controllers =
          <InterpretationDomain, StreamController<InterpretationStreamEvent>>{};
      final calls = <InterpretationDomain>[];
      final repository = _FakeInterpretationRepository()
        ..streamFactory = (domain) {
          calls.add(domain);
          return (controllers[domain] ??=
                  StreamController<InterpretationStreamEvent>())
              .stream;
        };
      final summaryBloc = InterpretationDeepDiveBloc(
        repository,
        InterpretationDomain.summary,
        const NoopAnalyticsService(),
      )..add(InterpretationDeepDiveEvent.started(user: user));
      final healthBloc = InterpretationDeepDiveBloc(
        repository,
        InterpretationDomain.health,
        const NoopAnalyticsService(),
      );
      var currentDomain = InterpretationDomain.summary;
      addTearDown(() async {
        await summaryBloc.close();
        await healthBloc.close();
        await auth.close();
        for (final controller in controllers.values) {
          await controller.close();
        }
      });
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            navigatorKey: rootNavigatorKey,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.western,
            home: MultiBlocProvider(
              providers: [BlocProvider<AuthBloc>.value(value: auth)],
              child: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      ChartLifeAspectTabs(
                        currentDomain: currentDomain,
                        onTabChanged: (domain) {
                          currentDomain = domain;
                          if (domain == InterpretationDomain.health) {
                            healthBloc.add(
                              InterpretationDeepDiveEvent.started(user: user),
                            );
                          }
                        },
                      ),
                      ChartLifeAspectContent(
                        interpretationDeepDiveBloc: summaryBloc,
                        onRetry: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      controllers[InterpretationDomain.summary]!.add(
        const InterpretationTextDeltaStreamEvent(
          sequence: 1,
          content: 'Summary partial',
        ),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(ChartKey.lifeAspectTab(InterpretationDomain.health.name)),
      );
      await tester.pump();
      expect(controllers[InterpretationDomain.summary]!.hasListener, isTrue);
      final completed = (await repository.getDeepDive(
        domain: InterpretationDomain.summary,
        user: user,
      )).copyWith(content: 'Summary completed in background');
      controllers[InterpretationDomain.summary]!.add(
        InterpretationDoneStreamEvent(sequence: 2, interpretation: completed),
      );
      await tester.pump();
      expect(currentDomain, InterpretationDomain.health);
      await tester.tap(
        find.byKey(ChartKey.lifeAspectTab(InterpretationDomain.summary.name)),
      );
      await tester.pump();
      expect(summaryBloc.state.content, 'Summary completed in background');
      expect(calls, [
        InterpretationDomain.summary,
        InterpretationDomain.health,
      ]);
      expect(tester.takeException(), isNull);
    },
  );
}
