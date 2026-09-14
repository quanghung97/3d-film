import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

part 'entitlement_entity.freezed.dart';

/// The entitlement and interpretation preferences returned with a session.
@freezed
abstract class EntitlementEntity with _$EntitlementEntity {
  const factory EntitlementEntity({
    /// Server-resolved Free or Pro entitlement from the auth/session API.
    required PaymentPlan plan,

    /// User's preferred interpretation style.
    required OnboardingReadingVoice preferredInterpretationStyle,

    /// User's preferred interpretation length.
    required OnboardingReadingLengthEnum preferredInterpretationLength,

    /// Whether the one-time Aha moment has already been consumed.
    required bool ahaConsumed,
  }) = _EntitlementEntity;
}
