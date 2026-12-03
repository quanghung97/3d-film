import assert from 'node:assert/strict';
import { test } from 'node:test';
import { readingsForChart } from '../interactive/src/content.ts';
import { resolveFilmManifest, filmReadingSeconds, filmOverviewReadings } from '../interactive/src/film-manifest.ts';

const ascendant = { sign: 'Pisces', nakshatra: 'Revati', pada: 1 };
const jupiter = { id: 'jupiter', planet: 'Jupiter', houseNumber: 5, sign: 'Cancer', nakshatra: 'Pushya', pada: 2 };
const moon = { id: 'moon', planet: 'Moon', houseNumber: 5, sign: 'Cancer', nakshatra: 'Ashlesha', pada: 3 };
const chart = {
  mode: 'vedic', locale: 'en-US', birthTimeVerified: true, ascendant, bodies: [jupiter, moon],
  houses: [
    { id: 'house-1', number: 1, sign: 'Pisces', lord: 'Jupiter', planets: [] },
    { id: 'house-2', number: 2, sign: 'Aries', planets: [] },
    { id: 'house-5', number: 5, sign: 'Cancer', lord: 'Moon', planets: ['Jupiter', 'Moon'] },
  ],
  aspects: [{ id: 'jupiter-house-2', sourcePlanet: 'Jupiter', targetHouseNumber: 2, houseCount: 10 }],
};
const houseLord = (ruledHouse, ruledSign, lordPlanet) => ({
  ruledHouse, ruledSign, lordPlanet, occupiedHouse: 5, occupiedSign: 'cancer',
});
const placement = { planet: 'jupiter', house: 5, sign: 'cancer' };
const nakshatra = { planet: 'moon', nakshatra: 'Ashlesha', pada: 3 };
const aspect = { sourcePlanet: 'jupiter', targetHouse: 2, targetSign: 'aries', targetPlanets: [], aspectSystem: 'parashara_drishti', aspectNumber: 10 };
const rows = [
  ['intro','SKY',{}], ['intro','ASC',{ house: 1, ...ascendant }],
  ['intro','HOUSE_LORD',houseLord(1, 'pisces', 'jupiter')], ['intro','PLANET_NAKSHATRA',nakshatra],
  ['identity','PLANET_HOUSE_SIGN',placement], ['personality','HOUSE_LORD',houseLord(5, 'cancer', 'moon')],
  ['strengths','PLANET_ASPECT',aspect], ['weaknesses','PLANET_NAKSHATRA',nakshatra],
  ['dasha_theme','PLANET_HOUSE_SIGN',placement], ['dasha_opportunities','SKY',{}],
  ['dasha_challenges','PLANET_NAKSHATRA',nakshatra], ['outro','SKY',{}],
];
const sections = ['intro', 'intro', 'intro', 'intro', 'overview', 'overview', 'overview', 'overview',
  'current_dasha', 'current_dasha', 'current_dasha', 'outro'];
const manifest = () => ({
  filmId: 'film', locale: 'en', status: 'committed', registryVersion: '1.0', policyVersion: '1.0',
  chartRevision: '2026-12-02T05:00:00.000Z', dashaAsOf: '2026-12-02',
  openingScene: 'OPENING', endingScene: 'ENDING',
  readings: rows.map(([slot, sceneType, sceneParams], index) => ({
    readingId: 'reading-' + index, configurationId: 'cfg-' + index, slot, section: sections[index],
    sceneType, sceneParams: { ...sceneParams }, markdown: 'A **bold** line.',
  })),
});

