import type { FilmVoiceReply, FilmVoiceRequest } from "./voice/film_voice_worker";

let worker: Worker | undefined;
const requests = new Set<number>();

function reply(id: number, pcm?: Int16Array) {
  if (!requests.delete(id)) return;
  const bytes = pcm && new Uint8Array(pcm.buffer, pcm.byteOffset, pcm.byteLength);
  let raw = "";
  if (bytes) {
    for (let start = 0; start < bytes.length; start += 16_384) {
      raw += String.fromCharCode(...bytes.subarray(start, start + 16_384));
    }
  }
  window.AstaraFilmChannel?.postMessage(JSON.stringify({ type: "narration.voiceResult", id, pcm: bytes ? btoa(raw) : undefined }));
}

export function releaseVietnameseVoice() {
  worker?.terminate();
  worker = undefined;
  for (const id of requests) reply(id);
}

export function synthesizeVietnameseVoice(id: number, text: string) {
  requests.add(id);
  try {
    if (!worker) {
      worker = new Worker(new URL("./voice/film_voice_worker.ts", import.meta.url), { type: "module" });
      worker.onmessage = ({ data }: MessageEvent<FilmVoiceReply>) => reply(data.id, data.pcm);
      worker.onerror = releaseVietnameseVoice;
    }
    worker.postMessage({ id, text } satisfies FilmVoiceRequest);
  } catch {
    releaseVietnameseVoice();
  }
}
