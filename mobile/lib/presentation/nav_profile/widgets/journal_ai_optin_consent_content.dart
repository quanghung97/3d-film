import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';

/// N-LEGAL-02 consent dialog (REQ-JOUR-003, `srs/10-notifications.md`).
///
/// Shown only when ENABLING the opt-in: consent has to be given explicitly,
/// while withdrawing it never needs confirming.
///
/// DESIGN-PENDING: Flow G has no Figma frame for this dialog (audit D-9 —
/// "Thiếu design. Hỏi designer hoặc defer"), so it reuses the ornamental
/// dialog the journal success modal uses. The copy is the SRS text verbatim;
/// when a frame lands, expect spacing/artwork to change, not the flow.
class JournalAiOptinConsentContent extends StatelessWidget {
  const JournalAiOptinConsentContent({
    required this.onAccept,
    required this.onDecline,
    super.key,
  });

  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = context.appColors.text.base.white;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          80.verticalSpace,
          Text(
            l10n.journalAiOptinConsentTitle,
            textAlign: TextAlign.center,
            style: context.textTheme.body.text1.semibold.copyWith(
              color: textColor,
            ),
          ),
          12.verticalSpace,
          Text(
            l10n.journalAiOptinConsentDescription,
            textAlign: TextAlign.center,
            style: context.textTheme.body.text4.copyWith(color: textColor),
          ),
          24.verticalSpace,
          AppButton(
            buttonKey: NavProfileKey.aiOptinConsentAccept,
            label: l10n.journalAiOptinConsentAccept,
            onPressed: onAccept,
          ),
          8.verticalSpace,
          AppButton(
            buttonKey: NavProfileKey.aiOptinConsentDecline,
            label: l10n.journalAiOptinConsentDecline,
            variant: AppButtonVariant.link,
            onPressed: onDecline,
          ),
        ],
      ),
    );
  }
}
