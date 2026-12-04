import type { FilmChartPayload } from "./chart";
import { SIGN_EN } from "../../src/lib/astro";
import { SkyTimeline, type SkySample } from "./sky-timeline";
import { bump, C } from "./store";
import { upcoming } from "./film-upcoming";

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
  if (sky.active || upcoming.active) {
    upcoming.stopPlayback();
    upcoming.suspend();
    sky.close();
  } else sky.open(Date.now());
}

export const transitView = () => sky.active || upcoming.active;

let renderCache = new WeakMap<SkySample, { chart: FilmChartPayload; display: FilmChartPayload }>();

/** Retain the natal wheel and house markers while projecting current bodies. */
export function skyChart(chart: FilmChartPayload): FilmChartPayload {
  const upcomingSample = upcoming.sceneSample && C.upcomingScene?.stage.sample === upcoming.sceneSample
    ? C.upcomingScene.sample : upcoming.sceneSample ?? upcoming.deck?.sky;
  return chartAtSkySample(chart, (upcoming.active ? upcomingSample : null) ?? sky.frame());
}

export function chartAtSkySample(chart: FilmChartPayload, frame: SkySample | null): FilmChartPayload {
  const cached = frame && renderCache.get(frame);
  if (cached?.chart === chart) return cached.display;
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
  if (frame) renderCache.set(frame, { chart, display });
  return display;
}

export function resetSky() {
  renderCache = new WeakMap();
  C.upcomingScene = null;
  upcoming.reset();
  sky.reset();
}
