import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/identifiers/client_message_id_generator.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:astara/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:astara/domain/conversation/entities/conversation_detail.dart';
import 'package:astara/domain/conversation/entities/conversation_language.dart';
import 'package:astara/domain/conversation/entities/conversation_message.dart';
import 'package:astara/domain/conversation/entities/conversation_message_page.dart';
import 'package:astara/domain/conversation/entities/conversation_page.dart';
import 'package:astara/domain/conversation/entities/conversation_persona.dart';
import 'package:astara/domain/conversation/entities/conversation_stream_event.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/conversation/entities/send_message_input.dart';
import 'package:astara/domain/conversation/entities/send_message_result.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/domain/location/entities/location_coordinate.dart';
import 'package:astara/domain/location/entities/location_permission_state.dart';
import 'package:astara/domain/location/i_location_manager.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_detail_screen.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/conversation_list_screen.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/nav_home/home_transit_orbit_screen.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:astara_markdown/astara_markdown.dart';

import '../test/presentation/conversation_detail/widgets/conversation_markdown_fixture.dart';
import '../test/support/chat_scroll_expectations.dart';
import '../test/support/markdown_contrast.dart';
import '../test/support/markdown_table_expectations.dart';
import '../test/support/conversation_repository_test_stubs.dart';
import '../test/support/fake_transit_repository.dart';
import '../test/support/fake_upcoming_transit_cache.dart';
import '../test/support/notification_repository_test_stubs.dart';
import '../test/support/test_auth_bloc.dart';
import '../test/support/upcoming_transit_fixtures.dart';

const _figmaUserMessage =
    "I'm feeling stagnant in my creative work. Is there a planetary blockage "
    'currently affecting my drive, and how can I remedy this?';
