import assert from 'node:assert/strict';
import { test } from 'node:test';
import { PerspectiveCamera, Vector3 } from 'three';
import { cameraAspectForFilm, cameraNakshatraForFilm, cameraPacingForScene, pickCameraVariant } from '../interactive/src/camera_track.ts';
import { METEORS, OPENING_FRAMES, meteorHeadAt, meteorPhaseAt, meteorZoomAt } from '../interactive/src/opening_meteors.ts';

const portraitCamera = (shot) => {
  // Match setCamera's portrait field of view and lift for the caption area.
  const tan = Math.tan(shot.fov * Math.PI / 360) * 2.15;
  const camera = new PerspectiveCamera(2 * Math.atan(tan) * 180 / Math.PI, 9 / 16, 0.05, 20000);
  camera.position.copy(shot.pos);
  camera.lookAt(shot.look);
  camera.rotateX(-Math.atan(0.42 * tan));
  camera.updateMatrixWorld();
  return camera;
};

test('the opening train travels right to left, freezes together and zooms before the cut', () => {
  const sweep = OPENING_FRAMES - 36;
  const hold = OPENING_FRAMES - 17;
  const zoom = OPENING_FRAMES - 7;
  assert.deepEqual([meteorPhaseAt(sweep), meteorPhaseAt(hold), meteorPhaseAt(zoom)], ['sweep', 'hold', 'zoom']);
  const visible = METEORS.filter((meteor) => {
    const { x, y } = meteorHeadAt(meteor, hold);
    return x > 0 && x < 1 && y > 0 && y < 1;
  });
  assert.ok(visible.length >= 12);
  for (const meteor of visible) {
    assert.ok(meteorHeadAt(meteor, sweep).x > meteorHeadAt(meteor, hold).x);
    assert.deepEqual(meteorHeadAt(meteor, hold), meteorHeadAt(meteor, zoom));
  }
  assert.equal(meteorZoomAt(hold), 0);
  assert.ok(meteorZoomAt(zoom) > 0 && meteorZoomAt(zoom) < 1);
  assert.equal(meteorZoomAt(OPENING_FRAMES), 1);
});

test('each committed scene can change its camera and only adds beats the narration can hold', () => {
  for (const scene of ['SKY', 'ASC', 'PLANET_HOUSE_SIGN', 'PLANET_NAKSHATRA', 'HOUSE_LORD', 'PLANET_ASPECT']) {
    const choices = [0, 1, 2].map((seed) => pickCameraVariant(seed));
    assert.equal(new Set(choices.map((variant) => cameraPacingForScene(scene, variant, 20).move)).size, 3);
    for (const variant of choices) {
      assert.notEqual(pickCameraVariant(variant, variant), variant);
      assert.equal(cameraPacingForScene(scene, variant, 5).detailAt, undefined);
    }
  }
  const medium = cameraPacingForScene('PLANET_HOUSE_SIGN', 1, 11);
  assert.ok(medium.detailAt >= 3 && medium.detailAt <= 7);
  assert.equal(medium.pullBackAt, undefined);
  const long = cameraPacingForScene('PLANET_HOUSE_SIGN', 1, 20);
  assert.ok(long.detailAt >= 3 && long.pullBackAt - long.detailAt >= 4 && 20 - long.pullBackAt >= 3);
  assert.equal(cameraPacingForScene('PLANET_ASPECT', 1, 20).detailAt, undefined);
});

test('every aspect angle fits its source, destination and arc in the portrait stage', () => {
  for (const points of [
    [new Vector3(-47, 2, -3), new Vector3(2, 20, 0), new Vector3(43, 0, 6)],
    [new Vector3(2, 3, 43), new Vector3(18, 13, 32), new Vector3(35, 0, 20)],
  ]) {
    for (const progress of [0, 0.45, 1]) {
      const positions = [];
      for (const variant of [0, 1, 2]) {
        const shot = cameraAspectForFilm(points, progress, true, variant);
        positions.push(shot.pos.toArray().join(','));
        const camera = portraitCamera(shot);
        for (const point of points) {
          const projected = point.clone().project(camera);
          assert.ok(Math.abs(projected.x) < 0.88 && projected.y > 0.12 && projected.y < 0.88 && projected.z < 1);
        }
      }
      assert.equal(new Set(positions).size, 3);
    }
  }
});

test('a Nakshatra shot keeps the chart subject and its constellation separately visible', () => {
  const point = (radius, longitude, y) => new Vector3(radius * Math.cos(longitude), y, -radius * Math.sin(longitude));
  const relic = point(53.4, 1.8, 2);
  for (const longitude of [1.8 - 0.11, 1.8, 1.8 + 0.11]) {
    const planet = point(48, longitude, 2.2);
    for (const variant of [0, 1, 2]) {
      const shot = cameraNakshatraForFilm(planet, relic, 1.1, 0.6, variant, 1, 0);
      const camera = portraitCamera(shot);
      const visiblePlanet = planet.clone().project(camera);
      const visibleRelic = relic.clone().project(camera);
      for (const p of [visiblePlanet, visibleRelic]) assert.ok(Math.abs(p.x) < 0.9 && p.y > 0.1 && p.y < 0.88);
      assert.ok(visiblePlanet.distanceTo(visibleRelic) > 0.16, 'The constellation must not sit behind the planet');
    }
  }
});
