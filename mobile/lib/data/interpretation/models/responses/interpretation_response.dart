import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

part 'interpretation_response.freezed.dart';
part 'interpretation_response.g.dart';

/// Response model for the successful `GET /interpretations` payload.
@freezed
abstract class InterpretationResponse with _$InterpretationResponse {
  const factory InterpretationResponse({
    /// Returned topic under `domain`, such as `summary` or `career`.
    required InterpretationDomain domain,

    /// Returned horizon under `timeScope`: day/week/month/year for legacy
    /// readings, or all_time for date-independent Chart readings.
    required InterpretationTimeScope timeScope,

    /// Date-only metadata under `scopeDate` as `yyyy-MM-dd`: the scoped cache
    /// key for legacy readings, generation UTC day for all_time history.
    /// It is not an applicability date or filter for an all_time reading.
    required String scopeDate,

    /// Astrology system used to generate the content (`vedic` or `western`).
    required AstrologyMode mode,

    /// User reading voice captured at generation time.
    required ReadingVoiceEnum interpretationStyle,

    /// User reading depth captured at generation time.
    required ReadingDepthEnum interpretationLength,

    /// Decrypted interpretation text returned by the backend.
    required String content,

    /// ISO-8601 UTC generation timestamp returned by the backend.
    required DateTime generatedAt,
  }) = _InterpretationResponse;

  factory InterpretationResponse.fromJson(Map<String, dynamic> json) =>
      _$InterpretationResponseFromJson(json);
}

extension InterpretationResponseMapping on InterpretationResponse {
  /// Maps the transport response to the domain entity consumed by the BLoC.
  Interpretation toEntity() => Interpretation(
    domain: domain,
    timeScope: timeScope,
    scopeDate: DateTime.parse(scopeDate),
    mode: mode,
    interpretationStyle: interpretationStyle,
    interpretationLength: interpretationLength,
    content: content,
    generatedAt: generatedAt,
  );
}
