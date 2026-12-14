import { JtdDictionary, analyze, moraToPhones } from "@jsr/hdae__yomi";
import { floatTensor, tokenTensor, waveform, type FilmVoice, type VoiceFiles } from "./runtime.ts";
import { normalizeCjkText, speechChunks } from "./text.ts";

type Config = { symbols: string[]; sample_rate: number; max_tokens: number };

// TinyVoca-JA's OpenJTalk mapping, adapted to Yomi's mora and punctuation output.
const vowels: Record<string, string> = { a: "æ", i: "i", u: "ɯᵝ", e: "eɪ", o: "oʊ" };
const phones: Record<string, string[]> = {
  g: ["ɡ"], y: ["j"], r: ["ɽ"], sh: ["ɕ"], ch: ["tɕ"], j: ["dʑ"], ts: ["t", "s"], f: ["ɸ"], N: ["ɴ"],
  ky: ["kʲ"], gy: ["ɡ", "j"], ny: ["n", "j"], hy: ["h", "j"], by: ["b", "j"], py: ["p", "j"],
  my: ["m", "j"], ry: ["ɽ", "j"], dy: ["d", "j"], ty: ["t", "j"], fy: ["ɸ", "j"], kw: ["k", "w"], gw: ["ɡ", "w"],
};

export async function openJapaneseVoice(files: VoiceFiles, speaker?: number): Promise<FilmVoice> {
  const voice = speaker === 1 ? 1 : 0;
  const [config, dictionaryData]: [Config, ArrayBuffer] = await Promise.all([
    files.fetch("config.json").then(response => response.json()),
    files.fetch("dict.jtd.gz").then(response => response.arrayBuffer()),
  ]);
  const dictionary = JtdDictionary.load(dictionaryData);
  const symbols = new Map(config.symbols.map((symbol, i) => [symbol, i]));
  const session = await files.model();
  return {
    sampleRate: config.sample_rate,
    async *synthesize(text) {
      const normalized = normalizeCjkText(text, "ja").replace(/\b(\d{4})-(\d{1,2})-(\d{1,2})\b/g, "$1年$2月$3日");
      for (const chunk of speechChunks(normalized, 90, "ja")) {
        const { accentPhrases } = analyze(dictionary, chunk);
        const ids: number[] = [];
        const stress: number[] = [];
        const emit = (symbol: string, stressed = false) => {
          ids.push(symbols.get(symbol) ?? symbols.get("<unk>")!);
          stress.push(stressed ? 1 : 0);
        };
        emit("<bos>");
        for (const [index, phrase] of accentPhrases.entries()) {
          if (index > 0 && !accentPhrases[index - 1].punctuations.length) emit("<sp>");
          const pronunciation = phrase.moras.flatMap(moraToPhones);
          let stressed = false;
          for (const [i, phone] of pronunciation.entries()) {
            const vowel = vowels[phone];
            if (phone === "q" || phone === "cl") {
              const next = pronunciation[i + 1];
              if (next) emit(next === "ch" ? "t" : next === "j" ? "d" : phones[next]?.[0] ?? next);
            } else if (vowel) {
              emit(vowel, !stressed);
              stressed = true;
            } else {
              for (const symbol of phones[phone] ?? [phone]) emit(symbol);
            }
          }
          for (const punct of phrase.punctuations) if (symbols.has(punct)) emit(punct);
        }
        emit("<eos>");
        if (ids.length <= 2 || ids.length > config.max_tokens) throw new Error("Invalid Japanese phoneme count");
        yield await waveform(session, {
          tokens: tokenTensor(ids),
          stress: tokenTensor(stress),
          voice: tokenTensor([voice], [1]),
          speed: floatTensor([1]),
          pitch_shift: floatTensor([0]),
          pitch_range: floatTensor([1]),
        }, "audio");
      }
    },
  };
}
