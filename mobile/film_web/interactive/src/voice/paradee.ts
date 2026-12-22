import { toCardinal as spanishNumber } from "n2words/es";
import { toCardinal as frenchNumber } from "n2words/fr";
import { openParadeeG2P } from "./paradee_g2p.ts";
import { floatTensor, tokenTensor, waveform, type FilmVoice, type VoiceFiles } from "./runtime.ts";
import { speechChunks, spellNumbers } from "./text.ts";

const voices = { fr: 6, es: 7 };
type ParadeeLocale = keyof typeof voices;
type Config = { sample_rate: number; vocab: Record<string, number> };

export async function openParadeeVoice(files: VoiceFiles, locale: ParadeeLocale): Promise<FilmVoice> {
  const voice = voices[locale];
  const config: Config = await (await files.fetch("config.json")).json();
  const phonemize = await openParadeeG2P(files, locale);
  const session = await files.model();
  const dates = new Intl.DateTimeFormat(locale, { year: "numeric", month: "long", day: "numeric", timeZone: "UTC" });
  return {
    sampleRate: config.sample_rate,
    async *synthesize(text) {
      const normalized = text.normalize("NFKC").replace(/\b\d{4}-\d{2}-\d{2}\b/g, iso => {
        const date = new Date(iso + "T00:00:00Z");
        return Number.isNaN(date.getTime()) ? iso : dates.format(date);
      });
      const spell = locale === "es"
        ? (value: string) => spanishNumber(value).replace(" punto ", " coma ")
        : frenchNumber;
      for (const chunk of speechChunks(spellNumbers(normalized, spell, ","), 180, locale)) {
        const phones = await phonemize(chunk);
        const ids = Array.from(phones).flatMap(phone => config.vocab[phone] ?? []);
        if (!ids.length || ids.length > 510) throw new Error("Invalid Paradee phoneme count");
        yield await waveform(session, {
          input_ids: tokenTensor([0, ...ids, 0]),
          voice: tokenTensor([voice], [1]),
          speed: floatTensor([1]),
        }, "waveform");
      }
    },
  };
}
