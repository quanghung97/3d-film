import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/app.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:lifelight/common/widgets/keys/app_toast_key.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';
import 'package:lifelight/domain/rectification/entities/rectification_session.dart';
import 'package:lifelight/domain/rectification/entities/rectification_status.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';
import 'package:lifelight/domain/rectification/rectification_constants.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/l10n/app_localizations_en.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_qa_bloc/rectification_qa_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/qa/rectification_qa_screen.dart';
import 'package:lifelight/presentation/rectification/qa/rectification_qa_start_args.dart';

import '../../../support/chat_scroll_expectations.dart';
import '../../../support/fake_rectification_repository.dart';
import '../../../support/test_auth_bloc.dart';

void main() {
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

  Future<String> startFakeSession(
    FakeRectificationRepository repository,
  ) async {
    String? sessionId;
    await for (final event in repository.startSession(
      estimatedWindow: const TimeWindow(start: '10:00', end: '14:00'),
    )) {
      if (event is RectificationSessionStartedTurnEvent) {
        sessionId = event.sessionId;
      }
    }
    return sessionId!;
  }

  for (final scenario in ['empty', 'loading', 'populated']) {
    testWidgets('clamps transcript edges when $scenario', (tester) async {
      final gate = Completer<void>();
      final bloc = RectificationQaBloc(
        _GatedStartRepository(FakeRectificationRepository(), gate.future),
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      await tester.pumpWidget(
        _harness(bloc: bloc, platform: TargetPlatform.iOS),
      );
      if (scenario != 'empty') {
        bloc.add(
          RectificationQaEvent.sessionRequested(
            RectificationQaStartArgs(
              summary: List.filled(
                40,
                'Controlled screening recap.',
              ).join('\n'),
              estimatedWindow: const TimeWindow(start: '06:00', end: '11:00'),
            ),
          ),
        );
        await tester.pump();
        expect(bloc.state.status, AppBlocStatus.loading);
        if (scenario == 'populated') {
          gate.complete();
          await tester.pumpAndSettle();
          expect(bloc.state.status, AppBlocStatus.success);
        }
      }
      try {
        await expectClampedChatTranscript(
          tester,
          RectificationKey.qaMessageList,
        );
      } finally {
        if (!gate.isCompleted) gate.complete();
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('shows a loading indicator before the first turn arrives, '
      'then the opening assistant bubble', (tester) async {
    final repository = FakeRectificationRepository();
    final sessionId = await startFakeSession(repository);
    final gate = Completer<void>();
    final bloc = RectificationQaBloc(
      _GatedRepository(repository, gate.future),
      const NoopAnalyticsService(),
    );

    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(RectificationQaEvent.started(sessionId));
    await tester.pump();

    expect(find.byKey(RectificationKey.qaMessageList), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    // The loading state hides the message list entirely.
    expect(find.byKey(RectificationKey.qaScreen), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.qaMessageList), findsOneWidget);
    // The redesign (Figma `2174:25036`) dropped the standalone
    // `center-profile` header: the opening assistant turn carries its own
    // `The Priest` caption instead.
    final openingMessageId = bloc.state.messages.single.id;
    final authorLabel = find.byKey(
      RectificationKey.qaMessageAuthorLabel(openingMessageId),
    );
    expect(authorLabel, findsOneWidget);
    expect(tester.widget<Text>(authorLabel).data, 'The Priest');

    bloc.close();
  });

  testWidgets('arriving from screening shows the user recap straight away '
      'instead of the first-turn spinner', (tester) async {
    final gate = Completer<void>();
    final bloc = RectificationQaBloc(
      _GatedStartRepository(FakeRectificationRepository(), gate.future),
      const NoopAnalyticsService(),
    );

    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(
      const RectificationQaEvent.sessionRequested(
        RectificationQaStartArgs(
          summary: 'Only know approximate time · Morning',
          estimatedWindow: TimeWindow(start: '06:00', end: '11:00'),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.byKey(
        RectificationKey.qaMessageBubble(
          RectificationQaBloc.localScreeningSummaryId,
        ),
      ),
      findsOneWidget,
      reason: "the user's own message must not be hidden behind the spinner",
    );
    expect(find.byKey(RectificationKey.qaMessageList), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    bloc.close();
  });

  testWidgets('a two-run assistant message renders the in-bubble divider '
      'between its runs', (tester) async {
    final bloc = RectificationQaBloc(
      _TwoRunMessageRepository(),
      const NoopAnalyticsService(),
    );
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(const RectificationQaEvent.started('session-1'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(RectificationKey.qaMessageDivider('opening')),
      findsOneWidget,
    );
    expect(find.text('First run'), findsOneWidget);
    expect(find.text('Second run'), findsOneWidget);
  });

  testWidgets('bubbles alternate alignment as the conversation progresses', (
    tester,
  ) async {
    final repository = FakeRectificationRepository();
    final sessionId = await startFakeSession(repository);
    final bloc = RectificationQaBloc(repository, const NoopAnalyticsService());
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(RectificationQaEvent.started(sessionId));
    await tester.pumpAndSettle();

    expect(bloc.state.messages, hasLength(1));
    expect(
      bloc.state.messages.first.author,
      RectificationMessageAuthor.assistant,
    );
    expect(
      find.byKey(
        RectificationKey.qaMessageBubble(bloc.state.messages.first.id),
      ),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(RectificationKey.qaComposerField),
      'Mùa hè',
    );
    await tester.pump();
    await tester.tap(find.byKey(RectificationKey.qaComposerSendButton));
    await tester.pumpAndSettle();

    expect(bloc.state.messages, hasLength(3));
    expect(
      bloc.state.messages[1].author,
      RectificationMessageAuthor.user,
      reason: 'the user turn must follow the opening assistant turn',
    );
    expect(bloc.state.messages[2].author, RectificationMessageAuthor.assistant);
    for (final message in bloc.state.messages) {
      expect(
        find.byKey(RectificationKey.qaMessageBubble(message.id)),
        findsOneWidget,
      );
    }

    bloc.close();
  });

  testWidgets('composer locks once REQ-RECT-05\'s max is reached', (
    tester,
  ) async {
    final bloc = RectificationQaBloc(
      _AlwaysRepliesRepository(),
      const NoopAnalyticsService(),
    );
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(const RectificationQaEvent.started('session-1'));
    await tester.pumpAndSettle();

    var sendButton = tester.widget<InkWell>(
      find.byKey(RectificationKey.qaComposerSendButton),
    );
    expect(sendButton.onTap, isNull, reason: 'empty composer cannot send');

    for (var i = 0; i < RectificationConstants.maxQuestions; i++) {
      await tester.enterText(
        find.byKey(RectificationKey.qaComposerField),
        'answer $i',
      );
      await tester.pumpAndSettle();
      sendButton = tester.widget<InkWell>(
        find.byKey(RectificationKey.qaComposerSendButton),
      );
      expect(
        sendButton.onTap,
        isNotNull,
        reason: 'composer must stay usable below the max ($i answered)',
      );
      await tester.tap(find.byKey(RectificationKey.qaComposerSendButton));
      await tester.pumpAndSettle();
    }

    expect(bloc.state.answeredCount, RectificationConstants.maxQuestions);
    expect(
      tester
          .widget<TextField>(find.byKey(RectificationKey.qaComposerField))
          .enabled,
      isFalse,
      reason: 'REQ-RECT-05: the dynamic Q&A field locks at the max',
    );

    bloc.close();
  });

  testWidgets('the result card renders its fields and both actions once the '
      'engine converges', (tester) async {
    final repository = FakeRectificationRepository();
    final sessionId = await startFakeSession(repository);
    final bloc = RectificationQaBloc(repository, const NoopAnalyticsService());
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(RectificationQaEvent.started(sessionId));
    await tester.pumpAndSettle();

    for (final answer in [
      'Mùa hè',
      'Sáng sớm',
      'Không có gì đặc biệt',
      'Xong',
    ]) {
      await tester.enterText(
        find.byKey(RectificationKey.qaComposerField),
        answer,
      );
      await tester.pump();
      await tester.tap(find.byKey(RectificationKey.qaComposerSendButton));
      await tester.pumpAndSettle();
    }

    expect(bloc.state.hasResult, isTrue);
    expect(find.byKey(RectificationKey.qaResultCard), findsOneWidget);
    expect(find.text(bloc.state.topProposedTime!.rationale), findsOneWidget);
    expect(
      find.byKey(RectificationKey.qaResultCardApplyButton),
      findsOneWidget,
    );
    expect(find.byKey(RectificationKey.qaResultCardSkipButton), findsOneWidget);
    // The composer is hidden once a result has arrived — nothing left to
    // answer.
    expect(find.byKey(RectificationKey.qaComposerField), findsNothing);

    // Skip (REQ-RECT-03) is out of Task 5's scope and stays a no-op; must
    // not throw.
    await tester.tap(find.byKey(RectificationKey.qaResultCardSkipButton));
    await tester.pumpAndSettle();

    bloc.close();
  });

  testWidgets(
    'tapping Apply on the result card opens the apply confirm sheet with '
    'the selected time, warning, and both actions (Task 5)',
    (tester) async {
      final repository = FakeRectificationRepository();
      final sessionId = await startFakeSession(repository);
      final bloc = RectificationQaBloc(
        repository,
        const NoopAnalyticsService(),
      );
      await tester.pumpWidget(_harness(bloc: bloc));
      bloc.add(RectificationQaEvent.started(sessionId));
      await tester.pumpAndSettle();
      await _answerToResult(tester);

      final proposedTime = bloc.state.topProposedTime!;
      expect(find.byKey(RectificationKey.applySheet), findsNothing);

      await tester.tap(find.byKey(RectificationKey.qaResultCardApplyButton));
      await tester.pumpAndSettle();

      expect(find.byKey(RectificationKey.applySheet), findsOneWidget);
      expect(
        find.text(l10nEn.rectificationApplySheetTimeLabel),
        findsOneWidget,
      );
      final timeValue = tester.widget<Text>(
        find.byKey(RectificationKey.applySheetTimeValue),
      );
      expect(timeValue.data, proposedTime.formattedTime);
      expect(
        find.ancestor(
          of: find.byKey(RectificationKey.applySheetTimeValue),
          matching: find.byType(TextGradient),
        ),
        findsOneWidget,
        reason:
            'the selected time must render through the brand gradient, '
            'not a solid colour',
      );

      final warning = tester.widget<Text>(
        find.byKey(RectificationKey.applySheetWarning),
      );
      final span = warning.textSpan! as TextSpan;
      // The styled run renders through a `WidgetSpan`, so
      // `toPlainText(includePlaceholders: false)` yields the surrounding
      // plain-text runs with the highlighted phrase removed.
      expect(
        span.toPlainText(includePlaceholders: false),
        l10nEn.rectificationApplySheetWarning.replaceFirst(
          l10nEn.rectificationApplySheetWarningHighlight,
          '',
        ),
      );
      expect(
        _widgetSpanTextContaining(
          span,
          l10nEn.rectificationApplySheetWarningHighlight,
        ),
        isNotNull,
        reason:
            '"2 days" must render through the same brand gradient run '
            '(Figma HAS_RICH_RUNS)',
      );

      expect(
        find.byKey(RectificationKey.applySheetConfirmButton),
        findsOneWidget,
      );
      expect(find.byKey(RectificationKey.applySheetBackButton), findsOneWidget);

      bloc.close();
    },
  );

  testWidgets('Back dismisses the apply sheet without applying', (
    tester,
  ) async {
    final repository = FakeRectificationRepository();
    final sessionId = await startFakeSession(repository);
    final bloc = RectificationQaBloc(repository, const NoopAnalyticsService());
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(RectificationQaEvent.started(sessionId));
    await tester.pumpAndSettle();
    await _answerToResult(tester);

    await tester.tap(find.byKey(RectificationKey.qaResultCardApplyButton));
    await tester.pumpAndSettle();
    expect(find.byKey(RectificationKey.applySheet), findsOneWidget);

    await tester.tap(find.byKey(RectificationKey.applySheetBackButton));
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.applySheet), findsNothing);
    expect(bloc.state.applyStatus, AppBlocStatus.initial);

    bloc.close();
  });

  testWidgets(
    'Confirm applies the proposal, refreshes the user, and reloads Home '
    'without the previous chat (REQ-RECT-02)',
    (tester) async {
      final repository = FakeRectificationRepository();
      final sessionId = await startFakeSession(repository);
      final bloc = RectificationQaBloc(
        repository,
        const NoopAnalyticsService(),
      );
      final authBloc = TestAuthBloc(ignoreStartup: true);
      await tester.pumpWidget(_routerHarness(bloc: bloc, authBloc: authBloc));
      bloc.add(RectificationQaEvent.started(sessionId));
      await tester.pumpAndSettle();
      await _answerToResult(tester);

      await tester.tap(find.byKey(RectificationKey.qaResultCardApplyButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(RectificationKey.applySheetConfirmButton));
      await tester.pumpAndSettle();

      expect(bloc.state.applyStatus, AppBlocStatus.success);
      expect(find.byKey(RectificationKey.applySheet), findsNothing);
      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(find.byKey(RectificationKey.qaScreen), findsNothing);
      expect(find.byKey(RectificationKey.swapScreen), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(AppToastKey.message)).data,
        AppLocalizations.of(
          tester.element(find.byKey(HomeKey.screen)),
        )!.updateSuccess,
      );
      expect(
        authBloc.dispatchedEvents,
        contains(const AuthEvent.userUpdated()),
      );
      // Let the toast's auto-dismiss timer fire before the test tears down.
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets(
    'a failed apply surfaces an error toast and keeps the sheet open',
    (tester) async {
      final repository = FakeRectificationRepository();
      final sessionId = await startFakeSession(repository);
      final bloc = RectificationQaBloc(
        _FailingApplyRectificationRepository(repository),
        const NoopAnalyticsService(),
      );
      await tester.pumpWidget(_routerHarness(bloc: bloc));
      bloc.add(RectificationQaEvent.started(sessionId));
      await tester.pumpAndSettle();
      await _answerToResult(tester);

      await tester.tap(find.byKey(RectificationKey.qaResultCardApplyButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(RectificationKey.applySheetConfirmButton));
      await tester.pumpAndSettle();

      expect(bloc.state.applyStatus, AppBlocStatus.failure);
      expect(
        find.byKey(RectificationKey.applySheet),
        findsOneWidget,
        reason:
            'a failed apply must not close the sheet, so the user can '
            'retry',
      );
      expect(find.byType(AppToast), findsOneWidget);
      // Let the toast's auto-dismiss timer fire before the test tears down.
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets('rapid double-confirm applies the proposal once', (tester) async {
    final repository = FakeRectificationRepository();
    final sessionId = await startFakeSession(repository);
    final gate = Completer<void>();
    final countingRepository = _CountingApplyRectificationRepository(
      repository,
      gate.future,
    );
    final bloc = RectificationQaBloc(
      countingRepository,
      const NoopAnalyticsService(),
    );
    await tester.pumpWidget(_routerHarness(bloc: bloc));
    bloc.add(RectificationQaEvent.started(sessionId));
    await tester.pumpAndSettle();
    await _answerToResult(tester);

    await tester.tap(find.byKey(RectificationKey.qaResultCardApplyButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RectificationKey.applySheetConfirmButton));
    await tester.tap(find.byKey(RectificationKey.applySheetConfirmButton));
    await tester.pump();

    expect(countingRepository.applyCallCount, 1);

    gate.complete();
    await tester.pumpAndSettle();

    expect(bloc.state.applyStatus, AppBlocStatus.success);
    expect(countingRepository.applyCallCount, 1);
    // Let the toast's auto-dismiss timer fire before the test tears down.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('the pending bubble remains after the session header until '
      'the first assistant text arrives', (tester) async {
    final gate = Completer<void>();
    final bloc = RectificationQaBloc(
      _GatedFirstTextRepository(FakeRectificationRepository(), gate.future),
      const NoopAnalyticsService(),
    );

    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(
      const RectificationQaEvent.sessionRequested(
        RectificationQaStartArgs(
          summary: 'Only know approximate time · Morning',
          estimatedWindow: TimeWindow(start: '06:00', end: '11:00'),
        ),
      ),
    );
    await tester.pump();

    expect(bloc.state.sessionId, isNotEmpty);
    expect(bloc.state.messages.last.author, RectificationMessageAuthor.user);
    expect(bloc.state.status, AppBlocStatus.loading);
    expect(find.byKey(RectificationKey.qaMessageList), findsOneWidget);
    expect(
      find.byKey(RectificationKey.qaPendingBubble),
      findsOneWidget,
      reason: 'the session header must not clear the placeholder before text',
    );
    // The label shares a `Text.rich` with the animated dots' `WidgetSpan`,
    // so it is not a plain `Text` and `find.text` cannot see it.
    expect(
      tester
          .widget<Text>(find.byKey(AppStreamingMarkdownV2Key.waitingLabel))
          .textSpan!
          .toPlainText(includePlaceholders: false),
      l10nEn.rectificationQaWaitingLabel,
    );

    gate.complete();
    await tester.pumpAndSettle();

    expect(
      find.byKey(RectificationKey.qaPendingBubble),
      findsNothing,
      reason: 'the real assistant bubble replaces the placeholder',
    );

    bloc.close();
  });

  testWidgets('the pending bubble stays after the answer response header '
      'until the assistant text arrives', (tester) async {
    final repository = FakeRectificationRepository();
    final sessionId = await startFakeSession(repository);
    final gate = Completer<void>();
    final bloc = RectificationQaBloc(
      _GatedFirstTextRepository(repository, gate.future),
      const NoopAnalyticsService(),
    );
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(RectificationQaEvent.started(sessionId));
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.qaPendingBubble), findsNothing);

    await tester.enterText(
      find.byKey(RectificationKey.qaComposerField),
      'Mùa hè',
    );
    await tester.pump();
    await tester.tap(find.byKey(RectificationKey.qaComposerSendButton));
    await tester.pump();

    expect(bloc.state.messages.last.author, RectificationMessageAuthor.user);
    expect(bloc.state.isSending, isTrue);
    expect(find.byKey(RectificationKey.qaPendingBubble), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.qaPendingBubble), findsNothing);

    bloc.close();
  });

  testWidgets('a QUOTA-001/402 rejection surfaces the monthly-allowance '
      'toast and locks the composer', (tester) async {
    final bloc = RectificationQaBloc(
      _RejectingStartRepository(
        const AppFailure(AppFailureReason.quotaExhausted),
      ),
      const NoopAnalyticsService(),
    );

    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(
      const RectificationQaEvent.sessionRequested(
        RectificationQaStartArgs(
          summary: 'Only know approximate time · Morning',
          estimatedWindow: TimeWindow(start: '06:00', end: '11:00'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppToast), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(AppToastKey.message)).data,
      l10nEn.rectificationQaQuotaExhausted,
      reason:
          'QUOTA-001 at 402 means the allowance is spent, not that the '
          'caller needs to subscribe — a Free tier is refused with 429',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(RectificationKey.qaComposerField))
          .enabled,
      isFalse,
      reason: 'no further turn on this session can succeed',
    );
    await tester.enterText(
      find.byKey(RectificationKey.qaComposerField),
      'Mùa hè',
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<InkWell>(find.byKey(RectificationKey.qaComposerSendButton))
          .onTap,
      isNull,
    );

    // Let the toast's auto-dismiss timer fire before the test tears down.
    await tester.pump(const Duration(seconds: 3));
    bloc.close();
  });

  testWidgets('a QUOTA-001 rejection at 429 prompts an upgrade and locks the '
      'composer — the tier allows no rectification at all', (tester) async {
    final bloc = RectificationQaBloc(
      _RejectingStartRepository(
        const AppFailure(AppFailureReason.upgradeRequired),
      ),
      const NoopAnalyticsService(),
    );
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(
      const RectificationQaEvent.sessionRequested(
        RectificationQaStartArgs(
          summary: 'Only know approximate time · Morning',
          estimatedWindow: TimeWindow(start: '06:00', end: '11:00'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppToastKey.message)).data,
      l10nEn.rectificationQaUpgradeRequired,
      reason:
          'QUOTA-001 at 429 means the tier is blocked outright (limit 0), '
          'so only a subscription unblocks it — unlike 402, where the '
          'caller already subscribes and merely spent the month',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(RectificationKey.qaComposerField))
          .enabled,
      isFalse,
      reason: 'no further turn on this session can succeed either',
    );

    await tester.pump(const Duration(seconds: 3));
    bloc.close();
  });

  testWidgets('a non-quota failure keeps the generic message and leaves the '
      'composer usable, so the user can retry', (tester) async {
    final repository = FakeRectificationRepository();
    final sessionId = await startFakeSession(repository);
    final bloc = RectificationQaBloc(
      _RejectingAnswerRepository(
        repository,
        const AppFailure(AppFailureReason.internalServerError),
      ),
      const NoopAnalyticsService(),
    );
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(RectificationQaEvent.started(sessionId));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(RectificationKey.qaComposerField),
      'Mùa hè',
    );
    await tester.pump();
    await tester.tap(find.byKey(RectificationKey.qaComposerSendButton));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppToastKey.message)).data,
      l10nEn.apiErrorServer,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(RectificationKey.qaComposerField))
          .enabled,
      isTrue,
    );

    await tester.pump(const Duration(seconds: 3));
    bloc.close();
  });

  testWidgets('the message list scrolls toward the latest message as the '
      'conversation grows', (tester) async {
    final repository = FakeRectificationRepository();
    final sessionId = await startFakeSession(repository);
    final bloc = RectificationQaBloc(repository, const NoopAnalyticsService());
    await tester.pumpWidget(_harness(bloc: bloc));
    bloc.add(RectificationQaEvent.started(sessionId));
    await tester.pumpAndSettle();

    for (final answer in ['Mùa hè', 'Sáng sớm']) {
      await tester.enterText(
        find.byKey(RectificationKey.qaComposerField),
        answer,
      );
      await tester.pump();
      await tester.tap(find.byKey(RectificationKey.qaComposerSendButton));
      await tester.pumpAndSettle();
    }

    final listView = tester.widget<ListView>(
      find.byKey(RectificationKey.qaMessageList),
    );
    final position = listView.controller!.position;
    expect(
      position.pixels,
      closeTo(position.maxScrollExtent, 1),
      reason:
          'sending an answer must scroll the transcript to the latest '
          'message',
    );

    bloc.close();
  });
}

final l10nEn = AppLocalizationsEn();

/// Drives the composer through the fake repository's fixed four-answer
/// script, from wherever the conversation currently stands, until the
/// terminal result card appears.
Future<void> _answerToResult(WidgetTester tester) async {
  for (final answer in ['Mùa hè', 'Sáng sớm', 'Không có gì đặc biệt', 'Xong']) {
    await tester.enterText(
      find.byKey(RectificationKey.qaComposerField),
      answer,
    );
    await tester.pump();
    await tester.tap(find.byKey(RectificationKey.qaComposerSendButton));
    await tester.pumpAndSettle();
  }
}

/// Depth-first search for a `WidgetSpan` wrapping a [TextGradient]-styled
/// `Text` whose own data equals [needle] — how the apply sheet's warning
/// composes its styled run (`RectificationApplySheet`).
WidgetSpan? _widgetSpanTextContaining(TextSpan root, String needle) {
  for (final child in root.children ?? const <InlineSpan>[]) {
    if (child is WidgetSpan &&
        child.child is TextGradient &&
        (child.child as TextGradient).child.data == needle) {
      return child;
    }
    if (child is TextSpan) {
      final found = _widgetSpanTextContaining(child, needle);
      if (found != null) return found;
    }
  }
  return null;
}

Widget _harness({
  required RectificationQaBloc bloc,
  TargetPlatform? platform,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    navigatorKey: rootNavigatorKey,
    theme: AppTheme.western.copyWith(platform: platform),
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<RectificationQaBloc>.value(
      value: bloc,
      child: const RectificationQaScreen(),
    ),
  ),
);

/// A minimal `GoRouter` proving the apply-success real navigation to Home,
/// without depending on the full app router's DI/auth wiring — mirrors
/// `rectification_screening_screen_test.dart`'s `_routerHarness`.
Widget _routerHarness({required RectificationQaBloc bloc, AuthBloc? authBloc}) {
  final languageBloc = testAppLanguageBloc();
  final session = authBloc ?? TestAuthBloc(ignoreStartup: true);
  addTearDown(languageBloc.close);
  addTearDown(session.close);
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.rectificationQaPath('session-1'),
    routes: [
      GoRoute(
        path: Routes.rectificationQa,
        builder: (context, state) => BlocProvider<RectificationQaBloc>.value(
          value: bloc,
          child: const RectificationQaScreen(),
        ),
      ),
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const Text('home', key: HomeKey.screen),
      ),
      GoRoute(
        path: Routes.rectificationSwap,
        builder: (context, state) =>
            const SizedBox(key: RectificationKey.swapScreen),
      ),
    ],
  );
  addTearDown(router.dispose);
  return LifelightApp(
    authBloc: session,
    appLanguageBloc: languageBloc,
    appLanguageManager: AppLanguageManager(),
    routerConfig: router,
  );
}

/// Delays [IRectificationRepository.loadCurrentSession] until [gate]
/// completes, so the widget test can observe the loading-first-turn state.
final class _GatedRepository implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  _GatedRepository(this._delegate, this._gate);

  final IRectificationRepository _delegate;
  final Future<void> _gate;

  @override
  Future<RectificationSession?> loadCurrentSession() async {
    await _gate;
    return _delegate.loadCurrentSession();
  }

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) => _delegate.startSession(
    knownTime: knownTime,
    estimatedWindow: estimatedWindow,
  );

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => _delegate.sendAnswer(sessionId: sessionId, message: message);

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.apply(sessionId: sessionId, proposedTimeId: proposedTimeId);

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
}

/// A minimal fake that never reaches a terminal result, so a widget test can
/// drive `answeredCount` all the way to
/// [RectificationConstants.maxQuestions] without depending on
/// [FakeRectificationRepository]'s fixed 3-follow-up script.
final class _AlwaysRepliesRepository implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      throw UnimplementedError();

  int _replySequence = 0;

  @override
  Future<RectificationSession?> loadCurrentSession() async =>
      RectificationSession(
        id: 'session-1',
        status: RectificationStatus.collecting,
        isFirst: true,
        timeRangeLimit: const TimeWindow(start: '10:00', end: '14:00'),
        questionCount: 0,
        proposedTimes: const [],
        messages: [
          RectificationMessage(
            id: 'opening',
            content: 'Chào bạn.',
            author: RectificationMessageAuthor.assistant,
            createdAt: DateTime(2026),
          ),
        ],
      );

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) async* {
    yield RectificationMessageTurnEvent(
      RectificationMessage(
        id: 'reply-${_replySequence++}',
        content: 'Cảm ơn bạn.',
        author: RectificationMessageAuthor.assistant,
        createdAt: DateTime(2026),
      ),
    );
  }

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) => throw UnimplementedError();

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();
}

