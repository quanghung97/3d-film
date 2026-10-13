import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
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

  testWidgets('Synastry push focuses a sealed letter without openTurn', (
    tester,
  ) async {
    final harness = await pumpNotificationActionJourney(
      tester,
      type: NotificationType.synastryAnswered,
    );
    expect(find.byKey(SynastryKey.letter('sealed-synastry')), findsOneWidget);
    expect(harness.synastry.opens, 0);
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
