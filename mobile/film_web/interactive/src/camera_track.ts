import { Box3, Quaternion, Vector3 } from "three";
import type { FilmSceneTarget } from "./chart";
import type { FilmCam } from "./cam";

const UP = new Vector3(0, 1, 0);
const TAU = Math.PI * 2;
const clamp = (value: number, min = 0, max = 1) => Math.max(min, Math.min(max, value));
const lerp = (a: number, b: number, t: number) => a + (b - a) * t;
const smooth = (t: number) => {
  const k = clamp(t);
  return k * k * (3 - 2 * k);
};

export type CameraMove = "orbitL" | "orbitR" | "push" | "crane" | "arc" | "dutch" | "rise" | "slide";

export const CAMERA_ENTRY_SECONDS = 1.5;

const FILM_MOVES: Record<string, readonly CameraMove[]> = {
  SKY: ["orbitL", "crane", "orbitR"],
  ASC: ["orbitL", "crane", "push"],
  PLANET_HOUSE_SIGN: ["arc", "crane", "push"],
  PLANET_NAKSHATRA: ["rise", "orbitR", "push"],
  HOUSE_LORD: ["crane", "orbitL", "arc"],
  PLANET_ASPECT: ["arc", "push", "orbitR"],
};

export const pickCameraVariant = (seed: number, previous?: number) =>
  previous === undefined ? seed % 3 : (previous + 1 + seed % 2) % 3;

export const cameraPacingForScene = (scene: string, variant: number, speechSeconds: number) => {
  const move = FILM_MOVES[scene][variant];
  if (scene === "PLANET_ASPECT") {
    return {
      move,
      aspectAt: speechSeconds >= 6.5 ? Math.min(6, speechSeconds * [0.34, 0.4, 0.46][variant]) : 0,
      pullBackAt: speechSeconds >= 17 ? speechSeconds * 0.72 : undefined,
    };
  }
  if (speechSeconds < 9) return { move };
  const detailAt = Math.min(7, speechSeconds * [0.32, 0.39, 0.44][variant]);
  const pullBackAt = speechSeconds >= 17 ? Math.max(detailAt + 4, speechSeconds * 0.72) : undefined;
  return { move, detailAt, pullBackAt };
};

export type CameraTrackOptions = {
  /** World-space chart target, such as a planet, house marker or aspect midpoint. */
  point: Vector3;
  /** Rendered radius of the focused chart body, in world units. */
  radius?: number;
  /** One of the eight Remotion rest-camera moves. */
  move: CameraMove;
  /** Elapsed time as a fraction of this reading, from zero through one. */
  progress: number;
  /** Shot duration, used to preserve the source's minimum 24-frame macro ramp. */
  durationSeconds?: number;
  /** Portrait framing centers the subject, like the original 9:16 variant. */
  portrait?: boolean;
  /** Camera pose from the preceding shot; the source fly-in follows this real pose. */
  start?: FilmCam;
  /** Continue the live Explore approach when Play is tapped before landing. */
  approach?: FilmCam;
  /** Camera velocity at the cut (world units per second), carried into the fly-in. */
  startVelocity?: Vector3;
  /** Macro entrance and exit window, relative to the shot. */
  macroWindow?: readonly [number, number];
  /** Optional stable yaw origin in degrees for the macro move. */
  macroYaw?: number;
  /** Optional linked points; the camera pulls back to frame the whole aspect path. */
  aspectPoints?: Vector3[];
  /** Aspect-link entrance and exit window, relative to the shot. */
  aspectWindow?: readonly [number, number];
  /** Direct aspect camera blend amount when the caller already owns beat timing. */
  aspectProgress?: number;
  /** Stable value used to vary the macro orbit between chart readings. */
  seed?: number;
  /** Stable reading order, matching the source film's per-shot camera alternation. */
  ordinal?: number;
  /** Reverses the orbit direction for a retrograde reading. */
  retrograde?: boolean;
};

const wrapAngle = (angle: number) => ((angle + Math.PI * 3) % TAU) - Math.PI;
const cylindrical = (point: Vector3) => ({ theta: Math.atan2(point.x, point.z), radius: Math.hypot(point.x, point.z), y: point.y });
const fromCylindrical = (theta: number, radius: number, y: number) => new Vector3(Math.sin(theta) * radius, y, Math.cos(theta) * radius);

const mixCam = (a: FilmCam, b: FilmCam, amount: number): FilmCam => ({
  pos: a.pos.clone().lerp(b.pos, amount),
  look: a.look.clone().lerp(b.look, amount),
  fov: lerp(a.fov, b.fov, amount),
  roll: lerp(a.roll ?? 0, b.roll ?? 0, amount),
});

