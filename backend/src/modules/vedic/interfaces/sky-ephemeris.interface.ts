export interface SkyEphemerisRequest {
  atUtcMs: number;
  includeTimeline: boolean;
}

export interface SkyEphemeris {
  frame: 'geocentric-ecliptic';
  zodiac: 'lahiri';
  samples: SkyEphemerisSample[];
}

export interface SkyEphemerisSample {
  utcMs: number;
  bodies: {
    planet: string;
    longitudeDeg: number;
    latitudeDeg: number;
    distanceAu: number;
    longitudeSpeedDegPerDay: number;
  }[];
}
