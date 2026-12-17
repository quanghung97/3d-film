// Shared scene/UI state. The renderer updates it on each frame; DOM panels subscribe through useTick.
import { useSyncExternalStore } from "react";
import type { FilmCam } from "./cam";
import type { FilmSceneTarget } from "./chart";
import type { ChartHit } from "./project";
import type { SkySample } from "./sky-timeline";
import type { UpcomingDirection, UpcomingStage } from "./upcoming-direction";

export type Hover = (ChartHit & { label: string; sub: string; x: number; y: number }) | null;
export type SceneBeat = "opening" | "entry" | "wide" | "macro" | "macro-sun" | "aspect" | "closing" | "manual";

export const C = {
  lineColor: undefined as string | undefined,
  filmRequest: "idle" as "idle" | "pending" | "failed" | "unavailable",
  mode: "explore" as "explore" | "read",
  cam: null as FilmCam | null,
  upcomingScene: null as {
    stage: UpcomingStage; direction: UpcomingDirection; sample: SkySample; interpolated: boolean;
    motion: readonly [SkySample, SkySample, SkySample] | null; motionProgress: number; shotProgress: number;
  } | null,
  hover: null as Hover,
  activeTarget: null as FilmSceneTarget | null,
  ruleScene: false,
  readingRate: 1,
  readingId: null as string | null,
  drawer: false,
  showAspects: true,
  wall: 0,
  visualTime: 0,
  sceneT: 0,
  readingElapsed: 0,
  readingSentence: undefined as number | undefined,
  speechDuration: 0,
  narrationMode: false,
  narrationReady: false,
  narrationError: null as string | null,
  playing: false,
  playbackPaused: false,
  appActive: true,
  sceneBeat: "opening" as SceneBeat,
  sceneBeatAt: 0,
  sceneAspectId: null as string | null,
  sceneAspectIds: [] as string[],
  closingFinished: false,
  muted: false,
  reduced: typeof window !== "undefined" && !!window.matchMedia?.("(prefers-reduced-motion: reduce)").matches,
  fps: 0,
  freeze: false,
};

if (typeof window !== "undefined" && new URLSearchParams(location.search).has("debug")) (window as unknown as { __C: typeof C }).__C = C;

const listeners = new Set<() => void>();
let tick = 0;
export const bump = () => { tick++; listeners.forEach((listener) => listener()); };
const subscribe = (listener: () => void) => { listeners.add(listener); return () => { listeners.delete(listener); }; };
export const useTick = () => useSyncExternalStore(subscribe, () => tick);
