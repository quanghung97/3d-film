import { EnglishG2P } from "@piper-plus/g2p/en";
import { toCardinal as spanishNumber } from "n2words/es";
import { toCardinal as frenchNumber } from "n2words/fr";
import { openParadeeG2P } from "./paradee_g2p.ts";
import { floatTensor, tokenTensor, waveform, type FilmVoice, type VoiceFiles } from "./runtime.ts";
import { speechChunks, spellNumbers } from "./text.ts";

const voices = { en: 0, fr: 6, es: 7 };
type ParadeeLocale = keyof typeof voices;
type Config = { sample_rate: number; vocab: Record<string, number> };

const englishPhones: Record<string, string> = {
  aɪ: "I", aʊ: "W", eɪ: "A", oʊ: "O", ɔɪ: "Y",
  dʒ: "ʤ", tʃ: "ʧ", "ɜːɹ": "ɜɹ", "ɜː": "ɜɹ", "ː": "", "ɾ": "T",
};

async function openEnglishG2P(files: VoiceFiles) {
  const dictionary: Record<string, string> = await (await files.fetch("cmudict.json")).json();
  Object.assign(dictionary, {
    astara: "AH0 S T AA1 R AH0",
    dasha: "D AA1 SH AH0",
    ketu: "K EY1 T UW0",
    nakshatra: "N AH0 K SH AA1 T R AH0",
    rahu: "R AA1 HH UW0",
  });
  const g2p = new EnglishG2P({ cmuDict: dictionary });
  return (text: string) => g2p.phonemize(text).tokens.join("")
    .replace(/ɜːɹ|ɜː|aɪ|aʊ|eɪ|oʊ|ɔɪ|dʒ|tʃ|ː|ɾ/g, phone => englishPhones[phone]);
}

export async function openParadeeVoice(files: VoiceFiles, locale: ParadeeLocale, speaker?: number): Promise<FilmVoice> {
  const voice = locale === "en" && (speaker === 1 || speaker === 2) ? speaker : voices[locale];
  const config: Config = await (await files.fetch("config.json")).json();
  const phonemize = locale === "en" ? await openEnglishG2P(files) : await openParadeeG2P(files, locale);
  const session = await files.model();
  const dates = new Intl.DateTimeFormat(locale, { year: "numeric", month: "long", day: "numeric", timeZone: "UTC" });
  return {
    sampleRate: config.sample_rate,
    async *synthesize(text) {
      let normalized = text.normalize("NFKC").replace(/\b\d{4}-\d{2}-\d{2}\b/g, iso => {
        const date = new Date(iso + "T00:00:00Z");
        return Number.isNaN(date.getTime()) ? iso : dates.format(date);
      });
      if (locale !== "en") {
        const spell = locale === "es"
          ? (value: string) => spanishNumber(value).replace(" punto ", " coma ")
          : frenchNumber;
        normalized = spellNumbers(normalized, spell, ",");
      }
      for (const chunk of speechChunks(normalized, 180, locale)) {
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
