/// <reference lib="webworker" />
import { env, InferenceSession, Tensor } from "onnxruntime-web/wasm";
import wasm from "../../../node_modules/onnxruntime-web/dist/ort-wasm-simd-threaded.wasm?url";
import mjs from "../../../node_modules/onnxruntime-web/dist/ort-wasm-simd-threaded.mjs?url";
import "./vendor/tiny-voca-g2p.js";

export type FilmVoiceRequest = { id: number; text: string };
export type FilmVoiceReply = { id: number; pcm?: Int16Array };

type Pronunciation = { phonemeIds: number[]; toneIds: number[]; sylPos: number[] };
const scope = self as unknown as DedicatedWorkerGlobalScope & {
  TinyVocaG2P: {
    setEnglishLexicon(text: string): void;
    chunkText(text: string): string[];
    phonemize(text: string): Pronunciation;
    stressFeatures(pronunciation: Pronunciation): number[];
  };
};
const g2p = scope.TinyVocaG2P;
env.wasm.numThreads = 1;
env.wasm.wasmPaths = { wasm, mjs };

let session: InferenceSession | undefined;

async function openVoice() {
  const response = await fetch("/voice/vi/words.txt");
  if (!response.ok) throw new Error("Film voice lexicon is unavailable");
  g2p.setEnglishLexicon((await response.text()).trimEnd().replace(/\r?\n/g, ";"));
  return InferenceSession.create("/voice/vi/model.onnx", { executionProviders: ["wasm"] });
}

function phonemeTensor(values: number[]) {
  return new Tensor("int64", BigInt64Array.from(values, BigInt), [1, values.length]);
}

async function read(text: string) {
  session ??= await openVoice();
  const phrases: Int16Array[] = [];
  const gap = 2400;
  for (const sentence of g2p.chunkText(text)) {
    const pronunciation = g2p.phonemize(sentence);
    const outputs = await session.run({
      phoneme_ids: phonemeTensor(pronunciation.phonemeIds),
      tone_ids: phonemeTensor(pronunciation.toneIds),
      syl_pos: phonemeTensor(pronunciation.sylPos),
      voice_id: new Tensor("int64", BigInt64Array.of(1n), [1]),
      speed: new Tensor("float32", Float32Array.of(1), [1]),
      pitch_shift: new Tensor("float32", Float32Array.of(0), [1]),
      pause: new Tensor("float32", Float32Array.of(1), [1]),
      stress: new Tensor("float32", Float32Array.from(g2p.stressFeatures(pronunciation)), [1, pronunciation.phonemeIds.length, 3]),
    }, ["audio"]);
    const { audio } = outputs;
    phrases.push(Int16Array.from(audio.data as Float32Array, (s) => Math.round(Math.max(-1, Math.min(1, s)) * 32767)));
    audio.dispose();
  }
  if (!phrases.length) throw new Error("Film voice produced no audio");
  const length = phrases.reduce((total, phrase) => total + phrase.length + gap, -gap);
  const pcm = new Int16Array(length);
  let offset = 0;
  for (const phrase of phrases) {
    pcm.set(phrase, offset);
    offset += phrase.length + gap;
  }
  return pcm;
}

let queue = Promise.resolve();
scope.onmessage = ({ data }: MessageEvent<FilmVoiceRequest>) => {
  queue = queue.then(async () => {
    try {
      const pcm = await read(data.text);
      scope.postMessage({ id: data.id, pcm } satisfies FilmVoiceReply, [pcm.buffer]);
    } catch (error) {
      console.warn("Vietnamese Film voice failed", error);
      scope.postMessage({ id: data.id } satisfies FilmVoiceReply);
    }
  });
};
