import assert from 'node:assert/strict';
import { test } from 'node:test';
import { resolveFilmManifest, filmReadingSeconds } from '../interactive/src/film-manifest.ts';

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
