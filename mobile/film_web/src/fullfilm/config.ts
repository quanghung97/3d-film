/** Shared presentation palette and link shape for chart driven scenes. */
export type BodyKey = string;
export type LinkKind = "aspect";
export type Link = { id: string; from: BodyKey; to: number; kind: LinkKind };

export const colors: Record<string, string> = {
  Sun: "#ffc77b",
  Moon: "#bddaff",
  Mercury: "#9bd4c5",
  Venus: "#ffc0d5",
  Mars: "#ff8f63",
  Jupiter: "#eac49a",
  Saturn: "#ebdab0",
  Uranus: "#92e5ef",
  Neptune: "#8baaff",
  Pluto: "#c6a2ff",
  "North Node": "#b79afa",
  "South Node": "#f5a981",
  Rahu: "#b79afa",
  Ketu: "#f5a981",
};

export const planetKey = (planet: string) => {
  const normalized = planet.trim().toLowerCase();
  if (normalized === "rahu" || normalized === "north node") return "North Node";
  if (normalized === "ketu" || normalized === "south node") return "South Node";
  return planet;
};

export const colorOf = (planet: string) => colors[planetKey(planet)] ?? "#c6d5f5";

export const names: Record<string, Record<string, string>> = {
  vi: {
    Sun: "MẶT TRỜI", Moon: "MẶT TRĂNG", Mercury: "SAO THỦY", Venus: "SAO KIM", Mars: "SAO HỎA",
    Jupiter: "SAO MỘC", Saturn: "SAO THỔ", Uranus: "THIÊN VƯƠNG", Neptune: "HẢI VƯƠNG", Pluto: "DIÊM VƯƠNG",
    "North Node": "LA HẦU", "South Node": "KẾ ĐÔ", Rahu: "LA HẦU", Ketu: "KẾ ĐÔ",
  },
  en: {
    Sun: "SUN", Moon: "MOON", Mercury: "MERCURY", Venus: "VENUS", Mars: "MARS", Jupiter: "JUPITER",
    Saturn: "SATURN", Uranus: "URANUS", Neptune: "NEPTUNE", Pluto: "PLUTO", "North Node": "NORTH NODE", "South Node": "SOUTH NODE", Rahu: "RAHU", Ketu: "KETU",
  },
};

const canonicalPlanets = new Map(
  Object.values(names).flatMap((localizedNames) => Object.entries(localizedNames).flatMap(([planet, label]) => [
    [planet.toLowerCase(), planet] as const,
    [label.toLowerCase(), planet] as const,
  ])),
);

export const englishPlanetName = (planet: string) => {
  const canonical = canonicalPlanets.get(planet.trim().toLowerCase()) ?? planet.trim();
  return names.en[canonical] ?? canonical.toUpperCase();
};
