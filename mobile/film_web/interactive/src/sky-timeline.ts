import { planetKey } from "../../src/fullfilm/config.ts";

export const SKY_DAY_MS = 86_400_000;
const STEP_MS = 6 * 3_600_000;
const MIN_UTC_MS = Date.UTC(1800, 0, 2);
const MAX_UTC_MS = Date.UTC(2400, 0, 1) - 1;

/** Bracket a filmed transition by at least one grid step on either side. */
export function skyMotionNeighbors(at: number): readonly [number, number] | null {
  const before = Math.max(MIN_UTC_MS, Math.floor((at - STEP_MS) / STEP_MS) * STEP_MS);
  const after = Math.min(MAX_UTC_MS, Math.ceil((at + STEP_MS) / STEP_MS) * STEP_MS);
  return before < at && at < after ? [before, after] : null;
}

export type SkyBody = {
  planet: string;
  longitudeDeg: number;
  latitudeDeg: number;
  distanceAu: number;
  longitudeSpeedDegPerDay: number;
};
export type SkySample = { utcMs: number; bodies: SkyBody[] };
export type SkyFrame = SkySample & { interpolated: boolean };
export type SkyRequest = { type: "sky.request"; requestId: number; atUtcMs: number; includeTimeline: boolean };
type SkyMessage = SkyRequest | { type: "sky.cancel"; requestId: number };

const normalizeLongitude = (longitude: number) => ((longitude % 360) + 360) % 360;
const lerp = (a: number, b: number, t: number) => a + (b - a) * t;

function skyFrame(sample: SkySample, interpolated: boolean): SkyFrame {
  const rahu = sample.bodies.find(({ planet }) => planetKey(planet) === "North Node");
  const bodies = rahu ? sample.bodies.map((body) => planetKey(body.planet) === "South Node" ? {
    ...body,
    longitudeDeg: normalizeLongitude(rahu.longitudeDeg + 180),
    longitudeSpeedDegPerDay: rahu.longitudeSpeedDegPerDay,
  } : body) : sample.bodies;
  return { ...sample, bodies, interpolated };
}

export function interpolateSky(from: SkySample, to: SkySample, utcMs: number): SkySample {
  const span = to.utcMs - from.utcMs;
  const days = span / SKY_DAY_MS;
  const t = (utcMs - from.utcMs) / span;
  const t2 = t * t;
  const t3 = t2 * t;
  return {
    utcMs,
    bodies: from.bodies.map((body, index) => {
      const next = to.bodies[index];
      const delta = normalizeLongitude(next.longitudeDeg - body.longitudeDeg + 180) - 180;
      // Cubic Hermite interpolation in unwrapped longitude. The derivative
      // follows the change of direction around a planetary station.
      const startSlope = body.longitudeSpeedDegPerDay * days;
      const endSlope = next.longitudeSpeedDegPerDay * days;
      return {
        planet: body.planet,
        longitudeDeg: normalizeLongitude(
          body.longitudeDeg + (3 * t2 - 2 * t3) * delta
          + (t3 - 2 * t2 + t) * startSlope + (t3 - t2) * endSlope,
        ),
        latitudeDeg: lerp(body.latitudeDeg, next.latitudeDeg, t),
        distanceAu: lerp(body.distanceAu, next.distanceAu, t),
        longitudeSpeedDegPerDay: (
          (6 * t - 6 * t2) * delta
          + (3 * t2 - 4 * t + 1) * startSlope + (3 * t2 - 2 * t) * endSlope
        ) / days,
      };
    }),
  };
}

export function skyLocalDateTime(utcMs: number): string {
  const date = new Date(utcMs);
  const two = (value: number) => String(value).padStart(2, "0");
  return `${date.getFullYear()}-${two(date.getMonth() + 1)}-${two(date.getDate())}T${two(date.getHours())}:${two(date.getMinutes())}`;
}

export function parseSkyLocalDateTime(value: string): number | null {
  if (!/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/.test(value)) return null;
  const utcMs = new Date(value).getTime();
  if (!Number.isFinite(utcMs) || utcMs < MIN_UTC_MS || utcMs > MAX_UTC_MS) return null;
  return skyLocalDateTime(utcMs) === value ? utcMs : null;
}

export class SkyTimeline {
  active = false;
  playing = false;
  utcMs = 0;
  confirmedUtcMs: number | null = null;
  selectedPlanet: string | null = null;
  selectionRevision = 0;
  pending: SkyRequest | null = null;
  failure: SkyRequest | null = null;

  private samples: SkySample[] = [];
  private exact = new Map<number, SkySample>();
  private lastFrame: SkyFrame | null = null;
  private requestId = 0;
  private playWhenLoaded = false;
  private readonly send: (message: SkyMessage) => void;
  private readonly notify: () => void;

  constructor(send: (message: SkyMessage) => void, notify: () => void) {
    this.send = send;
    this.notify = notify;
  }

  get range() {
    const first = this.samples[0], last = this.samples.at(-1);
    return first && last && this.utcMs >= first.utcMs && this.utcMs <= last.utcMs
      ? { start: first.utcMs, end: last.utcMs }
      : null;
  }

