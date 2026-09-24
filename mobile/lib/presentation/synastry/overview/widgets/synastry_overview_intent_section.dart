import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_chip.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

/// Relationship intent choices and the reading submission action.
class SynastryOverviewIntentSection extends StatelessWidget {
  const SynastryOverviewIntentSection({
    required this.selectedIntent,
    required this.canSubmit,
    required this.onIntentSelected,
    required this.onSubmit,
    super.key,
  });

  final SynastryRelationshipIntent? selectedIntent;
  final bool canSubmit;
  final ValueChanged<SynastryRelationshipIntent> onIntentSelected;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.synastryIntentLabel,
          style: typography.body.compact.copyWith(
            color: colors.text.base.white,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final intent in SynastryRelationshipIntent.values)
              KeyedSubtree(
                key: SynastryKey.intent(intent.name),
                child: AppChip(
                  label: switch (intent) {
                    SynastryRelationshipIntent.love => l10n.synastryIntentLove,
                    SynastryRelationshipIntent.friendship =>
                      l10n.synastryIntentFriendship,
                    SynastryRelationshipIntent.partnership =>
                      l10n.synastryIntentPartnership,
                  },
                  selected: selectedIntent == intent,
                  // These chips sit on the tab's dark ground, not on a light
                  // sheet like the chip's default assumes.
                  unselectedLabelColor: colors.text.base.white,
                  onTap: () => onIntentSelected(intent),
                ),
              ),
          ],
        ),
        SizedBox(height: AppSpacing.xl),
        AppButton(
          label: l10n.synastrySubmit,
          buttonKey: SynastryKey.submit,
          size: AppButtonSize.l,
          enabled: canSubmit,
          onPressed: canSubmit ? onSubmit : null,
        ),
        SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
