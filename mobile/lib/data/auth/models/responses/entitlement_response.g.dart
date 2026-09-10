// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entitlement_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EntitlementResponse _$EntitlementResponseFromJson(Map<String, dynamic> json) =>
    _EntitlementResponse(
      plan: json['plan'] as String,
      preferredInterpretationStyle:
          json['preferred_interpretation_style'] as String,
      preferredInterpretationLength:
          json['preferred_interpretation_length'] as String,
      ahaConsumed: json['aha_consumed'] as bool,
    );
