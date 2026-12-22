import { Easing } from "remotion";
import { Vector3 } from "three";
import { ZODIAC_GYRO_RADIUS } from "../../src/lib/astro.ts";
import { cameraReadingFlight, cameraReadingFlightSeconds, needsExteriorReadingFlight } from "./camera_track.ts";
import { FRAMING, H, PORTRAIT, W, type FilmCameraFrame } from "./layout.ts";

const UP = new Vector3(0, 1, 0);
const DEFAULT_SIDE = 0.2 * FRAMING.side;
const MIN_FOCUS_DISTANCE = 24;

export type FilmCam = { pos: Vector3; look: Vector3; fov: number; roll?: number };
export const cloneCam = (cam: FilmCam): FilmCam => ({ pos: cam.pos.clone(), look: cam.look.clone(), fov: cam.fov, roll: cam.roll ?? 0 });
export const mixCam = (a: FilmCam, b: FilmCam, k: number): FilmCam => ({
  pos: a.pos.clone().lerp(b.pos, k),
  look: a.look.clone().lerp(b.look, k),
  fov: a.fov + (b.fov - a.fov) * k,
  roll: (a.roll ?? 0) + ((b.roll ?? 0) - (a.roll ?? 0)) * k,
});

export const clampN = (value: number, min: number, max: number) => Math.max(min, Math.min(max, value));
const ease = Easing.bezier(0.45, 0, 0.25, 1);
const cyl = (value: Vector3) => ({ theta: Math.atan2(value.x, value.z), radius: Math.hypot(value.x, value.z), y: value.y });
const fromCyl = (theta: number, radius: number, y: number) => new Vector3(Math.sin(theta) * radius, y, Math.cos(theta) * radius);

/** Interpolate between two chart-directed camera poses with a gentle orbital arc. */
export const flyCam = (a: FilmCam, b: FilmCam, progress: number): FilmCam => {
  const t = ease(clampN(progress, 0, 1));
  const A = cyl(a.pos), B = cyl(b.pos);
  let angle = B.theta - A.theta;
  angle = ((angle + Math.PI * 3) % (Math.PI * 2)) - Math.PI;
  const arc = Math.sin(t * Math.PI);
  const cam = mixCam(a, b, t);
  cam.pos = fromCyl(
    A.theta + angle * t,
    A.radius + (B.radius - A.radius) * t + Math.min(18, Math.abs(angle) * 20) * arc,
    A.y + (B.y - A.y) * t + Math.min(22, 5 + Math.abs(angle) * 26) * Math.min(1, a.pos.distanceTo(b.pos) / 30) * arc,
  );
  return cam;
};

/** Camera focus around a supplied chart point, independent of a particular chart. */
export const aroundPoint = (point: Vector3, yawDeg: number, pitchDeg: number, distance: number, fov = 40): FilmCam => {
  const inward = point.clone().setY(0).normalize().negate();
  const yaw = (yawDeg * Math.PI) / 180, pitch = (pitchDeg * Math.PI) / 180;
  const direction = inward.applyAxisAngle(UP, yaw);
  const right = new Vector3().crossVectors(direction, UP).normalize();
  const pos = point.clone().addScaledVector(direction, distance * Math.cos(pitch)).addScaledVector(UP, distance * Math.sin(pitch));
  return { pos, look: point.clone().addScaledVector(right, -distance * 0.18 * FRAMING.side), fov };
};

/** Explore orbit shared by every chart. */
export class Orbit {
  // Preserve the overview's framing as the outer ring grows from its original radius of 65.
  static DIST = (PORTRAIT ? 150 : 118) * ZODIAC_GYRO_RADIUS / 65;
  static MIN = 46;
  static MAX = PORTRAIT ? 230 : 175;
  /** Lowest overview pitch: keeps the projected wheel at least about half as tall as it is wide. */
  static OVERVIEW_MIN_PITCH = PORTRAIT ? 0.6 : 0.5;

  yaw = 0.55;
  pitch = PORTRAIT ? 0.82 : 0.95;
  dist = Orbit.DIST;
  fov = 48;
  preserveFov = false;
  minDistance = Orbit.MIN;
  roll = 0;
  goalRoll = 0;
  target = new Vector3();
  targetGoal = new Vector3();
  goal = { yaw: this.yaw, pitch: this.pitch, dist: this.dist };
  side = DEFAULT_SIDE;
  auto = true;
  private followedBody: string | null = null;
  move: {
    from: { yaw: number; pitch: number; dist: number; roll: number; target: Vector3 };
    to: { yaw: number; pitch: number; dist: number; roll: number; target: Vector3 };
    elapsed: number;
    duration: number;
    yawDelta: number;
    bend: number;
    exterior?: { from: FilmCam; to: FilmCam };
  } | null = null;