/** Seconds for a flight between two poses: wide swings around the wheel get more time, so they stay gentle. */
export const cameraFlightSeconds = (from: FilmCam, to: FilmCam, base = CAMERA_ENTRY_SECONDS, max = base * 2.2) => {
  const swing = Math.abs(wrapAngle(cylindrical(to.pos).theta - cylindrical(from.pos).theta)) / Math.PI;
  const travel = Math.max(0, from.pos.distanceTo(to.pos) - 20) / 90;
  return Math.max(base, Math.min(max, base * (1 + swing * 0.9 + travel)));
};

/** Largest outgoing camera speed (world units per second) a flight inherits. */
const MAX_CARRIED_SPEED = 30;

/**
 * Lifted cylindrical flight between shots. With `velocity` (world units per second, the camera's motion just
 * before the cut) the flight keeps that momentum and lets it decay, so a cut never stops the camera dead. The
 * view direction turns with a spherical blend, so the shot never whips sideways on the way to the next subject.
 */
export const cameraFlyArc = (from: FilmCam, to: FilmCam, progress: number, velocity?: Vector3, flightSeconds = CAMERA_ENTRY_SECONDS, destination = to): FilmCam => {
  const raw = clamp(progress);
  // Zero acceleration at both ends keeps the handoff gentle without a mid-flight speed spike.
  const t = raw ** 3 * (10 + raw * (6 * raw - 15));
  const a = cylindrical(from.pos), b = cylindrical(to.pos);
  // Hold the side of the wheel fixed for the flight, even if the moving pose
  // momentarily crosses the opposite meridian.
  const destinationTheta = cylindrical(destination.pos).theta;
  const angle = wrapAngle(destinationTheta - a.theta) + wrapAngle(b.theta - destinationTheta);
  const arc = Math.sin(Math.PI * t);
  const lift = Math.min(22, 5 + Math.abs(angle) * 26);
  const push = Math.min(18, Math.abs(angle) * 20);
  const position = fromCylindrical(
    a.theta + angle * t,
    lerp(a.radius, b.radius, t) + push * arc,
    lerp(a.y, b.y, t) + lift * arc * Math.min(1, from.pos.distanceTo(to.pos) / 30),
  );
  if (velocity && velocity.lengthSq() > 1e-8) {
    // Hermite-carry the outgoing velocity; its offset fades out over the first part of the flight.
    const carried = velocity.clone().clampLength(0, MAX_CARRIED_SPEED).multiplyScalar(flightSeconds);
    position.addScaledVector(carried, raw * (1 - raw) * (1 - raw) * (1 - smooth(raw / 0.6)));
  }
  const distance = lerp(from.pos.distanceTo(from.look), to.pos.distanceTo(to.look), t);
  const fromDirection = from.look.clone().sub(from.pos).normalize();
  const toDirection = to.look.clone().sub(to.pos).normalize();
  const destinationDirection = destination.look.clone().sub(destination.pos).normalize();
  const aimProgress = smooth(raw);
  const direction = slerpDirection(fromDirection, destinationDirection, aimProgress);
  if (destination !== to) {
    const correction = new Quaternion().setFromUnitVectors(destinationDirection, toDirection);
    direction.applyQuaternion(new Quaternion().slerp(correction, aimProgress));
  }
  return { ...mixCam(from, to, t), pos: position, look: position.clone().addScaledVector(direction, distance) };
};

const slerpDirection = (from: Vector3, to: Vector3, t: number) => {
  const dot = clamp(from.dot(to), -1, 1);
  const theta = Math.acos(dot);
  if (theta < 1e-4) return from.clone().lerp(to, t).normalize();
  // Opposite views: rotate through the horizon rather than an arbitrary axis.
  const axis = new Vector3().crossVectors(from, to);
  if (axis.lengthSq() < 1e-8) axis.copy(UP);
  axis.normalize();
  return from.clone().applyAxisAngle(axis, theta * t).normalize();
};

