import { Tensor } from "onnxruntime-web/wasm";
import { tokenTensor, type VoiceFiles } from "./runtime.ts";

type Locale = "es" | "fr" | "en-us";
type Data = {
  vocab: { in: string[]; out: string[] };
  lexicon: Record<Locale, { w: Record<string, string>; c: Record<string, string> }>;
};

const edges = /^([\p{P}\p{S}]*)(.*?)([\p{P}\p{S}]*)$/u;

// Paradee's context-aware G2P and CTC decoding, adapted from paradee/g2p.py.
export async function openParadeeG2P(files: VoiceFiles, locale: Locale) {
  const data: Data = await (await files.fetch("g2p.json.gz")).json();
  const session = await files.model("g2p.onnx");
  const symbols = new Map(data.vocab.in.map((character, index) => [character, index]));
  const symbol = (character: string) => symbols.get(character) ?? symbols.get("<unk>")!;
  const { w: words, c: contexts } = data.lexicon[locale];

  return async (text: string) => {
    const pieces = text.split(/\s+/u).map(raw => {
      const [, before, word, after] = edges.exec(raw)!;
      return { before, word, after };
    });
    const jobs: { index: number; ids: number[] }[] = [];
    const phonemes = pieces.map(({ before, word, after }, index) => {
      if (!/\p{L}/u.test(word)) return "";
      const previous = pieces[index - 1];
      const next = pieces[index + 1];
      const left = before || previous?.after ? "#" : previous?.word.at(-1)?.toLowerCase() ?? "#";
      const right = after || next?.before ? "#" : next?.word[0]?.toLowerCase() ?? "#";
      const contextual = [word, left, right].join("\t");
      if (Object.hasOwn(contexts, contextual)) return contexts[contextual];
      if (Object.hasOwn(words, word)) return words[word];
      jobs.push({
        index,
        ids: [
          symbol(`<${locale}>`), symbol(left), symbol("<s1>"),
          ...Array.from(word.toLowerCase()).slice(0, 60).map(symbol),
          symbol("<s2>"), symbol(right),
        ],
      });
      return "";
    });
    if (jobs.length) {
      const width = Math.max(...jobs.map(job => job.ids.length));
      const chars = jobs.flatMap(job => job.ids.concat(new Array<number>(width - job.ids.length).fill(0)));
      const mask = Uint8Array.from(chars, id => id === 0 ? 1 : 0);
      const dims = [jobs.length, width];
      const { best } = await session.run({
        chars: tokenTensor(chars, dims),
        pad: new Tensor("bool", mask, dims),
      });
      try {
        const predicted = best.data as BigInt64Array;
        for (const [row, job] of jobs.entries()) {
          const start = row * best.dims[1];
          let last = 0;
          for (const token of predicted.subarray(start, start + job.ids.length * 3)) {
            const id = Number(token);
            if (id !== 0 && id !== last) phonemes[job.index] += data.vocab.out[id];
            last = id;
          }
        }
      } finally {
        best.dispose();
      }
    }
    return pieces.map(({ before, after }, index) => before + phonemes[index] + after).join(" ");
  };
}