  open(now: number, sample?: SkySample) {
    this.active = true;
    if (sample?.utcMs === now) this.remember(sample);
    this.choose(now);
  }

  close() {
    this.active = false;
    this.selectedPlanet = null;
    this.suspend();
  }

  suspend() {
    this.playing = false;
    this.cancel();
    this.failure = null;
    this.notify();
  }

  reset() {
    this.samples = [];
    this.exact.clear();
    this.lastFrame = null;
    this.utcMs = 0;
    this.confirmedUtcMs = null;
    this.selectionRevision = 0;
    this.close();
  }

  choose(utcMs: number) {
    this.playing = false;
    this.confirmedUtcMs = utcMs;
    const cached = this.exactSample(utcMs);
    if (cached) {
      this.cancel();
      this.failure = null;
      this.utcMs = this.confirmedUtcMs = utcMs;
      this.notify();
      return;
    }
    const first = this.samples[0], last = this.samples.at(-1);
    if (first && last && utcMs >= first.utcMs && utcMs <= last.utcMs) {
      this.utcMs = utcMs;
      this.seek(utcMs, true);
    } else this.request(utcMs, false);
  }

  seek(utcMs: number, commit = false) {
    const range = this.range;
    if (!range) return;
    this.playing = false;
    this.utcMs = Math.min(range.end, Math.max(range.start, utcMs));
    if (this.pending?.atUtcMs !== this.utcMs) this.cancel();
    if (this.failure?.atUtcMs !== this.utcMs) this.failure = null;
    if (commit) {
      this.confirmedUtcMs = this.utcMs;
      if (!this.exactSample(this.utcMs)) this.request(this.utcMs, false);
    }
    this.notify();
  }

  select(planet: string | null) {
    this.selectedPlanet = planet;
    this.selectionRevision++;
    this.notify();
  }

  loadTimeline(play = false) {
    if (!this.frame()) return;
    const at = Math.max(MIN_UTC_MS, Math.floor(this.utcMs / STEP_MS) * STEP_MS);
    this.request(at, true);
    this.playWhenLoaded = play;
  }

  play() {
    const range = this.range;
    if (!range) { this.loadTimeline(true); return; }
    if (range.start === range.end) return;
    this.cancel();
    this.failure = null;
    if (this.utcMs >= range.end) this.utcMs = range.start;
    this.playing = true;
    this.notify();
  }

  pause(exact = true) {
    if (!this.playing) return;
    this.playing = false;
    if (exact) this.seek(this.utcMs, true);
    else this.notify();
  }

  /** The scene frame publishes the updated time and camera together. */
  advance(seconds: number) {
    if (!this.playing) return;
    const end = this.samples[this.samples.length - 1].utcMs;
    this.utcMs = Math.min(end, this.utcMs + Math.round(seconds * SKY_DAY_MS));
    if (this.utcMs === end) this.playing = false;
  }

  retry() {
    if (!this.failure) return;
    const play = this.playWhenLoaded;
    this.request(this.failure.atUtcMs, this.failure.includeTimeline);
    this.playWhenLoaded = play;
  }

  receive(requestId: number, samples: SkySample[] | null) {
    const request = this.pending;
    if (!this.active || !request || request.requestId !== requestId) return;
    this.pending = null;
    const match = samples?.find((sample) => sample.utcMs === request.atUtcMs);
    if (!samples || !match) {
      this.failure = request;
    } else if (request.includeTimeline) {
      this.samples = samples;
      this.lastFrame = null;
      if (this.playWhenLoaded) this.play();
    } else {
      this.remember(match);
      this.utcMs = this.confirmedUtcMs = match.utcMs;
    }
    this.notify();
  }

  exactSample(utcMs: number): SkySample | null {
    return this.exact.get(utcMs) ?? this.samples.find((sample) => sample.utcMs === utcMs) ?? null;
  }

  frame(): SkyFrame | null {
    if (this.lastFrame?.utcMs === this.utcMs) return this.lastFrame;
    const match = this.exactSample(this.utcMs);
    if (match) return this.lastFrame = skyFrame(match, false);
    const index = this.samples.findIndex((sample) => sample.utcMs >= this.utcMs);
    if (index < 1) return null;
    return this.lastFrame = skyFrame(interpolateSky(this.samples[index - 1], this.samples[index], this.utcMs), true);
  }

  private remember(sample: SkySample) {
    this.exact.set(sample.utcMs, sample);
    if (this.exact.size > 113) this.exact.delete(this.exact.keys().next().value!);
    this.lastFrame = null;
  }

  private cancel() {
    if (this.pending) this.send({ type: "sky.cancel", requestId: this.pending.requestId });
    this.pending = null;
    this.playWhenLoaded = false;
  }

  private request(atUtcMs: number, includeTimeline: boolean) {
    if (this.pending?.atUtcMs === atUtcMs && this.pending.includeTimeline === includeTimeline) return;
    this.cancel();
    this.failure = null;
    this.pending = { type: "sky.request", requestId: ++this.requestId, atUtcMs, includeTimeline };
    this.send(this.pending);
    this.notify();
  }
}
