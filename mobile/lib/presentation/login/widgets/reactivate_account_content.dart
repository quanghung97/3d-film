import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/login/keys/login_keys.dart';

class ReactivateAccountContent extends StatelessWidget {
  const ReactivateAccountContent({required this.onChoice, super.key});

  final ValueChanged<bool> onChoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = context.appColors.text.base.white;
    return LayoutBuilder(
      builder: (context, constraints) {
        final artworkScale = constraints.maxWidth / 712;
        return Column(
          key: LoginKey.reactivationDialog,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Keep the title inside the artwork header, above its divider.
            SizedBox(
              height: 252 * artworkScale,
              child: Padding(
                padding: EdgeInsets.fromLTRB(32, 104 * artworkScale, 32, 12),
                child: Center(
                  child: SizedBox(
                    key: LoginKey.reactivationTitleViewport,
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: constraints.maxWidth - 64,
                        child: Text(
                          l10n.reactivateAccountTitle,
                          key: LoginKey.reactivationTitle,
                          textAlign: TextAlign.center,
                          style: context.textTheme.body.text2.semibold.copyWith(
                            color: color,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 60),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.reactivateAccountDescription,
                        key: LoginKey.reactivationDescription,
                        textAlign: TextAlign.center,
                        style: context.textTheme.body.text4Intrinsic.copyWith(
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        buttonKey: LoginKey.reactivateAccount,
                        label: l10n.reactivateAccountConfirm,
                        wrapLabel: true,
                        onPressed: () => onChoice(true),
                      ),
                      const SizedBox(height: 4),
                      AppButton(
                        buttonKey: LoginKey.keepDeletion,
                        label: l10n.reactivateAccountCancel,
                        wrapLabel: true,
                        variant: AppButtonVariant.link,
                        onPressed: () => onChoice(false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
