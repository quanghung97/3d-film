import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/common/wrapper/auth_user_wrapper.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_avatar.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Figma `Frame 45`: the "Your chart" / "Their chart" pair with a 32x32 "+"
/// connector between them.
///
/// There is no synastry-side own-chart data source yet (no [UserEntity]
/// plumbed into this screen), so the own-chart column always renders empty.
class SynastryChartPair extends StatelessWidget {
  const SynastryChartPair({
    required this.partner,
    required this.canAddPartner,
    required this.onAddPartner,
    super.key,
  });

  /// The selected partner, or null when none is selected yet.
  final SynastryProfile? partner;

  /// Whether the wallet still allows creating a new partner profile.
  final bool canAddPartner;
  final VoidCallback onAddPartner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.md,
      ),
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AuthUserWrapper(
              builder: (context, user) {
                return _ChartColumn(
                  label: l10n.synastryOwnChartLabel,
                  nameKey: SynastryKey.ownChart,
                  name: user.name ?? '',
                  birthDate: user.birthDate,
                  sign: user.birthDate?.tropicalSunSign(),
                );
              },
            ),
            Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.lg),
              child: const _AddConnector(),
            ),
            partner != null
                ? _ChartColumn(
                    label: l10n.synastryPartnerChartLabel,
                    nameKey: SynastryKey.partnerChart,
                    name: partner!.name,
                    birthDate: DateTime.parse(partner!.birthDate),
                    sign: DateTime.parse(partner!.birthDate).tropicalSunSign(),
                  )
                : _EmptyPartnerColumn(
                    label: l10n.synastryPartnerChartLabel,
                    canAdd: canAddPartner,
                    onAdd: onAddPartner,
                  ),
          ],
        ),
      ),
    );
  }
}

class _AddConnector extends StatelessWidget {
  const _AddConnector();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32.r,
      height: 32.r,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGradients.subtleCardBorder,
      ),
      child: Icon(
        Icons.add,
        size: 16.r,
        color: context.appColors.text.darkBlue.primary,
      ),
    );
  }
}

class _ChartColumn extends StatelessWidget {
  const _ChartColumn({
    required this.label,
    required this.nameKey,
    required this.name,
    required this.birthDate,
    required this.sign,
  });

  final String label;
  final Key nameKey;
  final String name;
  final DateTime? birthDate;
  final ZodiacSign? sign;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final colors = context.appColors;

    return SizedBox(
      width: 140.r,
      child: Column(
        children: [
          TextGradient(
            gradient: AppGradients.primaryBorder,
            child: Text(label, style: typography.body.text5Intrinsic128.medium),
          ),
          SizedBox(height: 10.r),
          SynastryAvatar(width: 140.r, height: 136.r, sign: sign),
          SizedBox(height: 10.r),
          Text(
            name,
            key: nameKey,
            textAlign: TextAlign.center,
            style: typography.body.text4Intrinsic.semibold.copyWith(
              color: colors.text.base.white,
            ),
          ),
          if (birthDate != null)
            Text(
              birthDate!.toDDMMYYYY,
              textAlign: TextAlign.center,
              style: typography.body.text5Intrinsic128.copyWith(
                color: colors.text.base.white,
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyPartnerColumn extends StatelessWidget {
  const _EmptyPartnerColumn({
    required this.label,
    required this.canAdd,
    required this.onAdd,
  });

  final String label;
  final bool canAdd;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      width: 140.r,
      child: Column(
        children: [
          TextGradient(
            gradient: AppGradients.primaryBorder,
            child: Text(label, style: typography.body.text5Intrinsic128.medium),
          ),
          SizedBox(height: 10.r),
          const SynastryAvatar(width: 140, height: 136),
          SizedBox(height: 16.r),
          if (canAdd)
            InkWell(
              key: SynastryKey.addProfile,
              onTap: onAdd,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: .end,
                  children: [
                    Assets.images.synastry.iconSynastryQuill.image(
                      width: 16.r,
                      height: 20.r,
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      l10n.synastryAddChartAction,
                      style: typography.body.text5Intrinsic128.copyWith(
                        color: colors.text.base.white,
                        decoration: TextDecoration.underline,
                        decorationColor: colors.text.base.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
