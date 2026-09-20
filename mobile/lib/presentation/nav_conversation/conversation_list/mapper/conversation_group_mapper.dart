import 'package:flutter/material.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';

/// Groups Conversations by their device-local calendar date.
class ConversationGroupMapper {
  const ConversationGroupMapper._();

  static List<ConversationDateGroup> groupByDate(
    List<ConversationSummary> source,
  ) {
    final groups = <ConversationDateGroup>[];

    for (final conversation in source) {
      final localDate = DateUtils.dateOnly(conversation.createdAt.toLocal());

      if (groups.isEmpty || !DateUtils.isSameDay(groups.last.date, localDate)) {
        groups.add(
          ConversationDateGroup(date: localDate, conversations: [conversation]),
        );
      } else {
        groups.last.conversations.add(conversation);
      }
    }

    return groups;
  }
}

/// One device-local day and the Ask turns created within it.
class ConversationDateGroup {
  ConversationDateGroup({required this.date, required this.conversations});

  final DateTime date;
  final List<ConversationSummary> conversations;
}
