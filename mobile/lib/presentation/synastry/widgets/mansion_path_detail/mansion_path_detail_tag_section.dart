import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/widgets/mansion_path_detail/mansion_path_detail_category_title.dart';
import 'package:lifelight/presentation/synastry/widgets/mansion_path_detail/mansion_path_detail_event_timeline.dart';

class MansionPathDetailTagSection extends StatelessWidget {
  const MansionPathDetailTagSection({
    required this.tag,
    required this.points,
    required this.l10n,
    super.key,
  });

  final SynastryDashaTag tag;
  final List<SynastryDashaPoint> points;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final tagPoints = points
        .where((point) => point.tag == tag)
        .toList(growable: false);
    if (tagPoints.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        MansionPathDetailCategoryTitle(
          tag: tag,
          count: tagPoints.length,
          l10n: l10n,
        ),
        SizedBox(height: AppSpacing.md),
        MansionPathDetailEventTimeline(tag: tag, points: tagPoints),
        16.verticalSpace,
      ],
    );
  }
}
