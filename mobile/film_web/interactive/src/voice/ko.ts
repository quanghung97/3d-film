import FFT from "fft.js";
import { Tensor } from "onnxruntime-web/wasm";
import { toCardinal } from "n2words/ko";
import { tokenTensor, type FilmVoice, type VoiceFiles } from "./runtime.ts";
import { normalizeCjkText, speechChunks, spellNumbers } from "./text.ts";

type Config = {
  max_phoneme_len: number;
  max_frame_len: number;
  sample_rate: number;
  n_fft: number;
  hop_length: number;
};

const initial = "k k͈ n t t͈ ɾ m p p͈ sʰ s͈ - tɕ tɕ͈ tɕʰ kʰ tʰ pʰ h".split(" ");
const medial = "ɐ ɛ jɐ jɛ ʌ e jʌ je o wɐ wɛ we jo u wʌ we wi ju ɨ ɰi i".split(" ");
const final = "- k̚ k̚ k̚ n n n t̚ ɭ k̚ m p̚ ɭ ɭ p̚ ɭ m p̚ p̚ t̚ t̚ ŋ t̚ t̚ k̚ t̚ p̚ t̚".split(" ");
const liaison: Record<string, string> = { "p̚": "p", "t̚": "t", "k̚": "k", "ɭ": "ɾ" };
const aspirated: Record<string, string> = { "p̚": "pʰ", "t̚": "tʰ", "k̚": "kʰ" };
const tense: Record<string, string> = { p: "p͈", b: "p͈", t: "t͈", d: "t͈", k: "k͈", ɡ: "k͈", s: "s͈", "sʰ": "s͈", tɕ: "tɕ͈" };

function wordPhones(word: string, lexicon: Record<string, string>) {
  const phones: string[] = [];
  // Intact dictionary readings take precedence over split-word morphology.
  if (Object.hasOwn(lexicon, word)) return lexicon[word].split(" ");
  for (let start = 0; start < word.length;) {
    let end = word.length;
    while (end > start + 1 && !Object.hasOwn(lexicon, word.slice(start, end))) end--;
    const part = word.slice(start, end);
    if (Object.hasOwn(lexicon, part)) {
      phones.push(...lexicon[part].split(" "));
    } else {
      const syllable = part.charCodeAt(0) - 0xac00;
      if (syllable < 0 || syllable >= 11172) throw new Error("No Korean pronunciation for Film text");
      phones.push(
        initial[Math.floor(syllable / 588)], medial[Math.floor(syllable / 28) % 21], final[syllable % 28],
      );
    }
    start = end;
  }
  const spoken = phones.filter(phone => phone !== "-");
  for (let i = 0; i < spoken.length - 1; i++) {
    const current = spoken[i];
    const next = spoken[i + 1];
    if (aspirated[current] && next === "h") {
      spoken.splice(i, 2, aspirated[current]);
    } else if (aspirated[current] && tense[next]) {
      spoken[i + 1] = tense[next];
    } else if (liaison[current] && medial.includes(next.replace("ː", ""))) {
      spoken[i] = liaison[current];
    }
  }
  return spoken;
}

function inverseStft(fft: FFT, window: Float32Array, hop: number, magnitude: Float32Array, phase: Float32Array, frames: number) {
  const size = window.length;
  const complex = fft.createComplexArray();
  const time = fft.createComplexArray();
  const audio = new Float32Array((frames - 1) * hop + size);
  const weights = new Float32Array(audio.length);
  for (let frame = 0; frame < frames; frame++) {
    for (let bin = 0; bin <= size / 2; bin++) {
      const index = bin * frames + frame;
      complex[2 * bin] = magnitude[index] * Math.cos(phase[index]);
      complex[2 * bin + 1] = magnitude[index] * Math.sin(phase[index]);
    }
    fft.completeSpectrum(complex);
    fft.inverseTransform(time, complex);
    const start = frame * hop;
    for (let i = 0; i < size; i++) {
      audio[start + i] += time[2 * i] * window[i];
      weights[start + i] += window[i] * window[i];
    }
  }
  // Ppaso trains with centered STFT and a periodic Hann window.
  const centered = audio.subarray(size / 2, audio.length - size / 2);
  for (let i = 0; i < centered.length; i++) centered[i] /= weights[i + size / 2];
  return centered;
}

