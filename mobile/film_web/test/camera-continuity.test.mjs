import assert from 'node:assert/strict';
import { test } from 'node:test';
import { PerspectiveCamera } from 'three';

globalThis.location = new URL('https://example.test/?layout=portrait');
const { cameraFlightSeconds, cameraFlyArc, cameraMacroForTarget, cameraReadingDeparture, cameraReadingFlight, cameraRestForTarget, cameraTrackForTarget, differentReadingSectors } = await import('../interactive/src/camera_track.ts');
const { HOUSE_MARKER_RADIUS, ZODIAC_GYRO_RADIUS, ZODIAC_OUTER_RADIUS, lonToVec } = await import('../src/lib/astro.ts');

const FRAME = 1 / 60;
const view = (cam) => cam.look.clone().sub(cam.pos).normalize();
const turn = (a, b) => Math.acos(Math.min(1, view(a).dot(view(b)))) * 180 / Math.PI;
const pitch = (cam) => Math.asin(-view(cam).y) * 180 / Math.PI;
const radial = (point) => Math.hypot(point.x, point.z);
const isWideExterior = (cam) => radial(cam.pos) > ZODIAC_GYRO_RADIUS &&
  cam.pos.y > 40 && radial(cam.look) < HOUSE_MARKER_RADIUS / 2;

test('inside-looking reading moves keep an elevated view of the wheel', () => {
  const house = lonToVec(285, HOUSE_MARKER_RADIUS, 0.04);
  for (const progress of [0, 0.25, 0.5, 0.75, 1]) {
    for (const move of ['orbitL', 'orbitR', 'push', 'crane', 'arc', 'dutch', 'rise', 'slide']) {
      const cam = cameraRestForTarget(house, 1.1, move, progress);
      assert.ok(pitch(cam) >= 18, `${move} at ${progress}: ${pitch(cam).toFixed(1)}°`);
    }
    const close = cameraMacroForTarget(lonToVec(285, 52.696, 1.6), 1.54, progress);
    assert.ok(pitch(close) >= 14, 'the macro skims the wheel');
  }
});

test('a narrated change of sectors pulls outside and pans before returning to the next house', () => {
  const point = lonToVec(285, HOUSE_MARKER_RADIUS, 0.04);
  const start = cameraRestForTarget(point, 1.1, 'slide', 1);
  for (const gap of [30, 90, 150, 180]) {
    const next = lonToVec(285 + gap, HOUSE_MARKER_RADIUS, 0.04);
    const durationSeconds = 12;
    let previous = start, wide = false;
    for (let frame = 1; frame <= durationSeconds / FRAME; frame++) {
      const progress = frame * FRAME / durationSeconds;
      const cam = cameraTrackForTarget({ start, point: next, radius: 1.1, move: 'crane', durationSeconds, progress });
      wide ||= isWideExterior(cam);
      assert.ok(turn(previous, cam) < 3, `gap ${gap}: abrupt pan at ${frame}`);
      assert.ok(cam.pos.distanceTo(previous.pos) < 5, `gap ${gap}: position jumps at ${frame}`);
      previous = cam;
    }
    assert.ok(wide, `gap ${gap}: never reveals the wheel from outside`);
    assert.ok(previous.look.distanceTo(next) < 1e-6, 'does not arrive at the next house');
  }
});

test('a nearby planet across a sign boundary belongs to the next sector', () => {
  assert.equal(differentReadingSectors(lonToVec(269), lonToVec(271)), true);
  assert.equal(differentReadingSectors(lonToVec(359), lonToVec(1)), true);
  assert.equal(differentReadingSectors(lonToVec(241), lonToVec(269)), false);
});

test('the departing house gets its own outside-facing view before the overview pan', async () => {
  const { setCamera } = await import('../interactive/src/cam.ts');
  const longitude = 285;
  const house = lonToVec(longitude, HOUSE_MARKER_RADIUS, 0.04);
  const start = cameraRestForTarget(house, 3.3, 'slide', 1);
  const next = cameraRestForTarget(lonToVec(75, HOUSE_MARKER_RADIUS, 0.04), 3.3, 'crane', 0);
  const outward = lonToVec(longitude, 1);
  const sectorCenter = lonToVec(longitude, (HOUSE_MARKER_RADIUS + ZODIAC_OUTER_RADIUS) / 2, 1.6);
  const frames = Array.from({ length: 301 }, (_, i) => cameraReadingFlight(start, next, i / 300));
  const localIndex = frames.findIndex((cam) => cam.pos.dot(outward) > ZODIAC_GYRO_RADIUS &&
    cam.look.distanceTo(sectorCenter) < 0.5 && cam.pos.distanceTo(cam.look) > 45 && pitch(cam) > 20);
  const overviewIndex = frames.findIndex((cam, i) => i > localIndex && isWideExterior(cam) && radial(cam.look) < 1);
  assert.ok(localIndex > 0 && overviewIndex > localIndex, 'the outgoing sector must be seen from its own exterior before the full wheel');

  const camera = new PerspectiveCamera(48, 390 / 844);
  setCamera(camera, frames[localIndex], { lift: 0, zoom: 1 });
  camera.updateMatrixWorld();
  for (const radius of [HOUSE_MARKER_RADIUS, ZODIAC_OUTER_RADIUS, 71]) {
    for (const offset of [-15, 0, 15]) {
      const projected = lonToVec(longitude + offset, radius, 1.6).project(camera);
      assert.ok(Math.abs(projected.x) < 0.98 && Math.abs(projected.y) < 0.98, 'the outside view crops the departing house');
    }
  }
  const wide = frames.slice(overviewIndex).filter(cam => radial(cam.look) < 1 && isWideExterior(cam));
  assert.ok(wide.length > 5);
  const first = wide[0].pos.clone().setY(0), last = wide.at(-1).pos.clone().setY(0);
  assert.ok(first.angleTo(last) > Math.PI / 12, 'the camera should pan while the chart is wide');
});

