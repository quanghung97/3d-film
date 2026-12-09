import assert from "node:assert/strict";
import { test } from "node:test";
import { SKY_DAY_MS, SkyTimeline, interpolateSky, parseSkyLocalDateTime } from "../interactive/src/sky-timeline.ts";

const HOUR = 3_600_000;
const AT = Date.UTC(2026, 11, 4, 3);
const body = (longitudeDeg, longitudeSpeedDegPerDay, planet = "Moon") => ({
  planet, longitudeDeg, longitudeSpeedDegPerDay, latitudeDeg: 1, distanceAu: 0.003,
});
const sample = (utcMs, bodies) => ({ utcMs, bodies });

test("wraps both directions across Aries, using planetary speed and actual times", () => {
  const from = sample(AT, [body(359, 12), body(1, -12, "Mercury")]);
  const to = sample(AT + 6 * HOUR, [body(2, 12), body(358, -12, "Mercury")]);
  const halfway = interpolateSky(from, to, AT + 3 * HOUR);
  assert.deepEqual(halfway.bodies.map((entry) => entry.longitudeDeg), [0.5, 359.5]);
  assert.deepEqual(halfway.bodies.map((entry) => Math.sign(entry.longitudeSpeedDegPerDay)), [1, -1]);
});

test("turns through station even if the start and end longitudes agree", () => {
  const from = sample(AT, [body(20, 0.2, "Mercury")]);
  const to = sample(AT + 6 * HOUR, [body(20, -0.2, "Mercury")]);
  const at = (hours) => interpolateSky(from, to, AT + hours * HOUR).bodies[0];
  assert.ok(at(2).longitudeSpeedDegPerDay > 0);
  assert.ok(at(4).longitudeSpeedDegPerDay < 0);
  assert.ok(at(3).longitudeDeg > 20);
});

test("six-hour longitude interpolation agrees with an observed Core Moon sample", () => {
  const start = sample(AT, [body(172.336468, 12.704945)]);
  const end = sample(AT + 6 * HOUR, [body(175.506027, 12.651871)]);
  const longitude = interpolateSky(start, end, AT + 3 * HOUR).bodies[0].longitudeDeg;
  assert.ok(Math.abs(longitude - 173.922895) < 0.001, String(longitude));
});

test("Sky keeps the two lunar nodes opposite across both samples and the 360-degree seam", () => {
  const messages = [];
  const timeline = new SkyTimeline((message) => messages.push(message), () => {});
  const last = AT + 6 * HOUR;
  const samples = [
    sample(AT, [body(1, -12, "Rahu"), body(179.5, -10, "Ketu")]),
    sample(last, [body(358, -12, "Rahu"), body(178.2, -10, "Ketu")]),
  ];
  timeline.open(AT, samples[0]);
  timeline.loadTimeline();
  const grid = AT - 3 * HOUR;
  timeline.receive(messages.at(-1).requestId, [sample(grid, samples[0].bodies), ...samples]);
  for (const instant of [AT, AT + 3 * HOUR, last]) {
    timeline.seek(instant);
    const [rahu, ketu] = timeline.frame().bodies;
    assert.ok(Math.abs(((ketu.longitudeDeg - rahu.longitudeDeg + 360) % 360) - 180) < 1e-9);
  }
  assert.equal(samples[0].bodies[1].longitudeDeg, 179.5);
});

test("interprets typed date and time in the device timezone and rejects normalized dates", () => {
  const original = process.env.TZ;
  try {
    process.env.TZ = "Asia/Ho_Chi_Minh";
    assert.equal(parseSkyLocalDateTime("2026-12-04T10:00"), AT);
    assert.equal(parseSkyLocalDateTime("2026-02-30T10:00"), null);
    process.env.TZ = "America/New_York";
    assert.equal(parseSkyLocalDateTime("2026-03-08T02:30"), null);
  } finally {
    if (original === undefined) delete process.env.TZ;
    else process.env.TZ = original;
  }
});

test("loads a window, animates offline, and requests an exact sample once on commit", () => {
  const messages = [];
  const timeline = new SkyTimeline((message) => messages.push(message), () => {});
  const end = AT + SKY_DAY_MS;
  const samples = [sample(AT, [body(2, 12)]), sample(end, [body(14, 12)])];
  timeline.open(AT);
  assert.deepEqual(messages[0], {
    type: "sky.request", requestId: 1, atUtcMs: AT, includeTimeline: false,
  });
  timeline.receive(1, [samples[0]]);
  assert.equal(timeline.frame().interpolated, false);
  assert.equal(timeline.range, null);
  timeline.play();
  const grid = AT - 3 * HOUR;
  assert.deepEqual(messages[1], {
    type: "sky.request", requestId: 2, atUtcMs: grid, includeTimeline: true,
  });
  timeline.receive(2, [sample(grid, [body(0.5, 12)]), ...samples]);
  timeline.advance(0.25);
  assert.equal(timeline.utcMs, AT + 6 * HOUR);
  assert.equal(timeline.frame().interpolated, true);
  assert.equal(messages.length, 2);
  timeline.pause();
  assert.equal(messages[2].includeTimeline, false);
  timeline.receive(3, null);
  assert.ok(timeline.failure);
  timeline.play();
  timeline.advance(1);
  assert.equal(timeline.utcMs, end);
  assert.equal(timeline.playing, false);
  assert.equal(messages.length, 3);
  timeline.seek(AT + HOUR);
  timeline.seek(AT + 2 * HOUR);
  assert.equal(messages.length, 3);
  timeline.seek(AT + 2 * HOUR, true);
  timeline.seek(AT + 2 * HOUR, true);
  assert.equal(messages.length, 4);
});

test("ignores stale responses after a new date, closing or chart replacement", () => {
  const messages = [];
  const timeline = new SkyTimeline((message) => messages.push(message), () => {});
  timeline.open(AT);
  timeline.choose(AT + 15 * SKY_DAY_MS);
  assert.deepEqual(messages[1], { type: "sky.cancel", requestId: 1 });
  timeline.receive(1, [sample(AT, [body(4, 12)])]);
  assert.equal(timeline.frame(), null);
  const later = AT + 15 * SKY_DAY_MS;
  timeline.receive(2, [sample(later, [body(5, 12)])]);
  assert.equal(timeline.frame().bodies[0].longitudeDeg, 5);
  timeline.choose(AT);
  timeline.close();
  assert.deepEqual(messages.at(-1), { type: "sky.cancel", requestId: 3 });
  timeline.receive(3, [sample(AT, [body(4, 12)])]);
  assert.equal(timeline.utcMs, later);
  timeline.reset();
  assert.equal(timeline.frame(), null);
});
