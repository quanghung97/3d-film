import type {
  PartnerGender,
  PartnerSexualOrientation,
} from './vedic-rest.interface';
import type { PartnerChartSignature } from './chart-signature.interface';
import type { PartnerChartPeriod } from './period-meaning.interface';

export interface VedicPartnerDashaPeriod extends PartnerChartPeriod {
  antardasas?: PartnerChartPeriod[];
}

export interface WesternPartnerPeriod extends PartnerChartPeriod {
  subPeriods?: PartnerChartPeriod[];
}

interface PartnerChartBirthInfo {
  date: string;
  time: string;
  place: string;
  latitude: number;
  longitude: number;
  timezone: string;
  gender: PartnerGender;
  sexualOrientation?: PartnerSexualOrientation;
}

interface PartnerChartAspect {
  planet: string;
  houseCount: number;
  strength: string;
}

interface PartnerChartPlanet {
  planet: string;
  sign: string;
  degree: string;
  motion: 'R' | 'D';
  speed: string;
  status: string;
  statusCategory: string;
  isCombust: boolean;
  combustType: string | null;
  sunDistance: number;
}

interface PartnerChartBase {
  /** Core generates these with the chart; legacy results may omit this field. */
  signatures?: PartnerChartSignature[];
  isEnrichment: boolean;
  birthInfo: PartnerChartBirthInfo;
  moonLongitude: number | null;
}

interface VedicPartnerPlanet extends PartnerChartPlanet {
  sanskrit: string;
  nakshatra: string;
  nakshatraLord: string;
  pada: number;
  avastha: string;
  isVargottama?: boolean;
}

interface VedicPartnerHouse {
  house: number;
  sanskrit: string;
  meaning: string;
  sign: string;
  houseLord: string;
  planets: VedicPartnerPlanet[];
  aspectedBy: PartnerChartAspect[];
  ascendant?: string;
  ascendantSign?: string;
  ascendantNakshatra?: string;
  ascendantNakshatraLord?: string;
  ascendantPada?: number;
}

export interface VedicPartnerChartResult extends PartnerChartBase {
  mode: 'vedic';
  ascendant: {
    degree: string;
    sign: string;
    nakshatra: string;
    nakshatraLord: string;
    pada: number;
  };
  houses: VedicPartnerHouse[];
  dasha: {
    vimshottariDasha: {
      currentDasha: PartnerChartPeriod | null;
      mahadashas: VedicPartnerDashaPeriod[];
    };
  };
  varga?: Partial<
    Record<
      string,
      Record<
        string,
        { sign: string; signIndex: number; houseFromLagna?: number }
      >
    >
  >;
}

interface WesternPartnerPlanet extends PartnerChartPlanet {
  lunarMansion: string;
  mansionLord: string;
  mansionQuarter: number;
  maturityStage: string;
  isChartConsistent?: boolean;
}

interface WesternPartnerHouse {
  house: number;
  meaning: string;
  sign: string;
  houseLord: string;
  planets: WesternPartnerPlanet[];
  aspectedBy: PartnerChartAspect[];
  ascendant?: string;
  ascendantSign?: string;
  ascendantMansion?: string;
  ascendantMansionLord?: string;
  ascendantQuarter?: number;
}

export interface WesternPartnerChartResult extends PartnerChartBase {
  mode: 'western';
  ascendant: {
    degree: string;
    sign: string;
    lunarMansion: string;
    mansionLord: string;
    mansionQuarter: number;
  };
  houses: WesternPartnerHouse[];
  period: {
    planetaryPeriods: {
      currentPeriod: PartnerChartPeriod | null;
      majorPeriods: WesternPartnerPeriod[];
    };
  };
  harmonicCharts?: Partial<
    Record<string, Record<string, Record<string, unknown>>>
  >;
}

/** JSON result returned by core-vedic's partner chart endpoint (after stripping). */
export type PartnerChartResult =
  | VedicPartnerChartResult
  | WesternPartnerChartResult;
