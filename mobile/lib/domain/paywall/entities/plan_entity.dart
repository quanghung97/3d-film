import 'package:freezed_annotation/freezed_annotation.dart';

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