/// A fixture-only repository whose opening turn carries a two-run marker
/// (`\n---\n`), proving `RectificationQaScreen` composes Figma `316:1484`'s
/// in-bubble divider when content actually has two runs. No scripted
/// [FakeRectificationRepository] turn produces this marker today.
final class _TwoRunMessageRepository implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      throw UnimplementedError();

  @override
  Future<RectificationSession?> loadCurrentSession() async =>
      RectificationSession(
        id: 'session-1',
        status: RectificationStatus.collecting,
        isFirst: true,
        timeRangeLimit: const TimeWindow(start: '10:00', end: '14:00'),
        questionCount: 0,
        proposedTimes: const [],
        messages: [
          RectificationMessage(
            id: 'opening',
            content: 'First run\n---\nSecond run',
            author: RectificationMessageAuthor.assistant,
            createdAt: DateTime(2026),
          ),
        ],
      );

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => throw UnimplementedError();

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) => throw UnimplementedError();

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();
}

/// Fails [IRectificationRepository.apply] with a typed [AppFailure],
/// proving the apply sheet surfaces the failure (Task 5) instead of
/// swallowing it.
final class _FailingApplyRectificationRepository
    implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  _FailingApplyRectificationRepository(this._delegate);

  final IRectificationRepository _delegate;

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => throw const AppFailure(AppFailureReason.internalServerError);

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      _delegate.loadCurrentSession();

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => _delegate.sendAnswer(sessionId: sessionId, message: message);

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) => _delegate.startSession(
    knownTime: knownTime,
    estimatedWindow: estimatedWindow,
  );

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
}

