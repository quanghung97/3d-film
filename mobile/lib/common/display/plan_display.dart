import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Marketing copy for a Store plan.
///
/// Takes the caller's [AppLocalizations] so the consuming widget's own context
/// registers the locale dependency. It previously read the global
/// root-context `l10n`, which made `domain/` depend on the router.
extension PlanDisplay on StoreProductId {
  /// The Pro feature bullets, in the order the paywall lists them.
  List<String> features(AppLocalizations l10n) => [
    l10n.proAskPriestDaily,
    l10n.proExplorePersonalProfiles,
    l10n.proDiscoverSynastry,
    l10n.proFreeBirthChartRectification,
  ];

  /// How often this plan bills.
  String billingCycle(AppLocalizations l10n) => switch (this) {
    StoreProductId.monthly => l10n.billedMonthly,
    StoreProductId.annual => l10n.billedAnnual,
  };
}
