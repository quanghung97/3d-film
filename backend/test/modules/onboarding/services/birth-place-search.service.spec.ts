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

  it('queries Photon and returns only place candidates with chart coordinates', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({
        features: [
          {
            properties: {
              osm_id: 19446790,
              osm_key: 'place',
              osm_value: 'town',
              name: 'Tokyo',
              country: 'Japan',
            },
            geometry: { coordinates: [139.6503, 35.6762] },
          },
          {
            properties: {
              osm_id: 334247,
              osm_key: 'place',
              osm_value: 'city',
              name: 'Paris',
              country: 'France',
            },
            geometry: { coordinates: [2.3522, 48.8566] },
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

    const results = await service.search(' Tokyo ');

    expect(results).toEqual([
      {
        placeId: 19446790,
        displayName: 'Tokyo, Japan',
        latitude: 35.6762,
        longitude: 139.6503,
        timezone: 'Asia/Tokyo',
        city: 'Tokyo',
        country: 'Japan',
      },
      {
        placeId: 334247,
        displayName: 'Paris, France',
        latitude: 48.8566,
        longitude: 2.3522,
        timezone: 'Europe/Paris',
        city: 'Paris',
        country: 'France',
      },
    ]);

    const [url, init] = (global.fetch as jest.Mock).mock.calls[0];
    expect(new URL(url).toString()).toContain('https://photon.komoot.io/api/?');
    expect(new URL(url).searchParams.get('q')).toBe('Tokyo');
    expect(new URL(url).searchParams.get('limit')).toBe('7');
    expect(init.headers).toEqual(
      expect.objectContaining({
        Accept: 'application/json',
        'User-Agent': expect.any(String),
      }),
    );
    expect(init.signal).toBeInstanceOf(AbortSignal);
  });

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