export async function openKoreanVoice(files: VoiceFiles): Promise<FilmVoice> {
  const [config, vocab, lexicon, english]: [Config, Record<string, number>, Record<string, string>, Record<string, string>] = await Promise.all([
    files.fetch("config.json").then(response => response.json()),
    files.fetch("phone_vocab.json").then(response => response.json()),
    files.fetch("lexicon.json").then(response => response.json()),
    files.fetch("english.json").then(response => response.json()),
  ]);
  const encoder = await files.model("text_encoder.onnx");
  const variance = await files.model("variance.onnx");
  const acoustic = await files.model("acoustic.onnx");
  const vocoder = await files.model("vocoder.onnx");
  const tokenLimit = config.max_phoneme_len - 4;
  const fft = new FFT(config.n_fft);
  const window = Float32Array.from({ length: config.n_fft }, (_, i) => 0.5 - 0.5 * Math.cos(2 * Math.PI * i / config.n_fft));

  async function* synthesizePhones(groups: number[][]): AsyncGenerator<Float32Array> {
    const phones = groups.flat();
    if (phones.length > tokenLimit) {
      const middle = Math.floor(groups.length / 2);
      yield* synthesizePhones(groups.slice(0, middle));
      yield* synthesizePhones(groups.slice(middle));
      return;
    }

    const ids = [vocab["<bos>"], vocab["(empty)"], ...phones, vocab["(empty)"], vocab["<eos>"]];
    const padding = new Array<number>(config.max_phoneme_len - ids.length).fill(0);
    const { hidden } = await encoder.run({
      phoneme_ids: tokenTensor(ids.concat(padding)),
      tone_ids: tokenTensor(new Array<number>(config.max_phoneme_len).fill(0)),
    });
    let lengths: number[];
    let frameHidden: Tensor | undefined;
    try {
      const output = await variance.run({ hidden }, ["log_duration", "hidden_with_variance"]);
      try {
        lengths = Array.from((output.log_duration.data as Float32Array).subarray(0, ids.length), value => Math.round(Math.min(50, Math.max(1, Math.exp(value)))));
        const frames = lengths.reduce((sum, len) => sum + len, 0);
        if (Number.isFinite(frames) && frames <= config.max_frame_len) {
          const encoded = output.hidden_with_variance.data as Float32Array;
          const channels = hidden.dims[1];
          const expanded = new Float32Array(channels * frames);
          for (let channel = 0; channel < channels; channel++) {
            let offset = channel * frames;
            for (const [i, count] of lengths.entries()) {
              expanded.fill(encoded[channel * config.max_phoneme_len + i], offset, offset + count);
              offset += count;
            }
          }
          frameHidden = new Tensor("float32", expanded, [1, channels, frames]);
        }
      } finally {
        output.log_duration.dispose();
        output.hidden_with_variance.dispose();
      }
    } finally {
      hidden.dispose();
    }

    if (!frameHidden) {
      // Re-synthesize smaller phrases if predicted duration exceeds the graph's budget.
      if (groups.length === 1) throw new Error("Korean word exceeds the Film voice frame budget");
      const middle = Math.floor(groups.length / 2);
      yield* synthesizePhones(groups.slice(0, middle));
      yield* synthesizePhones(groups.slice(middle));
      return;
    }

    const { mel } = await acoustic.run({ frame_hidden: frameHidden });
    try {
      const { mag, phase } = await vocoder.run({ mel });
      try {
        yield inverseStft(fft, window, config.hop_length, mag.data as Float32Array, phase.data as Float32Array, mag.dims[2]);
      } finally {
        mag.dispose();
        phase.dispose();
      }
    } finally {
      mel.dispose();
    }
  }

  return {
    sampleRate: config.sample_rate,
    async *synthesize(text) {
      const normalized = spellNumbers(
        normalizeCjkText(text, "ko")
          .replace(/\b(\d{4})-(\d{1,2})-(\d{1,2})\b/g, "$1년 $2월 $3일")
          .replace(/\b6(?=월)/g, "유").replace(/\b10(?=월)/g, "시")
          .replace(/(\d+)\s*°/g, "$1도")
          .replace(/[a-z]+/gi, word => {
            const lower = word.toLowerCase();
            if (Object.hasOwn(english, lower)) return english[lower];
            return Array.from(lower, letter => english[letter]).join(" ");
          }),
        toCardinal, ".",
      );
      for (const chunk of speechChunks(normalized, 90, "ko")) {
        const groups: number[][] = [];
        for (const token of chunk.match(/[,.!?;:]|[\p{L}]+/gu) ?? []) {
          const phones = token.length === 1 && ",.!?;:".includes(token) ? ["(empty)"] : wordPhones(token.toLowerCase(), lexicon);
          const ids = phones.map(phone => vocab[phone] ?? vocab["<unk>"]);
          for (let i = 0; i < ids.length; i += tokenLimit) groups.push(ids.slice(i, i + tokenLimit));
        }
        if (groups.length) yield* synthesizePhones(groups);
      }
    },
  };
}
