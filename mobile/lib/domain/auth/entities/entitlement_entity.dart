import 'package:freezed_annotation/freezed_annotation.dart';

part 'entitlement_entity.freezed.dart';

/// The entitlement and interpretation preferences returned with a session.
@freezed
abstract class EntitlementEntity with _$EntitlementEntity {
  const factory EntitlementEntity({
    required String plan,
    required String preferredInterpretationStyle,
    required String preferredInterpretationLength,
    required bool ahaConsumed,
  }) = _EntitlementEntity;
}