const _figmaAssistantMessage =
    'Cảm ơn bạn! Bạn nhận thấy bản thân phù hợp với nhóm\u00a0Song Tử '
    '(Gemini)\u00a0— thông minh, linh hoạt, giỏi giao tiếp, đa năng. Đây là một '
    'tín hiệu ban đầu khá rõ ràng.\nTuy nhiên, để xác nhận chính xác hơn, '
    'tôi muốn hỏi thêm về\u00a0hướng phát triển và lĩnh vực chủ đạo\u00a0trong cuộc '
    'đời bạn — điều này phụ thuộc vào vị trí của sao chủ trì Mọc '
    '(Ascendant ruler), và mỗi cung Mọc cho ra một kết quả rất khác nhau.';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('creates, streams, follows up, reconciles, and loads older messages', (
    tester,
  ) async {
    final repository = _RealtimeConversationRepository();
    final payments = _QuotaPaymentRepository(repository);
    final cache = _ConversationCache();
    final router = _buildRouter(repository, cache, paymentRepository: payments);
    addTearDown(() async {
      router.dispose();
      await repository.dispose();
    });

    await tester.pumpWidget(_harness(router));
    await _pumpFrames(tester);

    expect(find.byKey(ConversationListKey.emptyState), findsOneWidget);
    final listRequestsBeforeRefresh = repository.listRequestCount;
    await tester.drag(
      find.byKey(ConversationListKey.scrollable),
      const Offset(0, 400),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await _pumpUntil(
      tester,
      () => repository.listRequestCount > listRequestsBeforeRefresh,
    );
    expect(repository.listRequestCount, listRequestsBeforeRefresh + 1);
    await _pumpFrames(tester);
    final topics = find.byKey(ConversationComposeKey.topics);
    final initialTopics = tester.getRect(topics);
    await tester.drag(
      find.byKey(ConversationListKey.scrollable),
      const Offset(0, -350),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(topics), initialTopics);
    // Category selection only changes suggestions; choosing a question submits.
    await tester.tap(find.byKey(ConversationComposeKey.topic('work')));
    await tester.pump();
    expect(repository.createdInputs, isEmpty);
    expect(
      tester
          .widget<Text>(
            find.byKey(
              ConversationComposeKey.suggestionText('work.careerGrowth'),
            ),
          )
          .data,
      'What can I do this year to move up in my career?',
    );
    final suggestedQuestion = tester
        .widget<Text>(
          find.byKey(
            ConversationComposeKey.suggestionText('work.careerGrowth'),
          ),
        )
        .data!;
    await tester.tap(
      find.byKey(ConversationComposeKey.suggestion('work.careerGrowth')),
    );
    await tester.tap(
      find.byKey(ConversationComposeKey.suggestion('work.careerGrowth')),
    );
    await _pumpUntilAbsent(tester, ConversationComposeKey.content);

    expect(repository.createdInputs, hasLength(1));
    expect(repository.createdInputs.single.message, suggestedQuestion);
    expect(
      tester
          .widget<TextField>(find.byKey(ConversationComposeKey.questionField))
          .controller!
          .text,
      isEmpty,
    );
    expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
    expect(repository.streamAfter, [1]);
    final sharedList = tester
        .element(find.byKey(ConversationDetailKey.screen))
        .read<ConversationListBloc>();
    expect(
      sharedList.state.conversations.single.latestMessagePreview,
      suggestedQuestion,
    );
    expect(
      sharedList.state.conversations.single.latestGenerationStatus,
      ConversationGenerationStatus.queued,
    );

    final waiting = find.byKey(AppStreamingMarkdownV2Key.waitingLabel);
    expect(waiting, findsOneWidget);
    final firstWaitingCopy = tester
        .widget<Text>(waiting)
        .textSpan!
        .toPlainText();
    final l10n = AppLocalizations.of(tester.element(waiting))!;
    expect(
      firstWaitingCopy,
      isNot(contains(l10n.conversationDetailChartGuidanceLabel)),
    );
    await _pumpUntil(
      tester,
      () =>
          tester.widget<Text>(waiting).textSpan!.toPlainText() !=
          firstWaitingCopy,
      timeout: const Duration(seconds: 6),
    );

    expect(repository.renderedReads, isNot(contains('assistant-message-1')));
    repository.emit(
      const ConversationStatusStreamEvent(
        sequence: 2,
        assistantMessageId: 'assistant-message-1',
        status: ConversationMessageStatus.generating,
      ),
    );
    repository.emit(
      const ConversationTextDeltaStreamEvent(
        sequence: 3,
        assistantMessageId: 'assistant-message-1',
        content: conversationContrastMarkdown,
      ),
    );
    repository.emit(
      ConversationDoneStreamEvent(
        sequence: 4,
        assistantMessageId: 'assistant-message-1',
        completedAt: DateTime.utc(2026, 9, 16, 1, 2),
      ),
    );
    await _pumpFrames(tester);

    expect(
      find.byKey(ConversationDetailKey.messageContent('assistant-message-1')),
      findsOneWidget,
    );
    expect(repository.latestAssistant?.isComplete, isTrue);
    expect(waiting, findsNothing);
    await expectClampedChatTranscript(tester, ConversationDetailKey.scrollable);
    if (const bool.fromEnvironment('CAPTURE_CHAT_CLAMPING')) {
      final stamp = DateTime.now()
          .toIso8601String()
          .substring(0, 19)
          .replaceAll('-', '')
          .replaceAll(':', '')
          .replaceAll('T', '-');
      await binding.takeScreenshot(
        'conversation-detail--after-clamped-stream-complete--iphone-14-pro-max--en--western--$stamp',
      );
    }
    final completedRoot = ConversationDetailKey.messageContent(
      'assistant-message-1',
    );
    await _pumpUntil(
      tester,
      () => markdownTextSamples(
        tester,
        completedRoot,
        background: tester
            .element(find.byKey(completedRoot))
            .appColors
            .surface
            .assistantBubble,
      ).map((sample) => sample.text).join().contains('rhythm'),
    );
    expectMarkdownContrast(
      tester,
      completedRoot,
      background: tester
          .element(find.byKey(completedRoot))
          .appColors
          .surface
          .assistantBubble,
      expectedTokens: conversationContrastVisibleText,
    );
    if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
      final stamp = DateTime.now().toIso8601String().replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );
      await binding.takeScreenshot(
        'markdown-contrast--conversation-stream-complete--iphone-14-pro-max--en--western--$stamp',
      );
    }
    expectMarkdownTablesFit(tester, completedRoot, expectWrappedText: true);
    await _pumpUntil(
      tester,
      () => repository.renderedReads.contains('assistant-message-1'),
    );

    await _pumpUntil(
      tester,
      () =>
          tester
              .element(find.byKey(ConversationDetailKey.screen))
              .read<ConversationDetailBloc>()
              .state
              .canSubmit &&
          find.byKey(ConversationComposeKey.sendLoading).evaluate().isEmpty,
    );
    await tester.tap(find.byKey(ConversationComposeKey.questionField));
    await _pumpFrames(tester);
    await tester.enterText(
      find.byKey(ConversationComposeKey.questionField),
      'Can you explain that further?',
    );
    await _pumpUntil(
      tester,
      () =>
          tester
              .widget<TextField>(
                find.byKey(ConversationComposeKey.questionField),
              )
              .controller!
              .text ==
          'Can you explain that further?',
    );
    final composerField = tester.widget<TextField>(
      find.byKey(ConversationComposeKey.questionField),
    );
    expect(composerField.enabled, isTrue);
    expect(composerField.controller!.text, 'Can you explain that further?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(tester, () => repository.sentInputs.isNotEmpty);
    expect(repository.sentInputs, hasLength(1));
    await _pumpUntil(tester, () => repository.streamAfter.length == 2);
    expect(repository.streamAfter, [1, 1]);
    expect(
      tester.widget<Text>(find.byKey(AppBarWrapperKey.description)).data,
      '3 of 5 remaining today',
    );
    expect(
      sharedList.state.conversations.single.latestMessagePreview,
      'Can you explain that further?',
    );

    repository.emit(
      const ConversationStatusStreamEvent(
        sequence: 2,
        assistantMessageId: 'assistant-message-2',
        status: ConversationMessageStatus.generating,
      ),
    );
    repository.emit(
      const ConversationTextDeltaStreamEvent(
        sequence: 3,
        assistantMessageId: 'assistant-message-2',
        content: 'Here is the next detail.',
      ),
    );
    await _pumpFrames(tester);

    final detailContext = tester.element(
      find.byKey(ConversationDetailKey.screen),
    );
    detailContext.read<ConversationDetailBloc>().add(
      const ConversationDetailEvent.appLifecycleChanged(
        AppLifecycleState.paused,
      ),
    );
    await _pumpFrames(tester);
    expect(repository.streamCancelCount, greaterThanOrEqualTo(1));

    repository.completeLatestAssistant();
    final detailRequestCountBeforeResume = repository.detailRequests.length;
    detailContext.read<ConversationDetailBloc>().add(
      const ConversationDetailEvent.appLifecycleChanged(
        AppLifecycleState.resumed,
      ),
    );
    await _pumpUntil(
      tester,
      () => repository.detailRequests.length > detailRequestCountBeforeResume,
    );
    await _pumpUntil(
      tester,
      () => !detailContext.read<ConversationDetailBloc>().state.isRefreshing,
    );
    expect(repository.detailRequests.last, isNull);
    expect(repository.latestAssistant?.isComplete, isTrue);
    final detailState = detailContext.read<ConversationDetailBloc>().state;
    expect(detailState.hasOlderMessages, isTrue);
    expect(detailState.olderCursor, 'older-1');
    final alreadyLoadedOlder = detailState.conversation!.messages.messages.any(
      (message) => message.id == 'older-user-1',
    );
    if (!alreadyLoadedOlder) {
      await tester.drag(
        find.byKey(ConversationDetailKey.scrollable),
        const Offset(0, -500),
      );
      await _pumpFrames(tester);
    }
    final olderRequestCountBeforeScroll = repository.detailRequests
        .where((cursor) => cursor == 'older-1')
        .length;

    for (
      var attempt = 0;
      attempt < 8 &&
          !alreadyLoadedOlder &&
          repository.detailRequests
                  .where((cursor) => cursor == 'older-1')
                  .length <=
              olderRequestCountBeforeScroll;
      attempt++
    ) {
      await tester.drag(
        find.byKey(ConversationDetailKey.scrollable),
        const Offset(0, 600),
      );
      await _pumpFrames(tester);
    }

    if (!alreadyLoadedOlder) {
      expect(
        repository.detailRequests.where((cursor) => cursor == 'older-1').length,
        greaterThan(olderRequestCountBeforeScroll),
      );
    }
    expect(
      repository.detailRequests.where((cursor) => cursor == 'older-1'),
      isNotEmpty,
    );
    await _pumpUntil(
      tester,
      () => detailContext
          .read<ConversationDetailBloc>()
          .state
          .conversation!
          .messages
          .messages
          .any((message) => message.id == 'older-user-1'),
    );
    expect(
      detailContext
          .read<ConversationDetailBloc>()
          .state
          .conversation!
          .messages
          .messages,
      contains(
        isA<ConversationMessage>().having(
          (message) => message.id,
          'id',
          'older-user-1',
        ),
      ),
    );
    for (
      var attempt = 0;
      attempt < 4 &&
          find
              .byKey(ConversationDetailKey.messageRow('older-user-1'))
              .evaluate()
              .isEmpty;
      attempt++
    ) {
      await tester.drag(
        find.byKey(ConversationDetailKey.scrollable),
        const Offset(0, 600),
      );
      await _pumpFrames(tester);
    }
    expect(
      find.byKey(ConversationDetailKey.messageRow('older-user-1')),
      findsOneWidget,
    );
    final historyRoot = ConversationDetailKey.messageContent(
      'older-assistant-1',
    );
    await tester.dragUntilVisible(
      find.byKey(historyRoot),
      find.byKey(ConversationDetailKey.scrollable),
      const Offset(0, 300),
    );
    await _pumpFrames(tester);
    expect(find.byKey(historyRoot), findsOneWidget);
    expectMarkdownContrast(
      tester,
      historyRoot,
      background: tester
          .element(find.byKey(historyRoot))
          .appColors
          .surface
          .assistantBubble,
      expectedTokens: conversationContrastVisibleText,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('asks the Priest about a passage of a Home transit', (
    tester,
  ) async {
    final repository = _RealtimeConversationRepository();
    final cache = _ConversationCache();
    final router = _buildRouter(
      repository,
      cache,
      initialLocation: Routes.home,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_harness(router));
    await tester.pumpAndSettle();

    final event = UpcomingTransitFixtures.transits.first;
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(event.id)));
    await tester.pumpAndSettle();

    // Select the reading's first word and ask the Priest about it.
    final reading = find.byKey(HomeKey.transitOrbitDetailDescription);
    await tester.longPressAt(tester.getTopLeft(reading) + const Offset(12, 8));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(HomeKey.transitOrbitDetailSelectionAsk));
    await tester.pumpAndSettle();

    expect(find.byKey(ConversationDetailKey.transitCard), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(ConversationDetailKey.transitCardTitle))
          .data,
      event.title,
    );
    final transitDescription = tester.widget<AstaraMarkdown>(
      find.byKey(ConversationDetailKey.transitCardDescription),
    );
    expect(transitDescription.data, event.description);
    final firstWord = event.description!.split(' ').first;
    expect(
      tester.widget<Text>(find.byKey(ConversationComposeKey.quoteText)).data,
      '“$firstWord”',
    );

    await tester.enterText(
      find.byKey(ConversationComposeKey.questionField),
      'Is this a good time to start?',
    );
    await tester.pump();
    await tester.tap(find.byKey(ConversationComposeKey.sendAction));
    await _pumpUntil(tester, () => repository.createdInputs.isNotEmpty);

    final input = repository.createdInputs.single;
    expect(input.quote, firstWord);
    expect(input.transit?.eventId, event.id);
    expect(input.transit?.title, event.title);

    await _pumpUntil(
      tester,
      () => find
          .byKey(ConversationDetailKey.messageQuote('user-message-1'))
          .evaluate()
          .isNotEmpty,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(ConversationDetailKey.messageQuote('user-message-1')),
          )
          .data,
      '“$firstWord”',
    );
    expect(find.byKey(ConversationComposeKey.quoteHeader), findsNothing);
    expect(tester.takeException(), isNull);
  });

  // The orbit's own "Ask about this transit" link and the detail's button
  // start the same question.
  for (final viaDetail in [true, false]) {
    testWidgets('asks the Priest about a whole Home transit from '
        '${viaDetail ? 'its detail' : 'the orbit'}, starting from its '
        'suggested question', (tester) async {
      const topic = TransitEventTopic(
        topicId: 'work',
        label: 'Work',
        title: 'A clearer direction at work',
        narrative: 'Small choices can help you find a better rhythm.',
        chatQuestion: 'What should I focus on at work?',
      );
      final question = topic.chatQuestion;
      final event = UpcomingTransitFixtures.transits.first.copyWith(
        topics: const [topic],
        chatQuestions: const ['Legacy flat question'],
      );
      final repository = _RealtimeConversationRepository();
      final cache = _ConversationCache();
      final router = _buildRouter(
        repository,
        cache,
        initialLocation: Routes.home,
        upcomingEvents: [event],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(_harness(router));
      await tester.pumpAndSettle();

      if (viaDetail) {
        await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(event.id)));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(HomeKey.transitOrbitDetailSuggestion(question)),
        );
        await tester.tap(
          find.byKey(HomeKey.transitOrbitDetailSuggestion(question)),
        );
      } else {
        await tester.tap(find.byKey(HomeKey.transitOrbitAsk(event.id)));
      }
      await tester.pumpAndSettle();

      expect(find.byKey(ConversationDetailKey.transitCard), findsOneWidget);
      expect(find.byKey(ConversationComposeKey.quoteHeader), findsNothing);
      // Pre-filled, not sent: the user still decides to ask.
      expect(
        tester
            .widget<TextField>(find.byKey(ConversationComposeKey.questionField))
            .controller
            ?.text,
        question,
      );
      expect(repository.createdInputs, isEmpty);

      await tester.tap(find.byKey(ConversationComposeKey.sendAction));
      await _pumpUntil(tester, () => repository.createdInputs.isNotEmpty);

      final input = repository.createdInputs.single;
      expect(input.message, question);
      expect(input.quote, isNull);
      expect(input.transit?.eventId, event.id);
      expect(input.transit?.astroNote, event.astroNote);
      expect(input.transit?.entryAt, event.entryAt);
      expect(input.transit?.exitAt, event.exitAt);

      await _pumpUntil(
        tester,
        () => find
            .byKey(ConversationDetailKey.messageRow('user-message-1'))
            .evaluate()
            .isNotEmpty,
      );
      expect(tester.takeException(), isNull);
    });
  }
}

