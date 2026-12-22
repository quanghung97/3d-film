import assert from 'node:assert/strict';
import { test } from 'node:test';
import { PerspectiveCamera, Vector3 } from 'three';
import { BODY_RADII, HOUSE_GLYPH_RADIUS, LIFT, SATURN_RING_SCALE, SATURN_RING_TILT, SIGN_ART_SCALE, ZODIAC_DASH_RADIUS, ZODIAC_GYRO_RADIUS, ZODIAC_INNER_RADIUS, ZODIAC_MAIN_RADIUS, ZODIAC_OUTER_RADIUS, lonToVec, saturnRingYaw, skyBodyPositions, skyOrbitPoint } from '../src/lib/astro.ts';
import { nakshatraRelicCenter } from '../interactive/src/nakshatra-relic-geometry.ts';

globalThis.location = new URL('https://example.test/?layout=portrait');
const { Orbit, setCamera } = await import('../interactive/src/cam.ts');
const { CENTERED_CAMERA_FRAME, fitFilmCameraFrame } = await import('../interactive/src/layout.ts');
const projection = await import('../interactive/src/project.ts');
delete globalThis.location;

const moon = (longitudeDeg) =>
  skyOrbitPoint({ id: 'Moon', planet: 'Moon', sign: 'Aries', longitudeDeg });

const planets = ['Sun', 'Moon', 'Mercury', 'Venus', 'Mars', 'Jupiter', 'Saturn', 'Uranus', 'Neptune', 'Pluto', 'Rahu', 'Ketu'];
const outerPlanets = ['Uranus', 'Neptune', 'Pluto'];
const atLongitude = (planet, longitudeDeg) => ({ id: planet, planet, longitudeDeg });
const conjunction = (longitude) => ({ bodies: planets.map((planet) => atLongitude(planet, longitude + (planet === 'Ketu' ? 180 : 0))) });
const orbitCamera = (yaw, pitch, distance, point = new Vector3()) => {
  const pos = new Vector3(Math.sin(yaw) * Math.cos(pitch), Math.sin(pitch), Math.cos(yaw) * Math.cos(pitch));
  return { pos: pos.multiplyScalar(distance).add(point), look: point, fov: 48 };
};

const radial = (point) => Math.hypot(point.x, point.z);
const extent = (planet) => BODY_RADII[planet] * (planet === 'Saturn' ? SATURN_RING_SCALE : 1);

test('Sky keeps the inner centers between the zodiac glyphs and Nakshatra and the three outer bodies beyond it', () => {
  const nakshatraRadius = radial(nakshatraRelicCenter(0));
  assert.equal(ZODIAC_INNER_RADIUS, 42.5);
  assert.equal(ZODIAC_MAIN_RADIUS, 55.5);
  assert.ok(HOUSE_GLYPH_RADIUS + SIGN_ART_SCALE / 2 < ZODIAC_INNER_RADIUS);
  assert.ok(ZODIAC_DASH_RADIUS > ZODIAC_INNER_RADIUS && ZODIAC_DASH_RADIUS < ZODIAC_MAIN_RADIUS);
  assert.ok(nakshatraRadius > ZODIAC_MAIN_RADIUS && ZODIAC_OUTER_RADIUS > nakshatraRadius);
  const viewport = { width: 1080, height: 1920, scale: 428 / 1080, cameraFrame: CENTERED_CAMERA_FRAME };
  const chart = conjunction(233);
  const worldPositions = skyBodyPositions(chart);
  for (const [pitch, distance, selected] of [[0.12, 46, null], [0.82, 150, null], [1.5, 150, null], [0.55, 31, 'Moon']]) {
    const target = selected ? worldPositions.get(selected) : new Vector3();
    for (const turn of [0, 60, 120, 180, 240, 300]) {
      const cam = orbitCamera((323 + turn) * Math.PI / 180, pitch, distance, target);
      const positions = projection.skyBodyLayout(chart, cam, viewport);
      for (const body of chart.bodies) {
        const { point } = positions.get(body.id);
        assert.ok(point.distanceTo(worldPositions.get(body.id)) < 1e-9, `${body.id} moves as the camera turns`);
        const radius = radial(point);
        if (outerPlanets.includes(body.planet)) {
          assert.ok(radius - BODY_RADII[body.planet] > nakshatraRadius, `${body.id} must stay beyond the Nakshatra centers`);
          assert.ok(radius + BODY_RADII[body.planet] < ZODIAC_GYRO_RADIUS, `${body.id} extends beyond the outermost ring`);
        } else {
          assert.ok(radius >= ZODIAC_INNER_RADIUS - 1e-8 &&
            radius <= ZODIAC_MAIN_RADIUS + 1e-8 && radius + extent(body.planet) < nakshatraRadius,
            `${body.id} reaches ${radius.toFixed(2)} at pitch ${pitch} and turn ${turn}`);
        }
      }

      const { point: rahu } = positions.get('Rahu');
      const { point: ketu } = positions.get('Ketu');
      assert.ok(Math.abs(rahu.y - ketu.y) < 1e-9);
      assert.ok(Math.hypot(rahu.x + ketu.x, rahu.z + ketu.z) < 1e-9);
    }
  }
});

