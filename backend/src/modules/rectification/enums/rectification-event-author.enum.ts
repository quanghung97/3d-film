/** Who wrote a RECTIFICATION_EVENT row — the caller's answer, or the Priest's
 *  question. Existing rows (written before this column existed) default to
 *  `USER`. */
export enum RectificationEventAuthor {
  USER = 'user',
  ASSISTANT = 'assistant',
}
