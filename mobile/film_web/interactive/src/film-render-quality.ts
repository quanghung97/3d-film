export const FILM_RENDER_SETTLE_SECONDS = 2;

/** Keep adaptive resolution in sync with the Canvas's actual device-pixel ratio. */
export function adaptFilmPixelRatio(
  current: number,
  device: number,
  fps: number,
  dt: number,
  timing: { low: number; high: number; restoreAfter: number },
  opening = false,
) {
  const preferred = Math.min(2, Math.max(1, device));
  const elapsed = Math.min(dt, 0.1);
  // Hold the smaller framebuffer through the opening cut or renderer startup.
  // After the scene settles, try the preferred resolution again even on a
  // 30 Hz display. Ordinary adaptive quality takes over from that point.
  if (opening) {
    timing.restoreAfter = FILM_RENDER_SETTLE_SECONDS;
    timing.low = timing.high = 0;
    return Math.min(current, preferred, 1.5);
  }
  if (timing.restoreAfter > 0) {
    timing.restoreAfter = Math.max(0, timing.restoreAfter - elapsed);
    timing.low = timing.high = 0;
    return timing.restoreAfter > 0 ? Math.min(current, preferred) : preferred;
  }
  if (current > preferred) {
    timing.low = timing.high = 0;
    return preferred;
  }
  const minimum = Math.min(1.5, preferred);
  timing.low = current > minimum && fps > 0 && fps < 28 ? timing.low + elapsed : 0;
  timing.high = current < preferred && fps >= 48 ? timing.high + elapsed : 0;
  if (timing.low >= 2) {
    timing.low = 0;
    return minimum;
  }
  if (timing.high >= 4) {
    timing.high = 0;
    return preferred;
  }
  return current;
}
