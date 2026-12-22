import { InferenceSession, Tensor } from "onnxruntime-web/wasm";
import type { FilmLocale } from "../film-locales";
import { openNativeSession, type VoiceSession } from "./native-inference.ts";

export type FilmVoice = {
  sampleRate: number;
  synthesize(text: string): AsyncIterable<Float32Array>;
};

export function voiceFiles(locale: FilmLocale, origin = "", nativeBase?: string) {
  const path = (file: string) => `${origin}/voice/${locale}/${file}`;
  return {
    async fetch(file: string) {
      const response = await fetch(path(file));
      if (!response.ok) throw new Error(`Film voice asset unavailable: ${file}`);
      return response;
    },
    async model(file = "model.onnx"): Promise<VoiceSession> {
      if (nativeBase) return openNativeSession(nativeBase, locale, file);
      const session = await InferenceSession.create(path(file), { executionProviders: ["wasm"] });
      return {
        run: (feeds, outputs) => outputs ? session.run(feeds, [...outputs]) : session.run(feeds),
      };
    },
  };
}

export type VoiceFiles = ReturnType<typeof voiceFiles>;

export const tokenTensor = (values: number[], dims = [1, values.length]) =>
  new Tensor("int64", BigInt64Array.from(values, BigInt), dims);

export const floatTensor = (values: number[]) =>
  new Tensor("float32", Float32Array.from(values), [values.length]);

export async function waveform(session: VoiceSession, feeds: InferenceSession.FeedsType, outputName: string) {
  const outputs = await session.run(feeds, [outputName]);
  const audio = outputs[outputName];
  try {
    return (audio.data as Float32Array).slice();
  } finally {
    audio.dispose();
  }
}

export async function voicePcm(voice: FilmVoice, text: string) {
  const phrases: Int16Array[] = [];
  for await (const wave of voice.synthesize(text)) {
    if (!wave.length || !wave.every(Number.isFinite)) throw new Error("Invalid Film voice waveform");
    const phrase = Int16Array.from(wave, sample => Math.round(Math.max(-1, Math.min(1, sample)) * 32767));
    if (!phrase.some(sample => sample !== 0)) throw new Error("The Film voice returned silence");
    phrases.push(phrase);
  }
  if (!phrases.length) throw new Error("The Film voice returned no audio");
  const gap = Math.round(voice.sampleRate / 10);
  const length = phrases.reduce((total, phrase) => total + phrase.length + gap, -gap);
  const pcm = new Int16Array(length);
  let offset = 0;
  for (const phrase of phrases) {
    pcm.set(phrase, offset);
    offset += phrase.length + gap;
  }
  return pcm;
}
