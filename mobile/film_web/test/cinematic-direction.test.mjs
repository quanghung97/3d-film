import assert from 'node:assert/strict';
import { test } from 'node:test';
import { PerspectiveCamera, Vector3 } from 'three';
import { planCinematicCamera } from '../interactive/src/cinematic-direction.ts';
import { cinematicShotsFor, aspectPathsFor } from '../interactive/src/cinematic-shots.ts';
import { cameraReadingDeparture, cameraRestForTarget } from '../interactive/src/camera_track.ts';
import { bodyPos, BODY_RADII, HOUSE_GLYPH_RADIUS, HOUSE_MARKER_RADIUS, lonToVec, SATURN_RING_SCALE, ZODIAC_GYRO_RADIUS } from '../src/lib/astro.ts';

const signs = ['Aries', 'Taurus', 'Gemini', 'Cancer', 'Leo', 'Virgo', 'Libra', 'Scorpio', 'Sagittarius', 'Capricorn', 'Aquarius', 'Pisces'];
const bodies = [
  ['Jupiter', 'Capricorn', '8°', 10], ['Saturn', 'Aquarius', '27°', 11],
  ['Sun', 'Cancer', '23°', 4], ['Mars', 'Cancer', '10°', 4],
  ['Moon', 'Capricorn', '12°', 10],
].map(([planet, sign, degree, houseNumber]) => ({ id: planet.toLowerCase(), planet, sign, degree, houseNumber }));
const chart = {
  schemaVersion: 1, mode: 'vedic', locale: 'en', referenceDate: '2000-01-01', birthTimeVerified: true,
  ascendant: { sign: 'Aries', degree: '8°' }, bodies,
  houses: signs.map((sign, i) => ({ id: String(i + 1), number: i + 1, sign, planets: bodies.filter(body => body.houseNumber === i + 1).map(body => body.planet) })),
  aspects: [{ id: 'jupiter-4', sourcePlanet: 'Jupiter', targetHouseNumber: 4 }],
};
const reading = (target, ruleScene = 'PLANET_HOUSE_SIGN') => ({
  id: target.id, kind: 'fact', kicker: '', label: '', data: '', group: 'overview', locale: 'en', target, ruleScene,
  text: 'This is your place in the sky. Look at its influence on your chart. The house is a setting for your inner world. These themes develop in different ways over time.',
});
const placement = reading({ kind: 'body', id: 'jupiter', bodyId: 'jupiter', houseNumber: 10, emphasizeHouse: true });
const subject = bodyPos(bodies[0], chart);
const plan = (options = {}, entry = placement, payload = chart) => planCinematicCamera(entry, payload, {
  portrait: true, duration: 32, speechSeconds: 31, seed: 0, ...options,
});
const samePose = (a, b) => {
  assert.ok(a.pos.distanceTo(b.pos) < 1e-8);
  assert.ok(a.look.distanceTo(b.look) < 1e-8);
  assert.ok(Math.abs(a.fov - b.fov) < 1e-8);
};

test('repeated placement readings use diverse opening compositions, order and rhythm', () => {
  const history = [];
  const lengths = new Set(), openings = new Set(), sequences = new Set(), rhythms = new Set();
  for (let seed = 0; seed < 30; seed++) {
    const direction = plan({ seed, history: history.slice(-8) });
    const sequence = direction.sequence;
    assert.ok(sequence.includes('portrait'));
    assert.ok(sequence.includes('house-exterior'));
    if (history.length) assert.notEqual(sequence[0], history.at(-1)[0]);
    openings.add(sequence[0]);
    lengths.add(sequence.length);
    sequences.add(sequence.join('/'));
    rhythms.add(direction.shots.map(({ start }) => start.toFixed(1)).join('/'));
    history.push(sequence);
  }
  assert.ok(openings.size >= 5, `only ${openings.size} opening compositions`);
  assert.ok(sequences.size >= 7);
  assert.ok(lengths.size >= 2);
  assert.ok(rhythms.size >= 8);
});

