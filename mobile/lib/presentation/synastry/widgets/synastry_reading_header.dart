import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// F-07 header (Figma `454:8502` + `435:8310`): the Ashta Koota score badge
/// over the pair identity row.
///
/// The "own chart" column has no name source plumbed into this screen yet —
/// `SynastryChartPair` documents the same gap for F-01 ("no synastry-side
/// own-chart data source yet ... always renders empty") — so it mirrors that
/// choice rather than fabricating a name. Its birth date is real: `result`
/// carries `partnerA`'s resolved birth info from the compatibility engine.
class SynastryReadingHeader extends StatelessWidget {
  const SynastryReadingHeader({
    required this.result,
    this.partnerName,
    super.key,
  });

  final SynastryCompatibilityResult result;
  final String? partnerName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.textTheme;
    final colors = context.appColors;
    final ashtaKoota = result.ashtaKoota;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80.r,
          height: 79.r,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Assets.images.synastry.imageSynastryScoreBadge.image(
                width: 80.r,
                height: 79.r,
              ),
              Text(
                '${ashtaKoota.total}/${ashtaKoota.maxTotal}',
                key: SynastryKey.readingScore,
                style: typography.body.text3Intrinsic.copyWith(
                  color: colors.text.base.white,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _PairColumn(
                nameKey: SynastryKey.readingOwnName,
                birthDateKey: SynastryKey.readingOwnBirthDate,
                name: '',
                birthDate: DateTime.tryParse(result.partnerA.birthInfo.date),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Assets.images.synastry.imageSynastryPairConnector.image(
                width: 27.r,
                height: 26.r,
              ),
            ),
            Expanded(
              child: _PairColumn(
                nameKey: SynastryKey.readingPartnerName,
                birthDateKey: SynastryKey.readingPartnerBirthDate,
                name: partnerName ?? l10n.synastryPartnerChartLabel,
                birthDate: DateTime.tryParse(result.partnerB.birthInfo.date),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PairColumn extends StatelessWidget {
  const _PairColumn({
    required this.nameKey,
    required this.birthDateKey,
    required this.name,
    required this.birthDate,
  });

  final Key nameKey;
  final Key birthDateKey;
  final String name;
  final DateTime? birthDate;

  @override
  Widget build(BuildContext context) {
    final typography = context.textTheme;
    final colors = context.appColors;
    final locale = Localizations.localeOf(context);

    return Column(
      children: [
        Text(
          name,
          key: nameKey,
          textAlign: TextAlign.center,
          style: typography.body.text3Intrinsic.copyWith(
            color: colors.text.base.white,
          ),
        ),
        if (birthDate case final date?) ...[
          SizedBox(height: AppSpacing.xs),
          Text(
            date.toLongDate(locale),
            key: birthDateKey,
            textAlign: TextAlign.center,
            style: typography.body.text5Intrinsic128.copyWith(
              color: colors.text.base.whiteSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