test('a conjunction keeps every body on its assigned orbit and at its exact longitude', () => {
  const chart = conjunction(233);
  const positions = skyBodyPositions(chart);
  const alone = new Map(chart.bodies.map((body) => [body.id, skyBodyPositions({ bodies: [body] }).get(body.id)]));
  const heights = new Set();
  for (const body of chart.bodies) {
    const point = positions.get(body.id);
    assert.deepEqual(point.toArray(), alone.get(body.id).toArray(), `${body.id} shifted during conjunction`);
    assert.ok(point.distanceTo(lonToVec(body.longitudeDeg, radial(point), point.y)) < 1e-8);
    if (!outerPlanets.includes(body.planet)) {
      assert.ok(point.y >= LIFT && point.y <= 3.5);
      heights.add(point.y);
    }
  }
  assert.deepEqual([...heights].sort(), [1.6, 3]);
});

test('Sky follows the requested tracks and body sizes at exact conjunction', () => {
  const positions = skyBodyPositions(conjunction(233));
  const expected = {
    Sun: [42.5, 1.6, 1.86], Mercury: [45.010, 3, 0.8], Venus: [46.485, 1.6, 1.02],
    Moon: [48.096, 3, 0.9], Rahu: [49.102, 1.6, 0.61], Ketu: [49.102, 1.6, 0.61],
    Mars: [50.302, 3, 1.02], Jupiter: [52.696, 1.6, 1.54], Saturn: [55.5, 3, 1.38],
    Uranus: [63, 1.8, 1.19], Neptune: [67, 2.4, 1.16], Pluto: [71, 2.9, 0.99],
  };
  for (const [planet, [radius, height, sphereRadius]] of Object.entries(expected)) {
    const point = positions.get(planet);
    assert.ok(Math.abs(radial(point) - radius) < 1e-9, planet + ' orbit radius');
    assert.ok(Math.abs(point.y - height) < 1e-9, planet + ' orbit height');
    assert.equal(BODY_RADII[planet], sphereRadius, planet + ' sphere radius');
  }
});

test('body surfaces stay apart even when the planets have the same longitude', () => {
  const positions = skyBodyPositions(conjunction(233));
  for (const [i, planet] of planets.entries()) {
    for (const other of planets.slice(i + 1)) {
      const gap = positions.get(planet).distanceTo(positions.get(other)) - BODY_RADII[planet] - BODY_RADII[other];
      assert.ok(gap >= 0.21, `${planet} and ${other} are only ${gap.toFixed(3)} units apart`);
    }
  }
});

test("Saturn's ring plane clears Jupiter through a conjunction", () => {
  for (let longitude = 0; longitude < 360; longitude += 15) {
    const positions = skyBodyPositions(conjunction(longitude));
    const saturn = positions.get('Saturn'), jupiter = positions.get('Jupiter');
    const normal = new Vector3(0, Math.cos(SATURN_RING_TILT), Math.sin(SATURN_RING_TILT))
      .applyAxisAngle(new Vector3(0, 1, 0), saturnRingYaw(saturn));
    const clearance = Math.abs(normal.dot(jupiter.clone().sub(saturn))) - BODY_RADII.Jupiter;
    assert.ok(clearance > 0, `Saturn's ring plane intersects Jupiter at ${longitude}°`);
    for (const other of planets.filter(planet => planet !== 'Saturn' && planet !== 'Jupiter')) {
      assert.ok(saturn.distanceTo(positions.get(other)) > extent('Saturn') + BODY_RADII[other],
        `Saturn's ring reaches ${other} at ${longitude}°`);
    }
  }
});

