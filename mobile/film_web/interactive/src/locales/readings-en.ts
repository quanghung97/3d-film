import type { ReadingTranslation } from "../reading-copy";

const house = (number: number) => `House ${number}`;
const ordinal = (number: number) => {
  const mod100 = number % 100;
  const suffix = mod100 >= 11 && mod100 <= 13
    ? "th" : ({ 1: "st", 2: "nd", 3: "rd" } as Record<number, string>)[number % 10] ?? "th";
  return `${number}${suffix}`;
};

export default {
  copy: {
    groups: {
      overview: "CHART OVERVIEW", ascendant: "ASC", planets: "PLANETS",
      periods: "LIFE CHAPTERS", houses: "HOUSES", allHouses: "THE 12 HOUSES", signs: "ZODIAC SIGNS", aspects: "ASPECTS",
    },
    overview: {
      title: "A map of this sky",
      placements: (count) => `${count} chart ${count === 1 ? "placement" : "placements"}`,
      reference: (date) => `Reference ${date}`,
      description: (count) => `Your birth chart shows ${count} ${count === 1 ? "placement" : "placements"}. Explore a planet to see how its sign and house shape the way its themes show up.`,
      rising: (sign) => `${sign} was rising at your birth.`,
      unverified: "Add a verified birth time to see your rising sign, houses and life periods.",
    },
    title: {
      planet: (planet, sign) => `${planet} in ${sign}`,
      ascendant: (sign) => `${sign} rising`,
      house: (label, sign) => sign ? `${label} in ${sign}` : label,
      aspect: (planet, label) => `${planet} to ${label}`,
      period: (planet) => `${planet} period`,
    },
    house,
    quarter: (number) => `Quarter ${number}`,
    weight: (count) => `${count} ${count === 1 ? "house" : "houses"}`,
    strength: (value) => `Strength ${value}`,
    lifeChapter: (number) => `LIFE CHAPTER ${number}`,
    placement: ({ planet, sign, degree, house: number }, standalone) =>
      `${planet}${standalone ? " sits" : ""} in ${sign}${degree ? ` at ${degree}` : ""}${number ? ` in the ${ordinal(number)} house` : ""}${standalone ? "." : ""}`,
    planetMeaning: (subject, manner, houseTheme) =>
      `You express ${subject} ${manner}${houseTheme ? `, especially in matters involving ${houseTheme}` : ""}.`,
    ascendantPosition: (sign, degree) => `${sign} was rising when you were born${degree ? ` at ${degree}` : ""}.`,
    ascendantMeaning: (manner) => `You tend to meet new situations ${manner}.`,
    ascendantMansion: (mansion, quarter, theme) =>
      `The rising point falls in ${mansion}${quarter ? `, ${quarter.toLowerCase()}` : ""}${theme ? `, a lunar mansion associated with ${theme}` : ""}.`,
    signMeaning: (sign, manner) => `In astrology, ${sign} describes a way of expressing planetary themes ${manner}.`,
    houseMeaning: (title, theme) => `${title} covers ${theme}.`,
    occupants: (names, count, aspect) =>
      `${names} ${count === 1 ? "occupies" : "occupy"} ${aspect ? "the receiving house" : "this house"}.`,
    emptyHouse: "This house has no planets.",
    unlistedPlanets: "No listed planets",
    ruler: (planet, number, occupiedHouse) =>
      `${planet} rules this house${occupiedHouse ? ` and sits in ${occupiedHouse === number ? "this same house" : `the ${ordinal(occupiedHouse)} house`}` : ""}.`,
    aspect: (source, target, count) => `${source} casts ${count ? `a ${ordinal(count)}-house` : "an"} aspect to ${target}.`,
    aspectMeaning: (planetTheme, houseTheme) => `This connects ${planetTheme} with ${houseTheme}.`,
    period: (planet, vedic, start, end) => `${planet} rules this ${vedic ? "Dasha" : "major period"} from ${start} to ${end}.`,
    periodMeaning: (theme) => `This chapter brings ${theme} into focus.`,
    periodPlacement: (placement) => `In your birth chart, ${placement}`,
  },
  // Shared symbolic vocabulary from the Remotion generator's rules.
  vocabulary: {
    planets: [
      "identity and vitality", "emotions and belonging", "learning and communication", "relationships and values",
      "drive and action", "growth and learning", "duty and boundaries", "independence and change",
      "imagination and intuition", "power and transformation", "new experiences and ambition", "letting go and inward reflection",
    ],
    houses: [
      "identity, vitality and personal direction", "values, family, speech and resources",
      "communication, siblings and practical skills", "home, family and emotional security",
      "creativity, romance, play and learning", "daily work, health habits and service",
      "partnerships, clients and agreements", "shared resources and transformation",
      "beliefs, higher learning and long journeys", "career, public role and achievement",
      "friends, communities and long-term goals", "rest, solitude, spending and endings",
    ],
    signs: [
      "by taking the first step", "by building at a steady pace", "by asking questions and comparing ideas",
      "by paying attention to what feels familiar and safe", "by expressing what matters to you openly",
      "by breaking things into practical steps", "by weighing what each person needs", "by looking beneath the surface",
      "by exploring beyond what you already know", "by choosing a goal and making a plan",
      "by questioning the usual way of doing things", "by following an intuition or exploring an image",
    ],
    periods: [
      "standing in your own light", "feeling and belonging", "learning and communication", "love and self-worth",
      "courage and action", "growth and wisdom", "discipline and patience", "ambition and new experiences", "turning inward for answers",
    ],
    ascendantMansions: [
      "initiative and quick response", "responsibility and thresholds", "discernment and refinement",
      "nurturing and steady growth", "curiosity and the search for meaning", "inquiry and change",
      "renewal and returning to essentials", "care and dependable structure", "perception and integration",
      "heritage and presence", "creativity and enjoyment", "commitment and mutual support",
      "craft and practical skill", "design and expression", "independence and adaptability",
      "focus and reaching milestones", "connection and collaboration", "responsibility and clear boundaries",
      "inquiry and foundational change", "conviction and momentum", "perseverance and completion",
      "listening and learning", "rhythm and participation", "research and restoration",
      "intensity and principle", "steadiness and perspective", "guidance and transition",
    ],
  },
} satisfies ReadingTranslation;