GoRouter _buildRouter(
  _RealtimeConversationRepository repository,
  _ConversationCache cache, {
  String initialLocation = Routes.conversationList,
  IPaymentRepository? paymentRepository,
  List<TransitEvent>? upcomingEvents,
}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    // Like the app router's shell: the list and the detail share one list
    // BLoC, which the detail refreshes when a generation completes.
    ShellRoute(
      builder: (context, state, child) => BlocProvider(
        create: (_) =>
            ConversationListBloc(repository, cache, 'user-1')
              ..add(const ConversationListEvent.started()),
        child: child,
      ),
      routes: [
        // Home's transit orbit, whose detail asks the Priest about a transit.
        GoRoute(
          path: Routes.home,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>(create: (_) => TestAuthBloc()),
              BlocProvider(
                create: (_) => NotificationBadgeCubit(_NoNotifications()),
              ),
              BlocProvider(
                create: (_) =>
                    HomeUpcomingTransitsCubit(
                      FakeTransitRepository(upcoming: upcomingEvents),
                      FakeUpcomingTransitCache(),
                    )..load(
                      ownerUserId: 'user-1',
                      mode: AstrologyMode.western,
                      languageCode: 'en',
                    ),
              ),
            ],
            child: const Scaffold(body: HomeTransitOrbitScreen()),
          ),
        ),
        GoRoute(
          path: Routes.conversationList,
          builder: (context, state) =>
              const Scaffold(body: ConversationListScreen()),
        ),
        GoRoute(
          path: Routes.conversationDetail,
          builder: (context, state) {
            final seed = state.extra is ConversationAcceptedSeed
                ? state.extra! as ConversationAcceptedSeed
                : null;
            final conversationId = state.pathParameters['conversationId']!;
            // The draft id opens empty and creates its Conversation on first send,
            // on a Home transit's card when asked from one — as the app router.
            final startEvent = conversationId == Routes.draftConversationId
                ? switch (state.extra) {
                    ConversationDraftArgs(:final transit, :final quote) =>
                      ConversationDetailEvent.draftStarted(
                        transit: transit,
                        quote: quote,
                      ),
                    _ => const ConversationDetailEvent.draftStarted(),
                  }
                : ConversationDetailEvent.started(
                    conversationId,
                    acceptedSeed: seed,
                  );
            return MultiBlocProvider(
              providers: [
                // The composer gates its send action on a resolved entitlement.
                BlocProvider<AuthBloc>(
                  create: (_) => paymentRepository == null
                      ? TestAuthBloc.withQuota(remaining: 5, limit: 5)
                      : TestAuthBloc(
                          paymentState: const PaymentStateSnapshotEntity(
                            entitlement: PaymentEntitlementEntity(
                              plan: PaymentPlan.free,
                            ),
                            conversationQuota: ConversationQuotaEntity(
                              remaining: 5,
                              limit: 5,
                            ),
                          ),
                          paymentRepository: paymentRepository,
                        ),
                ),
                BlocProvider(
                  create: (_) => ConversationDetailBloc(
                    repository,
                    cache,
                    _LocationManager(),
                    AppLanguageManager()..updateLanguage('en'),
                    _ClientMessageIdGenerator(),
                    EventTrackingManager(const NoopAnalyticsService()),
                    'user-1',
                  )..add(startEvent),
                ),
              ],
              child: ConversationDetailScreen(
                isDraft: conversationId == Routes.draftConversationId,
                autoSubmitInitialMessage: switch (state.extra) {
                  ConversationDraftArgs(:final submitImmediately) =>
                    submitImmediately,
                  _ => false,
                },
                initialMessage: switch (state.extra) {
                  ConversationDraftArgs(:final question) => question,
                  _ => null,
                },
              ),
            );
          },
        ),
      ],
    ),
  ],
);

