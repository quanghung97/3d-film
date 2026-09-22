import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

part 'interpretation.freezed.dart';

/// A generated or cached life-map interpretation returned by the backend.
@freezed
abstract class Interpretation with _$Interpretation {
  const factory Interpretation({
    /// Topic returned under `domain`, including `summary` or one MVP domain.
    required InterpretationDomain domain,

    /// Time horizon returned under the backend's `timeScope` key.
    required InterpretationTimeScope timeScope,

    /// Start date of the requested day scope, represented as a date-only value.
    required DateTime scopeDate,

    /// Astrology system used by the engine (`vedic` or `western`).
    required ConversationMode mode,

    /// Reading voice captured when the interpretation was generated.
    required ReadingVoiceEnum interpretationStyle,

    /// Reading depth captured when the interpretation was generated.
    required ReadingDepthEnum interpretationLength,

    /// Decrypted interpretation text returned for rendering.
    required String content,

    /// UTC timestamp at which the backend generated the interpretation.
    required DateTime generatedAt,
  }) = _Interpretation;
}
