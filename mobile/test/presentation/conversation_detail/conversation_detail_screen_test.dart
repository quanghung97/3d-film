import 'dart:async';
import '../../support/chat_scroll_expectations.dart';
import '../../support/conversation_location_test_doubles.dart';
import '../../support/conversation_repository_test_stubs.dart';
import '../../support/test_auth_bloc.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_detail_visibility.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:astara/core/identifiers/client_message_id_generator.dart';
import 'package:astara/core/network/api_exception.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:astara/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:astara/domain/conversation/entities/conversation_detail.dart';
import 'package:astara/domain/conversation/entities/conversation_language.dart';
import 'package:astara/domain/conversation/entities/conversation_message.dart';
import 'package:astara/domain/location/entities/location_permission_state.dart';
import 'package:astara/domain/conversation/entities/conversation_message_page.dart';
import 'package:astara/domain/conversation/entities/conversation_page.dart';
import 'package:astara/domain/conversation/entities/conversation_persona.dart';
import 'package:astara/domain/conversation/entities/conversation_stream_event.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/domain/conversation/entities/conversation_transit.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/conversation/entities/send_message_input.dart';
import 'package:astara/domain/conversation/entities/send_message_result.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_detail_screen.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/widgets/conversation_message_list.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/widgets/conversation_list_content.dart';
import 'package:astara_markdown/astara_markdown.dart';
import '../../visual/ui_evidence_capture.dart';

