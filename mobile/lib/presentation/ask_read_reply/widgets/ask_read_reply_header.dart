import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_read_reply/widgets/ask_reply_arrival_label_mapper.dart';

/// Displays the reader title, arrival timestamp, and return affordance.
class AskReadReplyHeader extends StatelessWidget {
  const AskReadReplyHeader({required this.replyTurn, super.key});

  final AskTurnEntity? replyTurn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppBarWrapper(
      title: l10n.askReadReplyTitle,
      titleStyle: context.textTheme.title.medium,
      description: replyTurn == null
          ? null
          : AskReplyArrivalLabelMapper.fromTimestamp(
              replyTurn!.answeredAt ?? replyTurn!.createdAt,
              l10n,
            ),
      onBack: () => Navigator.of(context).pop(replyTurn == null ? null : true),
    );
  }
}