test('resolve committed IDs in order and keep same-house lordship in place', () => {
  const film = resolveFilmManifest(manifest(), chart);
  assert.deepEqual(film.readings.map(({id}) => id), rows.map((_, i) => 'reading-' + i));
  assert.equal(film.readings[2].leadTarget.id, '1');
  assert.equal(film.readings[2].target.id, 'jupiter');
  assert.equal(film.readings[5].leadTarget, undefined);
  assert.equal(film.readings[6].target.id, 'jupiter-house-2');
  assert.equal(film.readings[7].target.id, 'moon');
  assert.equal(film.readings[0].text, 'A **bold** line.');
  assert.equal(film.readings[0].plainText, 'A bold line.');
});
test('reject drafts, wrong chart targets, extra bookends and missing chapters', () => {
  for (const mutate of [
    (f) => { f.status = 'pending'; },
    (f) => { f.readings[6].sceneParams.targetPlanets = ['moon']; },
    (f) => { f.readings[5].sceneParams.lordPlanet = 'jupiter'; },
    (f) => { f.readings[3].sceneParams.pada = 1; },
    (f) => { f.readings[0].sceneType = 'OPENING'; },
    (f) => { f.readings.splice(8, 1); },
  ]) {
    const data = manifest();
    mutate(data);
    assert.throws(() => resolveFilmManifest(data, chart));
  }
});
test('uses reading speed with a comfortable transition floor', () => {
  const text = 'A controlled reading with enough text to measure its complete spoken playback time.';
  assert.ok(filmReadingSeconds(text, 'en', 90) > filmReadingSeconds(text, 'en', 180));
  assert.equal(filmReadingSeconds('Hello.', 'en', 180), 4);
});

test('Western Film resolves the same chapter order from a localized committed manifest', () => {
  const westernChart = {
    ...chart, mode: 'western', locale: 'ja-JP', ascendant: { sign: 'Pisces' },
    bodies: chart.bodies.map(({ nakshatra, ...body }) => ({
      ...body, nakshatra: nakshatra + ' (Lunar mansion)',
    })),
  };
  const data = { ...manifest(), mode: 'western', locale: 'ja' };
  data.readings[1].sceneParams = { house: 1, sign: 'pisces' };
  data.readings[3] = {
    ...data.readings[3], sceneType: 'PLANET_HOUSE_SIGN',
    sceneParams: { planet: 'moon', house: 5, sign: 'cancer' },
  };
  const film = resolveFilmManifest(data, westernChart);
  assert.equal(film.locale, 'ja');
  assert.equal(film.readings[3].target.id, 'moon');
  assert.equal(film.readings[4].label, 'あなたの本質');
  assert.throws(() => resolveFilmManifest({ ...data, mode: 'vedic' }, westernChart));
  assert.throws(() => resolveFilmManifest({ ...data, status: 'pending' }, westernChart));
  assert.deepEqual(filmOverviewReadings(film).map(({ id }) => id), [
    'reading-4', 'reading-5', 'reading-6', 'reading-7',
  ]);
  assert.deepEqual(filmOverviewReadings(), []);
});

test('committed narration is accepted for seven locales and English fallback', () => {
  for (const locale of ['en', 'es', 'fr', 'ja', 'ko', 'vi', 'zh']) {
    const input = { ...manifest(), locale };
    assert.equal(resolveFilmManifest(input, { ...chart, locale }).locale, locale);
  }
  assert.equal(resolveFilmManifest(manifest(), { ...chart, locale: 'de-DE' }).locale, 'en');
});

test('All Readings describes the chart in English while Film content is pending', () => {
  for (const mode of ['vedic', 'western']) {
    const readings = readingsForChart({
      ...chart, mode, locale: 'vi',
      lifePeriods: [{ planet: 'Jupiter', start: '2025-01-01', end: '2026-12-02', meaning: 'Lời luận giải từ phía máy chủ.' }],
    });
    const byId = new Map(readings.map(reading => [reading.id, reading.text]));
    assert.match(byId.get('body-jupiter'), /^Jupiter sits in Cancer in the 5th house\./);
    assert.match(byId.get('house-2'), /This house has no planets\./);
    assert.match(byId.get('house-5'), /Jupiter and Moon occupy this house\. Moon rules this house and sits in this same house\./);
    assert.match(byId.get('aspect-jupiter-house-2'), /Jupiter.* in House 5.* aspect to House 2 in Aries\./);
    assert.match(byId.get('period-1'), /^Jupiter rules this (?:Dasha|major period) from Jan 1, 2025 to Dec 2, 2026\./);
    assert.ok(readings.every(reading => !reading.text.includes('Lời luận giải')));
  }
});
