// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'first_glimpse_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FirstGlimpseResponse _$FirstGlimpseResponseFromJson(
  Map<String, dynamic> json,
) => _FirstGlimpseResponse(
  signatures: (json['signatures'] as List<dynamic>)
      .map(
        (e) => OnboardingSignatureResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);
