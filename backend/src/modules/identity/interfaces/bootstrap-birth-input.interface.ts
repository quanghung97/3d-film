import type { PartnerGender } from '../../vedic/interfaces';

/**
 * Input to `CustomerChartResolverService.bootstrap` — first-time customer +
 * chart creation for a user (called by `onboarding`, Task 3).
 *
 * `name`/`gender`/coordinates are required by the partner REST surface
 * (`FindOrCreateCustomerDto`/`CreateChartDto`) but are **not** persisted on
 * `BirthData` itself — `BirthData`'s columns are fixed by
 * docs/specs/planning/vedic-partner-architecture/2026-08-21-database.md and
 * carry no name/gender/coordinates column, so the caller supplies them at
 * call time on every bootstrap.
 */
export interface BootstrapBirthInput {
  name: string;
  gender: PartnerGender;
  /** Explicit chart system; never rely on the partner's Vedic default. */
  mode: 'vedic' | 'western';
  birthDate: string; // YYYY-MM-DD
  // Onboarding may supply midnight for a provisional chart while keeping the
  // user's actual saved birth time unset and timeVerified false.
  birthTime: string; // HH:MM:SS
  birthCity: string;
  timezone: string;
  latitude?: number;
  longitude?: number;
}
