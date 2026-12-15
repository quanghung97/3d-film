import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/identifiers/client_message_id_generator.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:astara/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/domain/conversation/entities/conversation_detail.dart';
import 'package:astara/domain/conversation/entities/conversation_language.dart';
import 'package:astara/domain/conversation/entities/conversation_message.dart';
import 'package:astara/domain/conversation/entities/conversation_message_page.dart';
import 'package:astara/domain/conversation/entities/conversation_page.dart';
import 'package:astara/domain/conversation/entities/conversation_persona.dart';
import 'package:astara/domain/conversation/entities/conversation_stream_event.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/conversation/entities/send_message_result.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_detail_screen.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';

import '../../support/conversation_location_test_doubles.dart';
import '../../support/conversation_repository_test_stubs.dart';
import '../../support/conversation_suggestion_fixtures.dart';
import '../../support/test_auth_bloc.dart';
import '../../visual/ui_evidence_capture.dart';

const _questions = {
  'general.unexpectedTurns':
      'What unexpected turns might show up in my week, and how can I prepare for them?',
  'general.importantDay':
      'I have something important on my plate today. What energy is on my side?',
  'general.planWeek':
      'How should I plan my week to make the most of my best days?',
  'general.tomorrowFocus':
      'What one thing should I focus on to make tomorrow go well?',
  'general.weeklyTheme':
      'What theme is running through my week, and where should my attention go?',
};