Widget _harness(GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  ),
);

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var index = 0; index < 8; index++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

Future<void> _pumpUntilAbsent(
  WidgetTester tester,
  Key key, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  const frame = Duration(milliseconds: 20);
  var elapsed = Duration.zero;
  final finder = find.byKey(key);
  while (finder.evaluate().isNotEmpty && elapsed < timeout) {
    await tester.pump(frame);
    elapsed += frame;
  }
}

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  const frame = Duration(milliseconds: 20);
  var elapsed = Duration.zero;
  while (!condition() && elapsed < timeout) {
    await tester.pump(frame);
    elapsed += frame;
  }
}

final class _QuotaPaymentRepository implements IPaymentRepository {
  _QuotaPaymentRepository(this.repository);

  final _RealtimeConversationRepository repository;

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async =>
      PaymentStateSnapshotEntity(
        entitlement: const PaymentEntitlementEntity(plan: PaymentPlan.free),
        conversationQuota: ConversationQuotaEntity(
          remaining:
              5 -
              repository.createdInputs.length -
              repository.sentInputs.length,
          limit: 5,
        ),
      );

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();
}

final class _RealtimeConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  _RealtimeConversationRepository() : _detail = _initialDetail();

  final createdInputs = <CreateConversationInput>[];
  final sentInputs = <SendMessageInput>[];
  final detailRequests = <String?>[];
  final streamAfter = <int>[];
  final _streams = <StreamController<ConversationStreamEvent>>[];
  ConversationDetail _detail;
  var _conversationCreated = false;
  int streamCancelCount = 0;
  int listRequestCount = 0;

  ConversationMessage? get latestAssistant =>
      _detail.messages.messages.lastWhere(
        (message) => message.role == ConversationMessageRole.assistant,
      );

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    listRequestCount++;
    return ConversationPage(
      conversations: !_conversationCreated
          ? const []
          : [
              ConversationSummary(
                id: _detail.id,
                title: _detail.title,
                latestMessagePreview: latestAssistant?.content ?? _detail.title,
                latestGenerationStatus: _generationStatus(
                  latestAssistant!.status,
                ),
                hasUnreadReply: false,
                lastMessageAt: _detail.lastMessageAt,
                createdAt: _detail.createdAt,
              ),
            ],
      endCursor: null,
      hasNextPage: false,
    );
  }

  @override
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = 20,
  }) async {
    detailRequests.add(after);
    if (after == 'older-1') return _olderPage();
    return _detail;
  }

  @override
  Future<SendMessageResult> createConversation(
    CreateConversationInput input,
  ) async {
    createdInputs.add(input);
    _conversationCreated = true;
    _detail = _detail.copyWith(
      transit: input.transit,
      messages: _detail.messages.copyWith(
        messages: [
          ..._detail.messages.messages,
          _message(
            'user-message-1',
            role: ConversationMessageRole.user,
            content: input.message,
            createdAt: 23,
            clientMessageId: input.clientMessageId,
          ).copyWith(quote: input.quote),
          _message(
            'assistant-message-1',
            status: ConversationMessageStatus.queued,
            content: '',
            createdAt: 24,
            latestSequence: 1,
          ),
        ],
      ),
    );
    return const SendMessageResult(
      conversationId: 'conversation-1',
      userMessageId: 'user-message-1',
      assistantMessageId: 'assistant-message-1',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    );
  }

  @override
  Future<SendMessageResult> sendMessage(
    String conversationId,
    SendMessageInput input,
  ) async {
    sentInputs.add(input);
    _detail = _detail.copyWith(
      messages: _detail.messages.copyWith(
        messages: [
          ..._detail.messages.messages,
          _message(
            'user-message-2',
            role: ConversationMessageRole.user,
            content: input.message,
            createdAt: 102,
            clientMessageId: input.clientMessageId,
          ),
          _message(
            'assistant-message-2',
            status: ConversationMessageStatus.queued,
            content: '',
            createdAt: 103,
            latestSequence: 1,
          ),
        ],
      ),
    );
    return const SendMessageResult(
      conversationId: 'conversation-1',
      userMessageId: 'user-message-2',
      assistantMessageId: 'assistant-message-2',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    );
  }

  @override
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) {
    streamAfter.add(after);
    final controller = StreamController<ConversationStreamEvent>(
      onCancel: () {
        streamCancelCount++;
      },
    );
    _streams.add(controller);
    return controller.stream;
  }

  @override
  Future<void> markConversationRead(
    String conversationId,
    String assistantMessageId,
  ) async {
    renderedReads.add(assistantMessageId);
  }

  final renderedReads = <String>[];

  @override
  Future<void> reportMessage(String assistantMessageId, String reason) async {}

  void emit(ConversationStreamEvent event) {
    _applyEvent(event);
    _streams.last.add(event);
  }

  void completeLatestAssistant() {
    final assistant = latestAssistant!;
    _applyEvent(
      ConversationDoneStreamEvent(
        sequence: assistant.latestEventSequence + 1,
        assistantMessageId: assistant.id,
        completedAt: DateTime.utc(2026, 9, 16, 1, 3),
      ),
    );
  }

  Future<void> dispose() async {
    for (final stream in _streams) {
      await stream.close();
    }
  }

  void _applyEvent(ConversationStreamEvent event) {
    final messages = [..._detail.messages.messages];
    final index = messages.indexWhere(
      (message) => message.id == event.assistantMessageId,
    );
    if (index < 0) return;
    final current = messages[index];
    messages[index] = switch (event) {
      ConversationStatusStreamEvent(:final status) => current.copyWith(
        status: status,
        isComplete: false,
        latestEventSequence: event.sequence,
      ),
      ConversationTextDeltaStreamEvent(:final content) => current.copyWith(
        content: current.content + content,
        latestEventSequence: event.sequence,
      ),
      ConversationDoneStreamEvent() => current.copyWith(
        status: ConversationMessageStatus.completed,
        isComplete: true,
        latestEventSequence: event.sequence,
      ),
      ConversationErrorStreamEvent(:final code) => current.copyWith(
        status: ConversationMessageStatus.failed,
        isComplete: false,
        failureCode: code,
        latestEventSequence: event.sequence,
      ),
    };
    _detail = _detail.copyWith(
      messages: _detail.messages.copyWith(messages: messages),
    );
  }

  ConversationDetail _olderPage() => _detail.copyWith(
    messages: ConversationMessagePage(
      messages: [
        _message(
          'older-user-1',
          role: ConversationMessageRole.user,
          content: 'An older question from this conversation.',
          createdAt: 1,
        ),
        _message(
          'older-assistant-1',
          content: conversationContrastMarkdown,
          createdAt: 2,
        ),
      ],
      startCursor: null,
      endCursor: null,
      hasNextPage: false,
      hasPreviousPage: true,
    ),
  );
}

