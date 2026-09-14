// @ts-nocheck
import { jest } from '@jest/globals';
import { ServiceUnavailableException } from '@nestjs/common';
import { Test } from '@nestjs/testing';

import { BirthPlaceSearchService } from '@/modules/onboarding/services/birth-place-search.service';

describe('BirthPlaceSearchService', () => {
  let service: BirthPlaceSearchService;

  beforeEach(async () => {
    global.fetch = jest.fn();
    const moduleRef = await Test.createTestingModule({
      providers: [BirthPlaceSearchService],
    }).compile();
    service = moduleRef.get(BirthPlaceSearchService);
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it(
    'queries Photon and returns only place candidates with chart coordinates',
    async () => {
      (global.fetch as jest.Mock).mockResolvedValue({
        ok: true,
        json: async () => ({
          features: [
            {
              properties: {
                osm_id: 19446790,
                osm_key: 'place',
                osm_value: 'town',
                name: 'Tiên Điền',
                state: 'Hà Tĩnh',
                country: 'Việt Nam',
              },
              geometry: { coordinates: [105.7951974, 18.6591211] },
            },
            {
              properties: {
                osm_id: 875450369,
                osm_key: 'railway',
                osm_value: 'subway',
                name: 'Đường sắt đô thị số 1',
              },
              geometry: { coordinates: [106.7, 10.8] },
            },
          ],
        }),
      });

      const results = await service.search(' Tiên Điền ');

      expect(results).toEqual([
        {
          placeId: 19446790,
          displayName: 'Tiên Điền, Hà Tĩnh, Việt Nam',
          latitude: 18.6591211,
          longitude: 105.7951974,
          city: 'Tiên Điền',
          country: 'Việt Nam',
        },
      ]);

      const [url, init] = (global.fetch as jest.Mock).mock.calls[0];
      expect(new URL(url).toString()).toContain(
        'https://photon.komoot.io/api/?',
      );
      expect(new URL(url).searchParams.get('q')).toBe('Tiên Điền');
      expect(new URL(url).searchParams.get('limit')).toBe('7');
      expect(init.headers).toEqual(
        expect.objectContaining({
          Accept: 'application/json',
          'User-Agent': expect.any(String),
        }),
      );
      expect(init.signal).toBeInstanceOf(AbortSignal);
    },
  );

  it.each([
    [new Error('connection refused')],
    [{ ok: false, status: 503 }],
    [{ ok: true, json: async () => ({ invalid: true }) }],
  ])(
    'maps upstream failures to ServiceUnavailableException',
    async (failure) => {
      if (failure instanceof Error) {
        (global.fetch as jest.Mock).mockRejectedValue(failure);
      } else {
        (global.fetch as jest.Mock).mockResolvedValue(failure);
      }

      await expect(service.search('Hanoi')).rejects.toBeInstanceOf(
        ServiceUnavailableException,
      );
    },
  );

  it('rejects queries shorter than two characters before calling Photon', async () => {
    await expect(service.search(' ')).rejects.toBeInstanceOf(Error);
    expect(global.fetch).not.toHaveBeenCalled();
  });
});
