const requested = typeof location === "undefined" ? null : new URLSearchParams(location.search).get("layout");
export const RECOVERY_MODE = typeof location !== "undefined" &&
  new URLSearchParams(location.search).get("recovery") === "1";

export const PORTRAIT = requested
  ? requested === "portrait" || requested === "916"
  : typeof window !== "undefined" && window.innerHeight > window.innerWidth;
export const W = PORTRAIT ? 1080 : 1920;
export const H = PORTRAIT ? 1920 : 1080;
export type FilmCameraFrame = { lift: number; zoom: number };
export type FilmViewport = { width: number; height: number; scale: number; cameraFrame: FilmCameraFrame };

export const CENTERED_CAMERA_FRAME: FilmCameraFrame = { lift: 0, zoom: 1 };

// Measured from the default overview orbit at zoom 1, in multiples of the stage width: the projected wheel's
// height, and how far its visual centre sits below the optical centre (the tilted near half projects larger).
const OVERVIEW_WHEEL_HEIGHT = 0.644;
const OVERVIEW_WHEEL_DROP = 0.095;

/** Centre the overview wheel in the clear space between the header and the dock, shrinking it only to fit. */
export function fitFilmCameraFrame(width: number, height: number, headerBottom: number, dockTop: number): FilmCameraFrame {
  const clearHeight = Math.max(dockTop - headerBottom, height * 0.18);
  const available = clearHeight * 0.88;
  const zoom = Math.min(1, available / (width * OVERVIEW_WHEEL_HEIGHT));
  const optical = (headerBottom + headerBottom + clearHeight) / 2 - width * OVERVIEW_WHEEL_DROP * zoom;
  return { lift: 1 - 2 * optical / height, zoom };
}

export const FRAMING = {
  side: PORTRAIT ? 0 : 1,
  tan: PORTRAIT ? 2.15 : 1,
  lift: PORTRAIT ? 0.42 : 0,
};