void main() {
  setUpAll(loadUiEvidenceFonts);

  for (final question in _questions.entries) {
    testWidgets(
      'tapping ${question.key} immediately sends once, without prefill',
      (tester) async {
        final fixture = await _pumpDraft(tester);
        final action = find.byKey(
          ConversationComposeKey.suggestion(question.key),
        );
        expect(action, findsOneWidget);
        expect(
          tester
              .widget<Text>(
                find.byKey(ConversationComposeKey.suggestionText(question.key)),
              )
              .data,
          question.value,
        );
        await tester.ensureVisible(action);
        await tester.tap(action);
        await tester.tap(action);
        await _pumpFrames(tester);

        expect(fixture.repository.inputs, hasLength(1));
        expect(fixture.repository.inputs.single.message, question.value);
        expect(
          tester
              .widget<TextField>(
                find.byKey(ConversationComposeKey.questionField),
              )
              .controller!
              .text,
          isEmpty,
        );
        expect(fixture.bloc.state.pendingUserMessage?.content, question.value);
        expect(find.byKey(ConversationComposeKey.content), findsNothing);
      },
    );
  }

  testWidgets('suggested send adopts the chat and updates the shared list', (
    tester,
  ) async {
    final fixture = await _pumpDraft(tester);
    await tester.ensureVisible(
      find.byKey(ConversationComposeKey.suggestion('general.weeklyTheme')),
    );
    await tester.tap(
      find.byKey(ConversationComposeKey.suggestion('general.weeklyTheme')),
    );
    await _pumpFrames(tester);
    expect(fixture.repository.inputs, hasLength(1));
    fixture.repository.accept();
    await _pumpFrames(tester);

    expect(fixture.bloc.state.isDraft, isFalse);
    expect(fixture.bloc.state.conversationId, 'suggested-conversation');
    expect(
      fixture.list.state.conversations.single.latestMessagePreview,
      _questions['general.weeklyTheme'],
    );
    expect(
      find.byKey(ConversationDetailKey.messageContent('suggested-user')),
      findsOneWidget,
    );
    expect(fixture.repository.streamRequests, 1);
    expect(find.byKey(ConversationComposeKey.content), findsNothing);
  });

  testWidgets(
    'suggested send keeps the existing server quota failure and retry',
    (tester) async {
      final fixture = await _pumpDraft(tester);
      await tester.tap(
        find.byKey(ConversationComposeKey.suggestion('general.planWeek')),
      );
      await _pumpFrames(tester);
      fixture.repository.pending.completeError(
        const AppFailure(AppFailureReason.quotaExhausted),
      );
      await _pumpFrames(tester);

      expect(fixture.repository.inputs, hasLength(1));
      expect(
        fixture.bloc.state.nonBlockingError?.reason,
        AppFailureReason.quotaExhausted,
      );
      expect(
        find.byKey(ConversationDetailKey.sendFailureToast),
        findsOneWidget,
      );
      final clientId = fixture.repository.inputs.single.clientMessageId;
      expect(
        find.byKey(ConversationDetailKey.pendingRetry(clientId)),
        findsOneWidget,
      );
      expect(find.byKey(ConversationComposeKey.content), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    },
  );

  testWidgets('new conversation renders exact topics and controlled evidence', (
    tester,
  ) async {
    await _pumpDraft(tester);
    expect(
      tester
          .widget<SingleChildScrollView>(
            find.byKey(ConversationComposeKey.suggestionsScrollable),
          )
          .physics,
      isA<ClampingScrollPhysics>(),
    );
    for (final topic in const {
      'general': 'General',
      'self': 'Self',
      'love': 'Love',
      'social': 'Social',
      'work': 'Work',
    }.entries) {
      expect(
        tester
            .widget<Text>(
              find.byKey(ConversationComposeKey.topicText(topic.key)),
            )
            .data,
        topic.value,
      );
    }
    if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
      expect(
        tester.getCenter(find.byKey(ConversationComposeKey.topic('work'))).dy,
        tester
            .getCenter(find.byKey(ConversationComposeKey.topic('general')))
            .dy,
      );
    }
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        ConversationComposeKey.evidence,
        screen: 'priest-new-conversation',
        state: 'after-general-default',
        locale: 'en',
        theme: 'western',
      ),
    );
  });

  final sourceCopy = loadConversationSuggestionCopy();
  for (final locale in ['en', 'vi']) {
    testWidgets(
      'all 100 suggestions match the localization bundle in $locale',
      (tester) async {
        final fixture = await _pumpDraft(tester, locale: locale);
        for (final topic in conversationSuggestionIds.entries) {
          final topicFinder = find.byKey(
            ConversationComposeKey.topic(topic.key),
          );
          await tester.ensureVisible(topicFinder);
          await tester.tap(topicFinder);
          await tester.pump();
          expect(
            tester
                .getSemantics(topicFinder)
                .getSemanticsData()
                .flagsCollection
                .isSelected,
            Tristate.isTrue,
          );
          final copy = sourceCopy[topic.key]![locale]!;
          expect(copy, hasLength(20));
          for (var i = 0; i < topic.value.length; i++) {
            final id = '${topic.key}.${topic.value[i]}';
            final text = find.byKey(ConversationComposeKey.suggestionText(id));
            await tester.ensureVisible(text);
            await tester.pump();
            expect(tester.widget<Text>(text).data, copy[i]);
          }
          expect(fixture.repository.inputs, isEmpty);
          await tester.ensureVisible(topicFinder);
          await tester.pump();
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              ConversationComposeKey.evidence,
              screen: 'priest-new-conversation',
              state: 'after-${topic.key}-questions',
              locale: locale,
              theme: 'western',
            ),
          );
        }
        final last = find.byKey(
          ConversationComposeKey.suggestion('work.growSavings'),
        );
        await tester.ensureVisible(last);
        await tester.tap(last);
        await _pumpFrames(tester);
        expect(
          fixture.repository.inputs.single.message,
          sourceCopy['work']![locale]!.last,
        );
      },
    );
  }

  for (final scenario in const [
    (Size(320, 568), 1.5, 'vi', 0.0),
    (Size(844, 390), 1.0, 'en', 0.0),
    (Size(768, 1024), 1.0, 'vi', 0.0),
    (Size(390, 844), 1.0, 'en', 300.0),
  ]) {
    testWidgets(
      'suggestions remain usable at ${scenario.$1} scale ${scenario.$2} ${scenario.$3} keyboard ${scenario.$4}',
      (tester) async {
        await _pumpDraft(
          tester,
          size: scenario.$1,
          textScale: scenario.$2,
          locale: scenario.$3,
          keyboard: scenario.$4,
        );
        final topics = tester.getRect(
          find.byKey(ConversationComposeKey.topics),
        );
        for (final id in ['general', 'self', 'love', 'social', 'work']) {
          expect(
            tester
                .getRect(find.byKey(ConversationComposeKey.topic(id)))
                .center
                .dy,
            closeTo(topics.center.dy, 0.5),
          );
        }
        await tester.ensureVisible(
          find.byKey(ConversationComposeKey.suggestion('general.weeklyTheme')),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        final text = tester.widget<Text>(
          find.byKey(
            ConversationComposeKey.suggestionText('general.weeklyTheme'),
          ),
        );
        expect(
          text.data,
          scenario.$3 == 'vi'
              ? 'Tuần này xoay quanh chủ đề gì, và mình nên dồn sự chú ý vào đâu?'
              : _questions['general.weeklyTheme'],
        );
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            ConversationComposeKey.evidence,
            screen: 'priest-new-conversation',
            state: 'after-general-scale-${scenario.$2}-keyboard-${scenario.$4}',
            locale: scenario.$3,
            theme: 'western',
          ),
        );
      },
    );
  }
}

