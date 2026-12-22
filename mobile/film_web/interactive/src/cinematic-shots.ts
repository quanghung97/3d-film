import { Vector3 } from "three";
import type { FilmCam } from "./cam.ts";
import type { FilmChartPayload } from "./chart.ts";
import type { FilmReading } from "./content.ts";
import {
  cameraAspectForFilm, cameraExteriorForReading, cameraNakshatraForFilm,
} from "./camera_track.ts";
import {
  ascendantLongitude, BODY_RADII, bodyLongitude, bodyPos, HOUSE_GLYPH_RADIUS, HOUSE_MARKER_RADIUS,
  lonToVec, LIFT, SATURN_RING_SCALE, SIGN_ART_SCALE, signIndex, ZODIAC_GYRO_RADIUS, ZODIAC_OUTER_RADIUS,
} from "../../src/lib/astro.ts";
import { planetKey } from "../../src/fullfilm/config.ts";
import { NAKSHATRA_RELIC_SCALE, nakshatraRelicPosition } from "./nakshatra-relic-geometry.ts";
import { aspectCurve, focusPointForTarget } from "./project.ts";

const UP = new Vector3(0, 1, 0);
const radians = Math.PI / 180;
const outward = (point: Vector3) => point.clone().setY(0).normalize();
const ease = (progress: number) => {
  const k = Math.max(0, Math.min(1, progress));
  return k * k * (3 - 2 * k);
};

export type ShotKind =
  | "overhead" | "wheel-orbit" | "crane"
  | "house-exterior" | "house-insert" | "sign-insert" | "ring-glide"
  | "planet-orbit" | "portrait" | "foreground" | "two-shot"
  | "mansion-pair" | "mansion-reveal" | "relic-detail"
  | "aspect-wide" | "aspect-track" | "aspect-receiver";

export type CinematicShot = {
  kind: ShotKind;
  beat: "wide" | "entry" | "macro" | "aspect";
  camera: (progress: number) => FilmCam;
};

export type CameraSubject = { point: Vector3; radius: number };
type Sphere = CameraSubject;
type ChartBody = FilmChartPayload["bodies"][number];
type BodySubject = Sphere & { body: ChartBody; bodyRadius: number };
export type AspectPath = { id: string; points: Vector3[] };

export const backAt = (direction: Vector3, yaw: number, pitch: number) =>
  direction.clone().applyAxisAngle(UP, yaw * radians).multiplyScalar(Math.cos(pitch * radians)).setY(Math.sin(pitch * radians));

/** Fit the actual silhouettes, including Saturn's rings, within the reading stage. */
export const framed = (
  look: Vector3, back: Vector3, fov: number, minimum: number, subjects: readonly Sphere[], portrait: boolean,
  offset = portrait ? 0 : 0.16,
): FilmCam => {
  const right = new Vector3().crossVectors(UP, back).normalize();
  const vertical = new Vector3().crossVectors(back, right);
  const tan = Math.tan(fov * radians / 2);
  // Landscape captions occupy the lower right of the stage. Keep the main
  // composition to their left while reserving space for the silhouette.
  const width = portrait ? tan * 0.94 : tan * 1.6 - Math.abs(offset);
  const height = tan * (portrait ? 1.06 : 0.78);
  const distance = Math.max(minimum, ...subjects.map(({ point, radius }) => {
    const delta = point.clone().sub(look);
    return delta.dot(back) + radius + Math.max(
      (Math.abs(delta.dot(right)) + radius) / width,
      (Math.abs(delta.dot(vertical)) + radius) / height,
    );
  }));
  return {
    pos: look.clone().addScaledVector(back, distance),
    look: look.clone().addScaledVector(right, distance * offset)
      .addScaledVector(vertical, portrait || offset === 0 ? 0 : -distance * 0.045),
    fov,
  };
};

const bodySubjects = (chart: FilmChartPayload): BodySubject[] => chart.bodies.flatMap((body) => {
  const point = bodyPos(body, chart);
  const planet = planetKey(body.planet);
  const bodyRadius = BODY_RADII[planet] ?? 0.72;
  return point ? [{ point, body, bodyRadius, radius: bodyRadius * (planet === "Saturn" ? SATURN_RING_SCALE : 1) }] : [];
});

export const aspectPathsFor = (chart: FilmChartPayload, ids: readonly string[]): AspectPath[] =>
  ids.flatMap((id) => {
    const aspect = chart.aspects?.find((candidate) => candidate.id === id);
    const points = aspect && aspectCurve(aspect, chart)?.getSpacedPoints(32);
    return points?.length ? [{ id, points }] : [];
  });

