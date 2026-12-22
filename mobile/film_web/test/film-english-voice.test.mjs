import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { test } from 'node:test';
import { InferenceSession, Tensor } from 'onnxruntime-web/wasm';
import { NAKSHATRA_ARTICLES } from '../interactive/src/nakshatra-articles.ts';
import { openFilmVoice } from '../interactive/src/voice/models.ts';
import { voicePcm } from '../interactive/src/voice/runtime.ts';

const symbols = [...new Set(' .,!?:-abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZɑæɐəɛɜɹɚɡɪʊʌɔʃʒθðŋʤʧˈˌᵻ')];
const vocab = Object.fromEntries(symbols.map((symbol, i) => [symbol, i + 20]));
const graphemes = ['<pad>', '<unk>', '<en-us>', '#', '<s1>', '<s2>', ...'abcdefghijklmnopqrstuvwxyz'];
const prediction = ['', 'z', 'ˈ', 'I', 'v', 'ɑ', 'ɹ'];
const dictionary = await readFile(new URL('../node_modules/@piper-plus/g2p/data/cmudict_data.json', import.meta.url), 'utf8');

// The bundled style table contains rows 0 through 352 of the original NPY entry.
function voiceStyles(marker) {
  const styles = Buffer.alloc(353 * 256 * 4);
  for (let row = 0; row < 353; row++) styles.writeFloatLE(marker + row / 1000, row * 256 * 4);
  return styles;
}

function mockPack(t) {
  const speech = [];
  const guessed = [];
  const requested = [];
  const files = {
    'config.json': JSON.stringify({ sample_rate: 24000, vocab }),
    'vocab.json': JSON.stringify(vocab),
    'eleanor.f32': voiceStyles(1),
    'iris.f32': voiceStyles(2),
    'vincent.f32': voiceStyles(3),
    'cmudict.json': dictionary,
    'g2p.json.gz': JSON.stringify({
      vocab: { in: graphemes, out: prediction },
      lexicon: { 'en-us': { w: {}, c: {} } },
    }),
  };
  t.mock.method(globalThis, 'fetch', async url => {
    const name = String(url).split('/').at(-1);
    requested.push(name);
    assert.ok(Object.hasOwn(files, name), `unexpected English voice file ${name}`);
    return new Response(files[name]);
  });
  t.mock.method(InferenceSession, 'create', async url => ({
    async run(feeds) {
      if (String(url).endsWith('/g2p.onnx')) {
        const width = feeds.chars.dims[1];
        const word = Array.from(feeds.chars.data, id => graphemes[Number(id)]).filter(part => /^[a-z]$/.test(part)).join('');
        guessed.push(word);
        const output = new BigInt64Array(width * 3);
        output.set(BigInt64Array.from([1, 2, 3, 4, 5, 6], BigInt));
        return { best: new Tensor('int64', output, [1, width * 3]) };
      }
      speech.push({
        ids: Array.from(feeds.input_ids.data, Number),
        style: feeds.style ? Array.from(feeds.style.data) : undefined,
        voice: feeds.voice ? Array.from(feeds.voice.data, Number) : undefined,
      });
      return {
        waveform: new Tensor('float32', new Float32Array(2400).fill(0.2), [2400]),
        durations: new Tensor('int64', new BigInt64Array(feeds.input_ids.dims[1]).fill(1n), [feeds.input_ids.dims[1]]),
      };
    },
  }));
  return { speech, guessed, requested };
}

test('the English Film worker uses the selected Nano style and token contract', async t => {
  const { speech, requested } = mockPack(t);
  for (const [speaker, marker] of [[undefined, 1], [1, 2], [2, 3]]) {
    const voice = await openFilmVoice('en', 'https://voice.example', speaker);
    assert.equal(voice.sampleRate, 24000);
    const pcm = await voicePcm(voice, 'The Moon.');
    assert.ok(pcm.length > 0 && pcm.some(value => value !== 0));
    const { ids, style, voice: oldVoice } = speech.at(-1);
    assert.equal(ids[0], 0);
    assert.deepEqual(ids.slice(-2), [10, 0]);
    assert.equal(oldVoice, undefined);
    assert.equal(style.length, 256);
    assert.ok(Math.abs(style[0] - (marker + (ids.length - 1) / 1000)) < 1e-5);
  }
  assert.deepEqual(requested.filter(file => file.endsWith('.f32')), ['eleanor.f32', 'iris.f32', 'vincent.f32']);
});

test('long normalized speech stays inside the compact style table', async t => {
  const { speech } = mockPack(t);
  const voice = await openFilmVoice('en', 'https://voice.example');
  await voicePcm(voice, '9'.repeat(160));
  assert.ok(speech.length > 1);
  for (const { ids, style } of speech) {
    assert.ok(ids.length <= 353);
    assert.equal(style.length, 256);
    assert.ok(Math.abs(style[0] - (1 + (ids.length - 1) / 1000)) < 1e-5);
  }
});

test('English speaks Nakshatra names and uses neural pronunciation for unknown names', async t => {
  const { speech, guessed } = mockPack(t);
  const voice = await openFilmVoice('en', 'https://voice.example');
  await voicePcm(voice, 'Ashwini and Shatabhisha meet Zyvar.');
  const reverse = Object.fromEntries(Object.entries(vocab).map(([symbol, id]) => [id, symbol]));
  const phones = speech.map(({ ids }) => ids.map(id => reverse[id] ?? '').join('')).join(' ');
  assert.match(phones, /əʃwˈɪni/);
  assert.match(phones, /ʃətəbˈiʃə/);
  assert.match(phones, /zˈIvɑɹ/);
  assert.deepEqual(guessed, ['zyvar']);
});

test('English speaks uppercase names without changing short initialisms or spelling lunar mansions', async t => {
  const { speech, guessed } = mockPack(t);
  const voice = await openFilmVoice('en', 'https://voice.example');
  await voicePcm(voice, 'ZYVAR and ASC.');
  const reverse = Object.fromEntries(Object.entries(vocab).map(([symbol, id]) => [id, symbol]));
  const phones = speech.map(({ ids }) => ids.map(id => reverse[id] ?? '').join('')).join(' ');
  assert.match(phones, /zˈIvɑɹ/);
  assert.deepEqual(guessed, ['zyvar']);
  await voicePcm(voice, Object.keys(NAKSHATRA_ARTICLES).join(', ') + '.');
  assert.deepEqual(guessed, ['zyvar']);
});
