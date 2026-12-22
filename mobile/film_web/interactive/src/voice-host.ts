import { releaseVoice, synthesizeVoice } from "./film-voice";
import type { FilmLocale } from "./film-locales";

const token = new URLSearchParams(location.search).get("inference");
if (!token) throw new Error("Film native inference is unavailable");
const host = window as unknown as {
  AstaraFilm: {
    synthesizeVoice: (id: number, locale: FilmLocale, text: string, speaker?: number) => void;
    releaseVoice: () => void;
  };
  AstaraFilmChannel?: { postMessage: (message: string) => void };
};
host.AstaraFilm = {
  synthesizeVoice: (id, locale, text, speaker) => synthesizeVoice(id, locale, text, speaker, `/native-voice/${token}`),
  releaseVoice,
};
host.AstaraFilmChannel?.postMessage("voiceReady");
