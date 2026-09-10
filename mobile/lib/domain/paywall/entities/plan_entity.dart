import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/core/i18n/l10n.dart';

part 'plan_entity.freezed.dart';

/// Pure-domain paywall plan. Populated from mock data today (see
/// `MockIapService`) — TODO(replace-store-ids): swap for a real store/backend
/// catalog once available.
@freezed
abstract class PlanEntity with _$PlanEntity {
  const factory PlanEntity({
    required String id,
    required String title,
    required String priceDisplay,
    String? trialDescription,
  }) = _PlanEntity;
}

enum PlanType {
  monthly('com.geniport.lifelight.monthly'),
  annual('com.geniport.lifelight.annual');

  final String storeId;
  const PlanType(this.storeId);

  static PlanType? fromStoreId(String storeId) {
    return PlanType.values.where((type) => type.storeId == storeId).firstOrNull;
  }
}

extension PlanTypeX on PlanType {
  List<String> get features => switch (this) {
    PlanType.monthly => [
      l10n.proAskPriestDaily,
      l10n.proExplorePersonalProfiles,
      l10n.proDiscoverSynastry,
      l10n.proFreeBirthChartRectification,
    ],
    PlanType.annual => [
      l10n.lifetimeAskPriestDaily,
      l10n.lifetimeExploreProfiles,
      l10n.lifetimePayOnceForever,
      l10n.lifetimeDiscoverSynastry,
      l10n.lifetimeFreeBirthChartRectification,
    ],
  };

  String get billingCycle => switch (this) {
    PlanType.monthly => l10n.billedMonthly,
    PlanType.annual => l10n.billedAnnual,
  };
}