test('short readings keep one composition, and longer readings have time to establish each shot', () => {
  for (const duration of [4, 7.5, 11, 18, 32]) {
    const from = cameraRestForTarget(lonToVec(105), 1, 'crane', 1, true);
    const direction = plan({ start: from, duration, speechSeconds: duration - 1.25 });
    assert.equal(direction.shots[0].start, 0);
    assert.equal(direction.shots.at(-1).end, duration);
    if (duration < 8) assert.equal(direction.sequence.length, 1);
    else if (direction.shots.length > 1) {
      for (const shot of direction.shots) assert.ok(shot.end - shot.arrival >= 2.2 - 1e-8);
    }
  }
  for (let seed = 0; seed < 24; seed++) {
    const direction = plan({ duration: 5, speechSeconds: 3.75, seed });
    assert.ok(!direction.sequence.includes('house-insert'), 'a brief planet reading must still establish the planet');
  }
});

test('camera timing is continuous, preserves an outgoing pose and can be sampled in any order', () => {
  const start = cameraReadingDeparture(cameraRestForTarget(lonToVec(105), 1, 'arc', 0.9), 1);
  const direction = plan({ start, exitSeconds: 3, seed: 5 });
  samePose(direction.camera(0), start);
  const saved = direction.camera(17.2);
  let previous = start;
  let wide = false;
  for (let frame = 1; frame <= 32 * 60; frame++) {
    const shot = direction.camera(frame / 60);
    const turn = previous.look.clone().sub(previous.pos).angleTo(shot.look.clone().sub(shot.pos));
    assert.ok(turn < 3 * Math.PI / 180, `whip at ${frame / 60}s`);
    assert.ok(previous.pos.distanceTo(shot.pos) < 5, `jump at ${frame / 60}s`);
    wide ||= Math.hypot(shot.pos.x, shot.pos.z) > 90 && shot.pos.y > 60 && shot.look.length() < 1;
    previous = shot;
  }
  assert.ok(wide, 'the previous exterior transition must still reveal the full wheel');
  assert.ok(previous.pos.dot(subject.clone().setY(0).normalize()) > ZODIAC_GYRO_RADIUS);
  samePose(direction.camera(17.2), saved);
  const restored = plan({ start, exitSeconds: 3, seed: 5, preferred: direction.sequence });
  samePose(restored.camera(17.2), saved);
});

test('foreground and two-body compositions require actual bodies in the chart', () => {
  const pair = cinematicShotsFor(placement, chart, true, 2).find(({ kind }) => kind === 'two-shot');
  assert.ok(pair);
  const alone = { ...chart, bodies: [bodies[0]] };
  const choices = cinematicShotsFor(placement, alone, true, 2).map(({ kind }) => kind);
  assert.ok(!choices.includes('two-shot') && !choices.includes('foreground'));
  assert.ok(choices.includes('house-insert') && choices.includes('house-exterior'));
});

test('parallax and paired shots keep the primary body clear of neighboring planets', () => {
  const sun = reading({ kind: 'body', id: 'sun', bodyId: 'sun', houseNumber: 4, emphasizeHouse: true });
  const main = bodyPos(bodies[2], chart), neighbor = bodyPos(bodies[3], chart);
  const library = cinematicShotsFor(sun, chart, true, 1);
  for (const kind of ['foreground', 'two-shot']) {
    const shot = library.find((candidate) => candidate.kind === kind);
    assert.ok(shot, `expected a safe ${kind} with the real neighboring planet`);
    for (const k of [0, 0.25, 0.5, 0.75, 1]) {
      const camera = cameraFor(shot.camera(k), true);
      const a = main.clone().project(camera), b = neighbor.clone().project(camera);
      assert.ok(Math.abs(a.x) < 0.8 && Math.abs(a.y) < 0.8);
      assert.ok(Math.abs(b.x) < 1.05 && Math.abs(b.y) < 1.05);
      assert.ok(Math.hypot(a.x - b.x, a.y - b.y) > 0.15);
    }
  }
});

const cameraFor = (shot, portrait) => {
  const tan = Math.tan(shot.fov * Math.PI / 360) * (portrait ? 2.15 : 1);
  const camera = new PerspectiveCamera(2 * Math.atan(tan) * 180 / Math.PI, portrait ? 9 / 16 : 16 / 9, 0.05, 20000);
  camera.position.copy(shot.pos);
  camera.lookAt(shot.look);
  camera.updateMatrixWorld();
  return camera;
};

