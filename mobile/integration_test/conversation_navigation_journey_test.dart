import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/app/router/app_router.dart' show rootNavigatorKey;
import 'package:astara/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/identifiers/client_message_id_generator.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:astara/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:astara/domain/conversation/entities/conversation_detail.dart';
import 'package:astara/domain/conversation/entities/conversation_language.dart';
import 'package:astara/domain/conversation/entities/conversation_message.dart';
import 'package:astara/domain/conversation/entities/conversation_message_page.dart';
import 'package:astara/domain/conversation/entities/conversation_page.dart';
import 'package:astara/domain/conversation/entities/conversation_persona.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/conversation/entities/send_message_result.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/domain/location/entities/location_permission_state.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/home_page_view.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_detail_screen.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/conversation_list_screen.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/conversation_list_arrival.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_questions/conversation_questions_page.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';

import '../test/support/conversation_location_test_doubles.dart';
import '../test/support/conversation_repository_test_stubs.dart';
import '../test/support/home_dependencies_fixture.dart';
import '../test/support/test_auth_bloc.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await binding.convertFlutterSurfaceToImage();
  });

  testWidgets(
    'Home prefetch shares pending quota with Ask then submits fresh 200/200',
    (tester) async {
      final payment = _PendingJourneyPayment();
      final fixture = _JourneyFixture(initialPayment: payment);
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await fixture.dispose();
      });
      await tester.pumpWidget(fixture.app);
      await tester.pump();
      await tester.pump();
      expect(
        payment.calls,
        1,
        reason: 'Home prefetches before Ask is selected',
      );
      await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.byKey(ConversationComposeKey.askPaymentLoading),
        findsOneWidget,
      );
      expect(find.byKey(ConversationComposeKey.askQuestionField), findsNothing);
      expect(payment.calls, 1);
      await _capture(binding, 'ask-payment', 'initial-loading');
      payment.pending.complete(
        const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
          conversationQuota: ConversationQuotaEntity(
            remaining: 200,
            limit: 200,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(ConversationComposeKey.askQuota)).data,
        contains('200/200'),
      );
      await _capture(binding, 'ask-payment', 'loaded-200-of-200');
      await tester.enterText(
        find.byKey(ConversationComposeKey.askQuestionField),
        'My fresh question',
      );
      await tester.pump();
      await tester.tap(find.byKey(ConversationComposeKey.askSend));
      await tester.pumpAndSettle();
      await _waitForSubmission(tester, fixture);
      expect(
        fixture.repository.createdInputs.single.message,
        'My fresh question',
      );
    },
  );

  testWidgets(
    'Home payment failure gives Ask explicit retry without an endless shimmer',
    (tester) async {
      final payment = _PendingJourneyPayment();
      final fixture = _JourneyFixture(initialPayment: payment);
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await fixture.dispose();
      });
      await tester.pumpWidget(fixture.app);
      await tester.pump();
      payment.pending.completeError(const AppFailure(AppFailureReason.unknown));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(ConversationComposeKey.askPaymentError),
        findsOneWidget,
      );
      expect(
        find.byKey(ConversationComposeKey.askPaymentLoading),
        findsNothing,
      );
      expect(payment.calls, 1);
      await _capture(binding, 'ask-payment', 'failed-retry');
      payment.pending = Completer<PaymentStateSnapshotEntity>();
      await tester.tap(find.byKey(ConversationComposeKey.askPaymentRetry));
      await tester.pump();
      expect(payment.calls, 2);
      expect(
        find.byKey(ConversationComposeKey.askPaymentLoading),
        findsOneWidget,
      );
      payment.pending.complete(
        const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
          conversationQuota: ConversationQuotaEntity(
            remaining: 200,
            limit: 200,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(ConversationComposeKey.askQuestionField),
        findsOneWidget,
      );
    },
  );

  testWidgets('Ask checks unread on entry and history reuses read flow', (
    tester,
  ) async {
    final fixture = _JourneyFixture();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await fixture.dispose();
    });
    await tester.pumpWidget(fixture.app);
    await tester.pumpAndSettle();
    expect(fixture.location.ensurePermissionCalls, 0);
    expect(fixture.repository.unreadRequests, 0);

    await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
    expect(find.byKey(ConversationListKey.screen), findsNothing);
    expect(fixture.repository.unreadRequests, 1);
    expect(fixture.location.ensurePermissionCalls, 0);
    expect(find.byKey(ConversationComposeKey.askHistoryBadge), findsOneWidget);
    expect(
      tester.getCenter(find.byKey(ConversationComposeKey.askHistory)).dx,
      greaterThan(
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
      ),
    );
    await _capture(binding, 'ask', 'unread-ready');

    await tester.tapAt(
      tester.getCenter(find.byKey(ConversationComposeKey.askHistoryBadge)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationListKey.screen), findsOneWidget);
    expect(find.byKey(ConversationListKey.composeButton), findsNothing);
    expect(
      find.byKey(ConversationListKey.conversationPreview('history-1')),
      findsOneWidget,
    );
    expect(fixture.repository.acknowledgements, isEmpty);
    await _capture(binding, 'history', 'unread');
    await tester.tap(
      find.byKey(ConversationListKey.unreadConversation('history-1')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
    for (
      var frame = 0;
      frame < 40 && fixture.repository.acknowledgements.isEmpty;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(fixture.repository.acknowledgements, [
      'history-1:history-assistant',
    ]);
    fixture.router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ConversationListKey.backButton));
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationComposeKey.askHistoryBadge), findsNothing);
    expect(fixture.repository.unreadRequests, 2);
    await _capture(binding, 'ask', 'read-ready');

    await tester.tap(find.byKey(AppBottomNavKey.tab('home')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
    await tester.pumpAndSettle();
    expect(fixture.repository.unreadRequests, 3);
    // The existing chat route checks permission once; returning to Ask does not.
    expect(fixture.location.ensurePermissionCalls, 1);
  });

  testWidgets(
    'clock opens empty History directly while its refresh is pending',
    (tester) async {
      final fixture = _JourneyFixture(
        permission: LocationPermissionState.denied,
      );
      fixture.repository
        ..emptyHistory = true
        ..unread = false;
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await fixture.dispose();
      });
      await tester.pumpWidget(fixture.app);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
      await tester.pumpAndSettle();
      final pending = Completer<ConversationPage>();
      fixture.repository.pendingHistory = pending;
      await tester.tap(find.byKey(ConversationComposeKey.askHistory));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(fixture.router.state.uri.path, Routes.conversationHistory);
      expect(find.byKey(ConversationListKey.screen), findsOneWidget);
      expect(find.byKey(ConversationComposeKey.questionsScreen), findsNothing);
      expect(fixture.location.ensurePermissionCalls, 1);
      await _capture(binding, 'history', 'refresh-pending');
      pending.complete(
        const ConversationPage(
          conversations: [],
          endCursor: null,
          hasNextPage: false,
        ),
      );
      fixture.repository.pendingHistory = null;
      await tester.pumpAndSettle();
      expect(find.byKey(ConversationListKey.emptyTitle), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(ConversationListKey.emptyTitle)).data,
        'Your mailbox is quiet.',
      );
      expect(find.byKey(ConversationComposeKey.topics), findsNothing);
      expect(find.byKey(ConversationListKey.composeButton), findsNothing);
      expect(fixture.repository.createdInputs, isEmpty);
      expect(find.byKey(ConversationListKey.startAskingButton), findsNothing);
      await _capture(binding, 'history', 'empty-without-action');
      await tester.tap(find.byKey(ConversationListKey.backButton));
      await tester.pumpAndSettle();
      expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
      expect(
        find.byKey(ConversationDetailKey.locationPermissionGate),
        findsOneWidget,
      );
      expect(fixture.repository.createdInputs, isEmpty);
    },
  );

  testWidgets(
    'suggestions have no chat box and selection starts existing chat once',
    (tester) async {
      final fixture = _JourneyFixture();
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await fixture.dispose();
      });
      await tester.pumpWidget(fixture.app);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
      await tester.pumpAndSettle();
      expect(
        find
            .byKey(ConversationComposeKey.suggestion('guide.growthChapter'))
            .hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.byKey(ConversationComposeKey.askSuggestions));
      await tester.pumpAndSettle();
      expect(
        find.byKey(ConversationComposeKey.questionsScreen),
        findsOneWidget,
      );
      expect(find.byKey(ConversationComposeKey.questionField), findsNothing);
      expect(find.byKey(ConversationComposeKey.inputBar), findsNothing);
      expect(fixture.location.ensurePermissionCalls, 0);
      _expectCenteredCategorySeparators(tester);
      await _capture(binding, 'questions', 'general');
      final topics = tester.getRect(find.byKey(ConversationComposeKey.topics));
      await tester.drag(
        find.byKey(ConversationComposeKey.suggestionsScrollable),
        const Offset(0, -350),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(ConversationComposeKey.topics)), topics);
      await tester.tap(find.byKey(ConversationComposeKey.topic('love')));
      await tester.pump();
      expect(
        tester
            .widget<Text>(
              find.byKey(
                ConversationComposeKey.suggestionText('love.deepLove'),
              ),
            )
            .style!
            .decoration,
        TextDecoration.none,
      );
      await _capture(binding, 'questions', 'love');
      await tester.tap(
        find.byKey(ConversationComposeKey.suggestion('love.deepLove')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
      await _waitForSubmission(tester, fixture);
      expect(
        fixture.repository.createdInputs.single.message,
        'What season of my life is most open to finding deep love?',
      );
    },
  );

  testWidgets(
    'denied Ask stays locked and selected question waits for permission',
    (tester) async {
      final fixture = _JourneyFixture(
        permission: LocationPermissionState.denied,
      );
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await fixture.dispose();
      });
      await tester.pumpWidget(fixture.app);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(ConversationDetailKey.locationPermissionGate),
        findsOneWidget,
      );
      expect(find.byKey(ConversationComposeKey.askQuestionField), findsNothing);
      await _capture(binding, 'ask', 'permission-denied');
      await tester.tap(find.byKey(ConversationComposeKey.askSuggestions));
      await tester.pumpAndSettle();
      expect(fixture.location.ensurePermissionCalls, 1);
      await tester.tap(
        find.byKey(ConversationComposeKey.suggestion('general.weeklyTheme')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(ConversationDetailKey.locationPermissionGate),
        findsOneWidget,
      );
      expect(fixture.repository.createdInputs, isEmpty);
      fixture.location.permission = LocationPermissionState.whileInUse;
      fixture.location.checkedPermission = LocationPermissionState.whileInUse;
      await tester.tap(
        find.byKey(ConversationDetailKey.locationPermissionAction),
      );
      await tester.pumpAndSettle();
      await _waitForSubmission(tester, fixture);
      expect(fixture.repository.createdInputs.single.message, isNotEmpty);
    },
  );

  testWidgets('exhausted Ask opens paywall before any API send', (
    tester,
  ) async {
    final fixture = _JourneyFixture();
    fixture.repository.createdInputs.addAll([
      for (var i = 0; i < 3; i++)
        CreateConversationInput(
          message: 'Earlier question',
          clientMessageId: '00000000-0000-4000-8000-00000000000$i',
          mode: AstrologyMode.vedic,
          language: 'en',
        ),
    ]);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await fixture.dispose();
    });
    await tester.pumpWidget(fixture.app);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
    await tester.pumpAndSettle();
    fixture.auth.add(const AuthEvent.entitlementRefreshRequested());
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(ConversationComposeKey.askQuota)).data,
      'You’ve used all your questions for The Priest today',
    );
    final field = find.byKey(ConversationComposeKey.askQuestionField);
    await tester.enterText(field, 'Keep this question');
    for (var frame = 0; frame < 40; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (tester
              .widget<IconButton>(find.byKey(ConversationComposeKey.askSend))
              .onPressed !=
          null) {
        break;
      }
    }
    expect(
      tester
          .widget<IconButton>(find.byKey(ConversationComposeKey.askSend))
          .onPressed,
      isNotNull,
    );
    await tester.ensureVisible(find.byKey(ConversationComposeKey.askSend));
    await tester.tap(find.byKey(ConversationComposeKey.askSend));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(fixture.router.state.uri.path, Routes.paywall);
    fixture.router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
    expect(
      tester.widget<TextField>(field).controller!.text,
      'Keep this question',
    );
    expect(fixture.repository.createdInputs, hasLength(3));
    await _capture(binding, 'ask', 'quota-exhausted-paywall-return');
    await tester.tap(find.byKey(ConversationComposeKey.askQuotaAction));
    await tester.pumpAndSettle();
    expect(fixture.router.state.uri.path, Routes.paywall);
    expect(fixture.repository.createdInputs, hasLength(3));
    fixture.router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ConversationComposeKey.askHistory));
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationListKey.screen), findsOneWidget);
  });

  testWidgets('direct immediate draft returns to an authorized Ask landing', (
    tester,
  ) async {
    final fixture = _JourneyFixture();
    fixture.repository.keepCreatedPending = true;
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await fixture.dispose();
    });
    await tester.pumpWidget(fixture.app);
    await tester.pumpAndSettle();
    fixture.router.go(
      Routes.conversationDraft,
      extra: const ConversationDraftArgs(
        question: 'What should I focus on today?',
        submitImmediately: true,
      ),
    );
    await _waitForSubmission(tester, fixture);
    await tester.pump(const Duration(milliseconds: 400));
    expect(fixture.repository.createdInputs, hasLength(1));
    fixture.router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationComposeKey.askQuestionField), findsOneWidget);
    expect(fixture.repository.createdInputs, hasLength(1));
    await _capture(binding, 'ask', 'direct-draft-return-granted');
  });

  testWidgets('typed Ask opens the existing draft with one initial send', (
    tester,
  ) async {
    final fixture = _JourneyFixture();
    fixture.repository.keepCreatedPending = true;
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await fixture.dispose();
    });
    await tester.pumpWidget(fixture.app);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationComposeKey.askQuota), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(ConversationComposeKey.askQuota)).data,
      '3/3 questions remaining today',
    );
    await tester.enterText(
      find.byKey(ConversationComposeKey.askQuestionField),
      'What should I focus on today?',
    );
    final send = find.byKey(ConversationComposeKey.askSend);
    for (var frame = 0; frame < 40; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (tester.widget<IconButton>(send).onPressed != null) break;
    }
    expect(tester.widget<IconButton>(send).onPressed, isNotNull);
    expect(
      tester
          .widget<TextField>(
            find.byKey(ConversationComposeKey.askQuestionField),
          )
          .controller
          ?.text,
      'What should I focus on today?',
    );
    await tester.ensureVisible(send);
    await _capture(binding, 'ask', 'typed-keyboard');
    final questionFocus = FocusManager.instance.primaryFocus!;
    await tester.tap(send);
    await tester.tap(send);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(ConversationComposeKey.questionsScreen), findsNothing);
    expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
    expect(questionFocus.hasFocus, isFalse);
    await _waitForSubmission(tester, fixture);
    expect(
      tester
          .element(find.byKey(ConversationDetailKey.screen))
          .read<ConversationDetailBloc>()
          .state
          .hasActiveGeneration,
      isTrue,
    );
    await _capture(binding, 'conversation', 'typed-immediate-result');
    expect(
      fixture.repository.createdInputs.single.message,
      'What should I focus on today?',
    );
    fixture.router.pop();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.byKey(ConversationComposeKey.askQuestionField),
          )
          .controller
          ?.text,
      isEmpty,
    );
    expect(
      tester.widget<Text>(find.byKey(ConversationComposeKey.askQuota)).data,
      '2/3 questions remaining today',
    );
    await _capture(binding, 'ask', 'submitted-return-cleared');
    await tester.enterText(
      find.byKey(ConversationComposeKey.askQuestionField),
      'Keep this draft for later',
    );
    await tester.pumpAndSettle();
    expect(fixture.router.state.uri.path, Routes.home);
    await _capture(binding, 'ask', 'keyboard-before-history');
    final historyFocus = FocusManager.instance.primaryFocus!;
    // The deterministic stream fixture can show a three-second error toast
    // over the clock after returning from chat; let that transient overlay expire.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ConversationComposeKey.askHistory));
    await tester.pumpAndSettle();
    expect(historyFocus.hasFocus, isFalse);
    expect(find.byKey(ConversationListKey.screen), findsOneWidget);
    fixture.router.pop();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.byKey(ConversationComposeKey.askQuestionField),
          )
          .controller!
          .text,
      'Keep this draft for later',
    );
    await tester.enterText(
      find.byKey(ConversationComposeKey.askQuestionField),
      'What should I focus on tomorrow?',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(ConversationComposeKey.askSend));
    await tester.tap(find.byKey(ConversationComposeKey.askSend));
    await tester.tap(find.byKey(ConversationComposeKey.askSend));
    for (
      var frame = 0;
      frame < 100 && fixture.repository.createdInputs.length < 2;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(fixture.repository.createdInputs, hasLength(2));
    expect(
      fixture.repository.createdInputs.last.message,
      'What should I focus on tomorrow?',
    );
    expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
    await _capture(binding, 'conversation', 'second-typed-result');
    fixture.router.pop();
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(ConversationComposeKey.askQuota)).data,
      '1/3 questions remaining today',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
    await tester.pumpAndSettle();
    await _capture(binding, 'ask', 'after-two-sends-quota');
    for (var cycle = 0; cycle < 3; cycle++) {
      final history = find.byKey(ConversationComposeKey.askHistory);
      for (
        var frame = 0;
        frame < 100 && history.hitTestable().evaluate().isEmpty;
        frame++
      ) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(history.hitTestable(), findsOneWidget);
      await tester.tap(history);
      await tester.pumpAndSettle();
      expect(find.byKey(ConversationListKey.screen), findsOneWidget);
      if (cycle < 2) {
        await tester.tap(find.byKey(ConversationListKey.backButton));
        await tester.pumpAndSettle();
      }
    }
    expect(fixture.repository.createdInputs, hasLength(2));
    await _capture(binding, 'history', 'after-typed-send');
  });
}