const bodyForReading = (reading: FilmReading, chart: FilmChartPayload) => {
  const { target } = reading;
  const aspect = target.kind === "aspect" ? chart.aspects?.find(({ id }) => id === target.id) : undefined;
  return chart.bodies.find((body) =>
    body.id === (target.bodyId ?? (target.kind === "body" ? target.id : undefined)) ||
    aspect && planetKey(body.planet) === planetKey(aspect.sourcePlanet));
};

export const cameraSubjectForReading = (reading: FilmReading, chart: FilmChartPayload) => {
  if (reading.target.kind === "overview") return new Vector3();
  const body = bodyForReading(reading, chart);
  if (body && reading.target.kind === "aspect") return bodyPos(body, chart);
  return focusPointForTarget(reading.target, chart);
};

const sameSector = (a: ChartBody, b: ChartBody, chart: FilmChartPayload) =>
  chart.birthTimeVerified && a.houseNumber !== undefined && b.houseNumber !== undefined
    ? a.houseNumber === b.houseNumber : signIndex(a.sign) !== null && signIndex(a.sign) === signIndex(b.sign);

/** A nearby body can supply parallax only while the narrated planet stays clear of its silhouette. */
export const foregroundCamera = (subject: Sphere, bodies: readonly Sphere[], side: number, portrait: boolean, neighbor?: Sphere) => {
  const candidates = bodies.filter((body) => body !== subject && (!neighbor || neighbor === body) && body.point.distanceTo(subject.point) < 32)
    .sort((a, b) => a.point.distanceTo(subject.point) - b.point.distanceTo(subject.point));
  for (const neighbor of candidates) {
    const direction = subject.point.clone().sub(neighbor.point).setY(0).normalize();
    const tangent = new Vector3().crossVectors(UP, direction).normalize();
    if (direction.lengthSq() < 0.9) continue;
    const standOff = Math.max(6, neighbor.radius * 3.2);
    const distance = neighbor.point.distanceTo(subject.point) + standOff;
    const camera = (k: number): FilmCam => ({
      pos: neighbor.point.clone().addScaledVector(direction, -standOff * (1.15 - k * 0.15))
        .addScaledVector(tangent, side * (neighbor.radius * 1.7 + 1.8 + k * 2.1))
        .addScaledVector(UP, Math.max(neighbor.radius * 2.5, distance * 0.38) + k * 1.6),
      look: subject.point.clone().lerp(neighbor.point, 0.06),
      fov: 40,
    });
    const safe = [0, 0.5, 1].every((k) => {
      const cam = camera(k);
      const forward = cam.look.clone().sub(cam.pos).normalize();
      const right = new Vector3().crossVectors(forward, UP).normalize();
      const vertical = new Vector3().crossVectors(right, forward);
      const project = ({ point, radius }: Sphere) => {
        const delta = point.clone().sub(cam.pos);
        const depth = delta.dot(forward);
        return { x: delta.dot(right) / depth, y: delta.dot(vertical) / depth, r: radius / (depth - radius), depth };
      };
      const main = project(subject), front = project(neighbor);
      const tan = Math.tan(cam.fov * radians / 2);
      return front.depth > neighbor.radius && front.depth < main.depth
        && Math.abs(front.x) < tan * (portrait ? 1.12 : 1.65) + front.r * 0.4
        && Math.abs(front.y) < tan * (portrait ? 1.4 : 0.9) + front.r * 0.4
        && Math.hypot(main.x - front.x, main.y - front.y) > main.r + front.r
        && bodies.every((other) => {
          if (other === subject || other === neighbor) return true;
          const disc = project(other);
          return disc.depth <= 0 || disc.depth >= main.depth || Math.hypot(main.x - disc.x, main.y - disc.y) > main.r + disc.r;
        });
    });
    if (safe) return camera;
  }
};

