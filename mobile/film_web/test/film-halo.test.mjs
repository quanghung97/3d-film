import assert from 'node:assert/strict';
import { test } from 'node:test';
import * as textures from '../src/lib/textures.ts';

function inspectMask(texture, size) {
  assert.equal(texture.isDataTexture, true);
  const { data, width, height } = texture.image;
  assert.deepEqual([width, height, data.length], [size, size, size * size * 4]);
  for (let i = 0; i < data.length; i += 4) {
    assert.ok(data[i] === 255 && data[i + 1] === 255 && data[i + 2] === 255, 'Only alpha shapes the glow');
  }
  return (x, y) => data[(y * size + x) * 4 + 3];
}

test('the soft glow uploads monochrome pixel data with an opaque center and a fading edge', () => {
  const texture = textures.glowTexture();
  const alpha = inspectMask(texture, 256);
  assert.ok(alpha(127, 127) > alpha(171, 127));
  assert.ok(alpha(171, 127) > alpha(214, 127));
  assert.equal(alpha(0, 0), 0);
  assert.equal(textures.glowTexture(), texture);
});

test('the planet halo is a cached monochrome mask with a clear center and a soft rim', () => {
  const texture = textures.planetHaloTexture();
  const alpha = inspectMask(texture, 64);
  assert.equal(alpha(31, 31), 0);
  assert.ok(alpha(47, 31) > 220);
  assert.ok(alpha(52, 31) > alpha(59, 31));
  assert.equal(alpha(47, 31), alpha(16, 31));
  assert.equal(alpha(0, 0), 0);
  assert.equal(textures.planetHaloTexture(), texture);
});
