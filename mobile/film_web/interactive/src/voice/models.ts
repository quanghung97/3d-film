import type { FilmLocale } from "../film-locales";
import { voiceFiles, type FilmVoice } from "./runtime.ts";

export async function openFilmVoice(locale: FilmLocale, origin?: string, speaker?: number): Promise<FilmVoice> {
  const files = voiceFiles(locale, origin);
  switch (locale) {
    case "vi": return (await import("./vi.ts")).openVietnameseVoice(files, speaker);
    case "en":
    case "es":
    case "fr": return (await import("./paradee.ts")).openParadeeVoice(files, locale, speaker);
    case "zh": return (await import("./zh.ts")).openMandarinVoice(files);
    case "ja": return (await import("./ja.ts")).openJapaneseVoice(files, speaker);
    case "ko": return (await import("./ko.ts")).openKoreanVoice(files);
  }
}
