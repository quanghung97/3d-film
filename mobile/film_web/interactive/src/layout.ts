const requested = typeof location === "undefined" ? null : new URLSearchParams(location.search).get("layout");

export const PORTRAIT = requested
  ? requested === "portrait" || requested === "916"
  : typeof window !== "undefined" && window.innerHeight > window.innerWidth;
export const W = PORTRAIT ? 1080 : 1920;
export const H = PORTRAIT ? 1920 : 1080;
export type FilmCameraFrame = { lift: number; zoom: number };
export type FilmViewport = { width: number; height: number; scale: number; cameraFrame: FilmCameraFrame };

export const CENTERED_CAMERA_FRAME: FilmCameraFrame = { lift: 0, zoom: 1 };

export function fitFilmCameraFrame(width: number, height: number, headerBottom: number, dockTop: number): FilmCameraFrame {
  const clearHeight = Math.max(dockTop - headerBottom, height * 0.18);
  // A wide wheel is about four fifths as tall as the portrait stage is wide.
  const wheelHeight = width * 0.8;
  const overlap = Math.min(wheelHeight * 0.1, clearHeight / 9);
  const frameHeight = clearHeight + overlap;
  // The nearer half of the tilted wheel projects larger, so aim slightly above the midpoint.
  const center = headerBottom + frameHeight * 0.46;
  return { lift: 1 - 2 * center / height, zoom: Math.min(1, frameHeight / wheelHeight) };
}

export const FRAMING = {
  side: PORTRAIT ? 0 : 1,
  tan: PORTRAIT ? 2.15 : 1,
  lift: PORTRAIT ? 0.42 : 0,
};
