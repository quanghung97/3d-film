import assert from 'node:assert/strict';
import { test } from 'node:test';
import { filmLabels } from '../interactive/src/film-locales.ts';
import { groupsForChart, readingDisplayHeading, readingsForChart } from '../interactive/src/content.ts';
import * as filmManifest from '../interactive/src/film-manifest.ts';
const { resolveFilmManifest, filmReadingSeconds, filmOverviewReadings } = filmManifest;
import { filmReadingQuestion } from '../interactive/src/film-questions.ts';
import { clearFilmChart, getFilmChart, parseFilmChartPayload, setFilmChart, setFilmManifest } from '../interactive/src/chart.ts';

test('Film Ask labels keep The Priest in every supported language', () => {
  for (const locale of ['en', 'es', 'fr', 'ja', 'ko', 'vi', 'zh']) {
    assert.match(filmLabels(locale).ask, /The Priest/, locale);
  }
});

test('Explore lists individual topics, leaving the chart overview to Your Sky', () => {
  const vietnamese = { ...chart, locale: 'vi' };
  const groups = groupsForChart(vietnamese);
  assert.ok(groups.some(({ ids }) => ids.includes('ascendant')));
  assert.ok(groups.some(({ ids }) => ids.includes('body-jupiter')));
  assert.ok(!groups.some(({ ids }) => ids.includes('overview')));
  assert.ok(readingsForChart(vietnamese).some(({ id }) => id === 'overview'));
});

