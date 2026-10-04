import type { ChatResponseLength } from 'public-vedic-sdk';

import { InterpretationLength } from '@/modules/onboarding/enums';

/** Max user-message length accepted by conversation endpoints. */
export const CONVERSATION_QUESTION_MAX = 500;

/** Max length of the passage a first-turn question quotes. Not counted in the question. */
export const CONVERSATION_QUOTE_MAX = 500;

/** Server-derived first-message excerpt shown in the conversation list. */
export const CONVERSATION_TITLE_MAX = 120;

/** Rolling history window exposed by the authenticated conversation list. */
export const CONVERSATIONS_LIST_WINDOW_MS = 30 * 24 * 60 * 60 * 1000;

/** Memory window used by Conversation generation to build the 30-day context. */
export const CONVERSATION_MEMORY_WINDOW_DAYS = 30;

/** Transit reading length given to Conversation generation on every turn. */
export const CONVERSATION_TRANSIT_DESCRIPTION_CONTEXT_MAX = 2000;

/** Transit card astrological-note length given to Conversation generation on every turn. */
export const CONVERSATION_TRANSIT_ASTRO_NOTE_CONTEXT_MAX = 1000;

export const CONVERSATION_MESSAGE_PREVIEW_MAX = 120;

/**
 * The user's reading length (`users.preferred_interpretation_length`) as the
 * engine's `ChatRequest.responseLength` soft hint, sent on every turn.
 */
export const CONVERSATION_RESPONSE_LENGTH: Record<
  InterpretationLength,
  ChatResponseLength
> = {
  [InterpretationLength.BRIEF]: 'short',
  [InterpretationLength.BALANCED]: 'medium',
  [InterpretationLength.DEEP]: 'long',
};