/// Delays [IRectificationRepository.apply] until [gate] completes and counts
/// calls, proving a rapid double Confirm tap applies once — widget-level
/// counterpart to `rectification_qa_bloc_test.dart`'s
/// `_GatedApplyRectificationRepository`.
final class _CountingApplyRectificationRepository
    implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  _CountingApplyRectificationRepository(this._delegate, this._gate);

  final IRectificationRepository _delegate;
  final Future<void> _gate;
  int applyCallCount = 0;

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) async {
    applyCallCount++;
    await _gate;
    return _delegate.apply(
      sessionId: sessionId,
      proposedTimeId: proposedTimeId,
    );
  }

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      _delegate.loadCurrentSession();

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => _delegate.sendAnswer(sessionId: sessionId, message: message);

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) => _delegate.startSession(
    knownTime: knownTime,
    estimatedWindow: estimatedWindow,
  );

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
}

/// Holds `startSession` open so the test can observe the state between the
/// local recap bubble and the engine's first frame.
/// Lets the response header through, then holds back the first assistant
/// message to expose the gap between SSE connection and visible text.
final class _GatedFirstTextRepository implements IRectificationRepository {
  _GatedFirstTextRepository(this._delegate, this._gate);

  final IRectificationRepository _delegate;
  final Future<void> _gate;

  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      _delegate.loadCurrentSession();

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) => _holdFirstMessage(
    _delegate.startSession(
      knownTime: knownTime,
      estimatedWindow: estimatedWindow,
    ),
  );

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => _holdFirstMessage(
    _delegate.sendAnswer(sessionId: sessionId, message: message),
  );

  Stream<RectificationTurnEvent> _holdFirstMessage(
    Stream<RectificationTurnEvent> events,
  ) async* {
    await for (final event in events) {
      if (event is RectificationMessageTurnEvent) await _gate;
      yield event;
    }
  }

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.apply(sessionId: sessionId, proposedTimeId: proposedTimeId);

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
}

