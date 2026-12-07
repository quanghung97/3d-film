import assert from 'node:assert/strict';
import { test } from 'node:test';
import { PerspectiveCamera, Vector3 } from 'three';
import { R, bodyPos, lonToVec } from '../src/lib/astro.ts';

globalThis.location = new URL('https://example.test/?layout=portrait');
const { Orbit, setCamera } = await import('../interactive/src/cam.ts');
const { CENTERED_CAMERA_FRAME, fitFilmCameraFrame } = await import('../interactive/src/layout.ts');
delete globalThis.location;

const moon = (longitudeDeg) =>
  bodyPos({ id: 'Moon', planet: 'Moon', sign: 'Aries', longitudeDeg });

test('a taller Film viewport reveals more sky without squeezing the orbit', () => {
  const view = new Orbit().step(0, true);
  const camera = new PerspectiveCamera(48, 1080 / 1920);
  setCamera(camera, view);
  const widthAtDepth = () => camera.aspect * Math.tan(camera.fov * Math.PI / 360);
  const chartWidth = widthAtDepth();

  camera.aspect = 1080 / 2340;
  setCamera(camera, view);
  camera.updateMatrixWorld();

  assert.ok(Math.abs(widthAtDepth() - chartWidth) < 1e-9);
  assert.ok(Math.abs(view.look.clone().project(camera).y - 0.42) < 1e-9);
});

test('Film focus centers the subject at the same camera distance and zoom', () => {
  const view = new Orbit().step(0, true);
  const camera = new PerspectiveCamera(48, 440 / 780);
  setCamera(camera, view);
  const fov = camera.fov;

  setCamera(camera, view, CENTERED_CAMERA_FRAME);
  camera.updateMatrixWorld();

  assert.ok(Math.abs(view.look.clone().project(camera).y) < 1e-9);
  assert.deepEqual(camera.position.toArray(), view.pos.toArray());
  assert.equal(camera.fov, fov);
});

test('a compact dock gives the wheel more space below the header', () => {
  const width = 440;
  const height = 780;
  const header = 104;
  const expandedDock = 365;
  const compactDock = 671;
  const view = new Orbit().step(0, true);
  const camera = new PerspectiveCamera(48, width / height);
  const outerRing = Array.from({ length: 72 }, (_, i) => lonToVec(i * 5, R + 17));

  function projectWheel(dockTop) {
    setCamera(camera, view, fitFilmCameraFrame(width, height, header, dockTop));
    camera.updateMatrixWorld();
    const points = outerRing.map(point => point.clone().project(camera));
    const y = points.map(point => (1 - point.y) * height / 2);
    const x = points.map(point => (1 + point.x) * width / 2);
    return { top: Math.min(...y), bottom: Math.max(...y), width: Math.max(...x) - Math.min(...x) };
  }

  const expanded = projectWheel(expandedDock);
  const compact = projectWheel(compactDock);
  const overlap = (expanded.bottom - expandedDock) / (expanded.bottom - expanded.top);
  assert.ok(expanded.top > header);
  assert.ok(overlap > 0.06 && overlap < 0.13);
  assert.ok(compact.top > expanded.top + height * 0.1);
  assert.ok(compact.width > width * 0.8 && compact.width > expanded.width);
  assert.ok(compact.bottom < compactDock);
});

test('a follow shot approaches a moving target then follows it across zero degrees', () => {
  const orbit = new Orbit();
  const overview = orbit.step(0, true);
  orbit.follow('Moon', moon(355), 31);
  const firstFrame = orbit.step(0, false);
  assert.ok(firstFrame.pos.distanceTo(overview.pos) < 1e-9);
  orbit.step(0.75, false);
  const beforeCrossing = moon(359);
  orbit.follow('Moon', beforeCrossing, 31);
  const focused = orbit.step(0.9, false);
  assert.ok(focused.look.distanceTo(beforeCrossing) < 1e-9);
  assert.ok(Math.abs(focused.pos.distanceTo(focused.look) - 31) < 1e-9);

  const pastCrossing = moon(1);
  orbit.follow('Moon', pastCrossing, 31);
  const tracked = orbit.step(0.03, false);
  assert.ok(tracked.look.distanceTo(pastCrossing) < 1e-9);
  assert.ok(tracked.pos.clone().sub(focused.pos).distanceTo(pastCrossing.clone().sub(beforeCrossing)) < 1e-9);

  orbit.releaseFollow();
  const wide = orbit.step(1.6, false);
  assert.deepEqual(wide.look.toArray(), [0, 0, 0]);
  assert.ok(wide.pos.length() > 100);
});

test('reduced motion focuses immediately and manual zoom still follows the latest position', () => {
  const orbit = new Orbit();
  orbit.follow('Moon', moon(10), 31);
  assert.ok(orbit.step(0, true).look.distanceTo(moon(10)) < 1e-9);
  orbit.zoom(200);
  orbit.follow('Moon', moon(11), 31);
  const moved = orbit.step(0, true);
  assert.ok(moved.look.distanceTo(moon(11)) < 1e-9);
  assert.ok(moved.pos.distanceTo(moved.look) > 31);

  const venus = new Vector3(10, 0, 20);
  orbit.follow('Venus', venus, 31);
  assert.ok(orbit.step(0, true).look.distanceTo(venus) < 1e-9);
});
