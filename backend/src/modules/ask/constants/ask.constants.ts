/** Max question length accepted by POST /ask/turns. */
export const ASK_QUESTION_MAX = 500;

/** Memory window used by the ask-reply job to build the 30-day context. */
export const ASK_MEMORY_WINDOW_DAYS = 30;

/** Length of the answer preview sent in the ASK_ANSWERED notification. */
export const ASK_PREVIEW_MAX = 80;

/**
 * Crisis topics. A question matching any keyword is answered with a safe,
 * generic reply (no partner chat call) but still deducts quota and is revealed
 * immediately (envelope pre-opened) so the client shows the safe answer at once.
 */
export const ASK_CRISIS_KEYWORDS: string[] = [
  'suicide',
  'kill myself',
  'end my life',
  'self-harm',
  'hurt myself',
  'die',
  'death',
];

/** Generic safe answer returned for crisis-topic questions. */
export const ASK_CRISIS_SAFE_ANSWER =
  'I hear that you are going through something really hard. Please reach out ' +
  'to a trusted person or a local crisis line right now — you deserve support. ' +
  'I am not a substitute for emergency care.';
