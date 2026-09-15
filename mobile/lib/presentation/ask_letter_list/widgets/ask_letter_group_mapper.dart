import 'package:flutter/material.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';

/// Groups Ask turns by their device-local calendar date.
class AskLetterGroupMapper {
  const AskLetterGroupMapper._();

  static List<AskLetterDateGroup> groupByDate(List<AskTurnEntity> source) {
    final groups = <AskLetterDateGroup>[];

    for (final turn in source) {
      final localDate = DateUtils.dateOnly(turn.createdAt.toLocal());

      if (groups.isEmpty || !DateUtils.isSameDay(groups.last.date, localDate)) {
        groups.add(AskLetterDateGroup(date: localDate, turns: [turn]));
      } else {
        groups.last.turns.add(turn);
      }
    }

    return groups;
  }
}

/// One device-local day and the Ask turns created within it.
class AskLetterDateGroup {
  AskLetterDateGroup({required this.date, required this.turns});

  final DateTime date;
  final List<AskTurnEntity> turns;
}