ConversationDetail _initialDetail() => ConversationDetail(
  id: 'conversation-1',
  title: 'Morning guidance',
  settings: const ConversationSettings(
    mode: AstrologyMode.western,
    personaId: ConversationPersona.digitalSoulmate,
    language: ConversationLanguage.en,
  ),
  messages: ConversationMessagePage(
    messages: [
      _message(
        'history-user-1',
        role: ConversationMessageRole.user,
        content: _figmaUserMessage,
        createdAt: 23,
      ),
      _message(
        'history-assistant-1',
        content: _figmaAssistantMessage,
        createdAt: 24,
      ),
    ],
    startCursor: null,
    endCursor: 'older-1',
    hasNextPage: true,
    hasPreviousPage: false,
  ),
  lastMessageAt: DateTime.utc(2026, 9, 16, 1),
  createdAt: DateTime.utc(2026, 9, 16),
);

ConversationMessage _message(
  String id, {
  required String content,
  required int createdAt,
  ConversationMessageRole role = ConversationMessageRole.assistant,
  ConversationMessageStatus status = ConversationMessageStatus.completed,
  String? clientMessageId,
  int latestSequence = 0,
}) => ConversationMessage(
  id: id,
  role: role,
  content: content,
  status: status,
  isComplete: status == ConversationMessageStatus.completed,
  clientMessageId: clientMessageId,
  createdAt: DateTime.utc(2026, 9, 16, 7, createdAt),
  latestEventSequence: latestSequence,
);

