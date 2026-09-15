/** Client-visible durable events for an assistant generation. */
export enum StreamEventKind {
  STATUS = 'status',
  TEXT_DELTA = 'text_delta',
  DONE = 'done',
  ERROR = 'error',
}
