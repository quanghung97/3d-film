import type { FilmLocale } from "./film-locales";
import type { FilmVoiceReply, FilmVoiceRequest } from "./voice/film_voice_worker";

let worker: Worker | undefined;
let workerLocale: FilmLocale | undefined;
const requests = new Set<number>();

function reply({ id, pcm, sampleRate }: FilmVoiceReply) {
  if (!requests.delete(id)) return;
  const bytes = pcm && new Uint8Array(pcm.buffer, pcm.byteOffset, pcm.byteLength);
  let raw = "";
  if (bytes) {
    for (let start = 0; start < bytes.length; start += 16_384) {
      raw += String.fromCharCode(...bytes.subarray(start, start + 16_384));
    }
  }
  window.AstaraFilmChannel?.postMessage(JSON.stringify({
    type: "narration.voiceResult", id, sampleRate, pcm: bytes ? btoa(raw) : undefined,
  }));
}

export function releaseVoice() {
  worker?.terminate();
  worker = undefined;
  workerLocale = undefined;
  for (const id of requests) reply({ id });
}

export function synthesizeVoice(id: number, locale: FilmLocale, text: string) {
  if (workerLocale !== locale) releaseVoice();
  requests.add(id);
  try {
    if (!worker) {
      const current = new Worker(new URL("./voice/film_voice_worker.ts", import.meta.url), { type: "module" });
      worker = current;
      workerLocale = locale;
      current.onmessage = ({ data }: MessageEvent<FilmVoiceReply>) => {
        if (current === worker) reply(data);
      };
      current.onerror = () => {
        if (current === worker) releaseVoice();
      };
    }
    worker.postMessage({ id, locale, text } satisfies FilmVoiceRequest);
  } catch {
    releaseVoice();
  }
}
