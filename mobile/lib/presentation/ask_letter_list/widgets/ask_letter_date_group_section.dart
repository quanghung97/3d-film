import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_conversation_list/keys/ask_conversation_list_key.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/ask_letter_group_mapper.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/ask_opened_letter_card.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/ask_sealed_letter_card.dart';

/// Renders one local-date heading and its opened or sealed letter cards.
class AskLetterDateGroupSection extends StatelessWidget {
  const AskLetterDateGroupSection({
    required this.group,
    required this.onOpenTurn,
    super.key,
  });

  final AskLetterDateGroup group;
  final ValueChanged<String> onOpenTurn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _groupLabel(context),
          key: AskConversationListKey.dateGroup(group.date),
          style: context.textTheme.body.text5
              .copyWith(color: context.appColors.text.base.white)
              .fontNormal,
        ),
        SizedBox(height: 8.h),
        for (final turn in group.turns) ...[
          _letterCard(turn),
          SizedBox(height: 16.h),
        ],
      ],
    );
  }

  Widget _letterCard(AskTurnEntity turn) {
    if (turn.envelopeOpenedAt != null) {
      return AskOpenedLetterCard(turn: turn, onTap: onOpenTurn);
    }

    return AskSealedLetterCard(
      turn: turn,
      onTap: turn.status == AskTurnStatus.answered
          ? () => onOpenTurn(turn.id)
          : null,
    );
  }

  String _groupLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateUtils.dateOnly(DateTime.now());
    if (DateUtils.isSameDay(group.date, now)) return l10n.askLetterListToday;
    if (DateUtils.isSameDay(
      group.date,
      now.subtract(const Duration(days: 1)),
    )) {
      return l10n.askLetterListYesterday;
    }
    return DateFormat.yMMMMd(
      Localizations.localeOf(context).toString(),
    ).format(group.date);
  }
}
