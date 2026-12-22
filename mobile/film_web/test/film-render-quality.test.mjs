import assert from 'node:assert/strict';
import { test } from 'node:test';
import { adaptFilmPixelRatio } from '../interactive/src/film-render-quality.ts';

test('sustained slow frames retain readable high-DPI resolution and a recovery restores it', () => {
  const timing = { low: 0, high: 0 };
  let ratio = 2;
  const frames = (count, fps) => {
    for (let frame = 0; frame < count; frame++) ratio = adaptFilmPixelRatio(ratio, 3, fps, 0.1, timing);
    return ratio;
  };
  assert.equal(frames(19, 25), 2);
  assert.equal(frames(1, 32), 2, 'a brief slowdown does not accumulate across a recovery');
  assert.equal(frames(19, 25), 2);
  assert.equal(frames(3, 25), 1.5);
  assert.equal(frames(30, 25), 1.5, 'sustained slowdown keeps the high-DPI floor');
  assert.equal(frames(35, 60), 1.5);
  assert.equal(frames(10, 60), 2, 'sustained recovery restores full resolution');
  assert.equal(adaptFilmPixelRatio(1, 1, 60, 0.1, timing), 1);
});

test('the adaptive floor respects lower-density displays', () => {
  const timing = { low: 0, high: 0 };
  let ratio = 1.25;
  for (let frame = 0; frame < 50; frame++) ratio = adaptFilmPixelRatio(ratio, 1.25, 20, 0.1, timing);
  assert.equal(ratio, 1.25);
  assert.equal(timing.low, 0);
});

test('the opening and renderer recovery cap the framebuffer immediately', () => {
  const timing = { low: 0, high: 0 };
  assert.equal(adaptFilmPixelRatio(2, 1.5, 60, 0.016, timing), 1.5);
  assert.equal(adaptFilmPixelRatio(1.5, 1, 60, 0.016, timing), 1);
  for (let frame = 0; frame < 100; frame++) {
    assert.equal(adaptFilmPixelRatio(1, 1, 60, 0.1, timing), 1);
  }
});
