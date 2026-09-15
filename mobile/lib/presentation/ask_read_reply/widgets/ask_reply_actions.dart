import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_read_reply/keys/ask_read_reply_key.dart';

/// Displays the report TODO action and the native share action.
class AskReplyActions extends StatelessWidget {
  const AskReplyActions({
    required this.onReport,
    required this.onShare,
    super.key,
  });

  final VoidCallback onReport;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppButton(
          label: l10n.askReadReplyReport,
          onPressed: onReport,
          variant: AppButtonVariant.link,
          size: AppButtonSize.s,
          buttonKey: AskReadReplyKey.reportButton,
          leading: Icon(
            Icons.info_outline,
            size: 16.r,
            color: context.appColors.text.accent,
          ),
        ),
        AppButton(
          label: l10n.askReadReplyShare,
          onPressed: onShare,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.s,
          buttonKey: AskReadReplyKey.shareButton,
          leading: Icon(
            Icons.ios_share_outlined,
            size: 16.r,
            color: context.appColors.text.onOverlay,
          ),
        ),
      ],
    );
  }
}
