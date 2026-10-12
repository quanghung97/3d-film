import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/interpretation/apis/interpretation_api.dart';
import 'package:lifelight/data/interpretation/datasources/interpretation_stream_data_source.dart';
import 'package:lifelight/data/interpretation/repositories/interpretation_repository_impl.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_content.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_tabs.dart';

import '../../../../support/test_auth_bloc.dart';

void main() {
  lifeMapTabSwitchTests();
  lifeMapStreamingIndicatorJourneyTests();
  lifeMapAnnualCacheJourneyTests();
  testWidgets('sets the reading on the night sky in the Figma body style', (
    tester,
  ) async {
    final bloc = InterpretationDeepDiveBloc(
      _FakeInterpretationRepository(),
      InterpretationDomain.summary,
      const NoopAnalyticsService(),
    )..add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
    addTearDown(bloc.close);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.western,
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

    final markdown = tester.widget<LifelightMarkdown>(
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
    )..add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
    addTearDown(bloc.close);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.western,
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
    );
    final bloc = InterpretationDeepDiveBloc(
      repository,
      InterpretationDomain.summary,
      const NoopAnalyticsService(),
    )..add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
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

    final partial = tester.widget<LifelightMarkdown>(
      find.byKey(AppStreamingMarkdownV2Key.body),
    );
    expect(partial.data, 'Streaming first chunk');
    expect(partial.isStreaming, isTrue);
    await tester.pump(const Duration(seconds: 2));

    final markdown = tester.widget<LifelightMarkdown>(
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
          .widget<LifelightMarkdown>(find.byKey(AppStreamingMarkdownV2Key.body))
          .data,
      'Streaming first chunk',
    );
  });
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
  _FakeInterpretationRepository({this.longContent = false});

  final bool longContent;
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
    content: longContent
        ? List.filled(
            100,
            '## Sức khỏe & Sinh lực\n\nA grounded **interpretation** for today.\n\n> A reminder to rest.\n\n',
          ).join()
        : 'Focus this day interpretation for the health domain.\n\n'
              '> A grounded reminder for today.\n\n'
              '## Sức khỏe & Sinh lực — Cái nhìn tổng thể\n\n'
              'A grounded interpretation for today.',
    generatedAt: DateTime(2026, 9, 22),
  );

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) {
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
          content: longContent
              ? List.filled(
                  100,
                  '## Sức khỏe & Sinh lực\n\nA grounded **interpretation** for today.\n\n> A reminder to rest.\n\n',
                ).join()
              : 'Focus this day interpretation for the health domain.\n\n'
                    '> A grounded reminder for today.\n\n'
                    '## Sức khỏe & Sinh lực — Cái nhìn tổng thể\n\n'
                    'A grounded interpretation for today.',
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
    );
    final bloc = InterpretationDeepDiveBloc(
      repository,
      InterpretationDomain.health,
      const NoopAnalyticsService(),
    )..add(InterpretationDeepDiveEvent.started(user: UserEntity.empty()));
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
          .widget<LifelightMarkdown>(find.byKey(AppStreamingMarkdownV2Key.body))
          .data,
      'Cached annual health reading',
    );
    expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

/// Shared active-to-finished Life Map streaming journey for widget and device execution.
void lifeMapStreamingIndicatorJourneyTests() {
  testWidgets(
    'Life Map dots follow a streamed delta and disappear at completion',
    (tester) async {
      final events = StreamController<InterpretationStreamEvent>();
      final repository = _FakeInterpretationRepository()
        ..streamFactory = (_) => events.stream;
      final user = UserEntity.empty();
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

      events.add(
        const InterpretationTextDeltaStreamEvent(sequence: 1, content: 'Hello'),
      );
      for (
        var frame = 0;
        frame < 20 &&
            (find.byKey(AppStreamingMarkdownV2Key.body).evaluate().isEmpty ||
                tester
                        .widget<LifelightMarkdown>(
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
      expect(tester.widget<LifelightMarkdown>(body).data, 'Hello');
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
      expect(tester.widget<LifelightMarkdown>(body).data, 'Hello');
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