const ascendant = { sign: 'Pisces', degree: '14°00′', nakshatra: 'Revati', pada: 1 };
const jupiter = { id: 'jupiter', planet: 'Jupiter', houseNumber: 5, sign: 'Cancer', nakshatra: 'Pushya', pada: 2 };
const moon = { id: 'moon', planet: 'Moon', houseNumber: 5, sign: 'Cancer', nakshatra: 'Ashlesha', pada: 3 };
const chart = {
  mode: 'vedic', locale: 'en-US', referenceDate: '2026-12-08', birthTimeVerified: true, ascendant, bodies: [jupiter, moon],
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

const westernManifest = (locale = 'en') => {
  const data = { ...manifest(), mode: 'western', locale };
  data.readings[1].sceneParams = { house: 1, sign: 'pisces' };
  data.readings[3] = {
    ...data.readings[3], sceneType: 'PLANET_HOUSE_SIGN',
    sceneParams: { planet: 'moon', house: 5, sign: 'cancer' },
  };
  return data;
};

test('builds a personal question for each All readings configuration', () => {
  const personal = { ...chart, locale: 'vi', lifePeriods: [
    { planet: 'Jupiter', start: '2026-01-01', end: '2042-01-01' },
  ] };
  const questions = readingsForChart(personal).map(reading => [reading, filmReadingQuestion(reading, personal)]);
  assert.deepEqual(new Set(questions.map(([{target}]) => target.kind)),
    new Set(['overview', 'ascendant', 'body', 'period', 'house', 'sign', 'aspect', 'nakshatra']));
  assert.equal(new Set(questions.map(([, question]) => question)).size, questions.length);
  for (const [, question] of questions) assert.match(question, /ảnh hưởng đến tôi như thế nào\?/);
  assert.equal(questions.find(([reading]) => reading.id === 'body-jupiter')[1],
    'Sao Mộc ở Cự Giải tại Nhà 5 ảnh hưởng đến tôi như thế nào?');
  assert.match(questions.find(([reading]) => reading.id === 'ascendant')[1], /Cung Mọc.*Song Ngư/);
  assert.match(questions.find(([reading]) => reading.id === 'period-1')[1], /Sao Mộc.*2026-01-01.*2042-01-01/);
  assert.match(questions.find(([reading]) => reading.id === 'aspect-jupiter-house-2')[1], /Sao Mộc.*[Nn]hà 2/);
  assert.match(questions.find(([reading]) => reading.label === 'Ashlesha')[1], /Ashlesha/);
  assert.match(questions.find(([reading]) => reading.id === 'sign-4')[1], /Cự Giải/);
});

test('uses the resolved film scene for questions that share a chapter heading', () => {
  const film = resolveFilmManifest(manifest(), chart);
  const questionAt = (index) => filmReadingQuestion(film.readings[index], chart);
  assert.match(questionAt(2), /ruler.*House 1.*Jupiter.*Cancer.*House 5/i);
  assert.match(questionAt(5), /ruler.*House 5.*Moon.*Cancer/i);
  assert.match(questionAt(6), /Jupiter.*House 2/);
  assert.match(questionAt(7), /Moon.*Ashlesha.*3/);
  assert.notEqual(questionAt(4), questionAt(5));
});

test('planetary films show the target placement with the active narration locale', () => {
  const localized = { ...chart, locale: 'vi', bodies: [{ ...jupiter, degree: '10°15′' }, moon] };
  const vietnamese = resolveFilmManifest({ ...manifest(), locale: 'vi' }, localized);
  assert.deepEqual(readingDisplayHeading(localized, vietnamese.readings[4]), {
    kicker: 'SAO MỘC', title: 'Sao Mộc ở Cự Giải', data: 'Cự Giải · 10°15′ · Nhà 5', planetary: true,
  });
  const fallback = resolveFilmManifest(manifest(), localized, true);
  assert.equal(readingDisplayHeading(localized, fallback.readings[4]).title, 'Jupiter in Cancer');
  assert.equal(readingDisplayHeading(localized, vietnamese.readings[0]).title, 'Mở đầu');
});

test('asks about a Western placement when birth time and house are unavailable', () => {
  const western = {
    mode: 'western', locale: 'en-US', birthTimeVerified: false,
    bodies: [{ id: 'moon', planet: 'Moon', sign: 'Cancer' }],
  };
  const reading = readingsForChart(western).find(({ id }) => id === 'body-moon');
  assert.equal(filmReadingQuestion(reading, western), 'How does Moon in Cancer affect me?');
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
  const data = westernManifest('ja');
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

test('Western Film matches saved and current names for all 27 lunar mansions', (t) => {
  t.after(clearFilmChart);
  const names = [
    ['The Pioneer', 'Ashwini'], ['The Creator', 'Bharani'], ['The Purifier', 'Krittika'],
    ['The Fertile One', 'Rohini'], ['The Seeker', 'Mrigashira'], ['The Storm Maker', 'Ardra'],
    ['The Returner', 'Punarvasu'], ['The Nourisher', 'Pushya'], ['The Serpent Coil', 'Ashlesha'],
    ['The Throne', 'Magha'], ['The Resting Place', 'Purva Phalguni'], ['The Gatherer', 'Uttara Phalguni'],
    ['The Open Hand', 'Hasta'], ['The Jewel', 'Chitra'], ['The Coral', 'Swati'],
    ['The Weaver', 'Vishakha'], ['The Heart Seeker', 'Anuradha'], ['The Protector', 'Jyeshtha'],
    ['The Root', 'Mula'], ['The Invincible', 'Purva Ashadha'], ['The Summit', 'Uttara Ashadha'],
    ['The Listener', 'Shravana'], ['The Drummer', 'Dhanishta'], ['The Healer', 'Shatabhisha'],
    ['The Awakener', 'Purva Bhadrapada'], ['The Deep', 'Uttara Bhadrapada'], ['The Nurturer', 'Revati'],
  ];
  for (const [legacy, current] of names) {
    const decoratedLegacy = `  ${legacy.toUpperCase()} (Saved meaning)  `;
    for (const [saved, scene] of [
      [decoratedLegacy, current], [current + ' (Current meaning)', decoratedLegacy], [legacy, legacy],
    ]) {
      const source = {
        ...chart, schemaVersion: 1, mode: 'western',
        ascendant: { sign: ascendant.sign, degree: ascendant.degree, lunarMansion: saved, mansionQuarter: 1 },
        bodies: [jupiter, { ...moon, nakshatra: saved }],
      };
      const data = westernManifest();
      for (const reading of data.readings.filter(({ sceneType }) => sceneType === 'PLANET_NAKSHATRA')) {
        reading.sceneParams.nakshatra = scene;
      }

      assert.equal(resolveFilmManifest(data, source).readings[7].target.bodyId, 'moon', legacy);
      setFilmChart(source);
      setFilmManifest(data);
      const displayed = getFilmChart();
      assert.equal(displayed.film.readings[7].target.bodyId, 'moon', legacy);
      assert.equal(displayed.bodies[1].nakshatra.split(' (')[0], current, legacy);
      assert.equal(displayed.bodies[1].pada, moon.pada, legacy);
      assert.equal(displayed.ascendant.lunarMansion.split(' (')[0], current, legacy);
      assert.equal(displayed.ascendant.mansionQuarter, 1, legacy);
      const ascendantReading = readingsForChart(displayed).find(({ id }) => id === 'ascendant');
      assert.ok(ascendantReading.data.includes(current), legacy);
      assert.ok(filmReadingQuestion(displayed.film.readings[7], displayed).includes(current), legacy);
      assert.equal(source.bodies[1].nakshatra, saved, legacy);
    }
  }
});

test('Western lunar mansion aliases preserve scene target validation and Vedic names', () => {
  const legacyChart = {
    ...chart, schemaVersion: 1, mode: 'western', ascendant: { sign: 'Pisces' },
    bodies: [jupiter, { ...moon, nakshatra: 'The Serpent Coil' }],
  };
  const data = westernManifest();
  for (const sceneParams of [
    { ...nakshatra, nakshatra: 'The Nourisher' }, { ...nakshatra, pada: 2 },
    { ...nakshatra, planet: 'jupiter' }, { ...nakshatra, nakshatra: '' },
  ]) {
    data.readings[7].sceneParams = sceneParams;
    assert.throws(() => resolveFilmManifest(data, legacyChart), /Film scene does not match/);
  }
  const vedic = { ...legacyChart, mode: 'vedic', ascendant };
  assert.equal(parseFilmChartPayload(vedic).bodies[1].nakshatra, 'The Serpent Coil');
  assert.throws(() => resolveFilmManifest(manifest(), vedic), /Film scene does not match/);
  const unknown = { ...legacyChart, bodies: [{ ...moon, nakshatra: 'Unknown (Meaning)' }] };
  assert.equal(parseFilmChartPayload(unknown).bodies[0].nakshatra, 'Unknown (Meaning)');
});

test('committed narration is accepted for seven locales and English fallback', () => {
  for (const locale of ['en', 'es', 'fr', 'ja', 'ko', 'vi', 'zh']) {
    const input = { ...manifest(), locale };
    assert.equal(resolveFilmManifest(input, { ...chart, locale }).locale, locale);
  }
  assert.equal(resolveFilmManifest(manifest(), { ...chart, locale: 'de-DE' }).locale, 'en');
});

test('builds a Vietnamese Film overview using only the loaded chart', () => {
  const natal = { ...chart, mode: 'western', locale: 'vi', bodies: [moon, jupiter] };
  assert.equal(typeof filmManifest.buildLocalOverviewFilm, 'function');
  const film = filmManifest.buildLocalOverviewFilm(natal);
  assert.equal(film.localOverview, true);
  assert.equal(film.locale, 'vi');
  assert.deepEqual(film.readings.map(({ target }) => target.kind), ['overview', 'ascendant', 'body']);
  assert.equal(film.readings[2].target.bodyId, 'moon');
  assert.match(film.readings[2].plainText, /Mặt Trăng.*Cự Giải/);
  assert.ok(film.readings.every(({ locale, section, plainText }) => locale === 'vi' && section === 'overview' && plainText));
  assert.ok(film.readings.every(({ id }) => !readingsForChart(natal).some((reading) => reading.id === id)));
  const limited = filmManifest.buildLocalOverviewFilm({ ...natal, birthTimeVerified: false });
  assert.deepEqual(limited.readings.map(({ target }) => target.kind), ['overview', 'body']);
  assert.doesNotMatch(limited.readings[1].plainText, /Nhà 5/);
});

test('accepts only explicit English fallback for a chart with a supported non-English voice', () => {
  const vietnamese = { ...chart, locale: 'vi' };
  assert.throws(() => resolveFilmManifest(manifest(), vietnamese));
  const film = resolveFilmManifest(manifest(), vietnamese, true);
  assert.equal(film.locale, 'en');
  assert.equal(film.readings[4].label, 'Your nature');
  assert.ok(film.readings.every(reading => reading.locale === 'en'));
  assert.equal(vietnamese.locale, 'vi');
  assert.throws(() => resolveFilmManifest({ ...manifest(), locale: 'es' }, vietnamese, true));
  assert.throws(() => resolveFilmManifest({ ...manifest(), mode: 'western' }, vietnamese, true));
});

test('All Readings describes the chart in the selected Film language before a manifest arrives', () => {
  for (const mode of ['vedic', 'western']) {
    const vietnamese = {
      ...chart, mode, locale: 'vi-VN',
      lifePeriods: [{ planet: 'Jupiter', start: '2025-01-01', end: '2026-12-02', meaning: 'Lời luận giải từ phía máy chủ.' }],
    };
    const readings = readingsForChart(vietnamese);
    const byId = new Map(readings.map(reading => [reading.id, reading]));
    assert.equal(byId.get('body-jupiter').label, 'Sao Mộc ở Cự Giải');
    assert.match(byId.get('body-jupiter').text, /^Sao Mộc ở Cự Giải.*Nhà 5/);
    assert.match(byId.get('ascendant').text, /Song Ngư.*Revati/s);
    assert.match(byId.get('house-2').text, /Nhà này không có hành tinh/);
    assert.match(byId.get('house-5').text, /Sao Mộc và Mặt Trăng.*Mặt Trăng.*chủ tinh/s);
    assert.match(byId.get('aspect-jupiter-house-2').text, /Sao Mộc.*Nhà 5.*Nhà 2.*Bạch Dương/);
    assert.match(byId.get('period-1').text, /Sao Mộc.*2025.*2026/);
    assert.match(byId.get('nakshatra-9').text, /Ashlesha.*rắn cuộn mình/s);
    assert.ok(groupsForChart(vietnamese).some(({ title }) => title === 'HÀNH TINH'));
    assert.ok(readings.every(({ locale }) => locale === 'vi'));
    assert.ok(readings.every(reading => !reading.text.includes('Lời luận giải')));
  }
});

test('bundles localized rule text and all 27 lunar mansion articles in every Film language', () => {
  const reference = readingsForChart(chart);
  for (const [locale, planet, sign] of [
    ['es', 'Júpiter', 'Cáncer'], ['fr', 'Jupiter', 'Cancer'],
    ['ja', '木星', '蟹座'], ['ko', '목성', '게자리'],
    ['vi', 'Sao Mộc', 'Cự Giải'], ['zh', '木星', '巨蟹座'],
  ]) {
    const localizedChart = { ...chart, locale };
    const translated = readingsForChart(localizedChart);
    assert.deepEqual(translated.map(({ id, target }) => [id, target]), reference.map(({ id, target }) => [id, target]));
    assert.ok(translated.every(reading => reading.locale === locale));
    const placement = translated.find(({ id }) => id === 'body-jupiter');
    assert.ok(placement.label.includes(planet));
    assert.ok(placement.label.includes(sign));
    const question = filmReadingQuestion(placement, localizedChart);
    assert.ok(question.includes(planet) && question.includes(sign));
    for (const [index, reading] of translated.entries()) {
      assert.ok(reading.text.length > 0);
      assert.notEqual(reading.text, reference[index].text, `${locale} ${reading.id}`);
    }
  }
  assert.deepEqual(readingsForChart({ ...chart, locale: 'de-DE' }), reference);
});

test('Explore narration and captions use the same locale-aware sentence boundaries', () => {
  assert.deepEqual(filmManifest.filmSentences('Sao ở 12.5°. Tiếp theo?', 'vi'), ['Sao ở 12.5°.', 'Tiếp theo?']);
  assert.deepEqual(filmManifest.filmSentences('月です。次は太陽です！', 'ja'), ['月です。', '次は太陽です！']);
});
