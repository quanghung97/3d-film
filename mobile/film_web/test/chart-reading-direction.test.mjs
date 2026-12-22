import assert from 'node:assert/strict';
import { test } from 'node:test';
import { groupsForChart, readingForChart, readingsForChart } from '../interactive/src/content.ts';
import { Orbit } from '../interactive/src/cam.ts';
import { chartReadingShots } from '../interactive/src/chart-reading-shots.ts';
import { nakshatraRelicCenter } from '../interactive/src/nakshatra-relic-geometry.ts';
import { applyCam, hitTargetAt, toScreen } from '../interactive/src/project.ts';
import { curveFor } from '../src/fullfilm/aspect-curve.ts';
import { bodyPos, bodyLongitude, skyOrbitPoint } from '../src/lib/astro.ts';
import { HOUSE_GLYPH_RADIUS, HOUSE_MARKER_RADIUS, lonToVec } from '../src/lib/astro.ts';

const chart = {
  mode: 'vedic', locale: 'en', birthTimeVerified: true, referenceDate: '2026-12-08',
  ascendant: { sign: 'Pisces', degree: '14°00′' },
  bodies: [
    { id: 'jupiter', planet: 'Jupiter', sign: 'Cancer', degree: '8°00′' },
    { id: 'moon', planet: 'Moon', sign: 'Cancer', degree: '25°00′' },
  ],
  houses: [{ number: 9, sign: 'Scorpio', planets: [] }, { number: 11, sign: 'Capricorn', planets: [] }],
  aspects: [
    { id: 'jupiter-9', sourcePlanet: 'Jupiter', targetHouseNumber: 9 },
    { id: 'jupiter-11', sourcePlanet: 'Jupiter', targetHouseNumber: 11 },
    { id: 'moon-11', sourcePlanet: 'Moon', targetHouseNumber: 11 },
  ],
};

test('both birth charts keep the Sky tracks when planets share a longitude', () => {
  const vedic = {
    ...chart,
    bodies: [
      { id: 'sun', planet: 'Sun', sign: 'Cancer', degree: '25°00′' },
      { id: 'mercury', planet: 'Mercury', sign: 'Cancer', degree: '25°00′' },
      { id: 'saturn', planet: 'Saturn', sign: 'Cancer', degree: '25°00′' },
      ...chart.bodies.map(body => ({ ...body, degree: '25°00′' })),
    ],
  };
  const western = { ...vedic, mode: 'western' };
  for (const body of vedic.bodies) {
    const track = skyOrbitPoint({ ...body, longitudeDeg: bodyLongitude(body) });
    assert.ok(bodyPos(body, vedic).distanceTo(track) < 1e-9, body.planet + ' in Vedic chart');
    assert.ok(bodyPos(body, western).distanceTo(track) < 1e-9, body.planet + ' in Western chart');
  }
});

test('opposite chart nodes share a fixed radius and height through conjunctions', () => {
  for (const [mode, north, south] of [['vedic', 'Rahu', 'Ketu'], ['western', 'North Node', 'South Node']]) {
    const bodies = [
      { id: 'rahu', planet: north, sign: 'Aries', degree: '0' },
      { id: 'ketu', planet: south, sign: 'Libra', degree: '0' },
      { id: 'saturn', planet: 'Saturn', sign: 'Libra', degree: '0' },
    ];
    const current = { ...chart, mode, bodies };
    const [rahu, ketu, saturn] = bodies.map(body => bodyPos(body, current));
    for (const point of [rahu, ketu]) {
      assert.ok(Math.abs(Math.hypot(point.x, point.z) - 49.102) < 1e-9, mode + ' node radius');
      assert.ok(Math.abs(point.y - 1.6) < 1e-9, mode + ' node height');
    }
    assert.ok(Math.hypot(rahu.x + ketu.x, rahu.z + ketu.z) < 1e-9);
    assert.ok(saturn.distanceTo(ketu) > 3.174 + 0.61);
  }
});

test('each wheel Nakshatra has a standalone article in both chart modes', () => {
  const textByMode = [];
  for (const [mode, groupTitle] of [['vedic', 'Nakshatra'], ['western', 'Lunar Mansions']]) {
    const current = { ...chart, mode };
    const group = groupsForChart(current).find(({ title }) => title === groupTitle);
    assert.ok(group, `expected the ${groupTitle} section`);
    assert.equal(group.ids.length, 27);
    assert.equal(new Set(group.ids).size, 27);
    assert.ok(!readingsForChart(current).some(({ group }) => group === 'deeper'));
    const articles = group.ids.map((id) => readingForChart(current, id));
    assert.equal(new Set(articles.map(({ text }) => text)).size, 27);
    assert.ok(articles.every(({ text, target }) => text.length > 50 && target.kind === 'nakshatra'));
    assert.equal(articles[0].text,
      "Ashwini is the star of new beginnings, speed, and divine healing. It is symbolized by a horse's head and associated with the power to swiftly achieve one's goals and bring rapid healing.");
    assert.equal(articles[8].text,
      'Ashlesha is the star of embrace, hidden wisdom, binding energy, and transformation. It is symbolized by a coiled serpent and associated with the power to inflict poison, dissolve poison, bind, release, and penetrate deeply.');
    assert.match(articles[26].text,
      /^Revati is the star of safe passage.*a fish, a pair of fish, or a small drum.*the power to nourish, protect, and foster growth through sustenance\.$/);
    textByMode.push(articles.map(({ id, text }) => [id, text]));
  }
  assert.deepEqual(textByMode[0], textByMode[1]);
});

