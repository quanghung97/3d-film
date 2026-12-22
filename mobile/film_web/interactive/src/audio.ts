// Web Audio wrapper for reusable scene effects.
import { staticFile } from "remotion";

export type AudioEvent = { src: string; at: number; vol: number; rate?: number; dur?: number; fadeIn?: number; fadeOut?: number };

class Engine {
  ctx: AudioContext | null = null;
  private out: GainNode | null = null;
  private buffers = new Map<string, Promise<AudioBuffer>>();
  private live: AudioBufferSourceNode[] = [];
  private generation = 0;
  private active = true;
  muted = false;

  /** Create/resume audio in response to a user interaction. */
  ensure() {
    if (!this.ctx) {
      if (navigator.mediaSession && typeof MediaMetadata !== "undefined") {
        navigator.mediaSession.metadata = new MediaMetadata({ title: "Astara" });
      }
      const session = (navigator as Navigator & { audioSession?: { type: string } }).audioSession;
      if (session) session.type = "playback";
      const AudioContextType = window.AudioContext ?? (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
      this.ctx = new AudioContextType();
      this.out = this.ctx.createGain();
      this.out.gain.value = this.muted ? 0 : 1;
      this.out.connect(this.ctx.destination);
    }
    if (this.active && this.ctx.state === "suspended") void this.ctx.resume().catch(() => {});
    return this.ctx;
  }

  setActive(active: boolean) {
    if (active === this.active) return;
    this.active = active;
    if (!active) {
      this.stop();
      if (this.ctx?.state === "running") void this.ctx.suspend().catch(() => {});
    }
  }

  load(path: string) {
    let request = this.buffers.get(path);
    if (!request) {
      request = fetch(staticFile(path))
        .then((response) => { if (!response.ok) throw new Error(`${path}: ${response.status}`); return response.arrayBuffer(); })
        .then((bytes) => this.ensure().decodeAudioData(bytes));
      request.catch((error) => { console.warn("[astara] không nạp được âm thanh", error); this.buffers.delete(path); });
      this.buffers.set(path, request);
    }
    return request;
  }

  preload(paths: string[]) { paths.forEach((path) => void this.load(path).catch(() => {})); }

  /** Stop scheduled and short-lived effects, including any pending buffer loads. */
  stop() {
    this.generation++;
    for (const source of this.live) { try { source.stop(); } catch { /* already stopped */ } }
    this.live = [];
  }

  schedule(events: AudioEvent[], from: number) {
    if (!this.active) return;
    this.stop();
    const ctx = this.ensure();
    const generation = this.generation;
    const startAt = ctx.currentTime + 0.03;
    for (const event of events) {
      const rate = event.rate ?? 1;
      if (event.dur !== undefined && event.at + event.dur <= from) continue;
      void this.load(event.src).then((buffer) => {
        if (!this.active || generation !== this.generation || !this.out) return;
        let when = startAt + (event.at - from);
        let offset = Math.max(0, from - event.at) * rate;
        if (when < ctx.currentTime) { offset += (ctx.currentTime - when) * rate; when = ctx.currentTime; }
        if (offset >= buffer.duration) return;
        const source = ctx.createBufferSource();
        source.buffer = buffer;
        source.playbackRate.value = rate;
        const gain = ctx.createGain();
        gain.gain.value = event.vol;
        source.connect(gain).connect(this.out);
        const length = event.dur === undefined ? undefined : Math.max(0, event.dur - Math.max(0, from - event.at));
        const startsAt = Math.max(when, ctx.currentTime);
        const playableDuration = Math.max(0, Math.min(length ?? buffer.duration - offset, buffer.duration - offset));
        if (playableDuration <= 0) return;
        if (event.fadeIn || event.fadeOut) {
          const fadeIn = Math.max(0, Math.min(event.fadeIn ?? 0, playableDuration));
          const fadeOut = Math.max(0, Math.min(event.fadeOut ?? 0, playableDuration));
          gain.gain.setValueAtTime(fadeIn > 0 ? 0 : event.vol, startsAt);
          if (fadeIn > 0) gain.gain.linearRampToValueAtTime(event.vol, startsAt + fadeIn);
          if (fadeOut > 0) {
            const fadeStart = Math.max(startsAt + fadeIn, startsAt + playableDuration - fadeOut);
            gain.gain.setValueAtTime(event.vol, fadeStart);
            gain.gain.linearRampToValueAtTime(0, startsAt + playableDuration);
          }
        }
        source.start(startsAt, offset, length);
        this.track(source);
      }).catch(() => {});
    }
  }

  blip(path: string, volume = 0.12, rate = 1) {
    if (!this.active || !this.ctx || this.ctx.state !== "running") return;
    const ctx = this.ctx;
    const generation = this.generation;
    void this.load(path).then((buffer) => {
      if (!this.active || generation !== this.generation || ctx.state !== "running" || !this.out) return;
      const source = ctx.createBufferSource();
      source.buffer = buffer;
      source.playbackRate.value = rate;
      const gain = ctx.createGain();
      gain.gain.value = volume;
      source.connect(gain).connect(this.out);
      source.start();
      this.track(source);
    }).catch(() => {});
  }

  setMuted(muted: boolean) {
    this.muted = muted;
    if (this.out && this.ctx) this.out.gain.setTargetAtTime(muted ? 0 : 1, this.ctx.currentTime, 0.05);
  }

  private track(source: AudioBufferSourceNode) {
    this.live.push(source);
    source.onended = () => { this.live = this.live.filter((current) => current !== source); };
  }
}

export const audio = new Engine();
