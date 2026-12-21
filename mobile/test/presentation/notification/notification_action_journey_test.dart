import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';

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
}