export const wheelComposition = (kind: "overhead" | "wheel-orbit" | "crane", k: number, portrait: boolean, seed: number) => {
  const ring = Array.from({ length: 24 }, (_, i) => ({ point: lonToVec(i * 15, ZODIAC_GYRO_RADIUS), radius: 0 }));
  const direction = lonToVec(seed % 360, 1), side = seed % 2 ? 1 : -1;
  const wide = (yaw: number, pitch: number, distance: number, fov: number) =>
    framed(new Vector3(), backAt(direction, yaw, pitch), fov, distance, ring, portrait, 0);
  if (kind === "overhead") return wide(side * 19 * k, 80 - 3 * k, portrait ? 172 : 188, 51);
  if (kind === "wheel-orbit") return wide(side * (8 + 40 * k), 39 + 6 * k, portrait ? 155 : 145, 54);
  return wide(side * (32 - 16 * k), 43 + 30 * k, portrait ? 161 : 173, 54);
};

export const planetComposition = (
  kind: "planet-orbit" | "portrait", subject: Sphere, radius: number, k: number, portrait: boolean, seed: number,
  crowded = false, retrograde = false, inwardPortrait = false,
) => {
  const direction = outward(subject.point);
  const side = seed % 2 ? 1 : -1, variant = Math.floor(seed / 2) % 3;
  const turn = retrograde ? -side : side;
  if (kind === "planet-orbit") {
    return framed(subject.point, backAt(direction, 180 + turn * (34 - 42 * k), crowded ? 45 : 29 + 7 * k),
      41, Math.max(5, radius * (10.5 - 1.8 * k)), [subject], portrait);
  }
  // The Moon phase can retain the Earth-facing hemisphere while the lens moves.
  const yaw = inwardPortrait ? 180 + side * (21 - 12 * k)
    : side * (variant === 0 ? 27 + 10 * k : variant === 1 ? 145 - 12 * k : 55 - 13 * k);
  return framed(subject.point, backAt(direction, yaw, (crowded ? 54 : 29 + variant * 8) + 4 * k),
    36, Math.max(2.8, radius * (5.8 - 0.65 * k)), [subject], portrait, portrait ? side * 0.045 : 0.16 + side * 0.027);
};

export const pairFacing = (first: Sphere, second: Sphere) => {
  const center = first.point.clone().lerp(second.point, 0.5);
  const back = new Vector3().crossVectors(UP, second.point.clone().sub(first.point)).normalize();
  if (back.lengthSq() < 1e-6) back.copy(outward(center));
  if (back.dot(center) < 0) back.negate();
  return back;
};

export const pairedComposition = (first: Sphere, second: Sphere, k: number, portrait: boolean, seed: number, context: Sphere[] = [], facing = pairFacing(first, second)) => {
  const center = first.point.clone().lerp(second.point, 0.5);
  const side = seed % 2 ? 1 : -1;
  return framed(center, backAt(facing, side * (12 - 25 * k), 34 + 8 * k), 42, 18 - 2 * k, [first, second, ...context], portrait);
};

export const ringGlideComposition = (look: Vector3, direction: Vector3, subjects: Sphere[], k: number, portrait: boolean, seed: number) =>
  framed(look, backAt(direction, (seed % 2 ? 1 : -1) * (98 - 32 * k), 23 + 9 * k), 44, 43 - 4 * k, subjects, portrait);

export const exteriorComposition = (look: Vector3, k: number, seed: number): FilmCam => {
  const side = seed % 2 ? 1 : -1;
  const exterior = cameraExteriorForReading({ pos: look.clone().addScaledVector(outward(look), 50), look, fov: 52 }, side);
  return { ...exterior, pos: exterior.pos.clone().sub(exterior.look).applyAxisAngle(UP, -side * 9 * k * radians)
    .multiplyScalar(1 + 0.07 * k).add(exterior.look) };
};

export const signDetailComposition = (direction: Vector3, k: number, portrait: boolean, seed: number) => {
  const glyph = direction.clone().multiplyScalar(HOUSE_GLYPH_RADIUS).setY(0.05);
  return framed(glyph, backAt(direction, (seed % 2 ? 1 : -1) * (32 - 22 * k), 49 + Math.floor(seed / 2) % 3 * 8),
    40, 20 - 3 * k, [{ point: glyph, radius: SIGN_ART_SCALE * 0.6 }], portrait);
};

export const aspectTrackComposition = (points: Vector3[], k: number, seed: number): FilmCam => {
  const last = points.length - 1;
  const along = (fraction: number) => {
    const index = Math.min(last - 1, Math.floor(fraction * last));
    return points[index].clone().lerp(points[index + 1], fraction * last - index);
  };
  const origin = along(0.02 + 0.62 * k);
  const look = along(0.29 + 0.68 * k);
  const forward = look.clone().sub(origin).setY(0).normalize();
  const pos = origin.clone().addScaledVector(forward, -16)
    .addScaledVector(new Vector3().crossVectors(forward, UP), (seed % 2 ? 1 : -1) * 12);
  // Long signed aspects need more elevation than a short cross-house link.
  const height = Math.hypot(pos.x - look.x, pos.z - look.z) * Math.tan(22 * radians);
  pos.y = Math.max(pos.y + 24, look.y + height);
  return {
    pos, look, fov: 46,
  };
};

