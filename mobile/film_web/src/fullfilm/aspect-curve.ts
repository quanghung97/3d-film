import { CatmullRomCurve3, Vector3 } from "three";
import type { FilmChartPayload } from "../../interactive/src/chart.ts";
import { bodyPos, houseMid } from "../lib/astro.ts";
import { planetKey, type Link } from "./config.ts";

export const curveFor = (link: Link, chart: FilmChartPayload) => {
  const source = chart.bodies.find((body) => planetKey(body.planet) === planetKey(link.from));
  const from = source ? bodyPos(source, chart) : null;
  const to = houseMid(chart, link.to, 44, 0.1);
  if (!from || !to) return null;
  const lift = Math.min(18, 4 + from.distanceTo(to) * 0.22);
  const middle = from.clone().lerp(to, 0.5).add(new Vector3(0, lift, 0)).multiplyScalar(0.92);
  const shoulder = new Vector3(0, lift * 0.25, 0);
  return new CatmullRomCurve3([from, from.clone().lerp(middle, 0.5).add(shoulder), middle, to.clone().lerp(middle, 0.5).add(shoulder), to]);
};

/** Sample the same polyline as the renderer, including its partial last segment. */
export const aspectPoint = (points: readonly Vector3[], progress: number) => {
  const offset = progress * (points.length - 1);
  const index = Math.min(Math.floor(offset), points.length - 2);
  return points[index].clone().lerp(points[index + 1], offset - index);
};
