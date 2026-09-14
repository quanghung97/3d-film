import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/keys/ask_letter_list_key.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/ask_opened_letter_card.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/ask_sealed_letter_card.dart';

/// Scrollable, local-date-grouped Ask letters content.
class AskLetterListContent extends StatelessWidget {
  const AskLetterListContent({required this.turns, super.key});

  final List<AskTurnEntity> turns;

  @override
  Widget build(BuildContext context) {
    final groups = _groupTurns(turns);

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      itemCount: groups.length,
      separatorBuilder: (_, _) => SizedBox(height: 24.h),
      itemBuilder: (context, index) {
        final group = groups[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _groupLabel(context, group.date),
              key: AskLetterListKey.dateGroup(group.date),
              style: context.textTheme.body.text1.copyWith(
                color: context.appColors.text.base.white,
              ),
            ),
            SizedBox(height: 12.h),
            for (final turn in group.turns) ...[
              if (turn.envelopeOpenedAt == null)
                AskSealedLetterCard(turn: turn)
              else
                AskOpenedLetterCard(turn: turn),
              SizedBox(height: 16.h),
            ],
          ],
        );
      },
    );
  }

  List<_AskLetterDateGroup> _groupTurns(List<AskTurnEntity> source) {
    final groups = <_AskLetterDateGroup>[];

    for (final turn in source) {
      final localDate = DateUtils.dateOnly(turn.createdAt.toLocal());
      if (groups.isEmpty || !DateUtils.isSameDay(groups.last.date, localDate)) {
        groups.add(_AskLetterDateGroup(date: localDate, turns: [turn]));
      } else {
        groups.last.turns.add(turn);
      }
    }

    return groups;
  }

  String _groupLabel(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateUtils.dateOnly(DateTime.now());
    if (DateUtils.isSameDay(date, now)) return l10n.askLetterListToday;
    if (DateUtils.isSameDay(date, now.subtract(const Duration(days: 1)))) {
      return l10n.askLetterListYesterday;
    }
    return DateFormat.yMMMMd(
      Localizations.localeOf(context).toString(),
    ).format(date);
  }
}

class _AskLetterDateGroup {
  _AskLetterDateGroup({required this.date, required this.turns});

  final DateTime date;
  final List<AskTurnEntity> turns;
}
