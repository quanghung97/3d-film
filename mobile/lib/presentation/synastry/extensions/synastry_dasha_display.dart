import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Periods represented by one Mansions Path marker on the year/tag chart.
final class SynastryDashaPointGroup {
  const SynastryDashaPointGroup({
    required this.year,
    required this.tag,
    required this.points,
  });

  final int year;
  final SynastryDashaTag tag;
  final List<SynastryDashaPoint> points;
}

/// Presentation mapping for a dasha tag's localized copy and artwork.
extension SynastryDashaTagDisplayX on SynastryDashaTag {
  AssetGenImage get eventAsset => switch (this) {
    SynastryDashaTag.supportive =>
      Assets.images.synastry.imageSynastryDashaSupportive,
    SynastryDashaTag.neutral =>
      Assets.images.synastry.imageSynastryDashaNeutral,
    SynastryDashaTag.caution =>
      Assets.images.synastry.imageSynastryDashaCaution,
  };

  String label(AppLocalizations l10n) => switch (this) {
    SynastryDashaTag.supportive => l10n.synastryDashaTagSupportive,
    SynastryDashaTag.neutral => l10n.synastryDashaTagNeutral,
    SynastryDashaTag.caution => l10n.synastryDashaTagCaution,
  };
}

/// Presentation grouping for the year/tag markers shown by Mansions Path.
extension SynastryDashaTimelineDisplayX on SynastryDashaTimeline {
  List<SynastryDashaPointGroup> get markerGroups {
    final grouped = <(int, SynastryDashaTag), List<SynastryDashaPoint>>{};
    for (final point in points) {
      final key = (point.year, point.tag);
      grouped.putIfAbsent(key, () => []).add(point);
    }

    return [
      for (final entry in grouped.entries)
        SynastryDashaPointGroup(
          year: entry.key.$1,
          tag: entry.key.$2,
          points: List.unmodifiable(entry.value),
        ),
    ];
  }
}

/// Presentation formatting for one dasha period in the Mansions Path sheet.
extension SynastryDashaPointDisplayX on SynastryDashaPoint {
  int get year => DateTime.tryParse(representativeDate)?.year ?? 0;

  String get periodRange {
    final start = DateTime.tryParse(startDate);
    final end = DateTime.tryParse(endDate);
    if (start == null || end == null) {
      return '$startDate → $endDate';
    }
    return '${start.toDDMMYYYYHyphen} → ${end.toDDMMYYYYHyphen}';
  }
}
