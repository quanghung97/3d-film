import assert from 'node:assert/strict';
import { test } from 'node:test';
import { NarrationClock } from '../interactive/src/narration-clock.ts';

const FRAME = 1000 / 60;

const run = (jitterMs, rate = 1) => {
  const clock = new NarrationClock();
  let random = 7;
  const noise = () => { random = (random * 48271) % 2147483647; return random / 2147483647 - 0.5; };
  const times = [];
  for (let frame = 0; frame < 900; frame++) {
    const now = frame * FRAME;
    if (frame % 7 === 0) clock.sync((now + noise() * jitterMs) / 1000 * rate, true, rate, now);
    times.push(clock.read(now));
  }
  return times;
};

test('jittery native ticks never move the film clock backwards', () => {
  const times = run(50);
  for (let i = 1; i < times.length; i++) assert.ok(times[i] >= times[i - 1], `frame ${i} went back`);
});

test('each frame advances close to one frame of audio time', () => {
  for (const rate of [0.85, 1, 1.2]) {
    const times = run(50, rate);
    for (let i = 60; i < times.length; i++) {
      const step = (times[i] - times[i - 1]) * 1000;
      assert.ok(Math.abs(step - FRAME * rate) < 6, `rate ${rate}: frame ${i} stepped ${step.toFixed(1)}ms`);
    }
  }
});

test('the clock converges on the native position without drifting', () => {
  const times = run(50);
  assert.ok(Math.abs(times.at(-1) - 899 * FRAME / 1000) < 0.04);
});

test('a seek, pause or large correction is applied immediately', () => {
  const clock = new NarrationClock();
  clock.sync(10, true, 1, 0);
  clock.read(16);
  clock.sync(42, true, 1, 32);
  assert.equal(clock.read(32), 42);
  clock.sync(42.5, false, 1, 100);
  assert.equal(clock.read(500), 42.5);
});