ConversationGenerationStatus _generationStatus(
  ConversationMessageStatus status,
) => switch (status) {
  ConversationMessageStatus.queued => ConversationGenerationStatus.queued,
  ConversationMessageStatus.generating =>
    ConversationGenerationStatus.generating,
  ConversationMessageStatus.completed => ConversationGenerationStatus.completed,
  ConversationMessageStatus.failed => ConversationGenerationStatus.failed,
};

final class _ConversationCache implements IConversationCache {
  final entries = <String, ConversationCacheEntry>{};

  @override
  Future<void> clearOwner({required String ownerUserId}) async {
    entries.clear();
  }

  @override
  Future<ConversationCacheEntry?> readConversation({
    required String ownerUserId,
    required String conversationId,
  }) async => entries[conversationId];

  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => entries.values.toList();

  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {
    entries[entry.conversationId] = entry;
  }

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
}

final class _LocationManager implements ILocationManager {
  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async => null;

  @override
  Future<LocationPermissionState> checkLocationPermission() async =>
      LocationPermissionState.whileInUse;

  @override
  Future<LocationPermissionState> ensureLocationPermission() async =>
      LocationPermissionState.whileInUse;

  @override
  Future<void> openLocationSettings() async {}

  @override
  Stream<LocationCoordinate> get positionUpdates => const Stream.empty();

  @override
  Future<void> dispose() async {}
}

final class _ClientMessageIdGenerator implements IClientMessageIdGenerator {
  var _index = 0;

  @override
  String generate() {
    _index++;
    return '550e8400-e29b-41d4-a716-44665544000$_index';
  }
}

final class _NoNotifications
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) => throw UnimplementedError();

  @override
  Future<void> markRead(String notificationId) => throw UnimplementedError();
}
