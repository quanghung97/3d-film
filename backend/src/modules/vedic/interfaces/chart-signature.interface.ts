/** Mirrors Core's bilingual natal signature contract. */
export interface PartnerChartSignature {
  id: string;
  kind:
    | 'house_cluster'
    | 'ascendant'
    | 'ascendant_segment'
    | 'relationship_pattern'
    | 'house_influence';
  evidence: {
    house: number;
    sign: string;
    planets: string[];
    energyCount?: number;
    specialAspects?: Array<{
      planet: string;
      fromHouse: number;
      houseCount: number;
      strength: string;
    }>;
    rulers: Array<{
      role: 'house' | 'mansion' | 'pada';
      planet: string;
      house: number;
      sign: string;
      statusCategory: string;
      motion: 'R' | 'D';
      isCombust: boolean;
      combustType: string | null;
    }>;
    mansion?: { index: number; name: string; pada: number; padaSign: string };
  };
  /** Insight: Markdown with a ## title and bold keywords, at most 5 bullets per strengths/challenges section, no character cap; question: plain text ≤500. */
  content: Record<'en' | 'vi', { insight: string; question: string }>;
}

/** App-facing projection; wording and question are supplied by Core verbatim. */
export interface LocalizedChartSignature extends Omit<
  PartnerChartSignature,
  'content'
> {
  /** Core Markdown with at most 5 bullets per strengths/challenges section, preserved verbatim without a character cap. */
  insight: string;
  /** Plain chat text, preserved verbatim. */
  question: string;
}
