import type { FilmChartPayload } from "./chart";
import { SIGN_EN } from "../../src/lib/astro";
import { SkyTimeline, type SkyFrame } from "./sky-timeline";
import { bump, C } from "./store";

export type SkyNames = { planets: Record<string, string>; signs: string[] };

export const sky = new SkyTimeline(
  (message) => window.AstaraFilmChannel?.postMessage(JSON.stringify(message)),
  bump,
);

export const skySignIndex = (longitudeDeg: number) => Math.floor(longitudeDeg / 30);

export function toggleSky() {
  if (!C.appActive) return;
  C.hover = null;
  C.drawer = false;
  if (sky.active) sky.close();
  else sky.open(Date.now());
}

let renderCache: { chart: FilmChartPayload; frame: SkyFrame | null; display: FilmChartPayload } | null = null;

/** Retain the natal wheel and house markers while projecting current bodies. */
export function skyChart(chart: FilmChartPayload): FilmChartPayload {
  const frame = sky.frame();
  if (renderCache?.chart === chart && renderCache.frame === frame) return renderCache.display;
  const display = {
    ...chart,
    bodies: (frame?.bodies ?? []).map((body) => ({
      id: body.planet,
      planet: body.planet,
      sign: SIGN_EN[skySignIndex(body.longitudeDeg)],
      longitudeDeg: body.longitudeDeg,
    })),
    film: undefined,
    aspects: undefined,
    lifePeriods: undefined,
  };
  renderCache = { chart, frame, display };
  return display;
}

export function resetSky() {
  renderCache = null;
  sky.reset();
}
