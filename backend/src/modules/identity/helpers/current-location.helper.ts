import type { CurrentLocation } from '../interfaces';

/** Prefer current coordinates, then the owned chart's birth coordinates as a pair. */
export function resolveCurrentLocation(
  current: {
    currentLatitude?: number | null;
    currentLongitude?: number | null;
  },
  birth?: { latitude?: number | null; longitude?: number | null },
): CurrentLocation | undefined {
  for (const [latitude, longitude] of [
    [current.currentLatitude, current.currentLongitude],
    [birth?.latitude, birth?.longitude],
  ]) {
    if (
      typeof latitude === 'number' &&
      Number.isFinite(latitude) &&
      typeof longitude === 'number' &&
      Number.isFinite(longitude)
    ) {
      return { currentLatitude: latitude, currentLongitude: longitude };
    }
  }
  return undefined;
}
