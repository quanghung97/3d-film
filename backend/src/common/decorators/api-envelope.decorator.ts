import { SetMetadata } from '@nestjs/common';

/** Marks a provider or streaming route as exempt from the JSON API envelope. */
export const SKIP_API_ENVELOPE_KEY = 'skip-api-envelope';

/** Preserves a protocol-owned response body such as SSE or a provider webhook. */
export const SkipApiEnvelope = () =>
  SetMetadata(SKIP_API_ENVELOPE_KEY, true);
