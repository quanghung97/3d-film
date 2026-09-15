import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_read_reply/keys/ask_read_reply_key.dart';
import 'package:lifelight/presentation/ask_read_reply/widgets/ask_inquiry_card.dart';
import 'package:lifelight/presentation/ask_read_reply/widgets/ask_reply_actions.dart';
import 'package:lifelight/presentation/ask_read_reply/widgets/ask_reply_parchment.dart';
import 'package:share_plus/share_plus.dart';

/// Displays the opened inquiry, its full reply, and available user actions.
class AskReadReplyLetterSection extends StatelessWidget {
  const AskReadReplyLetterSection({
    required this.turn,
    this.sharePlus,
    super.key,
  });

  final AskTurnEntity turn;
  final SharePlus? sharePlus;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      key: AskReadReplyKey.scrollable,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        key: AskReadReplyKey.contentColumn,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          //* Inquiry Section: shows the original question without changing its content.
          AskInquiryCard(turn: turn),
          24.verticalSpace,
          //* Reply Parchment Section: keeps the Figma height while long text scrolls inside.
          AskReplyParchment(turn: turn),
          //* Letter Actions Section: keeps Report as TODO and shares Question newline Answer.
          AskReplyActions(
            onReport: _reportReply,
            onShare: () => _shareReply(context),
          ),
        ],
      ),
    );
  }

  void _reportReply() {
    // TODO: connect the Report action to the backend report contract.
  }

  Future<void> _shareReply(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final content = '${turn.question}\n${turn.answer?.trim() ?? ''}';

    try {
      await (sharePlus ?? SharePlus.instance).share(ShareParams(text: content));
    } on Object {
      if (!context.mounted) return;
      AppToast.show(message: l10n.apiErrorGeneric, type: AppToastType.error);
    }
  }
}
