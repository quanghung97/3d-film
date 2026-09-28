import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_parchment_sheet.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/extensions/synastry_dasha_display.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/mansion_path_detail/mansion_path_detail_header.dart';
import 'package:lifelight/presentation/synastry/widgets/mansion_path_detail/mansion_path_detail_points_content.dart';
import 'package:lifelight/presentation/synastry/widgets/mansion_path_detail/mansion_path_detail_year_content.dart';

/// F-08a/F-08b parchment detail sheet for the local Synastry dasha timeline.
///
/// A selected [points] group renders the type detail state. A selected [year]
/// renders every period whose representative date falls in that year. Both
/// states are projections of the already loaded [timeline]; they do not make
/// another network request.
class MansionsPathDetailSheet extends StatelessWidget {
  const MansionsPathDetailSheet({
    required this.timeline,
    this.points,
    this.year,
    this.onClose,
    super.key,
  }) : assert(
         (points == null) != (year == null) &&
             (points == null || points.length > 0),
         'Supply either a non-empty period group or a year',
       );

  final SynastryDashaTimeline timeline;
  final List<SynastryDashaPoint>? points;
  final int? year;
  final VoidCallback? onClose;

  /// Presents the sheet using the existing modal bottom-sheet helper.
  static Future<void> show({
    required BuildContext context,
    required SynastryDashaTimeline timeline,
    List<SynastryDashaPoint>? points,
    int? year,
  }) async {
    await AppBottomSheet.show<void>(
      context: context,
      useSafeArea: false,
      builder: (sheetContext) => MansionsPathDetailSheet(
        timeline: timeline,
        points: points,
        year: year,
        onClose: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedPoints = points;
    final selectedYear = year;
    final headerYear = selectedPoints?.first.year ?? selectedYear!;
    final content = selectedPoints != null
        ? MansionPathDetailPointsContent(points: selectedPoints)
        : MansionPathDetailYearContent(timeline: timeline, year: selectedYear!);

    return FractionallySizedBox(
      key: SynastryKey.readingDashaDetailSheet,
      heightFactor: 770 / 844,
      child: AppParchmentSheet(
        fixedHeader: MansionPathDetailHeader(year: headerYear),
        onClose: onClose ?? () => Navigator.of(context).pop(),
        child: content,
      ),
    );
  }
}
