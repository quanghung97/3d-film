import assert from 'node:assert/strict';
import { test } from 'node:test';
import { adaptFilmPixelRatio } from '../interactive/src/film-render-quality.ts';

test('sustained slow frames retain readable high-DPI resolution and a recovery restores it', () => {
  const timing = { low: 0, high: 0, restoreAfter: 0 };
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
  const timing = { low: 0, high: 0, restoreAfter: 0 };
  let ratio = 1.25;
  for (let frame = 0; frame < 50; frame++) ratio = adaptFilmPixelRatio(ratio, 1.25, 20, 0.1, timing);
  assert.equal(ratio, 1.25);
  assert.equal(timing.low, 0);
});

test('the framebuffer respects a change in device density immediately', () => {
  const timing = { low: 0, high: 0, restoreAfter: 0 };
  assert.equal(adaptFilmPixelRatio(2, 1.5, 60, 0.016, timing), 1.5);
  assert.equal(adaptFilmPixelRatio(1.5, 1, 60, 0.016, timing), 1);
});

test('the opening cap expires after the chart has settled, including on 30 fps displays', () => {
  const timing = { low: 0, high: 0, restoreAfter: 0 };
  let ratio = adaptFilmPixelRatio(2, 3, 30, 0.1, timing, true);
  assert.equal(ratio, 1.5);
  for (let frame = 0; frame < 30; frame++) ratio = adaptFilmPixelRatio(ratio, 3, 30, 0.1, timing, true);
  assert.equal(ratio, 1.5);
  for (let frame = 0; frame < 10; frame++) ratio = adaptFilmPixelRatio(ratio, 3, 30, 0.1, timing);
  assert.equal(ratio, 1.5, 'retain the opening budget during the cut');
  for (let frame = 0; frame < 15; frame++) ratio = adaptFilmPixelRatio(ratio, 3, 30, 0.1, timing);
  assert.equal(ratio, 2, 'restore the chart to its preferred resolution');
});

test('a replacement renderer warms up at DPR 1 and restores full chart resolution', () => {
  const timing = { low: 0, high: 0, restoreAfter: 2 };
  let ratio = 1;
  for (let frame = 0; frame < 10; frame++) ratio = adaptFilmPixelRatio(ratio, 3, 30, 0.1, timing);
  assert.equal(ratio, 1);
  for (let frame = 0; frame < 15; frame++) ratio = adaptFilmPixelRatio(ratio, 3, 30, 0.1, timing);
  assert.equal(ratio, 2);
  for (let frame = 0; frame < 25; frame++) ratio = adaptFilmPixelRatio(ratio, 3, 25, 0.1, timing);
  assert.equal(ratio, 1.5, 'after warmup use the normal high-DPI performance floor');
});