Future<void> _waitForSubmission(
  WidgetTester tester,
  _JourneyFixture fixture,
) async {
  for (
    var frame = 0;
    frame < 100 && fixture.repository.createdInputs.isEmpty;
    frame++
  ) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  final context = tester.element(find.byKey(ConversationDetailKey.screen));
  expect(
    fixture.repository.createdInputs,
    hasLength(1),
    reason:
        'route=${fixture.router.state.uri}; '
        'detail=${context.read<ConversationDetailBloc>().state}; '
        'auth=${fixture.auth.state}',
  );
}

Future<void> _capture(
  IntegrationTestWidgetsFlutterBinding binding,
  String screen,
  String state,
) async {
  final now = DateTime.now().toIso8601String();
  final stamp = now
      .substring(0, 19)
      .replaceAll(RegExp('[-:]'), '')
      .replaceFirst('T', '-');
  final device = Platform.isIOS ? 'iphone-17e' : 'emulator-5554';
  final name = '$screen--after-$state--$device--en--vedic--$stamp';
  final bytes = await binding.takeScreenshot(name);
  if (Platform.isIOS && const bool.fromEnvironment('CAPTURE_FILM_CHAT')) {
    final directory = await getApplicationDocumentsDirectory();
    await File('${directory.path}/$name.png').writeAsBytes(bytes, flush: true);
  }
}

