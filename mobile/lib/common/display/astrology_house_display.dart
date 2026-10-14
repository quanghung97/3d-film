import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/l10n/app_localizations.dart';

extension AstrologyHouseDisplayX on AstrologyHouse {
  String displayName(AppLocalizations l10n) => this == AstrologyHouse.unknown
      ? l10n.lifeMapChartValueUnavailable
      : l10n.houseDetailKeywords(number.toString());
}
