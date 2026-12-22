import { Tensor } from "onnxruntime-web/wasm";
import { openEnglishG2P } from "./english_g2p.ts";
import { floatTensor, tokenTensor, type FilmVoice, type VoiceFiles } from "./runtime.ts";
import { speechChunks } from "./text.ts";

const sampleRate = 24000;
const styleWidth = 256;
const maxPhonemes = 350;
const styleRows = maxPhonemes + 3;

function* phonemeChunks(phones: string) {
  let rest = phones.trim();
  while (rest.length > maxPhonemes) {
    const space = rest.lastIndexOf(" ", maxPhonemes);
    const end = space > 0 ? space : maxPhonemes;
    yield rest.slice(0, end);
    rest = rest.slice(end).trimStart();
  }
  if (rest) yield rest;
}

// Kitten's official tiny-model decoder trims the final silence using predicted
// durations, keeps the leading pause of the first chunk and uses a 5 ms fade.
function trimWaveform(samples: Float32Array, durations: BigInt64Array, first: boolean) {
  const frames = Array.from(durations, Number);
  const total = frames.reduce((sum, value) => sum + value, 0);
  const samplesPerFrame = Math.max(1, Math.round(samples.length / Math.max(total, 1)));
  const lead = first ? 0 : Math.max(0, frames[0] - 1) * samplesPerFrame;
  const trail = Math.max(0, frames.at(-1)! - 1) * samplesPerFrame;
  const audio = lead + trail + samplesPerFrame < samples.length
    ? samples.slice(lead, samples.length - trail)
    : samples.slice();
  const fade = Math.min(120, Math.floor(audio.length / 8));
  for (let i = 0; i < fade; i++) {
    const gain = i / Math.max(1, fade - 1);
    audio[i] *= gain;
    audio[audio.length - 1 - i] *= gain;
  }
  return audio;
}

export async function openKittenVoice(files: VoiceFiles, speaker?: number): Promise<FilmVoice> {
  const voice = speaker === 1 ? "iris" : speaker === 2 ? "vincent" : "eleanor";
  const [vocab, styleData, phonemize]: [Record<string, number>, ArrayBuffer, Awaited<ReturnType<typeof openEnglishG2P>>] = await Promise.all([
    files.fetch("vocab.json").then(response => response.json()),
    files.fetch(`${voice}.f32`).then(response => response.arrayBuffer()),
    openEnglishG2P(files),
  ]);
  if (styleData.byteLength !== styleRows * styleWidth * Float32Array.BYTES_PER_ELEMENT) {
    throw new Error("Invalid Kitten voice style size");
  }
  const styles = new Float32Array(styleData);
  const session = await files.model();
  const dates = new Intl.DateTimeFormat("en", { year: "numeric", month: "long", day: "numeric", timeZone: "UTC" });
  return {
    sampleRate,
    async *synthesize(text) {
      const normalized = text.normalize("NFKC").replace(/[‘’]/g, "'").replace(/[–—]/g, " ")
        .replace(/\b\d{4}-\d{2}-\d{2}\b/g, iso => {
          const date = new Date(iso + "T00:00:00Z");
          return Number.isNaN(date.getTime()) ? iso : dates.format(date);
        });
      let first = true;
      for (const chunk of speechChunks(normalized, 180, "en")) {
        for (const phones of phonemeChunks(await phonemize(chunk))) {
          const ids = Array.from(phones).flatMap(phone => vocab[phone] ?? []);
          if (!ids.length) throw new Error("Invalid Kitten phoneme count");
          const tokens = [0, ...ids, 10, 0];
          const offset = (tokens.length - 1) * styleWidth;
          const outputs = await session.run({
            input_ids: tokenTensor(tokens),
            style: new Tensor("float32", styles.slice(offset, offset + styleWidth), [1, styleWidth]),
            speed: floatTensor([1]),
          }, ["waveform", "durations"]);
          let audio: Float32Array;
          try {
            audio = trimWaveform(outputs.waveform.data as Float32Array, outputs.durations.data as BigInt64Array, first);
          } finally {
            outputs.waveform.dispose();
            outputs.durations.dispose();
          }
          first = false;
          yield audio;
        }
      }
    },
  };
}
