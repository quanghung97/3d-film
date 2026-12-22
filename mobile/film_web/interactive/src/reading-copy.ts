export type PlacementCopy = { planet: string; sign: string; degree?: string; house?: number };

export type ReadingCopy = {
  groups: {
    overview: string; ascendant: string; planets: string; periods: string; houses: string; allHouses: string; signs: string; aspects: string;
  };
  overview: {
    title: string;
    placements: (count: number) => string;
    reference: (date: string) => string;
    description: (count: number) => string;
    rising: (sign: string) => string;
    unverified: string;
  };
  title: {
    planet: (planet: string, sign: string) => string;
    ascendant: (sign: string) => string;
    house: (house: string, sign?: string) => string;
    aspect: (planet: string, house: string) => string;
    period: (planet: string) => string;
  };
  house: (number: number) => string;
  quarter: (number: number) => string;
  weight: (count: number) => string;
  strength: (value: string) => string;
  lifeChapter: (number: number) => string;
  /** Returns a complete sentence when standalone, or the subject of an aspect. */
  placement: (value: PlacementCopy, standalone?: boolean) => string;
  planetMeaning: (subject: string, manner: string, houseTheme?: string) => string;
  ascendantPosition: (sign: string, degree?: string) => string;
  ascendantMeaning: (manner: string) => string;
  ascendantMansion: (mansion: string, quarter?: string, theme?: string) => string;
  houseMeaning: (title: string, theme: string) => string;
  signMeaning: (sign: string, manner: string) => string;
  occupants: (names: string, count: number, aspect?: boolean) => string;
  emptyHouse: string;
  unlistedPlanets: string;
  ruler: (planet: string, number: number, occupiedHouse?: number) => string;
  aspect: (source: string, house: string, count?: number) => string;
  aspectMeaning: (planetTheme: string, houseTheme: string) => string;
  period: (planet: string, vedic: boolean, start: string, end: string) => string;
  periodMeaning: (theme: string) => string;
  periodPlacement: (placement: string) => string;
};

export type ReadingVocabulary = {
  // Canonical order: traditional planets, modern planets, then the two nodes.
  planets: readonly [string, string, string, string, string, string, string, string, string, string, string, string];
  // Houses 1–12 and signs Aries–Pisces.
  houses: readonly [string, string, string, string, string, string, string, string, string, string, string, string];
  signs: readonly [string, string, string, string, string, string, string, string, string, string, string, string];
  // The traditional planets and nodes only.
  periods: readonly [string, string, string, string, string, string, string, string, string];
  // Ashwini through Revati in the same order as the chart wheel.
  ascendantMansions: readonly [
    string, string, string, string, string, string, string, string, string,
    string, string, string, string, string, string, string, string, string,
    string, string, string, string, string, string, string, string, string,
  ];
};

export type ReadingTranslation = { copy: ReadingCopy; vocabulary: ReadingVocabulary };
