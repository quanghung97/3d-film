import { type Vector3 } from "three";
import type { FilmChartPayload } from "./chart";
import { bodyPos, lonToVec } from "../../src/lib/astro";
import { aspectLongitudes, type EventAspect } from "./upcoming-events";
import { cameraAspectForFilm } from "./camera_track";
import { aroundPoint, mixCam, type FilmCam } from "./cam";
import { PORTRAIT } from "./layout";

let projected: { chart: FilmChartPayload; aspect: EventAspect; points: Vector3[] } | undefined;

export function upcomingAspectPoints(chart: FilmChartPayload, aspect: EventAspect): Vector3[] | null {
  if (projected?.chart === chart && projected.aspect === aspect) return projected.points;
  const actor = chart.bodies.find(({ id }) => id === aspect.actorBodyId);
  const target = chart.bodies.find(({ id }) => id === aspect.targetBodyId);
  if (actor?.longitudeDeg === undefined || target?.longitudeDeg === undefined) return null;
  const from = bodyPos(actor, chart)!, to = bodyPos(target, chart)!;
  const startRadius = Math.hypot(from.x, from.z), endRadius = Math.hypot(to.x, to.z);
  const longitudes = aspectLongitudes(actor.longitudeDeg, target.longitudeDeg, aspect.targetAngleDeg);
  const points = longitudes.map((longitude, index) => {
    const t = index / (longitudes.length - 1);
    return lonToVec(longitude, startRadius + (endRadius - startRadius) * t, from.y + 5 * Math.sin(Math.PI * t));
  });
  projected = { chart, aspect, points };
  return points;
}

// Each phase starts and ends on an audio timestamp. Reduced motion keeps a
// single wide shot with the entire measured link visible.
export function upcomingAspectCamera(points: Vector3[], elapsed: number, duration: number, reduced: boolean): FilmCam {
  const wide = cameraAspectForFilm(points, 0, PORTRAIT, 2);
  if (reduced) return wide;
  const close = aroundPoint(points[0], -27, 32, 31, 44);
  const time = elapsed / Math.max(duration, 1);
  const ramp = Math.max(0, Math.min(1, (time - 0.08) / 0.17, (0.52 - time) / 0.17));
  return mixCam(wide, close, ramp * ramp * (3 - 2 * ramp));
}
