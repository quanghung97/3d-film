import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/entitlement_entity.dart';

part 'entitlement_response.freezed.dart';
part 'entitlement_response.g.dart';

/// `entitlement` payload returned with the backend auth response.
@Freezed(fromJson: true, toJson: false)
abstract class EntitlementResponse with _$EntitlementResponse {
  const factory EntitlementResponse({
    required String plan,
    @JsonKey(name: 'preferred_interpretation_style')
    required String preferredInterpretationStyle,
    @JsonKey(name: 'preferred_interpretation_length')
    required String preferredInterpretationLength,
    @JsonKey(name: 'aha_consumed') required bool ahaConsumed,
  }) = _EntitlementResponse;

  factory EntitlementResponse.fromJson(Map<String, dynamic> json) =>
      _$EntitlementResponseFromJson(json);
}

extension EntitlementResponseMapping on EntitlementResponse {
  EntitlementEntity toEntity() => EntitlementEntity(
    plan: plan,
    preferredInterpretationStyle: preferredInterpretationStyle,
    preferredInterpretationLength: preferredInterpretationLength,
    ahaConsumed: ahaConsumed,
  );
}
