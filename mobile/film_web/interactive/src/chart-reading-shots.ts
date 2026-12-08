import type { FilmCam } from "./cam.ts";
import { aroundPoint } from "./cam.ts";
import { cameraAspectForFilm, cameraMoveForTarget, cameraRestForTarget } from "./camera_track.ts";
import type { FilmChartPayload } from "./chart.ts";
import { readingsForChart, type FilmReading } from "./content.ts";
import { BODY_RADII, bodyPos } from "../../src/lib/astro.ts";
import { planetKey } from "../../src/fullfilm/config.ts";
import { aspectCurve, focusPointForTarget } from "./project.ts";
import { PORTRAIT } from "./layout.ts";

export type ChartReadingShot = {
  reading: FilmReading;
  beat: "entry" | "aspect" | "macro";
  duration: number;
  camera: (progress: number) => FilmCam;
};

export function chartReadingShots(reading: FilmReading, chart: FilmChartPayload): ChartReadingShot[] {
  const { target } = reading;
  if (target.kind === "nakshatra") {
    const center = focusPointForTarget(target, chart);
    if (!center) return [];
    return [
      { reading, beat: "entry", duration: 3.2, camera: (k) => aroundPoint(center, 147 + 18 * k, 22, 24 - 4 * k, 42) },
      { reading, beat: "entry", duration: 2.8, camera: (k) => aroundPoint(center, 183 + 12 * k, 39 - 11 * k, 19 - 2 * k, 40) },
      { reading, beat: "macro", duration: 2.6, camera: (k) => aroundPoint(center, 214 - 14 * k, 13, 16 - 1.5 * k, 38) },
    ];
  }
  if (target.kind !== "body" && target.kind !== "aspect") return [];
  const body = chart.bodies.find(({ id }) => id === target.bodyId);
  const point = body && bodyPos(body, chart);
  if (!point) return [];
  const readings = readingsForChart(chart);
  const planetReading = readings.find(({ target }) => target.kind === "body" && target.id === body.id);
  if (!planetReading) return [];
  const radius = BODY_RADII[planetKey(body.planet)] ?? 0.72;
  const aspects = readings.filter(({ target }) => target.kind === "aspect" && target.bodyId === body.id);
  const ordered = target.kind === "aspect" ? [reading, ...aspects.filter(({ id }) => id !== reading.id)] : aspects;
  const aspectShots = ordered.flatMap<ChartReadingShot>((aspectReading, index) => {
    const aspect = chart.aspects?.find(({ id }) => id === aspectReading.target.id);
    const points = aspect && aspectCurve(aspect, chart)?.getSpacedPoints(16);
    if (!points) return [];
    const duration = Math.min(6, Math.max(4.5, aspectReading.text.split(/\s+/).length * 0.15));
    return [{
      reading: aspectReading, beat: "aspect", duration,
      camera: (k) => cameraAspectForFilm(points, k, PORTRAIT, index % 3),
    }];
  });
  const firstMove = cameraMoveForTarget(planetReading.target);
  const closeDistance = radius * (body.planet === "Saturn" ? 8 : 5);
  return [
    { reading: planetReading, beat: "entry", duration: 3.2, camera: (k) => cameraRestForTarget(point, radius, firstMove, k, PORTRAIT) },
    { reading: planetReading, beat: "entry", duration: 2.4, camera: (k) => aroundPoint(point, 50 - 12 * k, 48 - 13 * k, radius * 9.5, 41) },
    ...aspectShots,
    { reading: planetReading, beat: "macro", duration: 2.6, camera: (k) => aroundPoint(point, -20 + 12 * k, 14, closeDistance * (1.2 - 0.2 * k), 36) },
  ];
}
