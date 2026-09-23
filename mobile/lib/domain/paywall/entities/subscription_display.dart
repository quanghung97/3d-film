import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Copy the Current Subscription screen derives from a verified Store
/// snapshot. Each accessor takes the caller's [AppLocalizations] so the
/// consuming widget's own context registers the locale dependency.
extension SubscriptionPlanNameX on StoreProductId {
  /// Plan name shown on the subscription card.
  String planName(AppLocalizations l10n) => switch (this) {
    StoreProductId.monthly => l10n.currentSubscriptionPlanMonthly,
    StoreProductId.annual => l10n.currentSubscriptionPlanYearly,
  };
}

extension SubscriptionBillingPeriodX on StoreBillingPeriod {
  /// Suffix rendered beside the price (`/ month`, `/ year`).
  String periodSuffix(AppLocalizations l10n) => switch (this) {
    StoreBillingPeriod.monthly => l10n.currentSubscriptionPerMonth,
    StoreBillingPeriod.yearly => l10n.currentSubscriptionPerYear,
  };
}

extension SubscriptionStatusX on StoreSubscriptionStatus {
  /// Badge copy for the lifecycle states a Pro user can actually be in.
  ///
  /// `revoked` and `superseded` never reach this screen alongside a Pro
  /// entitlement, so they fall back to the expired wording rather than
  /// inventing a state the design has no badge for.
  String badgeLabel(AppLocalizations l10n) => switch (this) {
    StoreSubscriptionStatus.active => l10n.currentSubscriptionStatusActive,
    StoreSubscriptionStatus.gracePeriod =>
      l10n.currentSubscriptionStatusGracePeriod,
    StoreSubscriptionStatus.billingRetry =>
      l10n.currentSubscriptionStatusBillingRetry,
    StoreSubscriptionStatus.expired ||
    StoreSubscriptionStatus.revoked ||
    StoreSubscriptionStatus.superseded =>
      l10n.currentSubscriptionStatusExpired,
  };
}

extension SubscriptionProFeaturesX on AstrologyMode {
  /// The Pro benefits listed under `INCLUDED PRO FEATURES`. The two Figma
  /// columns name different benefits, so this is the one place where the
  /// mode changes copy rather than artwork.
  List<String> proFeatures(AppLocalizations l10n) => switch (this) {
    AstrologyMode.western => [
      l10n.proAskPriestDaily,
      l10n.proExplorePersonalProfiles,
      l10n.proDiscoverSynastry,
      l10n.proFreeBirthChartRectification,
    ],
    AstrologyMode.vedic => [
      l10n.vedicProUnlimitedAudioReadings,
      l10n.vedicProDeepBirthChartInsights,
      l10n.vedicProPriorityAstrologerSupport,
      l10n.vedicProAdFreeEnvironment,
      l10n.vedicProEncryptedJournalBackup,
    ],
  };
}