const _captureKey = ValueKey<String>('conversationDetail.evidence');
const _captureEvidence = bool.fromEnvironment('CAPTURE_UI_EVIDENCE');

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('composer clears Android navigation and keyboard insets', (
    tester,
  ) async {
    _setViewport(tester);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetViewInsets);
    final bloc = _bloc(_Repository(_detail(messages: [_message('safe-area')])));
    addTearDown(bloc.close);
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await tester.pumpWidget(_harness(bloc));
    await _settle(tester);
    final input = find.byKey(ConversationComposeKey.inputBar);
    final height =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(tester.getRect(input).bottom, lessThanOrEqualTo(height - 48));
    if (_captureEvidence) {
      await tester.runAsync(() => _capture(tester, 'android-navigation-48'));
    }
    tester.view.padding = FakeViewPadding.zero;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await _settle(tester);
    expect(tester.getRect(input).bottom, lessThanOrEqualTo(height - 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('acknowledges a completed result only after foreground render', (
    tester,
  ) async {
    _setViewport(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final repository = _Repository(
      _detail(messages: [_message('assistant-rendered')]),
    );
    final bloc = _bloc(repository);
    addTearDown(bloc.close);
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);
    expect(repository.renderedReads, isEmpty);
    await tester.pumpWidget(_harness(bloc));
    await _settle(tester);
    expect(repository.renderedReads, ['assistant-rendered']);
    if (_captureEvidence) {
      await tester.runAsync(
        () => _capture(tester, 'after-foreground-render-read'),
      );
    }
    await tester.pump();
    expect(repository.renderedReads, ['assistant-rendered']);
  });

  testWidgets('detail under a root shell overlay waits until uncovered', (
    tester,
  ) async {
    _setViewport(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final detail = _detail(messages: [_message('assistant-root-covered')]);
    final repository = _Repository(detail)
      ..pendingDetail = Completer<ConversationDetail>();
    final bloc = _bloc(repository);
    final list = ConversationListBloc(_ListRepository(), _Cache(), 'user-1');
    final auth = TestAuthBloc.withQuota(remaining: 1, limit: 1);
    final visibility = ConversationDetailVisibility();
    final root = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: root,
      initialLocation: '/detail',
      routes: [
        ShellRoute(
          builder: (context, state, child) => ConversationRootRouteScope(
            route: ModalRoute.of(context),
            isCurrent: ModalRoute.isCurrentOf(context) ?? true,
            child: child,
          ),
          routes: [
            GoRoute(
              path: '/detail',
              builder: (_, _) => const ConversationDetailScreen(),
            ),
          ],
        ),
        GoRoute(path: '/cover', builder: (_, _) => const Scaffold()),
      ],
    );
    addTearDown(() async {
      router.dispose();
      await bloc.close();
      await list.close();
      await auth.close();
    });
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => ConversationDetailVisibilityScope(
          visibility: visibility,
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: bloc),
              BlocProvider<AuthBloc>.value(value: auth),
              BlocProvider.value(value: list),
            ],
            child: MaterialApp.router(
              theme: AppTheme.vedic,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        ),
      ),
    );
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);
    expect(visibility.hasVisibleDetail, isTrue);
    unawaited(router.push('/cover'));
    await _settle(tester);
    expect(visibility.hasVisibleDetail, isFalse);
    repository.pendingDetail!.complete(detail);
    await _settle(tester);
    expect(repository.renderedReads, isEmpty);
    router.pop();
    await _settle(tester);
    expect(visibility.hasVisibleDetail, isTrue);
    expect(repository.renderedReads, ['assistant-root-covered']);
  });

  testWidgets('covered detail stays unread until its route is uncovered', (
    tester,
  ) async {
    _setViewport(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final detail = _detail(messages: [_message('assistant-covered')]);
    final repository = _Repository(detail)
      ..pendingDetail = Completer<ConversationDetail>();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(bloc));
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);
    unawaited(
      rootNavigatorKey.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Scaffold()),
      ),
    );
    await _settle(tester);
    repository.pendingDetail!.complete(detail);
    await _settle(tester);
    expect(repository.renderedReads, isEmpty);
    rootNavigatorKey.currentState!.pop();
    await _settle(tester);
    expect(repository.renderedReads, ['assistant-covered']);
  });

  testWidgets('background render waits for resume before acknowledging', (
    tester,
  ) async {
    _setViewport(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    final repository = _Repository(
      _detail(messages: [_message('assistant-hidden')]),
    );
    final bloc = _bloc(repository);
    addTearDown(bloc.close);
    await tester.pumpWidget(_harness(bloc));
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);
    expect(repository.renderedReads, isEmpty);
    if (_captureEvidence) {
      await tester.runAsync(() => _capture(tester, 'background-result-unread'));
    }
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settle(tester);
    expect(repository.renderedReads, ['assistant-hidden']);
  });

  testWidgets(
    'updates the shared list immediately after an accepted follow-up',
    (tester) async {
      _setViewport(tester);
      final repository = _Repository(
        _detail(
          messages: [_message('assistant-old', content: 'Earlier answer')],
        ),
      )..pendingSend = Completer<SendMessageResult>();
      final bloc = _bloc(repository);
      final listRepository = _ListRepository();
      final listBloc = ConversationListBloc(listRepository, _Cache(), 'user-1');
      addTearDown(bloc.close);
      addTearDown(listBloc.close);

      await tester.pumpWidget(_harness(bloc, listBloc: listBloc));
      bloc.add(const ConversationDetailEvent.started('conversation-1'));
      await _settle(tester);
      repository.pendingDetail = Completer<ConversationDetail>();
      await tester.enterText(
        find.byKey(ConversationComposeKey.questionField),
        'A new question before the answer',
      );
      await tester.pump();
      await tester.tap(find.byKey(ConversationComposeKey.sendAction));
      await _settle(tester);
      expect(listBloc.state.conversations, isEmpty);
      repository.pendingSend!.complete(
        const SendMessageResult(
          conversationId: 'conversation-1',
          userMessageId: 'user-new',
          assistantMessageId: 'assistant-new',
          generationStatus: ConversationGenerationStatus.queued,
          latestEventSequence: 1,
        ),
      );
      await _settle(tester);

      expect(listBloc.state.conversations, hasLength(1));
      expect(
        listBloc.state.conversations.single.latestMessagePreview,
        'A new question before the answer',
      );
      expect(
        listBloc.state.conversations.single.latestGenerationStatus,
        ConversationGenerationStatus.queued,
      );
      expect(listRepository.requestCount, 0);
      if (_captureEvidence) {
        await tester.pumpWidget(
          ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            builder: (context, _) => MaterialApp(
              theme: AppTheme.vedic,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: RepaintBoundary(
                  key: _captureKey,
                  child: ConversationListContent(
                    conversations: listBloc.state.conversations,
                    onOpenConversation: (_) {},
                    onRefresh: () async {},
                    onLoadMore: () {},
                    isLoadingMore: false,
                    canLoadMore: false,
                  ),
                ),
              ),
            ),
          ),
        );
        await _settle(tester);
        await tester.runAsync(
          () => _capture(tester, 'conversation-list--after-accepted-send'),
        );
      }
      repository.pendingDetail!.complete(repository.detail);
      await _settle(tester);
    },
  );

  testWidgets('renders distinct user and assistant chat bubbles', (
    tester,
  ) async {
    _setViewport(tester);
    final bloc = _bloc(
      _Repository(
        _detail(
          messages: [
            _message('user-1', role: ConversationMessageRole.user),
            _message(
              'assistant-1',
              content: 'A **complete** answer',
              createdAt: 2,
            ),
          ],
        ),
      ),
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);

    expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
    expect(
      find.byKey(ConversationDetailKey.messageRow('user-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(ConversationDetailKey.messageRow('assistant-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(ConversationDetailKey.messageBubble('user-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(ConversationDetailKey.messageBubble('assistant-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(ConversationDetailKey.messageTimestamp('user-1')),
      findsOneWidget,
    );
    expect(find.byKey(AppStreamingMarkdownV2Key.body), findsOneWidget);
  });

  testWidgets('keeps the composer disabled while assistant output streams', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = _Repository(
      _detail(
        messages: [
          _message(
            'assistant-1',
            status: ConversationMessageStatus.generating,
            content: 'Partial',
          ),
        ],
      ),
    );
    final bloc = _bloc(repository);
    addTearDown(() async {
      await bloc.close();
      await repository.closeStream();
    });

    await tester.pumpWidget(_harness(bloc));
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);

    final field = tester.widget<TextField>(
      find.byKey(ConversationComposeKey.questionField),
    );
    expect(field.enabled, isFalse);
    expect(
      find.byKey(ConversationDetailKey.messageContent('assistant-1')),
      findsOneWidget,
    );
  });

  testWidgets('renders incomplete assistant content with its footer', (
    tester,
  ) async {
    // The server withholds a failed assistant from the detail payload, so this
    // footer is now reachable only from a live SSE error on an active message.
    _setViewport(tester);
    final repository = _Repository(
      _detail(
        messages: [
          _message(
            'assistant-1',
            status: ConversationMessageStatus.generating,
            isComplete: false,
            content: 'Partial answer',
            latestSequence: 1,
          ),
        ],
      ),
    );
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);
    repository.streamController.add(
      const ConversationErrorStreamEvent(
        assistantMessageId: 'assistant-1',
        sequence: 2,
        code: 'AI-001',
        partial: true,
        refunded: true,
      ),
    );
    await _settle(tester);

    expect(
      find.byKey(ConversationDetailKey.incompleteFooter('assistant-1')),
      findsOneWidget,
    );
  });

  testWidgets('renders an empty failed assistant with the dark error style', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = _Repository(
      _detail(
        messages: [
          _message(
            'assistant-1',
            status: ConversationMessageStatus.failed,
            isComplete: false,
            content: '',
            replyToMessageId: 'user-1',
          ),
        ],
      ),
    );
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);

    expect(
      find.byKey(ConversationDetailKey.assistantFailure('assistant-1')),
      findsOneWidget,
    );
    expect(find.byKey(AppStreamingMarkdownV2Key.error), findsOneWidget);

    final retry = find.byKey(AppStreamingMarkdownV2Key.errorRetry);
    expect(retry, findsOneWidget);
    await tester.tap(retry);
    await _settle(tester);

    expect(repository.retriedUserMessageIds, ['user-1']);
  });

  testWidgets('refreshes the list once when a generation reaches a terminal '
      'state', (tester) async {
    _setViewport(tester);
    final repository = _Repository(
      _detail(
        messages: [
          _message(
            'assistant-1',
            status: ConversationMessageStatus.generating,
            isComplete: false,
            content: 'Partial answer',
            latestSequence: 1,
          ),
        ],
      ),
    );
    final bloc = _bloc(repository);
    final listRepository = _ListRepository();
    final listBloc = ConversationListBloc(listRepository, _Cache(), 'user-1');
    addTearDown(() async {
      await bloc.close();
      await repository.closeStream();
    });
    addTearDown(listBloc.close);

    await tester.pumpWidget(_harness(bloc, listBloc: listBloc));
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);
    expect(listRepository.requestCount, 0);

    repository.streamController.add(
      ConversationDoneStreamEvent(
        assistantMessageId: 'assistant-1',
        sequence: 2,
        completedAt: DateTime.utc(2026, 9, 16, 1),
      ),
    );
    await _settle(tester);

    // The list must pick up the finished reply while the user is still here.
    expect(listRepository.requestCount, 1);

    // Later rebuilds of the settled screen must not spend another request.
    await tester.pump();
    await _settle(tester);

    expect(listRepository.requestCount, 1);
  });

  testWidgets('refreshes the displayed quota after an accepted follow-up and '
      'a terminal refund', (tester) async {
    _setViewport(tester);
    final repository = _Repository(
      _detail(messages: [_message('assistant-previous')]),
    )..pendingSend = Completer<SendMessageResult>();
    final payments = _QuotaPaymentRepository();
    final auth = TestAuthBloc(
      paymentState: payments.snapshot,
      paymentRepository: payments,
    );
    final bloc = _bloc(repository);
    addTearDown(() async {
      await bloc.close();
      unawaited(repository.closeStream());
      await auth.close();
    });
    await tester.pumpWidget(_harness(bloc, authBloc: auth));
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);
    expect(
      _text(tester, AppBarWrapperKey.description),
      '3 of 3 remaining today',
    );
    payments.requests = 0;
    if (_captureEvidence) {
      await tester.runAsync(
        () => precacheImage(
          Assets.images.transitOrbit.backgroundMoon.provider(),
          tester.element(find.byKey(ConversationDetailKey.screen)),
        ),
      );
      await tester.pump();
      await tester.runAsync(() => _capture(tester, 'before-follow-up-quota-3'));
    }

    await tester.enterText(
      find.byKey(ConversationComposeKey.questionField),
      'A follow-up question',
    );
    await tester.pump();
    await tester.tap(find.byKey(ConversationComposeKey.sendAction));
    await _settle(tester);
    expect(repository.sentInputs, hasLength(1));
    payments.remaining = 2;
    repository.detail = _detail(
      messages: [
        _message('assistant-previous'),
        _message(
          'user-follow-up',
          role: ConversationMessageRole.user,
          createdAt: 2,
        ),
        _message(
          'assistant-follow-up',
          createdAt: 3,
          status: ConversationMessageStatus.queued,
          isComplete: false,
          content: '',
          latestSequence: 1,
          replyToMessageId: 'user-follow-up',
        ),
      ],
    );
    repository.pendingSend!.complete(
      const SendMessageResult(
        conversationId: 'conversation-1',
        userMessageId: 'user-follow-up',
        assistantMessageId: 'assistant-follow-up',
        generationStatus: ConversationGenerationStatus.queued,
        latestEventSequence: 1,
      ),
    );
    await _settle(tester);

    expect(payments.requests, 1);
    expect(
      _text(tester, AppBarWrapperKey.description),
      '2 of 3 remaining today',
    );
    if (_captureEvidence) {
      await tester.runAsync(() => _capture(tester, 'after-follow-up-quota-2'));
    }

    payments.remaining = 3;
    repository.streamController.add(
      const ConversationErrorStreamEvent(
        assistantMessageId: 'assistant-follow-up',
        sequence: 2,
        code: 'CONV-001',
        partial: false,
        refunded: true,
      ),
    );
    await _settle(tester);
    expect(payments.requests, 2);
    expect(
      _text(tester, AppBarWrapperKey.description),
      '3 of 3 remaining today',
    );
    await tester.pump(const Duration(seconds: 4));
    repository.streamController.add(
      const ConversationErrorStreamEvent(
        assistantMessageId: 'assistant-follow-up',
        sequence: 2,
        code: 'CONV-001',
        partial: false,
        refunded: true,
      ),
    );
    await _settle(tester);
    expect(
      payments.requests,
      2,
      reason: 'duplicate terminal frames do not refresh',
    );
    await tester.pump(const Duration(seconds: 1));
    if (_captureEvidence) {
      await tester.runAsync(() => _capture(tester, 'after-refund-quota-3'));
    }
  });

  testWidgets('offers a retry for an unanswered user message', (tester) async {
    _setViewport(tester);
    final repository = _Repository(
      _detail(
        messages: [
          _message(
            'user-1',
            role: ConversationMessageRole.user,
            content: 'What should I eat today',
          ),
        ],
      ),
    );
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);

    final retry = find.byKey(ConversationDetailKey.generationRetry('user-1'));
    expect(retry, findsOneWidget);

    await tester.tap(retry);
    await _settle(tester);

    expect(repository.retriedUserMessageIds, ['user-1']);
  });

  testWidgets('surfaces a toast when the follow-up send fails', (tester) async {
    _setViewport(tester);
    final repository = _Repository(
      _detail(messages: [_message('assistant-1', content: 'An answer')]),
    );
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    bloc.add(const ConversationDetailEvent.started('conversation-1'));
    await _settle(tester);

    repository.sendError = ApiException.customError(errorMessage: 'offline');
    await tester.enterText(
      find.byKey(ConversationComposeKey.questionField),
      'Can you explain that further?',
    );
    await tester.pump();
    await tester.tap(find.byKey(ConversationComposeKey.sendAction));
    await _settle(tester);

    expect(find.byKey(ConversationDetailKey.sendFailureToast), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets(
    'shows sending then failed status on an optimistic user message',
    (tester) async {
      _setViewport(tester);
      final completer = Completer<SendMessageResult>();
      final repository = _Repository(
        _detail(messages: [_message('assistant-1', content: 'An answer')]),
      )..pendingSend = completer;
      final bloc = _bloc(repository);
      addTearDown(bloc.close);

      await tester.pumpWidget(_harness(bloc));
      bloc.add(const ConversationDetailEvent.started('conversation-1'));
      await _settle(tester);

      await tester.enterText(
        find.byKey(ConversationComposeKey.questionField),
        'Can you explain that further?',
      );
      await tester.pump();
      await tester.tap(find.byKey(ConversationComposeKey.sendAction));
      await tester.pump();

      final sending = find.byKey(
        ConversationDetailKey.pendingDeliveryStatus(
          '550e8400-e29b-41d4-a716-446655440000',
        ),
      );
      expect(sending, findsOneWidget);
      expect(tester.widget<Text>(sending).data, 'Sending');

      completer.completeError(
        ApiException.customError(errorMessage: 'offline'),
      );
      await _settle(tester);

      final failed = find.byKey(
        ConversationDetailKey.pendingRetry(
          '550e8400-e29b-41d4-a716-446655440000',
        ),
      );
      expect(failed, findsOneWidget);
      expect(tester.widget<Text>(failed).data, 'Send failed, retry');

      await tester.tap(failed);
      await tester.pump();

      expect(repository.sentInputs, hasLength(2));
      expect(
        repository.sentInputs.map((input) => input.clientMessageId),
        everyElement('550e8400-e29b-41d4-a716-446655440000'),
      );
      await tester.pump(const Duration(seconds: 3));
    },
  );

  group('asked from a transit', () {
    final transit = ConversationTransit(
      eventId: 'evt-mars-leo',
      title: 'A changing rhythm around marriage',
      planet: AstrologyPlanet.mars,
      occursAt: DateTime(2026, 3, 12, 9, 41),
      description:
          '> **North Node** moves into another quarter of its mansion.',
    );
    const quote = 'Năng lượng của Sao Hỏa thúc đẩy chúng ta hành động';

    testWidgets('shows the transit card instead of the empty state', (
      tester,
    ) async {
      _setViewport(tester);
      final bloc = _bloc(_Repository(_detail(messages: [_message('a')])));
      addTearDown(bloc.close);

      await tester.pumpWidget(_harness(bloc, locale: const Locale('vi')));
      bloc.add(ConversationDetailEvent.draftStarted(transit: transit));
      await _settle(tester);

      expect(find.byKey(ConversationDetailKey.transitCard), findsOneWidget);
      expect(_text(tester, ConversationDetailKey.transitCardMonth), 'Tháng 3');
      expect(_text(tester, ConversationDetailKey.transitCardDay), '12');
      expect(
        _text(tester, ConversationDetailKey.transitCardTitle),
        transit.title,
      );
      final excerpt = tester.widget<AstaraMarkdown>(
        find.byKey(ConversationDetailKey.transitCardDescription),
      );
      expect(excerpt.data, transit.description);
      expect(excerpt.maxLines, 1);
      expect(excerpt.overflow, TextOverflow.ellipsis);
      expect(find.byKey(ConversationComposeKey.content), findsNothing);
      expect(find.byKey(ConversationComposeKey.quoteHeader), findsNothing);
      if (_captureEvidence) {
        await _capture(tester, 'transit-card-markdown', locale: 'vi');
      }
    });

    testWidgets('shows the quoted passage above the composer until dropped', (
      tester,
    ) async {
      _setViewport(tester);
      final bloc = _bloc(_Repository(_detail(messages: [_message('a')])));
      addTearDown(bloc.close);

      await tester.pumpWidget(_harness(bloc));
      bloc.add(
        ConversationDetailEvent.draftStarted(transit: transit, quote: quote),
      );
      await _settle(tester);

      expect(find.byKey(ConversationComposeKey.quoteHeader), findsOneWidget);
      expect(
        _text(tester, ConversationComposeKey.quoteLabel),
        'Asking The Priest',
      );
      expect(_text(tester, ConversationComposeKey.quoteText), '“$quote”');

      await tester.tap(find.byKey(ConversationComposeKey.quoteDismiss));
      await _settle(tester);

      expect(find.byKey(ConversationComposeKey.quoteHeader), findsNothing);
      expect(bloc.state.draftQuote, isNull);
      expect(
        find.byKey(ConversationDetailKey.transitCard),
        findsOneWidget,
        reason: 'dropping the quote keeps the conversation on the transit',
      );
    });

    testWidgets('asks with the quote and shows it on the question', (
      tester,
    ) async {
      _setViewport(tester);
      final repository = _Repository(
        _detail(messages: [_message('assistant-1', content: 'An answer')]),
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);

      await tester.pumpWidget(_harness(bloc));
      bloc.add(
        ConversationDetailEvent.draftStarted(transit: transit, quote: quote),
      );
      await _settle(tester);
      await tester.enterText(
        find.byKey(ConversationComposeKey.questionField),
        'Is this a good time to start?',
      );
      await tester.pump();
      await tester.tap(find.byKey(ConversationComposeKey.sendAction));
      await tester.pump();

      expect(repository.createdInputs.single.quote, quote);
      expect(repository.createdInputs.single.transit, transit);
      expect(find.byKey(ConversationComposeKey.quoteHeader), findsNothing);
      await _settle(tester);
    });

    testWidgets('opens the composer on the suggested question, unsent', (
      tester,
    ) async {
      _setViewport(tester);
      final repository = _Repository(
        _detail(messages: [_message('assistant-1', content: 'An answer')]),
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);

      await tester.pumpWidget(
        _harness(bloc, initialMessage: 'What should I finish first?'),
      );
      bloc.add(ConversationDetailEvent.draftStarted(transit: transit));
      await _settle(tester);

      expect(find.byKey(ConversationDetailKey.filmGuide), findsOneWidget);
      expect(
        _fieldText(tester),
        'What should I finish first?',
        reason: 'the suggestion is the user\'s to edit before asking',
      );
      expect(repository.createdInputs, isEmpty);

      await tester.enterText(
        find.byKey(ConversationComposeKey.questionField),
        'What should I finish first, at work?',
      );
      await tester.pump();
      await tester.tap(find.byKey(ConversationComposeKey.sendAction));
      await tester.pump();

      expect(
        repository.createdInputs.single.message,
        'What should I finish first, at work?',
      );
      expect(repository.createdInputs.single.transit, transit);
      await _settle(tester);
    });

    testWidgets('opens an empty composer without a suggested question', (
      tester,
    ) async {
      _setViewport(tester);
      final bloc = _bloc(_Repository(_detail(messages: [_message('a')])));
      addTearDown(bloc.close);

      await tester.pumpWidget(_harness(bloc));
      bloc.add(
        ConversationDetailEvent.draftStarted(transit: transit, quote: quote),
      );
      await _settle(tester);

      expect(_fieldText(tester), isEmpty);
    });

    testWidgets('folds a long quote on the question and unfolds it on tap', (
      tester,
    ) async {
      _setViewport(tester);
      final question = _message(
        'user-1',
        role: ConversationMessageRole.user,
        content: 'Is this a good time to start?',
      ).copyWith(quote: quote * 3);
      final bloc = _bloc(
        _Repository(
          _detail(
            messages: [question, _message('assistant-1', createdAt: 2)],
          ).copyWith(transit: transit),
        ),
      );
      addTearDown(bloc.close);

      await tester.pumpWidget(_harness(bloc));
      bloc.add(const ConversationDetailEvent.started('conversation-1'));
      await _settle(tester);

      expect(find.byKey(ConversationDetailKey.transitCard), findsOneWidget);
      final folded = tester.widget<Text>(
        find.byKey(ConversationDetailKey.messageQuote('user-1')),
      );
      expect(folded.data, '“${quote * 3}”');
      expect(folded.maxLines, 1);

      await tester.tap(
        find.byKey(ConversationDetailKey.messageQuoteToggle('user-1')),
      );
      await tester.pump();

      expect(
        tester
            .widget<Text>(
              find.byKey(ConversationDetailKey.messageQuote('user-1')),
            )
            .maxLines,
        isNull,
      );
    });
  });

  testWidgets('renders the compose empty state for a draft conversation', (
    tester,
  ) async {
    _setViewport(tester);
    final bloc = _bloc(_Repository(_detail(messages: [_message('a')])));
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    bloc.add(const ConversationDetailEvent.draftStarted());
    await _settle(tester);

    expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.content), findsOneWidget);
    expect(
      find.byKey(ConversationComposeKey.suggestion('general.unexpectedTurns')),
      findsOneWidget,
    );
    expect(find.byKey(ConversationComposeKey.sendAction), findsOneWidget);
    // Without a conversation to wait for, the gate must already have resolved.
    expect(find.byKey(ConversationComposeKey.sendLoading), findsNothing);
  });

  testWidgets(
    'Film draft fills the main Ask box and keeps the question editable',
    (tester) async {
      tester.view
        ..devicePixelRatio = 3
        ..physicalSize = const Size(1290, 2796)
        ..padding = const FakeViewPadding(top: 177, bottom: 102);
      addTearDown(tester.view.reset);
      final bloc = _bloc(_Repository(_detail(messages: const [])));
      addTearDown(bloc.close);
      const draft = 'Lá số Tây phương ảnh hưởng đến tôi như thế nào?';
      await tester.pumpWidget(
        _harness(
          bloc,
          fromFilm: true,
          isDraft: true,
          initialMessage: draft,
          locale: const Locale('vi'),
          theme: AppTheme.western,
        ),
      );
      bloc.add(const ConversationDetailEvent.draftStarted());
      await _settle(tester);

      final guide = find.byKey(ConversationDetailKey.filmGuide);
      final field = find.byKey(ConversationComposeKey.questionField);
      final title = find.byKey(ConversationComposeKey.askTitle);
      final more = find.byKey(ConversationDetailKey.filmGuideMore);
      expect(guide, findsOneWidget);
      expect(
        tester.getTopLeft(field).dy,
        greaterThan(tester.getBottomLeft(title).dy),
      );
      expect(
        tester.getBottomLeft(field).dy,
        lessThan(tester.getTopLeft(more).dy),
      );
      expect(find.byKey(ConversationComposeKey.inputBar), findsOneWidget);
      expect(_fieldText(tester), draft);
      expect(
        tester.widget<TextField>(field).style?.fontFamily,
        'IBM Plex Mono',
      );
      expect(
        find.byKey(ConversationComposeKey.sendAction).hitTestable(),
        findsOneWidget,
      );
      if (_captureEvidence) {
        await tester.runAsync(() async {
          final context = tester.element(guide);
          for (final path in [
            'assets/images/conversation_night.webp',
            'assets/images/conversation_ask_star.png',
            'assets/images/conversation_guide.webp',
            'assets/images/conversation_history_clock.webp',
            'assets/icons/icon_message_star.png',
          ]) {
            await precacheImage(AssetImage(path), context);
          }
        });
        await tester.pump();
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            _captureKey,
            screen: 'film-ask',
            state: 'after-centered-prefill',
            locale: 'vi',
            theme: 'western',
          ),
        );
      }
      for (final size in [const Size(960, 1704), const Size(2532, 1170)]) {
        tester.view.physicalSize = size;
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(_fieldText(tester), draft);
      }
      await tester.ensureVisible(field);
      await tester.enterText(field, 'Tôi cần chú ý điều gì trong lá số?');
      tester.view.viewInsets = const FakeViewPadding(bottom: 440);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(_fieldText(tester), 'Tôi cần chú ý điều gì trong lá số?');
    },
  );

  testWidgets('Film Ask keeps the question visible while location is blocked', (
    tester,
  ) async {
    _setViewport(tester);
    final location = FakeLocationManager(
      testCoordinate(),
      LocationPermissionState.denied,
    );
    final bloc = _bloc(
      _Repository(_detail(messages: const [])),
      location: location,
    );
    addTearDown(bloc.close);
    const question = 'How might this transit affect my work?';
    await tester.pumpWidget(
      _harness(bloc, isDraft: true, fromFilm: true, initialMessage: question),
    );
    bloc.add(const ConversationDetailEvent.draftStarted());
    await _settle(tester);

    final field = find.byKey(ConversationComposeKey.questionField);
    final permission = find.byKey(
      ConversationDetailKey.locationPermissionAction,
    );
    expect(_fieldText(tester), question);
    expect(tester.widget<TextField>(field).enabled, isFalse);
    expect(
      tester.getBottomLeft(field).dy,
      lessThan(tester.getTopLeft(permission).dy),
    );
    location.permission = LocationPermissionState.whileInUse;
    await tester.tap(permission);
    await _settle(tester);
    expect(_fieldText(tester), question);
    expect(tester.widget<TextField>(field).enabled, isTrue);
    expect(find.byKey(ConversationComposeKey.inputBar), findsOneWidget);
  });

  testWidgets('creates the conversation in place on the first draft send', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = _Repository(
      _detail(messages: [_message('assistant-1', content: 'An answer')]),
    );
    final bloc = _bloc(repository);
    // The reconciled snapshot has no active generation, so no SSE subscription
    // opens: closing the unlistened controller here would never complete.
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    bloc.add(const ConversationDetailEvent.draftStarted());
    await _settle(tester);

    await tester.enterText(
      find.byKey(ConversationComposeKey.questionField),
      'What should I focus on next?',
    );
    await tester.pump();
    await tester.tap(find.byKey(ConversationComposeKey.sendAction));
    await _settle(tester);

    expect(repository.createdInputs, hasLength(1));
    expect(
      repository.createdInputs.single.message,
      'What should I focus on next?',
    );
    expect(find.byKey(ConversationComposeKey.content), findsNothing);
    expect(
      find.byKey(ConversationDetailKey.messageRow('assistant-1')),
      findsOneWidget,
    );
  });

  testWidgets('surfaces a toast when the draft send fails', (tester) async {
    _setViewport(tester);
    final repository = _Repository(_detail(messages: [_message('a')]))
      ..createError = ApiException.customError(errorMessage: 'offline');
    final bloc = _bloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    bloc.add(const ConversationDetailEvent.draftStarted());
    await _settle(tester);

    await tester.enterText(
      find.byKey(ConversationComposeKey.questionField),
      'Show the error',
    );
    await tester.pump();
    await tester.tap(find.byKey(ConversationComposeKey.sendAction));
    await _settle(tester);

    expect(find.byKey(ConversationDetailKey.sendFailureToast), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  for (final scenario in ['empty', 'loading older', 'populated']) {
    testWidgets('clamps transcript edges when $scenario', (tester) async {
      _setViewport(tester);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            theme: AppTheme.vedic.copyWith(platform: TargetPlatform.iOS),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ConversationMessageList(
                messages: scenario == 'empty'
                    ? const []
                    : [
                        for (var index = 0; index < 20; index++)
                          _message('message-$index', content: 'Fixture answer'),
                      ],
                scrollController: controller,
                onOlderMessagesRequested: () {},
                isLoadingOlder: scenario == 'loading older',
                hasOlderMessages: false,
                olderPageError: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await expectClampedChatTranscript(
        tester,
        ConversationDetailKey.scrollable,
      );
    });
  }

  testWidgets('requests older messages only after a user scroll', (
    tester,
  ) async {
    _setViewport(tester);
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);
    var requestCount = 0;

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.vedic,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ConversationMessageList(
              messages: [
                for (var index = 0; index < 20; index++)
                  _message(
                    'message-$index',
                    content: 'Message $index with enough text to fill a row.',
                    createdAt: index,
                  ),
              ],
              scrollController: scrollController,
              onOlderMessagesRequested: () => requestCount++,
              isLoadingOlder: false,
              hasOlderMessages: true,
              olderPageError: false,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    scrollController.jumpTo(scrollController.position.maxScrollExtent);
    await tester.pump();

    unawaited(
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.linear,
      ),
    );
    await tester.pumpAndSettle();
    expect(requestCount, 0);

    scrollController.jumpTo(scrollController.position.maxScrollExtent);
    await tester.pump();
    await tester.drag(
      find.byKey(ConversationDetailKey.scrollable),
      const Offset(0, 2000),
    );
    await tester.pump();

    expect(requestCount, greaterThan(0));
  });

  group('location permission prompt', () {
    for (final scenario in [
      (const Size(320, 640), 1.5, const Locale('vi'), 0.0),
      (const Size(390, 844), 1.0, const Locale('vi'), 0.0),
      (const Size(844, 390), 1.0, const Locale('en'), 0.0),
      (const Size(768, 1024), 1.0, const Locale('en'), 0.0),
      (const Size(390, 844), 1.0, const Locale('en'), 300.0),
    ]) {
      testWidgets(
        'location gate adapts to ${scenario.$1}, scale ${scenario.$2}, ${scenario.$3}, keyboard ${scenario.$4}',
        (tester) async {
          tester.view
            ..physicalSize = scenario.$1
            ..devicePixelRatio = 1
            ..viewInsets = FakeViewPadding(bottom: scenario.$4);
          addTearDown(tester.view.reset);
          final location = FakeLocationManager(
            null,
            LocationPermissionState.deniedForever,
          );
          final repository = _Repository(_detail(messages: const []));
          final bloc = _bloc(repository, location: location);
          addTearDown(bloc.close);
          bloc.add(
            const ConversationDetailEvent.draftStarted(
              quote: 'Selected description remains available',
            ),
          );
          await tester.pumpWidget(
            _harness(
              bloc,
              initialMessage: 'Prepared question',
              isDraft: true,
              locale: scenario.$3,
              textScale: scenario.$2,
            ),
          );
          await _settle(tester);
          final description = find.byKey(
            ConversationDetailKey.locationPermissionDescription,
          );
          expect(description, findsOneWidget);
          final l10n = AppLocalizations.of(tester.element(description))!;
          expect(
            tester.widget<Text>(description).data,
            l10n.conversationLocationSettingsDescription,
          );
          final gate = tester.getRect(
            find.byKey(ConversationDetailKey.locationPermissionGate),
          );
          expect(gate.left, greaterThanOrEqualTo(0));
          expect(gate.right, lessThanOrEqualTo(scenario.$1.width));
          expect(repository.createdInputs, isEmpty);
          final action = find.byKey(
            ConversationDetailKey.locationPermissionAction,
          );
          expect(
            tester.getSize(action).height,
            greaterThanOrEqualTo(kMinInteractiveDimension),
          );
          await tester.ensureVisible(action);
          await tester.pump();
          expect(
            tester.getRect(action).bottom,
            lessThanOrEqualTo(
              tester.getRect(find.byKey(ConversationComposeKey.inputBar)).top,
            ),
            reason:
                'The location action must not be covered by the composer or keyboard',
          );
          expect(tester.takeException(), isNull);
          if (_captureEvidence) {
            final context = tester.element(description);
            await tester.runAsync(
              () => precacheImage(
                const AssetImage(
                  'assets/images/transit_orbit/background_moon.webp',
                ),
                context,
              ),
            );
            await tester.pump();
            await tester.runAsync(
              () => _capture(
                tester,
                'location-settings--scale-${scenario.$2}--keyboard-${scenario.$4}',
                locale: scenario.$3.languageCode,
              ),
            );
          }
        },
      );
    }
    for (final permission in [
      LocationPermissionState.denied,
      LocationPermissionState.deniedForever,
    ]) {
      testWidgets(
        'center action recovers $permission and sends prepared context once',
        (tester) async {
          _setViewport(tester);
          final location = FakeLocationManager(null, permission);
          final repository = _Repository(_detail(messages: const []));
          final bloc = _bloc(repository, location: location);
          addTearDown(bloc.close);
          bloc.add(
            const ConversationDetailEvent.draftStarted(
              quote: 'Keep the selected description',
            ),
          );
          await tester.pumpWidget(
            _harness(
              bloc,
              initialMessage: 'Prepared question',
              autoSubmitInitialMessage: true,
              isDraft: true,
            ),
          );
          await _settle(tester);
          expect(repository.createdInputs, isEmpty);
          final action = find.byKey(
            ConversationDetailKey.locationPermissionAction,
          );
          expect(action, findsOneWidget);
          expect(
            find.byKey(ConversationDetailKey.locationPermissionDescription),
            findsOneWidget,
          );
          expect(
            tester
                .widget<Text>(
                  find.byKey(
                    ConversationDetailKey.locationPermissionDescription,
                  ),
                )
                .data,
            contains('question'),
          );
          if (_captureEvidence) {
            await tester.runAsync(
              () => _capture(
                tester,
                'location-${permission.name}--prepared-question',
              ),
            );
          }
          if (permission == LocationPermissionState.deniedForever) {
            await tester.tap(action);
            await _settle(tester);
            expect(location.openSettingsCalls, 1);
            location.permission = LocationPermissionState.whileInUse;
            tester.binding.handleAppLifecycleStateChanged(
              AppLifecycleState.resumed,
            );
          } else {
            location.permission = LocationPermissionState.whileInUse;
            await tester.tap(action);
          }
          await _settle(tester);
          expect(repository.createdInputs, hasLength(1));
          expect(
            repository.createdInputs.single.quote,
            'Keep the selected description',
          );
          expect(
            find.byKey(ConversationDetailKey.locationPermissionAction),
            findsNothing,
          );
          if (_captureEvidence) {
            await tester.runAsync(
              () => _capture(tester, 'location-granted--submitted-once'),
            );
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
    testWidgets(
      'prepared question waits for location consent without losing its description',
      (tester) async {
        _setViewport(tester);
        final permission = Completer<LocationPermissionState>();
        final location = FakeLocationManager()..pendingPermission = permission;
        final repository = _Repository(_detail(messages: const []));
        final bloc = _bloc(repository, location: location);
        addTearDown(bloc.close);
        bloc.add(
          const ConversationDetailEvent.draftStarted(
            quote: 'Selected planet description',
          ),
        );
        await tester.pumpWidget(
          _harness(
            bloc,
            initialMessage: 'How does this affect me?',
            autoSubmitInitialMessage: true,
            isDraft: true,
          ),
        );
        await _settle(tester);
        await tester.pump(const Duration(seconds: 1));
        expect(repository.createdInputs, isEmpty);
        expect(
          tester
              .widget<TextField>(
                find.byKey(ConversationComposeKey.questionField),
              )
              .controller!
              .text,
          'How does this affect me?',
        );
        expect(bloc.state.draftQuote, 'Selected planet description');
        permission.complete(LocationPermissionState.whileInUse);
        await _settle(tester);
        expect(repository.createdInputs, hasLength(1));
        expect(
          repository.createdInputs.single.quote,
          'Selected planet description',
        );
        await _settle(tester);
        expect(repository.createdInputs, hasLength(1));
      },
    );

    testWidgets(
      'offers a centered settings action when access is denied forever',
      (tester) async {
        _setViewport(tester);
        final location = FakeLocationManager(
          null,
          LocationPermissionState.deniedForever,
        );
        final bloc = _bloc(
          _Repository(_detail(messages: const [])),
          location: location,
        );
        addTearDown(bloc.close);

        await tester.pumpWidget(_harness(bloc));
        await _settle(tester);

        expect(
          find.byKey(ConversationDetailKey.locationPermissionGate),
          findsOneWidget,
        );
      },
    );

    testWidgets('stays hidden once access is granted', (tester) async {
      _setViewport(tester);
      final location = FakeLocationManager(testCoordinate());
      final bloc = _bloc(
        _Repository(_detail(messages: const [])),
        location: location,
      );
      addTearDown(bloc.close);

      await tester.pumpWidget(_harness(bloc));
      await _settle(tester);

      expect(
        find.byKey(ConversationDetailKey.locationPermissionGate),
        findsNothing,
      );
    });

    testWidgets(
      'opening settings retains the permission gate until access is granted',
      (tester) async {
        _setViewport(tester);
        final location = FakeLocationManager(
          null,
          LocationPermissionState.deniedForever,
        );
        final bloc = _bloc(
          _Repository(_detail(messages: const [])),
          location: location,
        );
        addTearDown(bloc.close);

        await tester.pumpWidget(_harness(bloc));
        await _settle(tester);

        await tester.tap(
          find.byKey(ConversationDetailKey.locationPermissionAction),
        );
        await _settle(tester);

        expect(location.openSettingsCalls, 1);
        expect(
          find.byKey(ConversationDetailKey.locationPermissionGate),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'denied permission keeps the question unsent in the conversation',
      (tester) async {
        _setViewport(tester);
        final location = FakeLocationManager(
          null,
          LocationPermissionState.deniedForever,
        );
        final bloc = _bloc(
          _Repository(_detail(messages: const [])),
          location: location,
        );
        addTearDown(bloc.close);

        await tester.pumpWidget(_harness(bloc));
        await _settle(tester);

        expect(location.openSettingsCalls, 0);
        expect(
          find.byKey(ConversationDetailKey.locationPermissionGate),
          findsOneWidget,
        );
        expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
      },
    );

    testWidgets(
      'restores the conversation after permission is granted in settings',
      (tester) async {
        _setViewport(tester);
        final location = FakeLocationManager(
          null,
          LocationPermissionState.deniedForever,
        );
        final bloc = _bloc(
          _Repository(_detail(messages: const [])),
          location: location,
        );
        addTearDown(bloc.close);

        await tester.pumpWidget(_harness(bloc));
        await _settle(tester);
        expect(bloc.state.hasLocationPermission, isFalse);
        await tester.tap(
          find.byKey(ConversationDetailKey.locationPermissionAction),
        );
        await _settle(tester);
        location.permission = LocationPermissionState.whileInUse;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await _settle(tester);
        expect(bloc.state.hasLocationPermission, isTrue);
        expect(
          find.byKey(ConversationDetailKey.locationPermissionGate),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}

ConversationDetailBloc _bloc(
  _Repository repository, {
  FakeLocationManager? location,
}) => ConversationDetailBloc(
  repository,
  _Cache(),
  location ?? FakeLocationManager(testCoordinate()),
  testLanguageManager('en'),
  _Ids(),
  EventTrackingManager(const NoopAnalyticsService()),
  'user-1',
);

Widget _harness(
  ConversationDetailBloc bloc, {
  ConversationListBloc? listBloc,
  AuthBloc? authBloc,
  String? initialMessage,
  bool autoSubmitInitialMessage = false,
  bool isDraft = false,
  bool fromFilm = false,
  double textScale = 1,
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    navigatorKey: rootNavigatorKey,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    theme: theme ?? AppTheme.vedic,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: bloc),
        // The composer gates its send action on a resolved entitlement.
        if (authBloc != null)
          BlocProvider<AuthBloc>.value(value: authBloc)
        else
          BlocProvider<AuthBloc>(
            create: (_) => TestAuthBloc.withQuota(remaining: 1, limit: 1),
          ),
        // Production provides this from the shell route enclosing both
        // the list and the detail, so the harness always supplies one.
        // A caller-owned bloc is passed by value: `create` would make the
        // provider close it too, and the second close never settles.
        if (listBloc != null)
          BlocProvider<ConversationListBloc>.value(value: listBloc)
        else
          BlocProvider<ConversationListBloc>(
            create: (_) =>
                ConversationListBloc(_ListRepository(), _Cache(), 'user-1'),
          ),
      ],
      child: RepaintBoundary(
        key: _captureKey,
        child: ConversationDetailScreen(
          initialMessage: initialMessage,
          autoSubmitInitialMessage: autoSubmitInitialMessage,
          isDraft: isDraft,
          fromFilm: fromFilm,
        ),
      ),
    ),
  ),
);

final class _QuotaPaymentRepository implements IPaymentRepository {
  int remaining = 3;
  int requests = 0;

  PaymentStateSnapshotEntity get snapshot => PaymentStateSnapshotEntity(
    entitlement: const PaymentEntitlementEntity(plan: PaymentPlan.free),
    conversationQuota: ConversationQuotaEntity(remaining: remaining, limit: 3),
  );

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async {
    requests++;
    return snapshot;
  }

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

final class _ListRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  int requestCount = 0;

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    requestCount++;
    return const ConversationPage(
      conversations: [],
      endCursor: null,
      hasNextPage: false,
    );
  }

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

void _setViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _settle(WidgetTester tester) async {
  for (var index = 0; index < 8; index++) {
    await tester.pump();
  }
}

ConversationDetail _detail({required List<ConversationMessage> messages}) =>
    ConversationDetail(
      id: 'conversation-1',
      title: 'Morning guidance',
      settings: const ConversationSettings(
        mode: AstrologyMode.western,
        personaId: ConversationPersona.digitalSoulmate,
        language: ConversationLanguage.en,
      ),
      messages: ConversationMessagePage(
        messages: messages,
        startCursor: null,
        endCursor: null,
        hasNextPage: false,
        hasPreviousPage: false,
      ),
      lastMessageAt: DateTime.utc(2026, 9, 16, 1),
      createdAt: DateTime.utc(2026, 9, 16),
    );

ConversationMessage _message(
  String id, {
  ConversationMessageRole role = ConversationMessageRole.assistant,
  ConversationMessageStatus status = ConversationMessageStatus.completed,
  String content = 'Answer',
  int createdAt = 1,
  bool? isComplete,
  int latestSequence = 0,
  String? replyToMessageId,
}) => ConversationMessage(
  id: id,
  role: role,
  content: content,
  status: status,
  isComplete: isComplete ?? status == ConversationMessageStatus.completed,
  createdAt: DateTime.utc(2026, 9, 16, 0, createdAt),
  latestEventSequence: latestSequence,
  replyToMessageId: replyToMessageId,
);

final class _Repository implements IConversationRepository {
  @override
  Future<bool> hasUnreadReplies() async => false;

  _Repository(this.detail);

  ConversationDetail detail;
  final streamController = StreamController<ConversationStreamEvent>(
    onCancel: () {},
  );
  final streamControllers = <StreamController<ConversationStreamEvent>>[];
  int streamRequests = 0;

  /// Thrown by [sendMessage] to exercise follow-up failure surfaces.
  ApiException? sendError;

  Completer<SendMessageResult>? pendingSend;
  Completer<ConversationDetail>? pendingDetail;
  int detailRequests = 0;

  @override
  Future<ConversationPage> getConversations({String? after, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = 20,
  }) async {
    detailRequests++;
    return pendingDetail?.future ?? detail;
  }

  /// Inputs recorded by the draft's create request.
  final createdInputs = <CreateConversationInput>[];

  /// Inputs recorded by a follow-up send request.
  final sentInputs = <SendMessageInput>[];

  /// Thrown by [createConversation] to exercise draft failure surfaces.
  ApiException? createError;

  @override
  Future<SendMessageResult> createConversation(
    CreateConversationInput input,
  ) async {
    createdInputs.add(input);
    if (createError case final failure?) throw failure;
    return const SendMessageResult(
      conversationId: 'conversation-1',
      userMessageId: 'user-1',
      assistantMessageId: 'assistant-1',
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
    final pendingSend = this.pendingSend;
    if (pendingSend != null) return pendingSend.future;
    throw sendError ?? UnimplementedError();
  }

  @override
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) {
    final controller = streamRequests++ == 0
        ? streamController
        : StreamController<ConversationStreamEvent>();
    streamControllers.add(controller);
    return controller.stream;
  }

  final renderedReads = <String>[];

  @override
  Future<void> markConversationRead(
    String conversationId,
    String assistantMessageId,
  ) async {
    renderedReads.add(assistantMessageId);
  }

  @override
  Future<void> reportMessage(String assistantMessageId, String reason) async {}

  @override
  Future<SendMessageResult> retryGeneration(
    String conversationId,
    String userMessageId,
  ) async {
    retriedUserMessageIds.add(userMessageId);
    return SendMessageResult(
      conversationId: conversationId,
      userMessageId: userMessageId,
      assistantMessageId: 'assistant-retry',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 3,
    );
  }

  /// User messages a retry was requested for.
  final retriedUserMessageIds = <String>[];

  Future<void> closeStream() => streamController.close();
}

final class _Cache implements IConversationCache {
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
  }) async => const [];

  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {}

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

final class _Ids implements IClientMessageIdGenerator {
  @override
  String generate() => '550e8400-e29b-41d4-a716-446655440000';
}

Future<void> _capture(
  WidgetTester tester,
  String state, {
  String locale = 'en',
}) async {
  final isListCapture = state.startsWith('conversation-list--');
  await captureUiEvidence(
    tester,
    _captureKey,
    screen: isListCapture ? 'conversation-list' : 'conversation-detail',
    state: isListCapture
        ? state.substring('conversation-list--'.length)
        : state,
    locale: locale,
    theme: 'vedic',
  );
}

String? _text(WidgetTester tester, Key key) {
  final text = tester.widget<Text>(find.byKey(key));
  return text.data ?? text.textSpan?.toPlainText();
}

String? _fieldText(WidgetTester tester) => tester
    .widget<TextField>(find.byKey(ConversationComposeKey.questionField))
    .controller
    ?.text;
