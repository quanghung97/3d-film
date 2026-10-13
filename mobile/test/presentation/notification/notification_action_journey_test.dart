import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

import '../../support/notification_action_journey_harness.dart';

void main() {
  testWidgets(
    'Ask push refreshes retained Letters and keeps its response sealed',
    (tester) async {
      final harness = await pumpNotificationActionJourney(
        tester,
        type: NotificationType.askAnswered,
      );
      expect(
        find.byKey(ConversationListKey.unreadConversation('sealed-ask')),
        findsOneWidget,
      );
      expect(harness.conversations.listCalls, 2);
      expect(harness.conversations.reads, 0);
      expect(harness.conversations.creates, 0);
    },
  );

  testWidgets('Synastry push opens its sealed envelope without openTurn', (
    tester,
  ) async {
    final harness = await pumpNotificationActionJourney(
      tester,
      type: NotificationType.synastryAnswered,
    );
    expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
    expect(find.byKey(SynastryKey.letters), findsNothing);
    expect(harness.synastry.opens, 0);
  });

  for (final status in [
    SynastryTurnStatus.answeredOpened,
    SynastryTurnStatus.answeredLocked,
  ]) {
    testWidgets(
      'Synastry ${status.name} push bypasses Letters and opens once',
      (tester) async {
        final harness = await pumpNotificationActionJourney(
          tester,
          type: NotificationType.synastryAnswered,
          synastryStatus: status,
        );
        expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
        expect(find.byKey(SynastryKey.letters), findsNothing);
        expect(find.byKey(SynastryKey.sealedScreen), findsNothing);
        expect(harness.synastry.opens, 1);
        expect(harness.returned.isCompleted, isFalse);
        if (status == SynastryTurnStatus.answeredLocked) {
          expect(find.byKey(SynastryKey.readingLockedState), findsOneWidget);
        } else {
          expect(find.byKey(SynastryKey.readingNarrative), findsOneWidget);
        }
        harness.router.pop();
        await tester.pumpAndSettle();
        expect(find.byKey(HomeKey.screen), findsOneWidget);
        expect(harness.returned.isCompleted, isTrue);
        expect(harness.synastry.opens, 1);
      },
    );
  }

  testWidgets(
    'opening the notification envelope returns and allows another tap',
    (tester) async {
      final harness = await pumpNotificationActionJourney(
        tester,
        type: NotificationType.synastryAnswered,
      );
      harness.synastry.status = SynastryTurnStatus.answeredOpened;
      tester
          .element(find.byKey(SynastryKey.sealedScreen))
          .read<SynastryReadingFlowBloc>()
          .add(const SynastryReadingFlowEvent.openRequested('sealed-synastry'));
      await tester.pumpAndSettle();
      expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
      harness.router.pop();
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(harness.returned.isCompleted, isTrue);
      harness.navigation.followNotification(
        tester.element(find.byKey(HomeKey.screen)),
        harness.notice,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
    },
  );

  testWidgets('Synastry reading launch retries a failed open once', (
    tester,
  ) async {
    final harness = await pumpNotificationActionJourney(
      tester,
      type: NotificationType.synastryAnswered,
      synastryStatus: SynastryTurnStatus.answeredOpened,
      synastryOpenFailure: true,
    );
    expect(find.byKey(SynastryKey.sealedError), findsOneWidget);
    expect(harness.synastry.opens, 1);
    harness.synastry.openFailure = false;
    await tester.tap(find.byKey(SynastryKey.sealedRetryButton));
    await tester.pumpAndSettle();
    expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
    expect(harness.synastry.opens, 2);
  });

  for (final locale in ['en', 'vi']) {
    for (final mode in AstrologyMode.values) {
      testWidgets(
        '$locale ${mode.name} Dasha draft remains editable without spending quota',
        (tester) async {
          final harness = await pumpNotificationActionJourney(
            tester,
            type: NotificationType.dashaUpcoming,
            locale: locale,
            mode: mode,
          );
          final field = find.byKey(ConversationComposeKey.questionField);
          final initialQuestion = harness.notice.action!.question!;
          expect(
            tester.widget<TextField>(field).controller!.text,
            initialQuestion,
          );
          await tester.enterText(field, '$initialQuestion Edited');
          await tester.pump();
          expect(
            tester.widget<TextField>(field).controller!.text,
            '$initialQuestion Edited',
          );
          expect(harness.conversations.creates, 0);
          expect(
            harness.auth.state.paymentState?.conversationQuota.remaining,
            1,
          );
        },
      );
    }
  }

  testWidgets('snapshot suggestions reach a real editable transit draft', (
    tester,
  ) async {
    final harness = await pumpNotificationActionJourney(
      tester,
      type: NotificationType.upcomingEvent,
    );
    final question =
        harness.notice.action!.transitSnapshot!.chatQuestions.single;
    final suggestion = find.byKey(
      HomeKey.transitOrbitDetailSuggestion(question),
    );
    await tester.ensureVisible(suggestion);
    await tester.tap(suggestion);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(ConversationComposeKey.questionField))
          .controller!
          .text,
      question,
    );
    expect(harness.conversations.creates, 0);
    expect(harness.conversations.reads, 0);
  });

  for (final type in [
    NotificationType.dashaUpcoming,
    NotificationType.upcomingEvent,
  ]) {
    testWidgets(
      '${type.name} submits the stored Vedic question after switching to Western',
      (tester) async {
        final harness = await pumpNotificationActionJourney(
          tester,
          type: type,
          currentMode: AstrologyMode.western,
        );
        if (type == NotificationType.upcomingEvent) {
          final question =
              harness.notice.action!.transitSnapshot!.chatQuestions.single;
          final suggestion = find.byKey(
            HomeKey.transitOrbitDetailSuggestion(question),
          );
          await tester.ensureVisible(suggestion);
          await tester.tap(suggestion);
          await tester.pumpAndSettle();
        }
        final field = find.byKey(ConversationComposeKey.questionField);
        final editedQuestion =
            '${tester.widget<TextField>(field).controller!.text} Edited';
        await tester.enterText(field, editedQuestion);
        await tester.pump();
        expect(harness.conversations.creates, 0);
        expect(harness.auth.state.paymentState?.conversationQuota.remaining, 1);

        await tester.tap(find.byKey(ConversationComposeKey.sendAction));
        await tester.pumpAndSettle();

        final input = harness.conversations.createdInputs.single;
        expect(input.mode, AstrologyMode.vedic);
        expect(input.message, editedQuestion);
        expect(harness.auth.state.user?.mode, AstrologyMode.western);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