void _expectCenteredCategorySeparators(WidgetTester tester) {
  const topics = ['general', 'self', 'love', 'social', 'work'];
  for (var index = 0; index < topics.length - 1; index++) {
    final before = tester.getRect(
      find.byKey(ConversationComposeKey.topicText(topics[index])),
    );
    final after = tester.getRect(
      find.byKey(ConversationComposeKey.topicText(topics[index + 1])),
    );
    final separator = tester.getRect(
      find.byKey(ConversationComposeKey.topicSeparator(topics[index])),
    );
    expect(separator.center.dx, closeTo((before.right + after.left) / 2, 0.5));
  }
}

final class _JourneyFixture {
  _JourneyFixture({
    LocationPermissionState permission = LocationPermissionState.whileInUse,
    IPaymentRepository? initialPayment,
  }) {
    location = FakeLocationManager(testCoordinate(), permission)
      ..checkedPermission = permission;
    final payment = _JourneyPayment(repository);
    auth = TestAuthBloc(
      paymentState: initialPayment == null ? payment.snapshot : null,
      paymentRepository: initialPayment ?? payment,
    );
    list = ConversationListBloc(repository, cache, 'test-user')
      ..add(const ConversationListEvent.started());
    router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: Routes.home,
      routes: [
        ShellRoute(
          builder: (_, _, child) => MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: auth),
              BlocProvider<ConversationListBloc>.value(value: list),
              BlocProvider(create: (_) => JournalListBloc(journal)),
              BlocProvider(
                create: (_) =>
                    NotificationBadgeCubit(InertNotificationRepository()),
              ),
            ],
            child: child,
          ),
          routes: [
            GoRoute(path: Routes.paywall, builder: (_, _) => const Scaffold()),
            GoRoute(
              path: Routes.home,
              builder: (_, _) => HomePageView(
                dependencies: homeDependenciesFixture(
                  journalRepository: journal,
                  conversationRepository: repository,
                  locationManager: location,
                ),
              ),
            ),
            GoRoute(
              path: Routes.conversationQuestions,
              builder: (context, _) => ConversationQuestionsPage(
                onBack: () => context.pop(),
                onQuestionSelected: (question) => context.push<void>(
                  Routes.conversationDraft,
                  extra: ConversationDraftArgs(
                    question: question,
                    submitImmediately: true,
                  ),
                ),
              ),
            ),
            GoRoute(
              path: Routes.conversationHistory,
              builder: (_, state) => RefreshConversationListOnArrival(
                arrival: state.extra is ConversationListArrival
                    ? state.extra! as ConversationListArrival
                    : null,
                child: const ConversationListScreen(),
              ),
            ),
            GoRoute(
              path: Routes.conversationList,
              builder: (_, _) => HomePageView(
                initialIndex: AppBottomNavDestination.ask.index,
                dependencies: homeDependenciesFixture(
                  journalRepository: journal,
                  conversationRepository: repository,
                  locationManager: location,
                ),
              ),
              routes: [
                GoRoute(
                  path: ':conversationId',
                  builder: (context, state) {
                    final draft =
                        state.pathParameters['conversationId'] ==
                        Routes.draftConversationId;
                    final args = state.extra is ConversationDraftArgs
                        ? state.extra! as ConversationDraftArgs
                        : null;
                    return BlocProvider(
                      create: (_) =>
                          ConversationDetailBloc(
                            repository,
                            cache,
                            location,
                            AppLanguageManager()..updateLanguage('en'),
                            const _ClientMessageIdGenerator(),
                            EventTrackingManager(const NoopAnalyticsService()),
                            'test-user',
                          )..add(
                            draft
                                ? const ConversationDetailEvent.draftStarted()
                                : ConversationDetailEvent.started(
                                    state.pathParameters['conversationId']!,
                                  ),
                          ),
                      child: ConversationDetailScreen(
                        initialMessage: args?.question,
                        autoSubmitInitialMessage:
                            args?.submitImmediately ?? false,
                        isDraft: draft,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
    app = ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      autoRebuild: false,
      builder: (_, _) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.vedic,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }
  final repository = _JourneyRepository();
  final cache = _JourneyCache();
  final journal = InertJournalRepository();
  late final FakeLocationManager location;
  late final TestAuthBloc auth;
  late final ConversationListBloc list;
  late final GoRouter router;
  late final Widget app;
  Future<void> dispose() async {
    router.dispose();
    await list.close();
    await auth.close();
  }
}

final class _JourneyRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  bool unread = true;
  bool emptyHistory = false;
  bool keepCreatedPending = false;
  Completer<ConversationPage>? pendingHistory;
  int unreadRequests = 0;
  final acknowledgements = <String>[];
  final createdInputs = <CreateConversationInput>[];
  final now = DateTime.utc(2026, 10, 23, 12);
  @override
  Future<bool> hasUnreadReplies() async {
    unreadRequests++;
    return unread;
  }

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    if (pendingHistory case final pending?) return pending.future;
    return ConversationPage(
      conversations: emptyHistory
          ? []
          : [
              ConversationSummary(
                id: 'history-1',
                title: 'Career Alignment',
                latestMessagePreview:
                    'Be as a mountain. Steady during the storm.',
                latestGenerationStatus: ConversationGenerationStatus.completed,
                hasUnreadReply: unread,
                lastMessageAt: now,
                createdAt: now,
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
  }) async => ConversationDetail(
    id: conversationId,
    title: 'Career Alignment',
    settings: const ConversationSettings(
      mode: AstrologyMode.vedic,
      personaId: ConversationPersona.classicalJyotishi,
      language: ConversationLanguage.en,
    ),
    messages: ConversationMessagePage(
      messages: [
        ConversationMessage(
          id: 'history-assistant',
          role: ConversationMessageRole.assistant,
          content: keepCreatedPending && conversationId.startsWith('created-')
              ? ''
              : 'Be as a mountain. Steady during the storm.',
          status: keepCreatedPending && conversationId.startsWith('created-')
              ? ConversationMessageStatus.queued
              : ConversationMessageStatus.completed,
          isComplete:
              !(keepCreatedPending && conversationId.startsWith('created-')),
          createdAt: now,
          latestEventSequence: 2,
        ),
      ],
      startCursor: null,
      endCursor: null,
      hasNextPage: false,
      hasPreviousPage: false,
    ),
    lastMessageAt: now,
    createdAt: now,
  );
  @override
  Future<void> markConversationRead(
    String conversationId,
    String assistantMessageId,
  ) async {
    unread = false;
    acknowledgements.add('$conversationId:$assistantMessageId');
  }

  @override
  Future<SendMessageResult> createConversation(
    CreateConversationInput input,
  ) async {
    createdInputs.add(input);
    return const SendMessageResult(
      conversationId: 'created-1',
      userMessageId: 'new-user',
      assistantMessageId: 'new-assistant',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    );
  }

  @override
  Stream<Never> streamMessage(
    String assistantMessageId, {
    required int after,
  }) => const Stream.empty();
}

final class _JourneyCache implements IConversationCache {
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

final class _PendingJourneyPayment implements IPaymentRepository {
  var pending = Completer<PaymentStateSnapshotEntity>();
  int calls = 0;
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() {
    calls++;
    return pending.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _JourneyPayment implements IPaymentRepository {
  _JourneyPayment(this.repository);
  final _JourneyRepository repository;

  PaymentStateSnapshotEntity get snapshot => PaymentStateSnapshotEntity(
    entitlement: const PaymentEntitlementEntity(plan: PaymentPlan.free),
    conversationQuota: ConversationQuotaEntity(
      remaining: 3 - repository.createdInputs.length,
      limit: 3,
    ),
  );

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async => snapshot;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _ClientMessageIdGenerator implements IClientMessageIdGenerator {
  const _ClientMessageIdGenerator();
  @override
  String generate() => 'c86c1152-0741-44d2-9fac-dea78f699690';
}
