/** Keep adaptive resolution in sync with the Canvas's actual device-pixel ratio. */
export function adaptFilmPixelRatio(
  current: number,
  device: number,
  fps: number,
  dt: number,
  timing: { low: number; high: number },
) {
  const preferred = Math.min(2, Math.max(1, device));
  if (current > preferred) {
    timing.low = timing.high = 0;
    return preferred;
  }
  const minimum = Math.min(1.5, preferred);
  const elapsed = Math.min(dt, 0.1);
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
