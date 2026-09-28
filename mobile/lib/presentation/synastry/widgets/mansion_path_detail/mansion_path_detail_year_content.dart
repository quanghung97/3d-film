import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/extensions/synastry_dasha_display.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/mansion_path_detail/mansion_path_detail_tag_section.dart';

class MansionPathDetailYearContent extends StatelessWidget {
  const MansionPathDetailYearContent({
    required this.timeline,
    required this.year,
    super.key,
  });

  final SynastryDashaTimeline timeline;
  final int year;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final points = timeline.points
        .where((point) => point.year == year)
        .toList(growable: false);

    return Column(
      key: SynastryKey.readingDashaSheetPoint('year-$year'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final tag in SynastryDashaTag.values)
          MansionPathDetailTagSection(tag: tag, points: points, l10n: l10n),
        if (points.isEmpty)
          Text(
            l10n.synastryDashaEventsCount(0),
            style: context.textTheme.body.text4Intrinsic.copyWith(
              color: context.appColors.text.muted,
            ),
          ),
      ],
    );
  }
}
