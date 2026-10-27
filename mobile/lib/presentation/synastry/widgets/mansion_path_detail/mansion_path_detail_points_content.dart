import 'package:flutter/material.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/synastry/widgets/mansion_path_detail/mansion_path_detail_category_title.dart';
import 'package:astara/presentation/synastry/widgets/mansion_path_detail/mansion_path_detail_event_timeline.dart';

class MansionPathDetailPointsContent extends StatelessWidget {
  const MansionPathDetailPointsContent({required this.points, super.key});

  final List<SynastryDashaPoint> points;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final firstPoint = points.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MansionPathDetailCategoryTitle(
          tag: firstPoint.tag,
          count: points.length,
          l10n: l10n,
        ),
        SizedBox(height: AppSpacing.md),
        MansionPathDetailEventTimeline(tag: firstPoint.tag, points: points),
      ],
    );
  }
}
