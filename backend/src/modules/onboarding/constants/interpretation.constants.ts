/**
 * REQ-ONBD-004/005 — the fixed, catalog-style value sets for interpretation
 * style/length. Shared by `CompleteOnboardingDto` and `UpdatePreferencesDto`
 * (both DTOs accept the same two fields) and by `OnboardingService`'s
 * Free-tier length cap.
 */
export const INTERPRETATION_STYLE_VALUES = [
  'digital_soulmate',
  'beginner_friendly',
  'poetic_storyteller',
  'classic_jyotishi',
  'practical_coach',
  'warm_friend',
] as const;

export const INTERPRETATION_LENGTH_VALUES = [
  'brief',
  'balanced',
  'deep',
] as const;

export type InterpretationStyle = (typeof INTERPRETATION_STYLE_VALUES)[number];
export type InterpretationLength =
  (typeof INTERPRETATION_LENGTH_VALUES)[number];
