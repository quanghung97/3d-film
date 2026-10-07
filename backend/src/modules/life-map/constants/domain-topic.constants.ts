import { InterpretationDomain } from '../enums';

/**
 * Maps each MVP interpretation `domain` to the core-vedic `DeepDiveRequest.topic`
 * string the engine understands. The engine has no date/scope parameter, so the
 * `domain`'s topic is the only semantic selector fed to `deepDive`.
 *
 * NOTE: `spiritual → 'exploration'` is a placeholder pending core-vedic
 * confirmation of the exact topic string — see F05 resolved references.
 */
export const DOMAIN_TOPIC_MAP: Record<InterpretationDomain, string> = {
  [InterpretationDomain.HEALTH]: 'health',
  [InterpretationDomain.CAREER]: 'career',
  [InterpretationDomain.FINANCE]: 'finance',
  [InterpretationDomain.LOVE]: 'relationship',
  [InterpretationDomain.SPIRITUAL]: 'exploration',
  [InterpretationDomain.SUMMARY]: 'summary',
};

/** Engine persona for all life-map deep-dives. */
export const LIFE_MAP_PERSONA_ID = 'digital-soulmate';

/** All-time readings expire after exactly 365 elapsed days, not a calendar year. */
export const ALL_TIME_CACHE_TTL_MS = 365 * 24 * 60 * 60 * 1000;
