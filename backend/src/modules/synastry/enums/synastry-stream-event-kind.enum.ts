/**
 * Frame kinds replayed over `GET /synastry/:id/events`.
 *
 * `TEXT_DELTA` carries a narrative chunk; `DONE` and `ERROR` are terminal and
 * end the stream. There is deliberately no `status` kind: a synastry turn's
 * lifecycle is polled through `GET /synastry/:id`, and the stream only ever
 * opens for a turn already answered and opened.
 */
export enum SynastryStreamEventKind {
  TEXT_DELTA = 'text_delta',
  DONE = 'done',
  ERROR = 'error',
}
