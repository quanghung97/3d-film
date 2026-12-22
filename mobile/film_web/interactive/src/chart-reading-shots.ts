import type { FilmCam } from "./cam.ts";
import { orbitBetweenPoses } from "./camera_track.ts";
import { cinematicShotsFor, type ShotKind } from "./cinematic-shots.ts";
import type { FilmChartPayload } from "./chart.ts";
import { readingsForChart, type FilmReading } from "./content.ts";
import { PORTRAIT } from "./layout.ts";

export type ChartReadingShot = {
  reading: FilmReading;
  kind: ShotKind;
  beat: "entry" | "aspect" | "macro";
  duration: number;
  camera: (progress: number) => FilmCam;
};

export function chartReadingShots(reading: FilmReading, chart: FilmChartPayload, visit = 0, previousOpening?: ShotKind): ChartReadingShot[] {
  const { target } = reading;
  const base = target.kind === "nakshatra" ? Number(target.id)
    : [...target.id].reduce((hash, char) => (Math.imul(hash, 31) + char.charCodeAt(0)) >>> 0, 0);
  const seed = (base + visit * 5) >>> 0;
  const opening = <K extends ShotKind>(choices: K[]): K => {
    const available = choices.filter(kind => kind !== previousOpening);
    const pool = available.length ? available : choices;
    return pool[(Math.floor(seed / 2) + visit) % pool.length];
  };
  const composition = (entry: FilmReading, kinds: ShotKind[], durations: number[], choiceSeed = seed): ChartReadingShot[] => {
    const available = cinematicShotsFor(entry, chart, PORTRAIT, choiceSeed);
    return kinds.flatMap((kind, i) => {
      const shot = available.find((candidate) => candidate.kind === kind);
      return shot && shot.beat !== "wide" ? [{ reading: entry, kind: shot.kind, beat: shot.beat, duration: durations[i], camera: shot.camera }] : [];
    });
  };
  if (target.kind === "nakshatra") {
    return composition(reading, ["mansion-reveal", "ring-glide", "relic-detail"],
      [[3.2, 2.8, 2.6], [2.6, 3.5, 2.5], [3.8, 2.2, 2.6]][seed % 3]);
  }
  if (target.kind === "house" || target.kind === "sign") {
    const choices = cinematicShotsFor(reading, chart, PORTRAIT, seed);
    const first = opening((["house-exterior", "ring-glide", "two-shot"] as const)
      .filter(kind => choices.some(shot => shot.kind === kind)));
    return composition(reading, [first, target.kind === "sign" ? "sign-insert" : "house-insert"], [3.2 + seed % 3 * 0.25, 3.2]);
  }
  if (target.kind === "ascendant") {
    return composition(reading, [opening(["mansion-reveal", "ring-glide"]), "mansion-pair"], [3.4, 3.2]);
  }
  if (target.kind !== "body" && target.kind !== "aspect") return [];
  const body = chart.bodies.find(({ id }) => id === (target.bodyId ?? target.id));
  if (!body) return [];
  const readings = readingsForChart(chart);
  const planetReading = readings.find(({ target }) => target.kind === "body" && target.id === body.id);
  if (!planetReading) return [];
  const aspects = readings.filter(({ target }) => target.kind === "aspect" && target.bodyId === body.id);
  const ordered = target.kind === "aspect" ? [reading, ...aspects.filter(({ id }) => id !== reading.id)] : aspects;
  const aspectShots = ordered.flatMap<ChartReadingShot>((aspectReading, index) => {
    const library = cinematicShotsFor(aspectReading, chart, PORTRAIT, seed + index * 2);
    const wide = library.find(({ kind }) => kind === "aspect-wide");
    if (!wide) return [];
    const duration = Math.min(6, Math.max(4.5, aspectReading.text.split(/\s+/).length * 0.15));
    const detail = library.find(({ kind }) => kind === (visit % 2 ? "aspect-track" : "aspect-receiver"));
    if (!detail || (seed + index) % 3 === 0) return composition(aspectReading, ["aspect-wide"], [duration], seed + index * 2);
    // Establish the complete link first and follow it during the closing part of
    // the same article. The caption and aspect reveal stay on the same reading.
    return [{ reading: aspectReading, kind: detail.kind, beat: "aspect", duration: 6,
      camera: (k) => k < 0.53 ? wide.camera(k / 0.53)
        : orbitBetweenPoses(wide.camera(1), detail.camera((k - 0.53) / 0.47), (k - 0.53) / 0.47, detail.camera(0)) }];
  });
  const available = cinematicShotsFor(planetReading, chart, PORTRAIT, seed);
  const entries = (["planet-orbit", "foreground", "two-shot", "ring-glide", "house-exterior"] as const)
    .filter((kind) => available.some((shot) => shot.kind === kind));
  if (entries.length < 2) return [];
  const first = entries.indexOf(opening(entries));
  const second = (first + 1 + Math.floor(seed / 5) % (entries.length - 1)) % entries.length;
  const timings = [[3.2, 2.4], [2.7, 2.9], [3.5, 2.1]][seed % 3];
  return [
    ...composition(planetReading, [entries[first], entries[second]], timings),
    ...aspectShots,
    ...composition(planetReading, ["portrait"], [2.6]),
  ];
}
