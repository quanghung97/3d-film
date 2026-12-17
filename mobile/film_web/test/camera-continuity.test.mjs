import assert from 'node:assert/strict';
import { test } from 'node:test';

globalThis.location = new URL('https://example.test/?layout=portrait');
const { cameraFlightSeconds, cameraFlyArc, cameraRestForTarget, cameraTrackForTarget } = await import('../interactive/src/camera_track.ts');
const { lonToVec } = await import('../src/lib/astro.ts');

const FRAME = 1 / 60;
const view = (cam) => cam.look.clone().sub(cam.pos).normalize();
const turn = (a, b) => Math.acos(Math.min(1, view(a).dot(view(b)))) * 180 / Math.PI;

// A Sun reading hands over to a Moon reading at several wheel separations.
const flights = [20, 90, 150, 180].map((gap) => {
  const sun = lonToVec(250, 40, 0), moon = lonToVec(250 - gap, 40, 0);
  const before = (seconds) => cameraRestForTarget(sun, 1.2, 'orbitR', seconds / 8);
  const after = (seconds) => cameraRestForTarget(moon, 0.9, 'rise', seconds / 8);
  const start = before(8);
  const velocity = start.pos.clone().sub(before(8 - FRAME).pos).divideScalar(FRAME);
  const seconds = cameraFlightSeconds(start, after(0));
  const frames = [];
  const total = Math.ceil(seconds / FRAME) + 30;
  for (let i = -20; i <= total; i++) {
    const at = i * FRAME;
    frames.push(at < 0 ? before(8 + at)
      : at < seconds ? cameraFlyArc(start, after(at), at / seconds, velocity, seconds) : after(at));
  }
  return { gap, frames, landing: 20 + Math.ceil(seconds / FRAME) };
});

test('a shot cut keeps the outgoing camera moving and accelerates without a jolt', () => {
  for (const { gap, frames } of flights) {
    const velocity = (i) => frames[i + 1].pos.clone().sub(frames[i].pos).divideScalar(FRAME);
    const outgoing = velocity(18);
    // The first flight frame continues roughly the same way at roughly the same speed.
    const first = velocity(20);
    assert.ok(first.length() >= outgoing.length() * 0.7, `gap ${gap}: stalled at ${first.length().toFixed(2)}`);
    assert.ok(first.angleTo(outgoing) < Math.PI / 3, `gap ${gap}: direction snapped ${(first.angleTo(outgoing) * 180 / Math.PI).toFixed(0)}°`);
    // Acceleration ramps instead of jumping at the cut (world units per second squared).
    for (const i of [19, 20, 21]) {
      const jolt = velocity(i + 1).distanceTo(velocity(i)) / FRAME;
      assert.ok(jolt < 60, `gap ${gap}: frame ${i} acceleration ${jolt.toFixed(0)}`);
    }
  }
});

test('the flight between bodies never whips the view direction', () => {
  for (const { gap, frames } of flights) {
    let total = 0;
    for (let i = 1; i < frames.length; i++) {
      const step = turn(frames[i - 1], frames[i]);
      total += step;
      assert.ok(step < 2.6, `gap ${gap}: frame ${i} turns ${step.toFixed(2)}°`);
    }
    assert.ok(total < 150 + gap * 0.5, `gap ${gap}: view turns ${total.toFixed(0)}° in total`);
  }
});

test('the flight lands exactly on the next shot', () => {
  for (const { gap, frames, landing } of flights) {
    assert.ok(frames[landing - 1].pos.distanceTo(frames[landing].pos) < 0.5, `gap ${gap}`);
  }
});

test('wide swings around the wheel get a longer flight than neighbours', () => {
  const a = cameraRestForTarget(lonToVec(250, 40, 0), 1.2, 'orbitR', 1);
  const near = cameraFlightSeconds(a, cameraRestForTarget(lonToVec(235, 40, 0), 0.9, 'rise', 0));
  const far = cameraFlightSeconds(a, cameraRestForTarget(lonToVec(70, 40, 0), 0.9, 'rise', 0));
  assert.ok(near >= 1.5 && near < 2);
  assert.ok(far > near + 0.8 && far <= 3.31);
});

test('the flight does not reverse sides as a moving destination crosses the opposite meridian', () => {
  const start = cameraRestForTarget(lonToVec(250, 40, 1.2), 1.2, 'orbitR', 1);
  const point = lonToVec(57, 40, 1.2);
  let previous = start;
  for (let frame = 1; frame <= 180; frame++) {
    const camera = cameraTrackForTarget({
      point, radius: 0.9, move: 'orbitR', start, durationSeconds: 6,
      progress: frame / 360, macroWindow: [0.24, 0.57],
    });
    const distance = camera.pos.distanceTo(previous.pos);
    assert.ok(distance < 6, `frame ${frame} jumps ${distance.toFixed(1)} world units`);
    assert.ok(turn(previous, camera) < 4, `frame ${frame} snaps to another view`);
    previous = camera;
  }
});

test('Explore turns smoothly between opposite planets without overshooting neighbours', async () => {
  const { Orbit } = await import('../interactive/src/cam.ts');
  for (const gap of [5, 179]) {
    const orbit = new Orbit();
    orbit.focus(lonToVec(0, 45), 24, 0, 0.4);
    let previous = orbit.step(0, true);
    orbit.focus(lonToVec(gap, 45), 24, 0, 0.4);
    let total = 0, peak = 0;
    for (let i = 0; i < 156; i++) {
      const next = orbit.step(FRAME, false);
      total += turn(previous, next);
      peak = Math.max(peak, turn(previous, next));
      previous = next;
    }
    assert.equal(orbit.move, null);
    assert.ok(total <= gap + 2, 'extra turn: ' + (total - gap));
    assert.ok(peak < 2.25, 'peak turn: ' + peak);
  }
});

test('a narrated flight spreads its travel across the shot', () => {
  for (const { gap, frames, landing } of flights) {
    const distances = frames.slice(21, landing + 1).map((frame, i) => frame.pos.distanceTo(frames[i + 20].pos));
    const mean = distances.reduce((a, b) => a + b, 0) / distances.length;
    assert.ok(Math.max(...distances) < 2.25 * mean, 'gap ' + gap + ': peak/mean ' + Math.max(...distances) / mean);
  }
});

test('Play approaches a focused planet without losing it or crossing its surface', async () => {
  const { Orbit } = await import('../interactive/src/cam.ts');
  const point = lonToVec(315, 48, 3);
  const orbit = new Orbit();
  orbit.focus(point, 31, 0, 0.39);
  const start = orbit.step(0, true);
  for (const move of ['rise', 'orbitR', 'slide', 'dutch']) {
    let previous = start;
    for (let frame = 0; frame <= 120; frame++) {
      const cam = cameraTrackForTarget({
        start, point, move, radius: 0.9, durationSeconds: 9, progress: frame / 540,
      });
      const subject = point.clone().sub(cam.pos);
      assert.ok(subject.length() > 2.2, move + ' passes through the subject');
      assert.ok(view(cam).angleTo(subject) < 0.01, move + ' loses the subject at frame ' + frame);
      assert.ok(turn(previous, cam) < 2.3, move + ' changes direction too quickly');
      previous = cam;
    }
  }
});
