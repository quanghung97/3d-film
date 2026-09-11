import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_checkbox.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

/// Checkbox and copy for accepting the consent acknowledgement.
class OnboardingConsentAcknowledgementSection extends StatelessWidget {
  const OnboardingConsentAcknowledgementSection({
    required this.accepted,
    required this.onAcceptedChanged,
    super.key,
  });

  final bool accepted;
  final ValueChanged<bool> onAcceptedChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return Semantics(
      container: true,
      checked: accepted,
      label: l10n.onboardingConsentAcknowledgement,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: OnboardingKey.consentCheckbox,
          onTap: () => onAcceptedChanged(!accepted),
          borderRadius: BorderRadius.circular(4.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 2.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCheckbox(value: accepted, onChanged: onAcceptedChanged),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    l10n.onboardingConsentAcknowledgement,
                    key: OnboardingKey.consentAcknowledgement,
                    style: typography.body.text4.copyWith(
                      color: colors.text.secondary,
                      height: 1.h,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
