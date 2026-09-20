/** Max user-message length accepted by conversation endpoints. */
export const CONVERSATION_QUESTION_MAX = 500;

/** Server-derived first-message excerpt shown in the conversation list. */
export const CONVERSATION_TITLE_MAX = 120;

/** Rolling history window exposed by the authenticated conversation list. */
export const CONVERSATIONS_LIST_WINDOW_MS = 30 * 24 * 60 * 60 * 1000;

/** Memory window used by Conversation generation to build the 30-day context. */
export const CONVERSATION_MEMORY_WINDOW_DAYS = 30;

export const CONVERSATION_MESSAGE_PREVIEW_MAX = 120;
