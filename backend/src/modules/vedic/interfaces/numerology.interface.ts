export type NumerologyMode = 'vedic' | 'western';
export type NumerologyLanguage = 'en' | 'vi';

/** Direct partner calculation; no saved customer or chart is required. */
export interface CalculateNumerologyInput {
  day: number;
  month: number;
  year: number;
  fullName?: string | null;
  mode?: NumerologyMode | null;
  language?: NumerologyLanguage | null;
}

export type NumerologyAttribute =
  | 'finance'
  | 'love'
  | 'education'
  | 'health'
  | 'family'
  | 'growth'
  | 'career'
  | 'fame'
  | 'spirituality'
  | 'luck';

export type NumerologySectionId =
  | 'meaning'
  | 'compound'
  | 'overview'
  | 'strengths'
  | 'challenges'
  | 'relationships'
  | 'attributes';

export type NumerologySection = { id: NumerologySectionId; title: string } & (
  | { paragraphs: string[]; items?: never; metrics?: never }
  | { items: string[]; paragraphs?: never; metrics?: never }
  | {
      metrics: { id: NumerologyAttribute; label: string; value: number }[];
      paragraphs?: never;
      items?: never;
    }
);

export interface NumerologyPlanetProfile {
  planet: string;
  overview: string;
  attributes: Record<NumerologyAttribute, number>;
  strengths: string[];
  challenges: string[];
  relationships: string;
}

export interface NumerologyNumberResult {
  title: string;
  planetLabel: string;
  sections: NumerologySection[];
  digit: number;
  rawValue: number;
  planet: string;
  meaning: string;
  compoundMeaning?: string;
  profile: NumerologyPlanetProfile;
}

export type NumerologyWeekday =
  | 'Sunday'
  | 'Monday'
  | 'Tuesday'
  | 'Wednesday'
  | 'Thursday'
  | 'Friday'
  | 'Saturday';

export interface NumerologyWeekdayResult {
  title: string;
  planetLabel: string;
  weekdayLabel: string;
  sections: NumerologySection[];
  weekday: NumerologyWeekday;
  planet: string;
  meaning: string;
  attributes: Record<NumerologyAttribute, number>;
  strengths: string[];
  challenges: string[];
  relationships: string;
}

/** POST /partner/numerology response with localized display text and stable IDs. */
export interface NumerologyResult {
  mode: NumerologyMode;
  language: NumerologyLanguage;
  birth: NumerologyNumberResult;
  name?: NumerologyNumberResult;
  life: NumerologyNumberResult;
  weekday: NumerologyWeekdayResult;
}