/** Maps dynamic reading targets to the eight camera moves from the Remotion film. */
export const cameraMoveForTarget = (target: FilmSceneTarget, ordinal = 0): CameraMove => {
  const key = (target.bodyId ?? target.id).toLowerCase().replace(/[^a-z]/g, "");
  if (target.kind === "aspect") return "arc";
  if (target.kind === "ascendant") return "orbitL";
  if (target.kind === "house") return (["slide", "crane", "rise", "dutch"] as const)[(Number(target.houseNumber ?? key.replace(/\D/g, "")) + ordinal) % 4] ?? "slide";
  if (target.kind === "period") return (["crane", "rise", "arc", "slide"] as const)[ordinal % 4];
  const planetMoves: Record<string, CameraMove> = {
    sun: "orbitR", moon: "rise", mercury: "push", venus: "orbitL", mars: "dutch",
    jupiter: "slide", saturn: "crane", rahu: "arc", ketu: "orbitR",
    northnode: "arc", southnode: "orbitR", ascendingnode: "arc", descendingnode: "orbitR",
  };
  if (target.kind === "overview") return "orbitL";
  return planetMoves[key] ?? (["orbitL", "orbitR", "push", "crane", "arc", "dutch", "rise", "slide"] as const)[(ordinal + key.length) % 8];
};

/** Recreates `around()` and `restCam()` from the source using a dynamic chart point. */
export const cameraRestForTarget = (
  point: Vector3,
  radius: number,
  move: CameraMove,
  progress: number,
  portrait = true,
): FilmCam => {
  const k = clamp(progress);
  const base = radius > 1.25 ? 8.5 : radius >= 1 ? 9 : 10;
  const orbit = (yawDeg: number, pitchDeg: number, radii: number, fov = 40, side = 0.24, roll = 0): FilmCam => {
    const inward = point.clone().setY(0).normalize().negate();
    if (inward.lengthSq() < 1e-8) inward.set(0, 0, -1);
    const yaw = (yawDeg * Math.PI) / 180;
    const pitch = (pitchDeg * Math.PI) / 180;
    const direction = inward.applyAxisAngle(UP, yaw);
    const right = new Vector3().crossVectors(direction, UP).normalize();
    const distance = Math.max(2.2, radius * radii);
    const pos = point.clone()
      .addScaledVector(direction, distance * Math.cos(pitch))
      .addScaledVector(UP, distance * Math.sin(pitch));
    const look = point.clone().addScaledVector(right, -distance * side * (portrait ? 0 : 1));
    return { pos, look, fov, roll };
  };

  switch (move) {
    case "orbitL": return orbit(24 - 46 * k, 8, base);
    case "orbitR": return orbit(-26 + 48 * k, 10, base);
    case "push": return orbit(-12 + 8 * k, 5, base * (1.25 - 0.45 * k), 40 - 6 * k);
    case "crane": return orbit(12, 34 - 32 * k, base);
    case "arc": return orbit(-55 + 80 * k, 18 - 10 * k, base * 1.15, 44);
    case "dutch": return orbit(18 - 20 * k, 4, base * 0.95, 40, 0.24, 0.16 - 0.08 * k);
    case "rise": return orbit(-8 + 14 * k, -16 + 24 * k, base, 42);
    case "slide": {
      const cam = orbit(0, 6, base);
      const tangent = new Vector3().crossVectors(UP, point.clone().setY(0).normalize());
      if (tangent.lengthSq() > 1e-8) {
        tangent.normalize();
        const offset = (k - 0.5) * base * 0.9 * (portrait ? 0 : 1);
        cam.pos.addScaledVector(tangent, offset);
        cam.look.addScaledVector(tangent, offset * 0.6);
      }
      return cam;
    }
  }
};

/** Close framing from the source MACRO camera, scaled to the current planet radius. */
export const cameraMacroForTarget = (
  point: Vector3,
  radius: number,
  progress: number,
  seed = 0,
  portrait = true,
  retrograde = false,
  yaw0Override?: number,
): FilmCam => {
  const k = clamp(progress);
  const yaw0 = yaw0Override ?? ((Math.trunc(seed) * 37) % 40) - 20;
  const yaw = (yaw0 + (retrograde ? -14 : 14) * k) * (Math.PI / 180);
  const pitch = (6 - 4 * k) * (Math.PI / 180);
  const inward = point.clone().setY(0).normalize().negate();
  if (inward.lengthSq() < 1e-8) inward.set(0, 0, -1);
  const direction = inward.applyAxisAngle(UP, yaw);
  const right = new Vector3().crossVectors(direction, UP).normalize();
  const distance = Math.max(2.2, radius * ((radius > 1.15 ? 4.6 : 2.7) - 0.35 * k));
  const pos = point.clone().addScaledVector(direction, distance * Math.cos(pitch)).addScaledVector(UP, distance * Math.sin(pitch));
  const look = point.clone().addScaledVector(right, -distance * (radius > 1.15 ? 0.2 : 0.14) * (portrait ? 0 : 1));
  return { pos, look, fov: 34 };
};

