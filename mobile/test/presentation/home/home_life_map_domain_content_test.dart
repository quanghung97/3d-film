import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/interpretation/apis/interpretation_api.dart';
import 'package:lifelight/data/interpretation/datasources/interpretation_stream_data_source.dart';
import 'package:lifelight/data/interpretation/repositories/interpretation_repository_impl.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/life_map_tabs/home_life_map_domain_content.dart';

void main() {
  testWidgets('keeps the card background behind the life-map content', (
    tester,
  ) async {
    final bloc = InterpretationDeepDiveBloc(_FakeInterpretationRepository())
      ..add(
        InterpretationDeepDiveEvent.started(
          domain: InterpretationDomain.summary,
          user: UserEntity.empty(),
        ),
      );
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
              child: const HomeLifeMapDomainContent(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final cardFrame = find.byKey(AppDialogBgKey.surface);
    expect(cardFrame, findsOneWidget);
    final content = find.byKey(HomeKey.lifeMapDomainContent);
    expect(content, findsOneWidget);
    expect(tester.getSize(cardFrame), tester.getSize(content));

    final markdown = tester.widget<MarkdownBody>(
      find.byKey(AppStreamingMarkdownKey.body),
    );
    final style = markdown.styleSheet!;
    expect(style.h2!.fontSize, greaterThan(style.p!.fontSize!));
    expect(style.h2!.fontSize, lessThan(style.p!.fontSize! * 1.1));
    expect(style.h2!.fontWeight, FontWeight.w600);
    expect((style.blockquoteDecoration! as BoxDecoration).color, isNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets('scrolls long Markdown with fixed decorative ends', (
    tester,
  ) async {
    final bloc =
        InterpretationDeepDiveBloc(
          _FakeInterpretationRepository(longContent: true),
        )..add(
          InterpretationDeepDiveEvent.started(
            domain: InterpretationDomain.summary,
            user: UserEntity.empty(),
          ),
        );
    addTearDown(bloc.close);
    final controller = ScrollController();
    addTearDown(controller.dispose);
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
                controller: controller,
                child: const HomeLifeMapDomainContent(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final surface = find.byKey(AppDialogBgKey.surface);
    final content = find.byKey(HomeKey.lifeMapDomainContent);
    expect(tester.getSize(surface), tester.getSize(content));
    expect(tester.getSize(content).height, greaterThan(3000));
    expect(tester.getSize(find.byKey(AppDialogBgKey.topSlice)).height, 16);
    final middle = find.byKey(AppDialogBgKey.middleSlice);
    final frame = find.byKey(AppDialogBgKey.frame);
    final scale = tester.getSize(frame).height / 392;
    expect(
      tester.getTopLeft(frame).dy + 16 * scale,
      closeTo(tester.getTopLeft(middle).dy, 0.001),
    );
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(
      tester.getBottomRight(find.byKey(AppDialogBgKey.bottomSlice)).dy,
      closeTo(tester.getBottomRight(content).dy, 0.001),
    );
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
    final bloc = InterpretationDeepDiveBloc(repository)
      ..add(
        InterpretationDeepDiveEvent.started(
          domain: InterpretationDomain.summary,
          user: UserEntity.empty(),
        ),
      );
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
              child: const HomeLifeMapDomainContent(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(AppStreamingMarkdownKey.waitingLabel), findsOneWidget);
    expect(find.byKey(AppStreamingMarkdownKey.caret), findsOneWidget);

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
    expect(bloc.state.currentContent, 'Streaming first chunk');
    for (
      var frame = 0;
      frame < 10 && find.byKey(AppStreamingMarkdownKey.body).evaluate().isEmpty;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 33));
    }

    final partial = tester.widget<MarkdownBody>(
      find.byKey(AppStreamingMarkdownKey.body),
    );
    expect(partial.data, isNotEmpty);
    expect(partial.data.length, lessThan('Streaming first chunk'.length));
    await tester.pump(const Duration(seconds: 2));

    final markdown = tester.widget<MarkdownBody>(
      find.byKey(AppStreamingMarkdownKey.body),
    );
    expect(markdown.data, contains('Streaming first chunk'));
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
    expect(find.byKey(AppStreamingMarkdownKey.caret), findsNothing);
    expect(
      tester
          .widget<MarkdownBody>(find.byKey(AppStreamingMarkdownKey.body))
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

  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) async => Interpretation(
    domain: domain,
    timeScope: InterpretationTimeScope.day,
    scopeDate: DateTime(2026, 9, 22),
    mode: ConversationMode.western,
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
    return Stream.value(
      InterpretationDoneStreamEvent(
        sequence: 1,
        interpretation: Interpretation(
          domain: domain,
          timeScope: InterpretationTimeScope.day,
          scopeDate: DateTime(2026, 9, 22),
          mode: ConversationMode.western,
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
