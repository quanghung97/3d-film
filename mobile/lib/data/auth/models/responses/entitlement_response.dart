import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/entitlement_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

part 'entitlement_response.freezed.dart';
part 'entitlement_response.g.dart';

/// `entitlement` payload returned with the backend auth response.
@Freezed(fromJson: true, toJson: false)
abstract class EntitlementResponse with _$EntitlementResponse {
  const factory EntitlementResponse({
    /// Server entitlement: `free` or `pro`; additive unknown values map to
    /// non-entitling `free` and can never grant Pro.
    @JsonKey(unknownEnumValue: PaymentPlan.free) required PaymentPlan plan,

    /// User's preferred interpretation style; unknown values fail fast.
    @JsonKey(name: 'preferred_interpretation_style')
    required ReadingVoiceEnum preferredInterpretationStyle,

    /// User's preferred interpretation length; unknown values fail fast.
    @JsonKey(name: 'preferred_interpretation_length')
    required ReadingDepthEnum preferredInterpretationLength,

    /// Whether the one-time Aha moment has already been consumed.
    @JsonKey(name: 'aha_consumed') required bool ahaConsumed,
  }) = _EntitlementResponse;

  factory EntitlementResponse.fromJson(Map<String, dynamic> json) =>
      _$EntitlementResponseFromJson(json);
}

extension EntitlementResponseMapping on EntitlementResponse {
  /// Converts the transport snapshot into the domain entitlement value.
  EntitlementEntity toEntity() => EntitlementEntity(
    plan: plan,
    preferredInterpretationStyle: preferredInterpretationStyle,
    preferredInterpretationLength: preferredInterpretationLength,
    ahaConsumed: ahaConsumed,
  );
}
