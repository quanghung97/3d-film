/// <reference lib="webworker" />
import { env } from "onnxruntime-web/wasm";
import wasm from "../../../node_modules/onnxruntime-web/dist/ort-wasm-simd-threaded.wasm?url";
import mjs from "../../../node_modules/onnxruntime-web/dist/ort-wasm-simd-threaded.mjs?url";
import type { FilmLocale } from "../film-locales";
import { voicePcm, type FilmVoice } from "./runtime.ts";
import { openFilmVoice } from "./models.ts";

export type FilmVoiceRequest = { id: number; locale: FilmLocale; text: string; speaker?: number; nativeBase?: string };
export type FilmVoiceReply = { id: number; pcm?: Int16Array; sampleRate?: number };

const scope = self as unknown as DedicatedWorkerGlobalScope;
env.wasm.numThreads = 1;
env.wasm.wasmPaths = { wasm, mjs };

let voice: FilmVoice | undefined;
let queue = Promise.resolve();
scope.onmessage = ({ data: { id, locale, text, speaker, nativeBase } }: MessageEvent<FilmVoiceRequest>) => {
  queue = queue.then(async () => {
    try {
      voice ??= await openFilmVoice(locale, undefined, speaker, nativeBase);
      const pcm = await voicePcm(voice, text);
      scope.postMessage({ id, pcm, sampleRate: voice.sampleRate } satisfies FilmVoiceReply, [pcm.buffer]);
    } catch (error) {
      console.warn("Film ONNX voice failed", locale, error);
      scope.postMessage({ id } satisfies FilmVoiceReply);
    }
  });
};