/** Pulls back to the linked points using the original `linksCam()` composition. */
export const cameraAspectForPoints = (points: Vector3[], progress = 0, portrait = true, ordinal = 0): FilmCam => {
  if (points.length === 0) return { pos: new Vector3(0, 82, 88), look: new Vector3(), fov: 48 };
  const bounds = new Box3().setFromPoints(points);
  const center = bounds.getCenter(new Vector3());
  const size = bounds.getSize(new Vector3()).length();
  const outward = center.clone().setY(0);
  const outwardDirection = outward.lengthSq() < 1 ? new Vector3(0, 0, 1) : outward.normalize();
  const angle = ((Math.abs(Math.trunc(ordinal)) % 2) ? 1 : -1) * (0.3 - 0.25 * clamp(progress));
  const back = outwardDirection.negate().applyAxisAngle(UP, angle);
  const distance = Math.max(20, size * 0.82);
  const pos = center.clone().addScaledVector(back, distance * 0.78).addScaledVector(UP, distance * 0.55);
  const forward = center.clone().sub(pos).normalize();
  const right = new Vector3().crossVectors(forward, UP).normalize();
  const look = center.clone().add(new Vector3(0, 2, 0)).addScaledVector(right, distance * 0.3 * (portrait ? 0 : 1));
  return { pos, look, fov: 50 };
};

/** Angle across the committed link and fit its entire curve above the reading panel. */
export const cameraAspectForFilm = (points: Vector3[], progress: number, portrait: boolean, variant: number): FilmCam => {
  const center = new Box3().setFromPoints(points).getCenter(new Vector3());
  const back = new Vector3().crossVectors(UP, points[points.length - 1].clone().sub(points[0]));
  if (back.lengthSq() < 1) back.set(0, 0, 1);
  if (back.dot(center) > 0) back.negate();
  const k = clamp(progress);
  const angle = [-0.46 + 0.2 * k, 0.12 - 0.16 * k, 0.48 - 0.23 * k][variant];
  const elevation = [0.48, 0.9, 0.65][variant];
  back.normalize().applyAxisAngle(UP, angle).multiplyScalar(Math.cos(elevation)).setY(Math.sin(elevation));
  const forward = back.clone().negate();
  const right = new Vector3().crossVectors(forward, UP).normalize();
  const vertical = new Vector3().crossVectors(right, forward);
  const fov = 48;
  const tan = Math.tan(fov * Math.PI / 360);
  const safeWidth = tan * (portrait ? 0.78 : 1.08);
  const safeHeight = tan * (portrait ? 0.96 : 0.66);
  const distance = Math.max(17, ...points.map((point) => {
    const delta = point.clone().sub(center);
    return Math.max(Math.abs(delta.dot(right)) / safeWidth, Math.abs(delta.dot(vertical)) / safeHeight) - delta.dot(forward);
  })) + lerp(8, 4, k);
  return {
    pos: center.clone().addScaledVector(back, distance),
    look: center.clone().addScaledVector(right, portrait ? 0 : 0.16 * distance),
    fov,
  };
};

export const cameraSkyForFilm = (progress: number, portrait: boolean, variant: number, detail: number): FilmCam => {
  const k = clamp(progress);
  const yaw = [0.5 + 0.38 * k, -0.56 + 0.12 * k, 1.9 - 0.4 * k][variant];
  const pitch = [0.83 + 0.15 * k, 1.35 - 0.43 * k, 0.96 + 0.12 * k][variant];
  const distance = (portrait ? 148 : 124) * (1 - detail * 0.23);
  return { pos: fromCylindrical(yaw, distance * Math.cos(pitch), distance * Math.sin(pitch)), look: new Vector3(), fov: 48 };
};

export const cameraNakshatraForFilm = (
  subject: Vector3, relic: Vector3, radius: number, progress: number, variant: number, detail: number, pullBack: number,
): FilmCam => {
  const k = clamp(progress);
  const look = subject.clone().lerp(relic, lerp(0.46, 0.6, detail));
  const inward = look.clone().setY(0).normalize().negate();
  const tangent = new Vector3().crossVectors(inward, UP);
  const side = relic.clone().sub(subject).dot(tangent) < 0 ? 1 : -1;
  const yaw = side * [35 - 12 * k, 28 + 15 * k, 51 - 8 * k][variant] * Math.PI / 180;
  const pitch = [13 + 6 * k, 34 - 15 * k, 21 - 5 * k][variant] * Math.PI / 180;
  const approach = variant === 2 ? 1 - 0.15 * k : 1;
  const distance = Math.max(13, subject.distanceTo(relic) * 1.87 + radius * 2.1) * approach * (1 - 0.21 * detail + 0.22 * pullBack);
  const pos = look.clone().addScaledVector(inward.applyAxisAngle(UP, yaw), distance * Math.cos(pitch))
    .addScaledVector(UP, distance * Math.sin(pitch));
  return { pos, look, fov: 43 };
};