export const aspectReceiverComposition = (points: Vector3[], k: number, portrait: boolean, seed: number) => {
  const last = points.length - 1, receiver = points[last];
  const back = receiver.clone().sub(points[Math.floor(last * 0.7)]).setY(0).normalize();
  return framed(receiver.clone().lerp(points[Math.floor(last * 0.78)], 0.25),
    backAt(back.lengthSq() ? back : outward(receiver), (seed % 2 ? 1 : -1) * (35 - 18 * k), 40 + 5 * k),
    47, 31 - 3 * k, points.slice(Math.floor(last * 0.7)).map((point) => ({ point, radius: 1 })), portrait);
};

/** Independent compositions, built only from positions present in the chart. */
export const cinematicShotsFor = (
  reading: FilmReading, chart: FilmChartPayload, portrait: boolean, seed: number,
  paths = aspectPathsFor(chart, reading.target.kind === "aspect" ? [reading.target.id] : []),
): CinematicShot[] => {
  const point = cameraSubjectForReading(reading, chart);
  if (!point) return [];
  const { target } = reading;
  const side = seed % 2 ? 1 : -1;
  const variant = Math.floor(seed / 2) % 3;
  const shots: CinematicShot[] = [];
  const add = (kind: ShotKind, beat: CinematicShot["beat"], camera: CinematicShot["camera"]) =>
    shots.push({ kind, beat, camera: (k) => camera(ease(k)) });

  if (target.kind === "overview") {
    for (const kind of ["overhead", "wheel-orbit", "crane"] as const) {
      add(kind, "wide", (k) => wheelComposition(kind, k, portrait, seed));
    }
    return shots;
  }

  const sector = outward(point);
  if (target.kind === "nakshatra") {
    // The models face the outside of the wheel. Each approach retains the relic as
    // its eyeline while varying height, direction and the amount of parallax.
    const relic = [{ point, radius: NAKSHATRA_RELIC_SCALE * 0.52 }];
    add("mansion-reveal", "entry", (k) =>
      framed(point, backAt(sector, side * (45 - 20 * k), 24 + variant * 8), 42, 25 - 3 * k, relic, portrait));
    add("ring-glide", "entry", (k) =>
      framed(point, backAt(sector, side * (10 + 38 * k), 43 + variant * 7 - 7 * k), 41, 20 - 2 * k, relic, portrait));
    add("relic-detail", "macro", (k) =>
      framed(point, backAt(sector, -side * (24 - 12 * k), 23 + variant * 9), 38, 16 - 1.5 * k, relic, portrait));
    return shots;
  }

  const bodies = bodySubjects(chart);
  const body = bodyForReading(reading, chart);
  const subject = bodies.find((candidate) => candidate.body === body);
  const subjectBounds: Sphere[] = subject ? [subject] : [{ point, radius: target.kind === "ascendant" ? 1 : 0.75 }];
  const houseNumber = target.houseNumber ?? body?.houseNumber;
  const house = chart.birthTimeVerified ? chart.houses?.find(({ number }) => number === houseNumber) : undefined;
  const sign = target.kind === "sign" ? Number(target.id) - 1 : signIndex(house?.sign);
  const houseDirection = sign === null ? sector : lonToVec(sign * 30 + 15, 1);
  const houseCenter = houseDirection.clone().multiplyScalar((HOUSE_MARKER_RADIUS + ZODIAC_OUTER_RADIUS) / 2).setY(LIFT);
  add("house-exterior", "entry", (k) => exteriorComposition(houseCenter, k, seed));
  if (sign !== null && target.kind !== "sign") {
    const marker = houseDirection.clone().multiplyScalar(HOUSE_MARKER_RADIUS).setY(0.04);
    const glyph = houseDirection.clone().multiplyScalar(HOUSE_GLYPH_RADIUS).setY(0.2);
    const look = marker.clone().lerp(glyph, 0.51);
    add("house-insert", "entry", (k) => framed(look, backAt(houseDirection, side * (30 - 20 * k), 58 + 7 * k), 40, 22 - 2 * k,
      [{ point: marker, radius: 2 }, { point: glyph, radius: SIGN_ART_SCALE * 0.5 }], portrait));
  }
  if (target.kind === "sign") add("sign-insert", "entry", (k) => signDetailComposition(houseDirection, k, portrait, seed));
  const glideLook = houseCenter.clone().lerp(point, 0.28);
  add("ring-glide", "entry", (k) => ringGlideComposition(glideLook, houseDirection, subjectBounds, k, portrait, seed));

  if (subject) {
    // A close shot keeps the real planet, including its rings, comfortably within the lens.
    // Steeper diagonals clear other members of crowded conjunctions.
    const crowded = bodies.some((other) => other !== subject && other.point.distanceTo(point) < subject.radius + other.radius + 6);
    const retrograde = body?.motion === "retrograde" || /retrograde/i.test(body?.statusCategory ?? body?.status ?? "");
    add("planet-orbit", "entry", (k) => planetComposition("planet-orbit", subject, subject.bodyRadius, k, portrait, seed, crowded, retrograde));
    add("portrait", "macro", (k) => planetComposition("portrait", subject, subject.bodyRadius, k, portrait, seed, crowded));
    const foreground = foregroundCamera(subject, bodies, side, portrait) ?? foregroundCamera(subject, bodies, -side, portrait);
    if (foreground) add("foreground", "entry", foreground);
  }
  const companions = bodies.filter((candidate) => subject
    ? candidate !== subject && sameSector(subject.body, candidate.body, chart)
    : sign !== null && signIndex(candidate.body.sign) === sign);
  const pair = subject
    ? [subject, ...companions.sort((a, b) => a.point.distanceTo(point) - b.point.distanceTo(point)).slice(0, 1)]
    : companions.slice(0, 2);
  // The two chart nodes are also a real pair even in opposite signs.
  const node = subject && planetKey(subject.body.planet);
  if (!reading.ruleScene && pair.length === 1 && (node === "North Node" || node === "South Node")) {
    const opposite = bodies.find(({ body }) => planetKey(body.planet) === (node === "North Node" ? "South Node" : "North Node"));
    if (opposite) pair.push(opposite);
  }
  if (pair.length === 2 && pair[0].point.distanceTo(pair[1].point) > 0.5) {
    add("two-shot", "entry", (k) => pairedComposition(pair[0], pair[1], k, portrait, seed));
  }

  const longitude = target.kind === "ascendant" ? ascendantLongitude(chart)
    : target.focusNakshatra && body ? bodyLongitude(body) : null;
  if (longitude !== null) {
    const relic = nakshatraRelicPosition(longitude);
    const relicBounds = [...subjectBounds, { point: relic, radius: NAKSHATRA_RELIC_SCALE * 0.55 }];
    const center = point.clone().lerp(relic, 0.49);
    // The inward and exterior views reveal the constellation from different sides of its orbit.
    add("mansion-pair", "entry", (k) => {
      const pose = cameraNakshatraForFilm(point, relic, subject?.bodyRadius ?? 1, k, variant, 0.16, 0);
      const back = pose.pos.clone().sub(pose.look);
      return framed(pose.look, back.clone().normalize(), pose.fov, back.length(), relicBounds, portrait);
    });
    add("mansion-reveal", "entry", (k) => framed(center, backAt(outward(center), side * (45 - 18 * k), 39 - 7 * k),
      44, 25 - 3 * k, relicBounds, portrait));
    add("relic-detail", "macro", (k) => framed(relic, backAt(outward(relic), -side * (32 - 18 * k), 31 + variant * 8),
      38, 17 - 2 * k, [{ point: relic, radius: NAKSHATRA_RELIC_SCALE * 0.66 }], portrait));
  }

  const allPoints = paths.flatMap(({ points }) => points);
  if (allPoints.length > 1) {
    add("aspect-wide", "aspect", (k) => cameraAspectForFilm(allPoints, k, portrait, variant));
    // Track an actual arc in its source-to-receiver direction. Multi-link scenes keep
    // the whole network visible rather than inventing a path between unrelated arcs.
    if (paths.length === 1) {
      const points = paths[0].points;
      add("aspect-track", "aspect", (k) => aspectTrackComposition(points, k, seed));
      add("aspect-receiver", "aspect", (k) => aspectReceiverComposition(points, k, portrait, seed));
    }
  }
  return shots;
};
