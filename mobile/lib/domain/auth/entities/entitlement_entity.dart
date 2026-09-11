import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

part 'entitlement_entity.freezed.dart';

/// The entitlement and interpretation preferences returned with a session.
@freezed
abstract class EntitlementEntity with _$EntitlementEntity {
  const factory EntitlementEntity({
    /// Current entitlement tier, for example `free` or `pro`.
    required String plan,

    /// User's preferred interpretation style.
    required OnboardingReadingVoice preferredInterpretationStyle,

    /// User's preferred interpretation length.
    required OnboardingReadingLengthEnum preferredInterpretationLength,

    /// Whether the one-time Aha moment has already been consumed.
    required bool ahaConsumed,
  }) = _EntitlementEntity;
}