const blendWindow = (progress: number, window: readonly [number, number], durationSeconds: number) => {
  const ramp = Math.max(0.06, 1 / Math.max(1, durationSeconds));
  const [start, end] = window;
  if (end <= start) return 0;
  const amount = clamp(Math.min(
    (progress - start) / ramp,
    1,
    (end - progress) / ramp,
  ));
  return smooth(amount);
};

/**
 * Full dynamic shot camera: the original move runs continuously, with optional macro and link beats,
 * then flies into the moving shot from the real preceding camera pose over 36 frames (1.5 seconds).
 */
export const cameraTrackForTarget = ({
  point,
  radius = 0.72,
  move,
  progress,
  durationSeconds = 8,
  portrait = true,
  start,
  approach,
  startVelocity,
  macroWindow,
  aspectPoints,
  aspectWindow,
  aspectProgress,
  macroYaw,
  seed = 0,
  ordinal = 0,
  retrograde = false,
}: CameraTrackOptions): FilmCam => {
  const k = clamp(progress);
  const rest = cameraRestForTarget(point, radius, move, k, portrait);
  let target = rest;
  const windowDuration = Math.max(1, durationSeconds);
  if (macroWindow) {
    const macroProgress = clamp((k - macroWindow[0]) / (macroWindow[1] - macroWindow[0]));
    const macro = cameraMacroForTarget(point, radius, macroProgress, seed, portrait, retrograde, macroYaw);
    target = mixCam(target, macro, blendWindow(k, macroWindow, windowDuration));
  }
  if (aspectPoints?.length && (aspectWindow || aspectProgress !== undefined)) {
    const aspect = cameraAspectForPoints(aspectPoints, k, portrait, ordinal);
    const blend = aspectProgress === undefined && aspectWindow
      ? blendWindow(k, aspectWindow, windowDuration)
      : smooth(aspectProgress ?? 0);
    target = mixCam(target, aspect, blend);
  }
  if (!start) return target;
  const destination = cameraRestForTarget(point, radius, move, 0, portrait);
  // A focused reading should orbit its subject, not the centre of the zodiac.
  // Interpolate the camera offset in polar coordinates so opposite views never
  // cut through the planet or lose it halfway through the zoom.
  if (approach || start.look.distanceToSquared(point) < 1e-6) {
    const from = approach ?? start;
    const a = from.pos.clone().sub(from.look);
    const b = target.pos.clone().sub(target.look);
    const initial = start.pos.clone().sub(start.look);
    const bearing = (v: Vector3) => Math.atan2(v.x, v.z);
    const initialTurn = wrapAngle(bearing(destination.pos.clone().sub(destination.look)) - bearing(initial));
    const seconds = Math.min(windowDuration, CAMERA_ENTRY_SECONDS + Math.abs(initialTurn) * 0.4);
    const raw = k * windowDuration / seconds;
    if (raw >= 1) return target;
    const t = smooth(raw);
    const turn = initialTurn + wrapAngle(bearing(b) - bearing(a) - initialTurn);
    const pitch = lerp(Math.asin(clamp(a.y / a.length(), -1, 1)), Math.asin(clamp(b.y / b.length(), -1, 1)), t);
    const distance = lerp(a.length(), b.length(), t);
    const pose = mixCam(from, target, t);
    pose.pos = fromCylindrical(bearing(a) + turn * t, distance * Math.cos(pitch), distance * Math.sin(pitch)).add(pose.look);
    return pose;
  }
  const flightSeconds = Math.min(cameraFlightSeconds(start, destination), Math.max(CAMERA_ENTRY_SECONDS, windowDuration * 0.35));
  const flightDuration = Math.min(1, flightSeconds / windowDuration);
  if (k >= flightDuration) return target;
  return cameraFlyArc(start, target, k / flightDuration, startVelocity, flightSeconds, destination);
};

/** Two-body slide used by the original twin-planet and node-axis shots. */
export const cameraTwinForTargets = (
  first: Vector3,
  second: Vector3,
  radius: number,
  move: CameraMove,
  progress: number,
  window: readonly [number, number] = [0.3, 0.46],
  portrait = true,
): FilmCam => {
  const k = clamp(progress);
  const a = cameraRestForTarget(first, radius, move, k, portrait);
  const b = cameraRestForTarget(second, radius, move, k, portrait);
  return mixCam(a, b, smooth(clamp((k - window[0]) / (window[1] - window[0]))));
};
