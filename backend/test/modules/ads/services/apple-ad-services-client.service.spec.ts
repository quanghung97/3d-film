// @ts-nocheck
import { jest } from '@jest/globals';
import { AppleAdServicesClient } from '@/modules/ads/services/apple-ad-services-client.service';

describe('Apple AdServices token exchange', () => {
  let request;

  beforeEach(() => {
    jest.useFakeTimers();
    request = jest.spyOn(global, 'fetch');
  });

  afterEach(() => {
    jest.restoreAllMocks();
    jest.useRealTimers();
  });

  it('retries an early 404 and keeps campaign identifiers from a valid match', async () => {
    request.mockResolvedValueOnce(new Response(null, { status: 404 }));
    request.mockResolvedValueOnce(
      Response.json({
        attribution: true,
        campaignId: 456,
        adGroupId: 789,
        keywordId: 12,
      }),
    );
    const result = new AppleAdServicesClient().exchange('opaque-token');
    const check = expect(result).resolves.toEqual({
      attributed: true,
      campaignId: '456',
      adGroupId: '789',
      keywordId: '12',
    });
    await Promise.all([check, jest.advanceTimersByTimeAsync(5000)]);
    expect(request).toHaveBeenCalledTimes(2);
    expect(request).toHaveBeenCalledWith(
      'https://api-adservices.apple.com/api/v1/',
      expect.objectContaining({
        method: 'POST',
        headers: { 'Content-Type': 'text/plain' },
        body: 'opaque-token',
      }),
    );
  });

  it('distinguishes confirmed organic installs from an unavailable result', async () => {
    request.mockResolvedValueOnce(Response.json({ attribution: false }));
    await expect(
      new AppleAdServicesClient().exchange('opaque-token'),
    ).resolves.toEqual({ attributed: false });
    request.mockResolvedValueOnce(new Response(null, { status: 500 }));
    await expect(
      new AppleAdServicesClient().exchange('opaque-token'),
    ).rejects.toMatchObject({ status: 503 });
  });

  it('rejects an invalid token without retrying Apple', async () => {
    request.mockResolvedValueOnce(new Response(null, { status: 400 }));
    await expect(
      new AppleAdServicesClient().exchange('bad-token'),
    ).rejects.toMatchObject({ status: 400 });
    expect(request).toHaveBeenCalledTimes(1);
  });

  it('does not record Apple developer-mode data as a real campaign', async () => {
    request.mockResolvedValueOnce(
      Response.json({ attribution: true, campaignId: 1234567890 }),
    );
    await expect(
      new AppleAdServicesClient().exchange('opaque-token'),
    ).rejects.toMatchObject({ status: 503 });
  });
});
