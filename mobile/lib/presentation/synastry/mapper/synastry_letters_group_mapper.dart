import 'package:flutter/material.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';

/// Groups Synastry letters by their device-local calendar date, mirroring
/// `ConversationGroupMapper`.
class SynastryLettersGroupMapper {
  const SynastryLettersGroupMapper._();

  static List<SynastryLetterDateGroup> groupByDate(List<SynastryTurn> source) {
    final groups = <SynastryLetterDateGroup>[];

    for (final turn in source) {
      final localDate = DateUtils.dateOnly(turn.createdAt.toLocal());

      if (groups.isEmpty || !DateUtils.isSameDay(groups.last.date, localDate)) {
        groups.add(SynastryLetterDateGroup(date: localDate, turns: [turn]));
      } else {
        groups.last.turns.add(turn);
      }
    }

    return groups;
  }
}

/// One device-local day and the letters created within it.
class SynastryLetterDateGroup {
  SynastryLetterDateGroup({required this.date, required this.turns});

  final DateTime date;
  final List<SynastryTurn> turns;
}
