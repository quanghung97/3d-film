import 'package:lifelight/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:lifelight/l10n/app_localizations.dart';

extension UpcomingTransitTimingDisplayX on UpcomingTransitTiming {
  String? displayName(AppLocalizations l10n) => switch (this) {
    UpcomingTransitTiming.justHappened => l10n.homeTransitOrbitTimingPast,
    UpcomingTransitTiming.ongoing => l10n.homeTransitOrbitTimingOngoing,
    UpcomingTransitTiming.future => l10n.homeTransitOrbitTimingFuture,
    UpcomingTransitTiming.unknown => null,
  };
}