test('Sky conjunction labels stay legible through camera and viewport changes', () => {
  const viewport = { width: 1080, height: 1920, scale: 390 / 1080, cameraFrame: CENTERED_CAMERA_FRAME };
  const narrow = { ...viewport, height: 2280, scale: 320 / 1080, cameraFrame: { lift: 0.1, zoom: 0.85 } };
  const chart = conjunction(233);
  const labelWidths = new Map(planets.map((planet, i) => [planet, 75 + i * 17]));
  const yaw = (233 + 90) * Math.PI / 180;
  const cams = [orbitCamera(yaw, 0.82, 150), orbitCamera(yaw + Math.PI, 0.21, 84), orbitCamera(yaw, 0.55, 31, skyBodyPositions(chart).get('Moon'))];
  for (const [cam, frame, selected] of [[cams[0], viewport, null], [cams[1], viewport, null], [cams[2], viewport, 'Moon'], [cams[2], narrow, 'Moon']]) {
    const positions = projection.skyBodyLayout(chart, cam, frame);
    const labels = projection.skyLabelLayout(positions, labelWidths, 25, frame);
    const inFrame = [...positions.values()].filter(({ disc }) => disc && disc.x >= 0 && disc.x <= frame.width && disc.y >= 0 && disc.y <= frame.height);
    assert.ok(inFrame.length >= 5);
    assert.equal(labels.size, inFrame.length);
    const boxes = [...labels.values()];
    for (const [index, a] of boxes.entries()) {
      for (const b of boxes.slice(index + 1)) {
        assert.ok(a.x + a.width <= b.x || b.x + b.width <= a.x || a.y + 25 <= b.y || b.y + 25 <= a.y);
      }
    }
    if (selected) assert.ok(positions.get(selected).point.distanceTo(cam.look) < 1e-9);
  }
});

test('tapping aligned orbits selects the foreground sphere', () => {
  const viewport = { width: 1080, height: 1920, scale: 0.39, cameraFrame: CENTERED_CAMERA_FRAME };
  const chart = { bodies: [atLongitude('Sun', 233), atLongitude('Moon', 233)] };
  const world = skyBodyPositions(chart);
  const sun = world.get('Sun'), moon = world.get('Moon');
  const cam = { look: moon, pos: moon.clone().add(moon.clone().sub(sun).setLength(31)), fov: 48 };
  const hit = projection.hitTargetAt(viewport.width / 2, viewport.height / 2, chart, cam, viewport, true, false);
  assert.deepEqual(hit, { kind: 'body', id: 'Moon' });
});

test('a near-camera body outside the frame does not intercept taps on a visible body', () => {
  const viewport = { width: 1080, height: 1920, scale: 0.36, cameraFrame: { lift: 0.1, zoom: 1 } };
  const chart = { bodies: [atLongitude('Sun', 257.12), atLongitude('Moon', 193.15), atLongitude('Mercury', 257.30)] };
  const cam = orbitCamera(533 * Math.PI / 180, 0.55, 24, skyOrbitPoint(chart.bodies[0]));
  const positions = projection.skyBodyLayout(chart, cam, viewport);
  const sun = positions.get('Sun').disc;
  assert.equal(positions.get('Moon').disc, undefined);
  assert.deepEqual(projection.hitTargetAt(sun.x, sun.y, chart, cam, viewport, true, false), { kind: 'body', id: 'Sun' });
});

test('the Moon moves along its orbit without jumping through a projected alignment', () => {
  const viewport = { width: 1080, height: 1920, scale: 0.39, cameraFrame: CENTERED_CAMERA_FRAME };
  const cam = orbitCamera(230 * Math.PI / 180, 0.55, 150);
  let previous;
  for (let step = 0; step <= 100; step++) {
    const longitude = 225 + step * 0.16;
    const chart = { bodies: [atLongitude('Sun', 233), atLongitude('Moon', longitude)] };
    const positions = projection.skyBodyLayout(chart, cam, viewport);
    const { disc } = positions.get('Moon');
    if (previous) {
      const distance = Math.hypot(disc.x - previous.x, disc.y - previous.y) * viewport.scale;
      assert.ok(distance < 6, `Moon moved ${distance.toFixed(1)} pixels at ${longitude.toFixed(2)}°`);
    }
    previous = disc;
  }
});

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
  const outerRing = Array.from({ length: 72 }, (_, i) => lonToVec(i * 5, ZODIAC_GYRO_RADIUS));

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
  assert.ok(expanded.top > header);
  assert.ok(expanded.bottom < expandedDock);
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

