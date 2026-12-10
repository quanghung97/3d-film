import 'package:astara/common/widgets/dialog_bottom_sheet/account_confirmation_dialog.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/privacy/keys/ads_consent_key.dart';
import 'package:flutter/material.dart';

class AdsConsentDialog extends StatelessWidget {
  const AdsConsentDialog({super.key});

  static Future<bool?> show(BuildContext context) =>
      AccountConfirmationDialog.show<bool>(
        context,
        (_) => const AdsConsentDialog(),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AccountConfirmationDialog(
      surfaceKey: AdsConsentKey.dialog,
      closeKey: AdsConsentKey.close,
      title: l10n.adsMeasurementTitle,
      children: [
        Text(
          l10n.adsMeasurementDescription,
          style: context.textTheme.body.text4Intrinsic.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        AccountDialogAction(
          actionKey: AdsConsentKey.allow,
          label: l10n.adsMeasurementAllow,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        SizedBox(height: AppSpacing.sm),
        AccountDialogAction(
          actionKey: AdsConsentKey.decline,
          label: l10n.adsMeasurementDecline,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
