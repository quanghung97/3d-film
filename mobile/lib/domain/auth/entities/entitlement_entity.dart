import 'package:freezed_annotation/freezed_annotation.dart';

part 'entitlement_entity.freezed.dart';

/// The entitlement and interpretation preferences returned with a session.
@freezed
abstract class EntitlementEntity with _$EntitlementEntity {
  const factory EntitlementEntity({
    /// Current entitlement tier, for example `free` or `pro`.
    required String plan,

    /// User's preferred interpretation style.
    required String preferredInterpretationStyle,

    /// User's preferred interpretation length.
    required String preferredInterpretationLength,

    /// Whether the one-time Aha moment has already been consumed.
    required bool ahaConsumed,
  }) = _EntitlementEntity;
}
