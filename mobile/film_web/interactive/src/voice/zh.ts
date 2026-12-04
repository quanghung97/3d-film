import { toCardinal } from "n2words/zh-Hans-CN";
import { floatTensor, tokenTensor, waveform, type FilmVoice, type VoiceFiles } from "./runtime.ts";
import { normalizeCjkText, speechChunks, spellNumbers } from "./text.ts";

const letterNames = "诶 比 西 迪 伊 艾弗 吉 艾尺 艾 杰 凯 艾勒 艾姆 恩 欧 皮 丘 阿尔 艾丝 提 优 维 达布留 艾克斯 歪 贼德".split(" ");

function mandarinNumber(value: string) {
  return toCardinal(value, { formal: false }).replace(/^(负?)一十/u, "$1十");
}

type Config = {
  audio: { sample_rate: number };
  inference: { noise_scale: number; length_scale: number; noise_w: number };
  phoneme_id_map: Record<string, number[]>;
};

export async function openMandarinVoice(files: VoiceFiles): Promise<FilmVoice> {
  const [config, lexiconText]: [Config, string] = await Promise.all([
    files.fetch("config.json").then(response => response.json()),
    files.fetch("lexicon.txt").then(response => response.text()),
  ]);
  const lexicon = new Map<string, string[]>();
  let longest = 1;
  for (const line of lexiconText.trim().split("\n")) {
    const [word, ...phones] = line.trim().split(/\s+/);
    if (!lexicon.has(word)) lexicon.set(word, phones);
    longest = Math.max(longest, word.length);
  }
  const map = config.phoneme_id_map;
  const session = await files.model();
  const { noise_scale, length_scale, noise_w } = config.inference;
  return {
    sampleRate: config.audio.sample_rate,
    async *synthesize(text) {
      const normalized = spellNumbers(
        normalizeCjkText(text, "zh")
          .replace(/\b(\d{4})-(\d{1,2})-(\d{1,2})\b/g, "$1年$2月$3日")
          .replace(/(\d{4})(?=年)/g, year => Array.from(year, mandarinNumber).join(""))
          .replace(/(\d+)\s*°/g, "$1度")
          .replace(/[a-z]+/gi, word => Array.from(word.toLowerCase(), letter => letterNames[letter.charCodeAt(0) - 97]).join("")),
        mandarinNumber, ".",
      );
      for (const chunk of speechChunks(normalized, 115, "zh")) {
        const ids = [...map["^"], ...map._];
        for (let start = 0; start < chunk.length;) {
          let end = Math.min(chunk.length, start + longest);
          while (end > start + 1 && !lexicon.has(chunk.slice(start, end))) end--;
          const word = chunk.slice(start, end);
          const phones = lexicon.get(word);
          if (phones) {
            for (const phone of phones) {
              const phoneIds = map[phone];
              if (!phoneIds) throw new Error("Unsupported Mandarin phoneme");
              ids.push(...phoneIds);
            }
          } else if (map[word]) {
            ids.push(...map[word], ...map._);
          } else if (/\p{L}/u.test(word)) {
            throw new Error("No Mandarin pronunciation for Film text");
          }
          start = end;
        }
        ids.push(...map.$);
        yield await waveform(session, {
          input: tokenTensor(ids),
          input_lengths: tokenTensor([ids.length], [1]),
          scales: floatTensor([noise_scale, length_scale, noise_w]),
        }, "output");
      }
    },
  };
}
