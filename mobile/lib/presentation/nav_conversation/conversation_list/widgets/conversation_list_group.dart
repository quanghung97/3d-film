import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/mapper/conversation_group_mapper.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/widgets/conversation_summary_card.dart';
import 'package:intl/intl.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';

/// Renders one local-date heading and its opened or sealed letter cards.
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
          style: context.textTheme.body.text5.semibold
              .copyWith(color: context.appColors.text.base.white)
              .fontNormal,
        ),
        SizedBox(height: 8.h),
        for (final conversation in group.conversations) ...[
          _conversationCard(conversation),
          SizedBox(height: 16.h),
        ],
      ],
    );
  }

  Widget _conversationCard(ConversationSummary conversation) {
    if (conversation.hasUnreadReply) {
      return Assets.images.askLetterSealedEnvelope.image();
    }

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
    return DateFormat.yMMMMd(
      Localizations.localeOf(context).toString(),
    ).format(group.date);
  }
}