test('a short placement reading after an exterior departure stays outside the next house', () => {
  const from = cameraRestForTarget(lonToVec(285, HOUSE_MARKER_RADIUS), 3.3, 'crane', 1);
  const start = cameraReadingDeparture(from, 1);
  const point = lonToVec(75, HOUSE_MARKER_RADIUS);
  const durationSeconds = 4;
  let previous = start, wide = false;
  for (let frame = 0; frame <= durationSeconds / FRAME; frame++) {
    const cam = cameraTrackForTarget({
      start, point, radius: 3.3, move: 'arc', shortExterior: true, durationSeconds, progress: frame * FRAME / durationSeconds,
    });
    wide ||= isWideExterior(cam);
    assert.ok(turn(previous, cam) < 3, `short reading whips at frame ${frame}`);
    previous = cam;
  }
  assert.ok(wide);
  assert.ok(previous.pos.dot(lonToVec(75, 1)) > ZODIAC_GYRO_RADIUS, 'the camera rushes back inside during the short shot');
  assert.ok(previous.look.distanceTo(lonToVec(75, (HOUSE_MARKER_RADIUS + ZODIAC_OUTER_RADIUS) / 2, 1.6)) < 1e-6);
});

test('the exterior passage reveals the full wheel in portrait and landscape', async () => {
  const { setCamera } = await import('../interactive/src/cam.ts');
  const start = cameraRestForTarget(lonToVec(285, HOUSE_MARKER_RADIUS), 1.1, 'slide', 1);
  const next = cameraRestForTarget(lonToVec(15, HOUSE_MARKER_RADIUS), 1.1, 'crane', 0);
  const exterior = Array.from({ length: 101 }, (_, i) => cameraReadingFlight(start, next, i / 100))
    .find(cam => radial(cam.look) < 1e-6 && isWideExterior(cam));
  assert.ok(exterior, 'the transition never opens the full wheel');
  for (const [width, height] of [[390, 844], [320, 580], [1920, 1080]]) {
    const camera = new PerspectiveCamera(48, width / height);
    if (width < height) setCamera(camera, exterior, { lift: 0, zoom: 1 });
    else {
      // The landscape layout uses the shot's unscaled vertical field of view.
      camera.position.copy(exterior.pos);
      camera.lookAt(exterior.look);
      camera.fov = exterior.fov;
      camera.updateProjectionMatrix();
    }
    camera.updateMatrixWorld();
    for (let longitude = 0; longitude < 360; longitude += 5) {
      const point = lonToVec(longitude, ZODIAC_GYRO_RADIUS).project(camera);
      assert.ok(Math.abs(point.x) < 0.98 && Math.abs(point.y) < 0.98, `${width}px: the outer ring is cropped at ${longitude}°`);
    }
  }
});

test('manual navigation from an inside view to another house uses the same wide passage', async () => {
  const { Orbit } = await import('../interactive/src/cam.ts');
  const orbit = new Orbit();
  const house = lonToVec(285, HOUSE_MARKER_RADIUS, 0.04);
  const start = cameraRestForTarget(house, 1.1, 'slide', 1);
  const next = lonToVec(15, HOUSE_MARKER_RADIUS, 0.04);
  orbit.adopt(start);
  orbit.focus(next, 39, 0, 0.52, 0, start);
  let previous = start, wide = false;
  for (let frame = 0; frame < 600; frame++) {
    const cam = orbit.step(FRAME, false);
    wide ||= isWideExterior(cam);
    assert.ok(turn(previous, cam) < 3, `manual pan at frame ${frame}`);
    previous = cam;
  }
  assert.ok(wide, 'manual navigation stays inside the wheel');
  assert.equal(orbit.move, null);
  assert.ok(previous.look.distanceTo(next) < 1e-6);

  orbit.adopt(start);
  orbit.focus(next, 39, 0, 0.52, 0, start);
  const reduced = orbit.step(0, true);
  assert.equal(orbit.move, null);
  assert.ok(reduced.look.distanceTo(next) < 1e-6);
});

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
