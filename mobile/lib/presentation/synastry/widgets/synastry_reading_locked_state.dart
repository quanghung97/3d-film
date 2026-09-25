import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

/// F-07's `locked` content-access state: the account's access has expired
/// since this turn was answered, so none of what it once showed renders —
/// no narrative, no score, no tabs — only this message and an upgrade path.
///
/// Distinct from [SynastryLockedRemainder]: that widget pairs with a real
/// (backend-truncated) teaser it renders above; `locked` has no reading
/// content at all to pair with.
class SynastryReadingLockedState extends StatelessWidget {
  const SynastryReadingLockedState({required this.onUpgrade, super.key});

  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = context.textTheme;

    return KeyedSubtree(
      key: SynastryKey.readingLockedState,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.synastryReadingLockedTitle,
              key: SynastryKey.readingLockedTitle,
              textAlign: TextAlign.center,
              style: typography.body.text3Intrinsic.semibold.copyWith(
                color: colors.text.base.white,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              l10n.synastryReadingLockedDescription,
              key: SynastryKey.readingLockedDescription,
              textAlign: TextAlign.center,
              style: typography.body.text5Intrinsic128.copyWith(
                color: colors.text.base.whiteSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.xl),
            AppButton(
              label: l10n.synastryLockedUnlockButton,
              onPressed: onUpgrade,
              buttonKey: SynastryKey.readingLockedUnlockButton,
            ),
          ],
        ),
      ),
    );
  }
}