test('the whole wheel, house detail and planet portraits fit both display directions', () => {
  const saturn = reading({ kind: 'body', id: 'saturn', bodyId: 'saturn', houseNumber: 11, emphasizeHouse: true });
  const house = reading({ kind: 'house', id: '10', houseNumber: 10 }, undefined);
  for (const portrait of [true, false]) {
    for (const seed of [0, 1, 2, 3, 4, 5]) {
      const mapShots = cinematicShotsFor(reading({ kind: 'overview', id: 'sky' }, 'SKY'), chart, portrait, seed);
      const insert = cinematicShotsFor(house, chart, portrait, seed).find(({ kind }) => kind === 'house-insert');
      const close = cinematicShotsFor(saturn, chart, portrait, seed).find(({ kind }) => kind === 'portrait');
      const saturnCenter = bodyPos(bodies[1], chart);
      for (const k of [0, 0.5, 1]) {
        const check = (shot, points) => {
          const camera = cameraFor(shot.camera(k), portrait);
          for (const point of points) {
            const p = point.clone().project(camera);
            assert.ok(Math.abs(p.x) < 0.98 && Math.abs(p.y) < 0.98 && p.z < 1, `${shot.kind} crops the subject`);
          }
        };
        for (const map of mapShots) check(map, Array.from({ length: 72 }, (_, i) => lonToVec(i * 5, ZODIAC_GYRO_RADIUS)));
        check(insert, [lonToVec(285, HOUSE_MARKER_RADIUS), lonToVec(285, HOUSE_GLYPH_RADIUS)]);
        check(close, Array.from({ length: 12 }, (_, i) =>
          saturnCenter.clone().add(lonToVec(i * 30, BODY_RADII.Saturn * SATURN_RING_SCALE))));
        if (!portrait) {
          const camera = cameraFor(close.camera(k), false);
          const center = saturnCenter.clone().project(camera);
          assert.ok(center.x < -0.12 && center.y > 0, 'the planet stays above and left of the landscape reading panel');
        }
      }
    }
  }
});

test('directed aspects establish the real complete arc and can travel along it', () => {
  const aspect = reading({ kind: 'aspect', id: 'jupiter-4', bodyId: 'jupiter', houseNumber: 4 }, 'PLANET_ASPECT');
  const paths = aspectPathsFor(chart, ['jupiter-4']);
  assert.equal(paths.length, 1);
  const directions = Array.from({ length: 18 }, (_, seed) => plan({ seed }, aspect));
  assert.ok(directions.every(({ sequence }) => sequence.includes('aspect-wide')));
  assert.ok(directions.some(({ sequence }) => sequence.includes('aspect-track')));
  for (const direction of directions) {
    const firstLink = direction.shots.findIndex(({ shot }) => shot.beat === 'aspect');
    assert.ok(direction.shots.slice(firstLink).every(({ shot }) => shot.beat === 'aspect'));
  }
  const follow = cinematicShotsFor(aspect, chart, true, 2, paths).find(({ kind }) => kind === 'aspect-track');
  assert.ok(follow.camera(1).look.distanceTo(paths[0].points.at(-1)) < follow.camera(0).look.distanceTo(paths[0].points.at(-1)) / 3);
  assert.deepEqual(plan({ duration: 5, speechSeconds: 4 }, aspect).sequence, ['aspect-wide']);
  for (let seed = 0; seed < 12; seed++) {
    const article = plan({ seed, paths }, { ...placement, ruleScene: undefined });
    assert.ok(article.sequence.includes('aspect-wide'), 'a long planet article retains its related aspect context');
  }
});

test('ASC, planetary mansions and a wide sky have their own sequences throughout the narration', () => {
  const asc = reading({ kind: 'ascendant', id: 'ascendant', houseNumber: 1 }, 'ASC');
  const mansion = reading({ ...placement.target, focusNakshatra: true }, 'PLANET_NAKSHATRA');
  const sky = reading({ kind: 'overview', id: 'sky' }, 'SKY');
  for (const entry of [asc, mansion, sky]) {
    const history = [];
    for (let seed = 0; seed < 12; seed++) {
      const direction = plan({ seed, history: history.slice(-8), duration: 26, speechSeconds: 24.75 }, entry);
      if (entry === sky) assert.ok(direction.shots.every(({ shot }) => shot.beat === 'wide'));
      else assert.ok(direction.sequence.some((kind) => kind === 'mansion-pair' || kind === 'mansion-reveal'));
      history.push(direction.sequence);
    }
    assert.ok(new Set(history.map((sequence) => sequence.join('/'))).size >= 4);
  }
});