test('all 27 lunar mansion readings omit the Sanskrit subtitle in every Film locale', () => {
  for (const mode of ['vedic', 'western']) {
    for (const locale of ['en', 'es', 'fr', 'ja', 'ko', 'vi', 'zh']) {
      const articles = readingsForChart({ ...chart, mode, locale }).filter(({ target }) => target.kind === 'nakshatra');
      assert.equal(articles.length, 27);
      for (const { label, kicker, data, text } of articles) {
        assert.equal(kicker, '', `${mode}/${locale}: ${label} has an eyebrow`);
        assert.equal(data, '', `${mode}/${locale}: ${label} has a subtitle`);
        assert.doesNotMatch(label + text, /\p{Script=Devanagari}/u);
        if (locale === 'vi') assert.doesNotMatch(text, /\bnakshatra\b/i);
      }
    }
  }
});

test('a tap near the planet wins where an aspect line is within reach', () => {
  const viewport = { width: 1080, height: 1920, scale: 390 / 1080, cameraFrame: { lift: 0, zoom: 1 } };
  const cam = new Orbit().step(0, true);
  applyCam(cam, viewport);
  const point = toScreen(bodyPos(chart.bodies[0], chart), viewport);
  const curve = curveFor({ id: 'jupiter-9', from: 'Jupiter', to: 9, kind: 'aspect' }, chart);
  const near = toScreen(curve.getPointAt(0.10), viewport);
  const middle = toScreen(curve.getPointAt(0.5), viewport);
  assert.ok(Math.hypot(near.x - point.x, near.y - point.y) * viewport.scale < 12);
  assert.deepEqual(hitTargetAt(near.x, near.y, chart, cam, viewport), { kind: 'body', id: 'jupiter' });
  assert.deepEqual(hitTargetAt(middle.x, middle.y, chart, cam, viewport), { kind: 'aspect', id: 'jupiter-9' });
  assert.notEqual(hitTargetAt(middle.x, middle.y, chart, cam, viewport, false, false)?.kind, 'aspect');
});

test('a planet or its aspect starts on the planet, shows each outgoing aspect and returns closer', () => {
  for (const [id, aspects] of [
    ['body-jupiter', ['aspect-jupiter-9', 'aspect-jupiter-11']],
    ['aspect-jupiter-11', ['aspect-jupiter-11', 'aspect-jupiter-9']],
    ['body-moon', ['aspect-moon-11']],
  ]) {
    const selected = readingForChart(chart, id);
    const shots = chartReadingShots(selected, chart);
    const planet = `body-${selected.target.bodyId}`;
    assert.deepEqual(shots.map(({ reading }) => reading.id), [planet, planet, ...aspects, planet]);
    assert.ok(shots.filter(({ beat }) => beat === 'aspect').every(({ duration }) => duration >= 4.5 && duration <= 6));
    const distance = ({ pos, look }) => pos.distanceTo(look);
    assert.ok(distance(shots.at(-1).camera(1)) < distance(shots[0].camera(1)));
    assert.ok(shots[0].camera(1).pos.distanceTo(shots[1].camera(1).pos) > 3);
  }
  const noAspects = { ...chart, aspects: [] };
  const shots = chartReadingShots(readingForChart(noAspects, 'body-jupiter'), noAspects);
  assert.deepEqual(shots.map(({ beat }) => beat), ['entry', 'entry', 'macro']);
});

test('a standalone Nakshatra uses three different views of the same relic and zooms in', () => {
  const viewport = { width: 1080, height: 1920, scale: 390 / 1080, cameraFrame: { lift: 0, zoom: 1 } };
  const cam = new Orbit().step(0, true);
  const relic = nakshatraRelicCenter(15);
  applyCam(cam, viewport);
  const point = toScreen(relic, viewport);
  assert.deepEqual(hitTargetAt(point.x, point.y, chart, cam, viewport), { kind: 'nakshatra', id: '16' });

  const reading = readingForChart(chart, 'nakshatra-16');
  const shots = chartReadingShots(reading, chart);
  const poses = shots.map((shot) => shot.camera(1));
  assert.deepEqual(shots.map((shot) => shot.reading.id), Array(3).fill(reading.id));
  const distances = poses.map(({ pos, look }) => {
    assert.ok(look.distanceTo(relic) / pos.distanceTo(relic) <= 0.18 + Number.EPSILON);
    return pos.distanceTo(relic);
  });
  assert.ok(distances[0] > distances[1] && distances[1] > distances[2]);
  assert.ok(poses[0].pos.distanceTo(poses[1].pos) > 4);
  assert.ok(poses[1].pos.distanceTo(poses[2].pos) > 4);
});

