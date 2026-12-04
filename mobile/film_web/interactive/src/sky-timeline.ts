export const SKY_DAY_MS = 86_400_000;
const MIN_UTC_MS = Date.UTC(1800, 0, 2);
const MAX_UTC_MS = Date.UTC(2400, 0, 1) - 1;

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
  selectedPlanet: string | null = null;
  pending: SkyRequest | null = null;
  failure: SkyRequest | null = null;

  private samples: SkySample[] = [];
  private exact = new Map<number, SkySample>();
  private lastFrame: SkyFrame | null = null;
  private requestId = 0;
  private readonly send: (message: SkyMessage) => void;
  private readonly notify: () => void;

  constructor(send: (message: SkyMessage) => void, notify: () => void) {
    this.send = send;
    this.notify = notify;
  }

  get range() {
    return this.samples.length
      ? { start: this.samples[0].utcMs, end: this.samples[this.samples.length - 1].utcMs }
      : null;
  }

  open(now: number) {
    this.active = true;
    this.choose(now);
  }

  close() {
    this.active = false;
    this.playing = false;
    this.selectedPlanet = null;
    this.cancel();
    this.failure = null;
    this.notify();
  }

  reset() {
    this.samples = [];
    this.exact.clear();
    this.lastFrame = null;
    this.utcMs = 0;
    this.close();
  }

  choose(utcMs: number) {
    this.playing = false;
    const range = this.range;
    if (range && utcMs >= range.start && utcMs <= range.end) this.seek(utcMs, true);
    else this.request(utcMs, true);
  }

  seek(utcMs: number, commit = false) {
    const range = this.range;
    if (!range) return;
    this.playing = false;
    this.utcMs = Math.min(range.end, Math.max(range.start, utcMs));
    if (this.pending?.atUtcMs !== this.utcMs) this.cancel();
    if (this.failure?.atUtcMs !== this.utcMs) this.failure = null;
    if (commit && this.frame()?.interpolated) this.request(this.utcMs, false);
    this.notify();
  }

  select(planet: string | null) {
    this.selectedPlanet = planet;
    this.notify();
  }

  play() {
    const range = this.range;
    if (!range || range.start === range.end) return;
    this.cancel();
    this.failure = null;
    if (this.utcMs >= range.end) this.utcMs = range.start;
    this.playing = true;
    this.notify();
  }

  pause(exact = true) {
    if (!this.playing) return;
    this.playing = false;
    if (exact && this.frame()?.interpolated) this.request(this.utcMs, false);
    this.notify();
  }

  /** The scene frame publishes the updated time and camera together. */
  advance(seconds: number) {
    if (!this.playing) return;
    const end = this.samples[this.samples.length - 1].utcMs;
    this.utcMs = Math.min(end, this.utcMs + Math.round(seconds * SKY_DAY_MS));
    if (this.utcMs === end) this.playing = false;
  }

  retry() {
    if (this.failure) this.request(this.failure.atUtcMs, this.failure.includeTimeline);
  }

  receive(requestId: number, samples: SkySample[] | null) {
    const request = this.pending;
    if (!this.active || !request || request.requestId !== requestId) return;
    this.pending = null;
    if (!samples?.some((sample) => sample.utcMs === request.atUtcMs)) {
      this.failure = request;
    } else {
      if (request.includeTimeline) {
        this.samples = samples;
        this.exact.clear();
        this.utcMs = request.atUtcMs;
      } else {
        this.exact.set(samples[0].utcMs, samples[0]);
      }
      this.lastFrame = null;
    }
    this.notify();
  }

  frame(): SkyFrame | null {
    if (!this.samples.length) return null;
    if (this.lastFrame?.utcMs === this.utcMs) return this.lastFrame;
    const exact = this.exact.get(this.utcMs);
    const index = this.samples.findIndex((sample) => sample.utcMs >= this.utcMs);
    const next = this.samples[index];
    const match = exact ?? (next.utcMs === this.utcMs ? next : null);
    this.lastFrame = match
      ? { ...match, interpolated: false }
      : { ...interpolateSky(this.samples[index - 1], next, this.utcMs), interpolated: true };
    return this.lastFrame;
  }

  private cancel() {
    if (this.pending) this.send({ type: "sky.cancel", requestId: this.pending.requestId });
    this.pending = null;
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