/// Rejects the first turn with [_error], the shape a quota refusal takes —
/// the backend answers `POST /rectification/sessions` with a JSON envelope
/// before any SSE byte.
final class _RejectingStartRepository implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      throw UnimplementedError();

  _RejectingStartRepository(this._error);

  final AppFailure _error;

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) async* {
    throw _error;
  }

  @override
  Future<RectificationSession?> loadCurrentSession() async => null;

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => throw UnimplementedError();

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();
}

/// Rejects an answer turn with [_error] while hydrating normally, so a test
/// can assert per-turn failure handling without a session-start failure.
final class _RejectingAnswerRepository implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  _RejectingAnswerRepository(this._delegate, this._error);

  final IRectificationRepository _delegate;
  final AppFailure _error;

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) async* {
    throw _error;
  }

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      _delegate.loadCurrentSession();

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) => _delegate.startSession(
    knownTime: knownTime,
    estimatedWindow: estimatedWindow,
  );

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.apply(sessionId: sessionId, proposedTimeId: proposedTimeId);

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
}

final class _GatedStartRepository implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  _GatedStartRepository(this._delegate, this._gate);

  final IRectificationRepository _delegate;
  final Future<void> _gate;

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) async* {
    await _gate;
    yield* _delegate.startSession(
      knownTime: knownTime,
      estimatedWindow: estimatedWindow,
    );
  }

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.apply(sessionId: sessionId, proposedTimeId: proposedTimeId);

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      _delegate.loadCurrentSession();

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => _delegate.sendAnswer(sessionId: sessionId, message: message);

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
}