test('a house tap establishes the sector and settles closer to its marker and sign', () => {
  for (const id of ['house-9', 'house-11']) {
    const reading = readingForChart(chart, id);
    const shots = chartReadingShots(reading, chart);
    assert.deepEqual(shots.map(({ reading }) => reading.id), [id, id]);
    const first = shots[0].camera(1), detail = shots[1].camera(1);
    assert.ok(detail.pos.distanceTo(detail.look) < first.pos.distanceTo(first.look));
    assert.ok(Math.hypot(detail.look.x, detail.look.z) > 29);
    assert.ok(Math.hypot(detail.look.x, detail.look.z) < 39);
  }
});

test('zodiac glyphs have their own selectable readings, even without verified houses', () => {
  const viewport = { width: 1080, height: 1920, scale: 390 / 1080, cameraFrame: { lift: 0, zoom: 1 } };
  const cam = new Orbit().step(0, true);
  const glyph = lonToVec(225, HOUSE_GLYPH_RADIUS, 0.05);
  const roman = lonToVec(225, HOUSE_MARKER_RADIUS, 0.04);
  applyCam(cam, viewport);
  const signScreen = toScreen(glyph, viewport), houseScreen = toScreen(roman, viewport);
  assert.deepEqual(hitTargetAt(signScreen.x, signScreen.y, chart, cam, viewport), { kind: 'sign', id: '8' });
  assert.deepEqual(hitTargetAt(houseScreen.x, houseScreen.y, chart, cam, viewport), { kind: 'house', id: '9' });
  for (const mode of ['vedic', 'western']) {
    for (const locale of ['en', 'vi', 'es', 'fr', 'ja', 'ko', 'zh']) {
      const unverified = { ...chart, mode, locale, birthTimeVerified: false, houses: undefined };
      assert.equal(readingsForChart(unverified).filter(reading => reading.target.kind === 'sign').length, 12);
      const selected = readingForChart(unverified, 'sign-8');
      assert.ok(selected.text.length > 15);
      assert.ok(!selected.target.houseNumber);
      assert.deepEqual(hitTargetAt(signScreen.x, signScreen.y, unverified, cam, viewport), { kind: 'sign', id: '8' });
      assert.ok(chartReadingShots(selected, unverified).length >= 2);
    }
  }
});

test('revisiting a planet, house, sign, ASC or mansion produces a different opening camera', () => {
  for (const id of ['body-jupiter', 'house-9', 'sign-8', 'ascendant', 'nakshatra-9']) {
    const selected = readingForChart(chart, id);
    assert.ok(selected, id);
    const openings = new Set();
    for (let visit = 0; visit < 6; visit++) {
      const shots = chartReadingShots(selected, chart, visit);
      assert.ok(shots.length >= 2, id);
      const pose = shots[0].camera(1);
      openings.add(pose.pos.toArray().map(v => v.toFixed(2)).join('/'));
      assert.ok(shots.every(shot => shot.duration > 0));
    }
    assert.ok(openings.size >= 3, id);
  }
});

test('the 27 standalone articles vary elevation, direction and pacing instead of replaying one camera move', () => {
  const compositions = new Set();
  const rhythms = new Set();
  for (let index = 1; index <= 27; index++) {
    const reading = readingForChart(chart, `nakshatra-${index}`);
    const relic = nakshatraRelicCenter(index - 1);
    const shots = chartReadingShots(reading, chart);
    const outward = relic.clone().setY(0).normalize();
    const tangent = outward.clone().cross(relic.clone().set(0, 1, 0));
    const signatures = shots.map((shot) => {
      const offset = shot.camera(0.5).pos.clone().sub(relic);
      const pitch = Math.asin(offset.y / offset.length()) * 180 / Math.PI;
      const yaw = Math.atan2(offset.dot(tangent), offset.dot(outward)) * 180 / Math.PI;
      assert.ok(pitch >= 20, 'the relic remains legible above the wheel');
      return [Math.round(pitch / 5), Math.round(yaw / 10)].join(':');
    });
    compositions.add(signatures.join('/'));
    rhythms.add(shots.map(({ duration }) => duration).join('/'));
  }
  assert.ok(compositions.size >= 5);
  assert.ok(rhythms.size >= 3);
});

test('aspect lights follow the drawn endpoint between samples at 120 Hz', async () => {
  const { aspectPoint } = await import('../src/fullfilm/aspect-curve.ts');
  const curve = curveFor({ id: 'jupiter-9', from: 'Jupiter', to: 9, kind: 'aspect' }, chart);
  for (const steps of [48, 160]) {
    const points = curve.getSpacedPoints(steps);
    for (let frame = 0; frame <= 110; frame++) {
      const progress = frame / 110;
      const tip = aspectPoint(points, progress);
      assert.ok(tip.distanceTo(curve.getPointAt(progress)) < 0.05);
    }
    assert.ok(points[0].equals(curve.getPointAt(0)));
    assert.ok(points.at(-1).equals(curve.getPointAt(1)));
  }
});
