import {
  BadRequestException,
  Injectable,
  ServiceUnavailableException,
} from '@nestjs/common';
import type { AppleAttribution } from '../interfaces';

@Injectable()
export class AppleAdServicesClient {
  async exchange(token: string): Promise<AppleAttribution> {
    for (let attempt = 0; attempt < 3; attempt++) {
      const response = await fetch('https://api-adservices.apple.com/api/v1/', {
        method: 'POST',
        headers: { 'Content-Type': 'text/plain' },
        body: token,
        redirect: 'error',
        signal: AbortSignal.timeout(4000),
      }).catch(() => null);
      if (response?.status === 400) {
        throw new BadRequestException('Invalid Apple attribution token');
      }
      if (response?.status === 404 && attempt < 2) {
        await new Promise((resolve) => setTimeout(resolve, 5000));
        continue;
      }
      if (response?.ok) {
        const payload = (await response.json().catch(() => null)) as Record<
          string,
          unknown
        > | null;
        if (payload?.attribution === false) return { attributed: false };
        const campaignId = appleId(payload?.campaignId);
        // AdServices emits this synthetic campaign ID in developer mode.
        if (
          payload?.attribution === true &&
          campaignId &&
          campaignId !== '1234567890'
        ) {
          return {
            attributed: true,
            campaignId,
            adGroupId: appleId(payload.adGroupId),
            keywordId: appleId(payload.keywordId),
          };
        }
      }
      break;
    }
    throw new ServiceUnavailableException();
  }
}

function appleId(value: unknown): string | undefined {
  if (typeof value === 'number' && Number.isSafeInteger(value) && value > 0) {
    return String(value);
  }
  if (typeof value === 'string' && /^[1-9]\d{0,19}$/.test(value)) return value;
}
