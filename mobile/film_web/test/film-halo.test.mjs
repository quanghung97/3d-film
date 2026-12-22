import assert from 'node:assert/strict';
import { test } from 'node:test';
import { AdditiveBlending, ShaderMaterial } from 'three';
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

test('planet halos are procedural additive light rendered behind solid surfaces', () => {
  assert.ok(textures.planetHaloMaterial, 'the planet halo must use a shader instead of a raster mask');
  const material = new ShaderMaterial(textures.planetHaloMaterial);
  assert.equal(material.blending, AdditiveBlending);
  assert.equal(material.transparent, false, 'draw in the opaque pass before solid bodies');
  assert.equal(material.depthTest, true);
  assert.equal(material.depthWrite, false, 'solid planets must be able to overwrite the halo');
  assert.doesNotMatch(material.fragmentShader, /sampler2D|texture2D\s*\(/);
  assert.match(material.fragmentShader, /smoothstep\s*\(/);
  material.dispose();
});

test('overview halos are wider and brighter while close-up halos keep a softer glow', () => {
  assert.equal(typeof textures.planetHaloView, 'function');
  const close = textures.planetHaloView(5);
  const middle = textures.planetHaloView(70);
  const overview = textures.planetHaloView(170);
  assert.ok(close.radiusScale > 2);
  assert.ok(middle.radiusScale > close.radiusScale);
  assert.ok(overview.radiusScale > middle.radiusScale);
  assert.ok(overview.brightness > middle.brightness && middle.brightness > close.brightness);
  assert.deepEqual(textures.planetHaloView(300), overview);
});