Future<
  ({
    SuggestionRepository repository,
    ConversationDetailBloc bloc,
    ConversationListBloc list,
  })
>
_pumpDraft(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  String locale = 'en',
  double keyboard = 0,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = SuggestionRepository();
  final cache = _Cache();
  final auth = TestAuthBloc.withQuota(remaining: 1, limit: 1);
  final bloc = ConversationDetailBloc(
    repository,
    cache,
    FakeLocationManager(testCoordinate()),
    testLanguageManager(locale),
    _Ids(),
    EventTrackingManager(const NoopAnalyticsService()),
    'test-user',
    auth,
  );
  final list = ConversationListBloc(repository, cache, 'test-user');
  addTearDown(() async {
    if (repository.inputs.isNotEmpty && !repository.pending.isCompleted) {
      repository.accept();
      await _pumpFrames(tester);
    }
    await bloc.close();
    await list.close();
    await auth.close();
  });
  bloc.add(const ConversationDetailEvent.draftStarted());
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        navigatorKey: rootNavigatorKey,
        theme: AppTheme.western,
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            viewInsets: EdgeInsets.only(bottom: keyboard),
          ),
          child: child!,
        ),
        home: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: bloc),
            BlocProvider.value(value: list),
            BlocProvider<AuthBloc>.value(value: auth),
          ],
          child: const RepaintBoundary(
            key: ConversationComposeKey.evidence,
            child: ConversationDetailScreen(isDraft: true),
          ),
        ),
      ),
    ),
  );
  await _pumpFrames(tester);
  if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
    final context = tester.element(find.byKey(ConversationDetailKey.screen));
    await tester.runAsync(() async {
      await precacheImage(
        Assets.images.transitOrbit.backgroundMoon.provider(),
        context,
      );
      await precacheImage(Assets.icons.iconMessageStar.provider(), context);
    });
    await tester.pump();
  }
  return (repository: repository, bloc: bloc, list: list);
}

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump();
  }
}

final class SuggestionRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  final inputs = <CreateConversationInput>[];
  final pending = Completer<SendMessageResult>();
  int streamRequests = 0;
  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) {
    inputs.add(input);
    return pending.future;
  }

  void accept() => pending.complete(
    const SendMessageResult(
      conversationId: 'suggested-conversation',
      userMessageId: 'suggested-user',
      assistantMessageId: 'suggested-assistant',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    ),
  );
  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async => const ConversationPage(
    conversations: [],
    endCursor: null,
    hasNextPage: false,
  );
  @override
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = 20,
  }) async => ConversationDetail(
    id: conversationId,
    title: inputs.single.message,
    settings: const ConversationSettings(
      mode: AstrologyMode.western,
      personaId: ConversationPersona.digitalSoulmate,
      language: ConversationLanguage.en,
    ),
    messages: ConversationMessagePage(
      messages: [
        ConversationMessage(
          id: 'suggested-user',
          role: ConversationMessageRole.user,
          content: inputs.single.message,
          status: ConversationMessageStatus.completed,
          isComplete: true,
          latestEventSequence: 0,
          createdAt: DateTime.utc(2026, 10, 19),
        ),
        ConversationMessage(
          id: 'suggested-assistant',
          role: ConversationMessageRole.assistant,
          content: '',
          status: ConversationMessageStatus.queued,
          isComplete: false,
          latestEventSequence: 1,
          createdAt: DateTime.utc(2026, 10, 19),
        ),
      ],
      startCursor: null,
      endCursor: null,
      hasNextPage: false,
      hasPreviousPage: false,
    ),
    lastMessageAt: DateTime.utc(2026, 10, 19),
    createdAt: DateTime.utc(2026, 10, 19),
  );
  @override
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) {
    streamRequests++;
    return const Stream.empty();
  }
}

final class _Cache implements IConversationCache {
  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {}
  @override
  Future<void> upsertAcceptedSeed({
    required String ownerUserId,
    required ConversationAcceptedSeed seed,
    required DateTime updatedAt,
  }) async {}
  @override
  Future<void> clearOwner({required String ownerUserId}) async {}
  @override
  Future<ConversationCacheEntry?> readConversation({
    required String ownerUserId,
    required String conversationId,
  }) async => null;
  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => [];
  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {}
}

final class _Ids implements IClientMessageIdGenerator {
  @override
  String generate() => '11111111-1111-4111-8111-111111111111';
}
