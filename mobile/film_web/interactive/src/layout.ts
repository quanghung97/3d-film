const requested = typeof location === "undefined" ? null : new URLSearchParams(location.search).get("layout");

export const PORTRAIT = requested
  ? requested === "portrait" || requested === "916"
  : typeof window !== "undefined" && window.innerHeight > window.innerWidth;
export const W = PORTRAIT ? 1080 : 1920;
export const H = PORTRAIT ? 1920 : 1080;
export type FilmViewport = { width: number; height: number; cameraLift: number };

export const FRAMING = {
  side: PORTRAIT ? 0 : 1,
  tan: PORTRAIT ? 2.15 : 1,
  lift: PORTRAIT ? 0.42 : 0,
};
