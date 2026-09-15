import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_priest/keys/ask_priest_key.dart';

class AskPriestActions extends StatelessWidget {
  const AskPriestActions({
    required this.onSend,
    required this.onCancel,
    super.key,
  });

  final VoidCallback onSend;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      width: double.infinity,
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: l10n.askPriestSendLetter,
              onPressed: onSend,
              size: AppButtonSize.l,
              buttonKey: AskPriestKey.sendButton,
              leading: Assets.icons.askPriestSend.image(
                key: AskPriestKey.sendIcon,
                width: 16.r,
                height: 16.r,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: l10n.askPriestCancel,
              onPressed: onCancel,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.l,
              buttonKey: AskPriestKey.cancelButton,
            ),
          ),
        ],
      ),
    );
  }
}