test('live planet focus accepts a new cinematic angle without resetting it during tracking', () => {
  const orbit = new Orbit();
  const first = moon(25);
  orbit.follow('Moon', first, 31, { yawOffset: 0.65, pitch: 0.9, retake: true });
  const selected = orbit.step(0, true);
  assert.ok(Math.abs(orbit.pitch - 0.9) < 1e-8);
  const next = moon(26);
  orbit.follow('Moon', next, 31, { yawOffset: 0.65, pitch: 0.9 });
  const tracked = orbit.step(0, true);
  assert.ok(tracked.look.distanceTo(next) < 1e-8);
  assert.ok(tracked.pos.clone().sub(next).distanceTo(selected.pos.clone().sub(first)) < 1e-8);
  orbit.follow('Moon', next, 31, { yawOffset: -0.4, pitch: 0.65, retake: true });
  assert.ok(orbit.step(0, true).pos.distanceTo(tracked.pos) > 1);
});

test('dragging the wide overview never flattens the wheel edge-on', () => {
  const width = 369, height = 800, header = 140, dock = 485;
  const ring = Array.from({ length: 72 }, (_, i) => lonToVec(i * 5, ZODIAC_GYRO_RADIUS));
  const ratio = (view) => {
    const camera = new PerspectiveCamera(48, width / height);
    setCamera(camera, view, fitFilmCameraFrame(width, height, header, dock));
    camera.updateMatrixWorld();
    const points = ring.map((point) => point.clone().project(camera));
    const ys = points.map((point) => (1 - point.y) * height / 2);
    const xs = points.map((point) => (1 + point.x) * width / 2);
    return (Math.max(...ys) - Math.min(...ys)) / (Math.max(...xs) - Math.min(...xs));
  };
  const orbit = new Orbit();
  orbit.drag(0, -2000);
  let view;
  for (let i = 0; i < 240; i++) view = orbit.step(1 / 60, false);
  assert.ok(ratio(view) > 0.45, `overview ratio ${ratio(view).toFixed(2)}`);

  // Zooming back out from a low close angle lifts the camera to the same readable overview.
  const close = new Orbit();
  close.zoom(-3000);
  close.drag(0, -2000);
  for (let i = 0; i < 240; i++) close.step(1 / 60, false);
  assert.ok(close.pitch < 0.3, `close shots keep low angles (${close.pitch.toFixed(2)})`);
  close.zoom(3000);
  for (let i = 0; i < 240; i++) view = close.step(1 / 60, false);
  assert.ok(ratio(view) > 0.45, `zoomed-out ratio ${ratio(view).toFixed(2)}`);
});

test('the overview wheel sits centred between the header and the dock on every phone', () => {
  const ring = Array.from({ length: 72 }, (_, i) => lonToVec(i * 5, ZODIAC_GYRO_RADIUS));
  for (const [width, height, header, dock] of [[369, 800, 140, 485], [390, 844, 150, 520], [440, 956, 150, 600], [320, 568, 110, 330]]) {
    const camera = new PerspectiveCamera(48, width / height);
    setCamera(camera, new Orbit().step(0, true), fitFilmCameraFrame(width, height, header, dock));
    camera.updateMatrixWorld();
    const ys = ring.map((point) => (1 - point.clone().project(camera).y) * height / 2);
    const above = Math.min(...ys) - header, below = dock - Math.max(...ys);
    const label = `${width}x${height}: above ${above.toFixed(0)}, below ${below.toFixed(0)}`;
    assert.ok(above > 0 && below > 0, `${label} — wheel must clear the header and the dock`);
    assert.ok(Math.abs(above - below) < (dock - header) * 0.12, `${label} — wheel is not centred`);
  }
});
