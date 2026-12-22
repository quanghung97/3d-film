import { EnglishG2P, normalizeAndTokenize } from "@piper-plus/g2p/en";
import { openParadeeG2P } from "./paradee_g2p.ts";
import type { VoiceFiles } from "./runtime.ts";

// English approximations of the Vedic names used in Film's narration.
const filmPronunciations: Record<string, string> = {
  astara: "AH0 S T AA1 R AH0",
  dasha: "D AA1 SH AH0",
  ketu: "K EY1 T UW0",
  nakshatra: "N AH0 K SH AA1 T R AH0",
  rahu: "R AA1 HH UW0",
  pada: "P AA1 D AH0",
  mahadasha: "M AH0 HH AA0 D AA1 SH AH0",
  antardasha: "AH0 N T ER0 D AA1 SH AH0",
  vimshottari: "V IH0 M SH OW1 T AH0 R IY0",
  ashwini: "AH0 SH W IH1 N IY0",
  bharani: "B AH0 R AA1 N IY0",
  krittika: "K R IH1 T IH0 K AH0",
  rohini: "R OW0 HH IY1 N IY0",
  mrigashira: "M R IH0 G AH0 SH IH1 R AH0",
  ardra: "AA1 R D R AH0",
  punarvasu: "P UH0 N ER0 V AA1 S UW0",
  pushya: "P UH1 SH Y AH0",
  ashlesha: "AH0 SH L EY1 SH AH0",
  magha: "M AA1 G AH0",
  purva: "P UH1 R V AH0",
  phalguni: "F AA0 L G UH1 N IY0",
  uttara: "UH1 T AH0 R AH0",
  hasta: "HH AH1 S T AH0",
  chitra: "CH IH1 T R AH0",
  swati: "S W AA1 T IY0",
  vishakha: "V IH0 SH AA1 K AH0",
  anuradha: "AH0 N UH0 R AA1 D AH0",
  jyeshtha: "JH Y EH1 SH T AH0",
  mula: "M UW1 L AH0",
  ashadha: "AH0 SH AA1 D AH0",
  shravana: "SH R AH1 V AH0 N AH0",
  dhanishta: "D AH0 N IH1 SH T AH0",
  shatabhisha: "SH AH0 T AH0 B IY1 SH AH0",
  bhadrapada: "B AA2 D R AH0 P AA1 D AH0",
  revati: "R EY1 V AH0 T IY0",
};

const englishPhones: Record<string, string> = {
  aɪ: "I", aʊ: "W", eɪ: "A", oʊ: "O", ɔɪ: "Y",
  dʒ: "ʤ", tʃ: "ʧ", "ɜːɹ": "ɜɹ", "ɜː": "ɜɹ", "ː": "", "ɾ": "T",
};

export async function openEnglishG2P(files: VoiceFiles) {
  const dictionary: Record<string, string> = await (await files.fetch("cmudict.json")).json();
  Object.assign(dictionary, filmPronunciations);
  const g2p = new EnglishG2P({ cmuDict: dictionary });
  const phonemize = (text: string) => g2p.phonemize(text).tokens.join("");
  const known = (word: string) => Object.hasOwn(dictionary, word.toLowerCase());
  const initialism = (word: string) => /^[A-Z]{2,3}$/.test(word) || /^[B-DF-HJ-NP-TV-Z]+$/.test(word);
  const needsGuess = (word: string) => /^[A-Za-z][A-Za-z'-]+$/.test(word) &&
    !initialism(word) && !known(word) && !word.split(/[-']/).every(part => known(part));
  let neural: ReturnType<typeof openParadeeG2P> | undefined;
  const guesses = new Map<string, string>();

  return async (text: string) => {
    const words = normalizeAndTokenize(text);
    let phones: string;
    if (!words.some(needsGuess)) {
      phones = phonemize(text);
    } else {
      const chunks: string[] = [];
      let ordinary: string[] = [];
      const flush = () => {
        if (!ordinary.length) return;
        chunks.push(phonemize(ordinary.join(" ")));
        ordinary = [];
      };
      for (const word of words) {
        if (!needsGuess(word)) {
          ordinary.push(word);
          continue;
        }
        let guess = guesses.get(word);
        if (guess === undefined) {
          neural ??= openParadeeG2P(files, "en-us");
          guess = await (await neural)(word);
          guesses.set(word, guess);
        }
        if (!guess) {
          ordinary.push(word);
          continue;
        }
        flush();
        chunks.push(guess);
      }
      flush();
      phones = chunks.join(" ").replace(/\s+([.,?!])/g, "$1");
    }
    return phones.replace(/ɜːɹ|ɜː|aɪ|aʊ|eɪ|oʊ|ɔɪ|dʒ|tʃ|ː|ɾ/g, phone => englishPhones[phone]);
  };
}
