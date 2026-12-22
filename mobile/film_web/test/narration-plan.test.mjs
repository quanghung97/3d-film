import assert from 'node:assert/strict';
import { test } from 'node:test';
import { extendsFilmNarration, matchesFilmNarration } from '../interactive/src/narration-plan.ts';

const ids = ['intro', 'sun', 'moon', 'ascendant', 'mars', 'closing'];
const plan = (count, streaming = count < ids.length) => ({
  filmId: 'film', openingDuration: 2, closingDuration: streaming ? 0 : 1,
  totalDuration: 2 + count * 3 + (streaming ? 0 : 1), streaming,
  segments: ids.slice(0, count).map((id, index) => ({ id, start: 2 + index * 3, speechDuration: 2, duration: 3 })),
});

test('a streaming Film plan is an exact prefix, and a finished plan covers the whole Film', () => {
  assert.equal(matchesFilmNarration(plan(4), 'film', ids), true);
  assert.equal(matchesFilmNarration(plan(6), 'film', ids), true);
  assert.equal(matchesFilmNarration(plan(4, false), 'film', ids), false);
  assert.equal(matchesFilmNarration({ ...plan(4), segments: plan(4).segments.slice().reverse() }, 'film', ids), false);
  assert.equal(matchesFilmNarration(plan(4), 'another-film', ids), false);
});

test('progressive plans preserve the timing of all previously buffered segments', () => {
  assert.equal(extendsFilmNarration(plan(4), plan(5)), true);
  assert.equal(extendsFilmNarration(plan(5), plan(6)), true);
  assert.equal(extendsFilmNarration(plan(5), plan(4)), false);
  const changed = plan(5);
  changed.segments[0].duration += 0.5;
  assert.equal(extendsFilmNarration(plan(4), changed), false);
});
