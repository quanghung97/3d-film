import {
  BadRequestException,
  Injectable,
  ServiceUnavailableException,
} from '@nestjs/common';
import { find as findTimezones } from 'geo-tz';

import type { BirthPlaceSearchResultDto } from '../dto';

const PHOTON_API_URL = 'https://photon.komoot.io/api/';
const SEARCH_LIMIT = 7;
const REQUEST_TIMEOUT_MS = 5000;
const PLACE_VALUES = new Set([
  'city',
  'town',
  'village',
  'municipality',
  'hamlet',
]);

/** Resolves birthplace autocomplete candidates through the backend boundary. */
@Injectable()
export class BirthPlaceSearchService {
  async search(query: string): Promise<BirthPlaceSearchResultDto[]> {
    const normalizedQuery = query.trim();
    if (normalizedQuery.length < 2) {
      throw new BadRequestException();
    }

    const params = new URLSearchParams({
      q: normalizedQuery,
      limit: String(SEARCH_LIMIT),
      lang: 'default',
    });

    let response: Response;
    try {
      response = await fetch(`${PHOTON_API_URL}?${params.toString()}`, {
        headers: {
          Accept: 'application/json',
          'User-Agent': 'LifeLightBackend/1.0',
        },
        signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
      });
    } catch {
      throw new ServiceUnavailableException();
    }

    if (!response.ok) {
      throw new ServiceUnavailableException();
    }

    let payload: unknown;
    try {
      payload = await response.json();
    } catch {
      throw new ServiceUnavailableException();
    }

    if (!isRecord(payload) || !Array.isArray(payload.features)) {
      throw new ServiceUnavailableException();
    }

    return payload.features
      .map((feature) => this.toResult(feature))
      .filter((result): result is BirthPlaceSearchResultDto => result !== null);
  }

  private toResult(feature: unknown): BirthPlaceSearchResultDto | null {
    if (!isRecord(feature)) return null;

    const properties = isRecord(feature.properties) ? feature.properties : null;
    const geometry = isRecord(feature.geometry) ? feature.geometry : null;
    const coordinates = Array.isArray(geometry?.coordinates)
      ? geometry.coordinates
      : null;
    const placeId = asNumber(properties?.osm_id);
    const longitude = asNumber(coordinates?.[0]);
    const latitude = asNumber(coordinates?.[1]);
    const placeValue = asString(properties?.osm_value);
    const name = firstString(properties, [
      'name',
      'city',
      'town',
      'village',
      'municipality',
      'hamlet',
    ]);

    if (
      placeId === null ||
      !Number.isInteger(placeId) ||
      longitude === null ||
      latitude === null ||
      longitude < -180 ||
      longitude > 180 ||
      latitude < -90 ||
      latitude > 90 ||
      properties?.osm_key !== 'place' ||
      placeValue === null ||
      !PLACE_VALUES.has(placeValue) ||
      name === null
    ) {
      return null;
    }

    const displayName = uniqueStrings([
      name,
      asString(properties?.city),
      asString(properties?.state),
      asString(properties?.country),
    ]).join(', ');
    const city =
      firstString(properties, [
        'city',
        'town',
        'village',
        'municipality',
        'hamlet',
        'name',
      ]) ?? undefined;

    const timezone = findTimezones(latitude, longitude)[0];
    if (!timezone) return null;

    return {
      placeId,
      displayName,
      latitude,
      longitude,
      timezone,
      city,
      country: asString(properties?.country) ?? undefined,
    };
  }
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null;
}

function asString(value: unknown): string | null {
  return typeof value === 'string' && value.trim() !== '' ? value.trim() : null;
}

function asNumber(value: unknown): number | null {
  return typeof value === 'number' && Number.isFinite(value) ? value : null;
}

function firstString(
  values: Record<string, unknown> | null,
  keys: string[],
): string | null {
  if (values === null) return null;
  for (const key of keys) {
    const value = asString(values[key]);
    if (value !== null) return value;
  }
  return null;
}

function uniqueStrings(values: (string | null)[]): string[] {
  return [
    ...new Set(values.filter((value): value is string => value !== null)),
  ];
}
