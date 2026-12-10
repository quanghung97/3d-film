import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/mapper/conversation_group_mapper.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/widgets/conversation_summary_card.dart';
import 'package:intl/intl.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';

/// Renders one local-date heading and its conversation rows.
class ConversationDateGroupSection extends StatelessWidget {
  const ConversationDateGroupSection({
    required this.group,
    required this.onOpenTurn,
    super.key,
  });

  final ConversationDateGroup group;
  final ValueChanged<String> onOpenTurn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _groupLabel(context),
          key: ConversationListKey.dateGroup(group.date),
          style: context.textTheme.body.text3Normal140.copyWith(
            fontFamily: 'IBM Plex Mono',
            color: context.appColors.text.base.white,
          ),
        ),
        SizedBox(height: 8.h),
        for (final (index, conversation) in group.conversations.indexed) ...[
          if (index > 0) SizedBox(height: 8.h),
          _conversationCard(conversation),
        ],
      ],
    );
  }

  Widget _conversationCard(ConversationSummary conversation) {
    return ConversationSummaryCard(
      conversation: conversation,
      onTap: () => onOpenTurn(conversation.id),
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
    return DateFormat.MMMMd(
      Localizations.localeOf(context).toString(),
    ).format(group.date);
  }
}