  private cameraPose(yaw: number, pitch: number, dist: number, target: Vector3, roll: number, fov = this.fov): FilmCam {
    const pos = fromCyl(yaw, dist * Math.cos(pitch), dist * Math.sin(pitch)).add(target);
    const forward = target.clone().sub(pos).normalize();
    const right = new Vector3().crossVectors(forward, UP).normalize();
    return { pos, look: target.clone().addScaledVector(right, dist * this.side), fov, roll };
  }

  adopt(cam: FilmCam, preserveDistance = false) {
    this.followedBody = null;
    const right = new Vector3().subVectors(cam.look, cam.pos).normalize().cross(UP).normalize();
    const offset = cam.pos.clone().sub(cam.look);
    const distance = offset.length();
    this.side = preserveDistance ? 0 : DEFAULT_SIDE;
    this.target.copy(cam.look);
    if (!preserveDistance) this.target.addScaledVector(right, -distance * this.side * 0.5);
    this.targetGoal.copy(this.target);
    const orbit = cam.pos.clone().sub(this.target);
    this.dist = orbit.length();
    this.yaw = Math.atan2(orbit.x, orbit.z);
    this.pitch = Math.asin(clampN(orbit.y / Math.max(1e-3, this.dist), -1, 1));
    this.fov = cam.fov;
    this.preserveFov = preserveDistance;
    this.roll = cam.roll ?? 0;
    this.goalRoll = this.roll;
    this.minDistance = preserveDistance ? 2.2 : Orbit.MIN;
    const targetDistance = preserveDistance ? this.dist : Math.max(this.dist, Orbit.DIST * 0.82);
    this.goal = { yaw: this.yaw, pitch: clampN(this.pitch, preserveDistance ? 0.12 : 0.35, preserveDistance ? 1.5 : 1.35), dist: clampN(targetDistance, this.minDistance, Orbit.MAX) };
    this.move = null;
  }

  /**
   * Lowest pitch for a camera distance. Close shots may skim the wheel; a wide view stays high enough that the
   * whole wheel reads as a ring instead of a flat sliver tipping toward the viewer.
   */
  private minPitch(distance: number) {
    const wide = clampN((distance - Orbit.MIN) / (Orbit.DIST - Orbit.MIN), 0, 1);
    return 0.12 + (Orbit.OVERVIEW_MIN_PITCH - 0.12) * wide * wide * (3 - 2 * wide);
  }

  drag(dx: number, dy: number) {
    this.move = null;
    this.auto = false;
    this.goalRoll = 0;
    this.goal.yaw -= dx * 0.005;
    this.goal.pitch = clampN(this.goal.pitch + dy * 0.004, this.minPitch(this.goal.dist), 1.5);
  }

  zoom(delta: number) {
    this.move = null;
    this.auto = false;
    this.goalRoll = 0;
    this.goal.dist = clampN(this.goal.dist * Math.exp(delta * 0.0011), this.minDistance, Orbit.MAX);
    this.goal.pitch = Math.max(this.goal.pitch, this.minPitch(this.goal.dist));
  }

  focus(point: Vector3 | null, distance = Orbit.DIST, yawOffset = 0, pitch = PORTRAIT ? 0.82 : 0.95, roll = 0, readingStart?: FilmCam) {
    this.followedBody = null;
    this.side = DEFAULT_SIDE;
    this.minDistance = Orbit.MIN;
    this.preserveFov = false;
    const destination = point ?? new Vector3();
    this.auto = !point;
    this.targetGoal.copy(destination);
    this.goal = point
      ? {
        yaw: Math.atan2(point.x, point.z) + yawOffset,
        pitch: clampN(pitch, 0.12, 1.5),
        dist: clampN(distance, MIN_FOCUS_DISTANCE, Orbit.MAX),
      }
      : { yaw: 0.55, pitch: PORTRAIT ? 0.82 : 0.95, dist: Orbit.DIST };
    this.goalRoll = point ? clampN(roll, -0.14, 0.14) : 0;
    const from = { yaw: this.yaw, pitch: this.pitch, dist: this.dist, roll: this.roll, target: this.target.clone() };
    const to = { ...this.goal, roll: this.goalRoll, target: destination.clone() };
    const angle = to.yaw - from.yaw;
    const yawDelta = Math.atan2(Math.sin(angle), Math.cos(angle));
    // Scale the arc down on neighbouring bodies and allow more time for a wide turn.
    const betweenBodies = point && from.dist < Orbit.MIN && to.dist < Orbit.MIN;
    const bend = betweenBodies ? Math.min(1, Math.abs(yawDelta) / 1.6) : 1;
    const duration = betweenBodies ? 1.55 + 0.85 * (yawDelta / Math.PI) ** 2 : 1.55;
    this.move = { from, to, elapsed: 0, duration, yawDelta, bend };
    if (point && readingStart) {
      const end = this.cameraPose(to.yaw, to.pitch, to.dist, to.target, to.roll, 48);
      if (needsExteriorReadingFlight(readingStart, end)) {
        this.move.exterior = { from: cloneCam(readingStart), to: end };
        this.move.duration = cameraReadingFlightSeconds(readingStart, end);
      }
    }
  }

