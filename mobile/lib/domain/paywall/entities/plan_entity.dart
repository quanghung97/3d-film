import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

part 'plan_entity.freezed.dart';

/// Pure-domain paywall plan
@freezed
abstract class PlanEntity with _$PlanEntity {
  const factory PlanEntity({
    required String id,
    required String title,
    required String priceDisplay,
    String? trialDescription,
  }) = _PlanEntity;
}

extension StoreProductIdX on StoreProductId {
  List<String> get features => switch (this) {
    StoreProductId.monthly => [
      l10n.proAskPriestDaily,
      l10n.proExplorePersonalProfiles,
      l10n.proDiscoverSynastry,
      l10n.proFreeBirthChartRectification,
    ],
    StoreProductId.annual => [
      l10n.lifetimeAskPriestDaily,
      l10n.lifetimeExploreProfiles,
      l10n.lifetimePayOnceForever,
      l10n.lifetimeDiscoverSynastry,
      l10n.lifetimeFreeBirthChartRectification,
    ],
  };

  String get billingCycle => switch (this) {
    StoreProductId.monthly => l10n.billedMonthly,
    StoreProductId.annual => l10n.billedAnnual,
  };
}
