import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/widgets/lifemap_table_sheet/models/lifemap_house_row_data.dart';

/// Maps a typed chart result to the rows consumed by the Life Map sheet.
extension PartnerChartResultLifeMapX on PartnerChartResult {
  List<LifeMapHouseRowData> lifeMapHouseRows(AppLocalizations l10n) {
    final mode = this.mode;
    final rows = switch (this) {
      VedicPartnerChartResult(:final houses) =>
        houses
                ?.map(
                  (house) => LifeMapHouseRowData(
                    number: house.house,
                    title:
                        house.sanskrit ??
                        house.sign.displayNameOrNull(l10n, mode: mode),
                    meaning: house.meaning,
                  ),
                )
                .toList() ??
            <LifeMapHouseRowData>[],
      WesternPartnerChartResult(:final houses) =>
        houses
                ?.map(
                  (house) => LifeMapHouseRowData(
                    number: house.house,
                    title: house.sign.displayNameOrNull(l10n, mode: mode),
                    meaning: house.meaning,
                  ),
                )
                .toList() ??
            <LifeMapHouseRowData>[],
    };

    rows.sort((left, right) => (left.number ?? 0).compareTo(right.number ?? 0));
    return rows;
  }
}