  follow(body: string, point: Vector3, distance: number, view?: { yawOffset: number; pitch: number; retake?: boolean; start?: FilmCam }) {
    if (this.followedBody !== body || view?.retake) {
      if (view?.start) this.adopt(view.start, true);
      this.focus(point, distance, view?.yawOffset ?? 0, view?.pitch ?? 0.55, 0, view?.start);
      this.followedBody = body;
      this.minDistance = MIN_FOCUS_DISTANCE;
    }
    this.targetGoal.copy(point);
    // Update the endpoint during the approach, then keep the body in frame.
    if (this.move) {
      const delta = point.clone().sub(this.move.to.target);
      this.move.to.target.copy(point);
      if (this.move.exterior) {
        this.move.exterior.to.pos.add(delta);
        this.move.exterior.to.look.add(delta);
      }
    }
    else this.target.copy(point);
  }

  releaseFollow() {
    if (this.followedBody !== null) this.focus(null);
  }

  step(dt: number, reduced: boolean): FilmCam {
    if (this.auto && !reduced) this.goal.yaw += dt * 0.012;
    if (this.move && !reduced) {
      const move = this.move;
      move.elapsed = Math.min(move.duration, move.elapsed + dt);
      const raw = move.elapsed / move.duration;
      if (move.exterior && raw < 1) {
        const cam = cameraReadingFlight(move.exterior.from, move.exterior.to, raw);
        const offset = cam.pos.clone().sub(cam.look);
        this.target.copy(cam.look);
        this.side = 0;
        this.dist = offset.length();
        this.yaw = Math.atan2(offset.x, offset.z);
        this.pitch = Math.asin(clampN(offset.y / this.dist, -1, 1));
        this.fov = cam.fov;
        this.roll = cam.roll ?? 0;
        return cam;
      }
      if (move.exterior) {
        this.side = DEFAULT_SIDE;
        this.fov = move.exterior.to.fov;
      }
      const t = raw * raw * (3 - 2 * raw);
      const arc = Math.sin(t * Math.PI) * move.bend;
      this.yaw = move.from.yaw + move.yawDelta * t + (Math.sign(move.yawDelta) || 1) * 0.16 * arc;
      this.pitch = move.from.pitch + (move.to.pitch - move.from.pitch) * t + 0.11 * arc;
      this.dist = move.from.dist + (move.to.dist - move.from.dist) * t - Math.min(12, Math.abs(move.to.dist - move.from.dist) * 0.14) * arc;
      this.roll = move.from.roll + (move.to.roll - move.from.roll) * t + 0.045 * arc;
      this.target.copy(move.from.target).lerp(move.to.target, t);
      if (raw >= 1) {
        this.yaw = move.to.yaw;
        this.pitch = move.to.pitch;
        this.dist = move.to.dist;
        this.roll = move.to.roll;
        this.target.copy(move.to.target);
        this.move = null;
      }
    } else {
      const k = reduced ? 1 : 1 - Math.exp(-dt * 4.5);
      let yawDelta = this.goal.yaw - this.yaw;
      yawDelta = ((yawDelta + Math.PI * 3) % (Math.PI * 2)) - Math.PI;
      this.yaw += yawDelta * k;
      this.pitch += (this.goal.pitch - this.pitch) * k;
      this.dist += (this.goal.dist - this.dist) * k;
      this.target.lerp(this.targetGoal, reduced ? 1 : 1 - Math.exp(-dt * 2.2));
      this.roll += (this.goalRoll - this.roll) * k;
      if (!this.preserveFov) this.fov += (48 - this.fov) * k;
      if (reduced) {
        if (this.move?.exterior) this.side = DEFAULT_SIDE;
        this.move = null;
        this.target.copy(this.targetGoal);
      }
    }
    return this.cameraPose(this.yaw, this.pitch, this.dist, this.target, this.roll);
  }
}

export const setCamera = (camera: import("three").PerspectiveCamera, cam: FilmCam, frame?: FilmCameraFrame) => {
  camera.position.copy(cam.pos);
  camera.up.set(0, 1, 0);
  camera.lookAt(cam.look);
  // A taller viewport reveals more sky without cropping the chart on either side.
  const fit = Math.max(1, W / H / camera.aspect);
  const halfAngleTan = Math.tan((cam.fov * Math.PI) / 360) * FRAMING.tan * fit;
  camera.fov = (2 * Math.atan(halfAngleTan / (frame?.zoom ?? 1)) * 180) / Math.PI;
  if (!frame && FRAMING.lift) camera.rotateX(-Math.atan(FRAMING.lift * halfAngleTan));
  if (cam.roll) camera.rotateZ(cam.roll);
  camera.near = 0.05;
  camera.far = 20000;
  camera.updateProjectionMatrix();
  if (frame?.lift) {
    // Shift the optical center in screen space while preserving the shot's camera angles.
    camera.projectionMatrix.elements[9] -= frame.lift;
    camera.projectionMatrixInverse.copy(camera.projectionMatrix).invert();
  }
};
