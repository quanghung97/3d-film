import 'package:freezed_annotation/freezed_annotation.dart';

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
