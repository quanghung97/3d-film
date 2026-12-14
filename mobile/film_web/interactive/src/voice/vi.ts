import { Tensor } from "onnxruntime-web/wasm";
import "./vendor/tiny-voca-g2p.js";
import { floatTensor, tokenTensor, waveform, type FilmVoice, type VoiceFiles } from "./runtime.ts";

type Pronunciation = { phonemeIds: number[]; toneIds: number[]; sylPos: number[] };

export async function openVietnameseVoice(files: VoiceFiles, speaker?: number): Promise<FilmVoice> {
  const voice = speaker === 0 || speaker === 2 ? speaker : 1;
  const { TinyVocaG2P: g2p } = globalThis as unknown as {
    TinyVocaG2P: {
      setEnglishLexicon(text: string): void;
      chunkText(text: string): string[];
      phonemize(text: string): Pronunciation;
      stressFeatures(pronunciation: Pronunciation): number[];
    };
  };
  const lexicon = await (await files.fetch("words.txt")).text();
  g2p.setEnglishLexicon(lexicon.trimEnd().replace(/\r?\n/g, ";"));
  const session = await files.model();
  return {
    sampleRate: 24000,
    async *synthesize(text) {
      for (const sentence of g2p.chunkText(text)) {
        const pronunciation = g2p.phonemize(sentence);
        yield await waveform(session, {
          phoneme_ids: tokenTensor(pronunciation.phonemeIds),
          tone_ids: tokenTensor(pronunciation.toneIds),
          syl_pos: tokenTensor(pronunciation.sylPos),
          voice_id: tokenTensor([voice], [1]),
          speed: floatTensor([1]),
          pitch_shift: floatTensor([0]),
          pause: floatTensor([1]),
          stress: new Tensor("float32", Float32Array.from(g2p.stressFeatures(pronunciation)), [1, pronunciation.phonemeIds.length, 3]),
        }, "audio");
      }
    },
  };
}
