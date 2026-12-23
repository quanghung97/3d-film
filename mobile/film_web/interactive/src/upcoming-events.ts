import { skyMotionNeighbors, type SkySample } from "./sky-timeline.ts";
import { NarrationClock } from "./narration-clock.ts";

type TabOrigin = "sky" | "readings";
export type EventAspect = {
  actorBodyId: string;
  targetBodyId: string;
  aspectHouse: number;
  aspectType: string;
  targetAngleDeg: number;
};
export type EventScene = {
  bodyIds: string[];
  eventAtUtc?: string;
  fromSign?: string;
  toSign?: string;
  eclipseSubtype?: "Total" | "Partial" | "Annular" | "Hybrid";
  combustDirectOrbDeg?: number;
  combustRetrogradeOrbDeg?: number;
  entryAtUtc?: string;
  exactAtUtc?: string;
  exitAtUtc?: string;
  aspect?: EventAspect;
};
export type EventTopic = { topicId: string; label: string; title: string; narrative: string; canAsk: boolean };
export type EventTiming = "just_happened" | "ongoing" | "future";
export type EventCard = {
  id: string;
  masterTitle: string;
  sortAtUtc: string;
  /** Core's event lifecycle at the deck anchor. */
  timing?: EventTiming;
  /** UTC card milestones shared with Home's detail. */
  milestones?: { entryAtUtc?: string; exactAtUtc?: string; exitAtUtc?: string };
  eventType?: string;
  house?: number;
  topics: EventTopic[];
  scene?: EventScene;
};
type EventDeck = { sky: SkySample; cards: EventCard[] };
type VoicePlan = { duration: number; speechDuration: number };
type CachedSample = (at: number) => SkySample | null;

const EVENT_FAMILIES = {
  Ingress: "ingress", "Station Retrograde": "station-retrograde", Station_Retrograde: "station-retrograde",
  "Station Direct": "station-direct", Station_Direct: "station-direct",
  Combust_Entry: "combust-entry", Combust_Exit: "combust-exit", New_Moon: "new-moon", Full_Moon: "full-moon",
  Solar_Eclipse: "solar-eclipse", Lunar_Eclipse: "lunar-eclipse",
} as const;
export type UpcomingFamily = typeof EVENT_FAMILIES[keyof typeof EVENT_FAMILIES] | "aspect" | "body";

export function upcomingFamily(card?: EventCard): UpcomingFamily {
  if (card?.scene?.aspect) return "aspect";
  const type = card?.eventType;
  return type && Object.hasOwn(EVENT_FAMILIES, type) ? EVENT_FAMILIES[type as keyof typeof EVENT_FAMILIES] : "body";
}

export const upcomingShowsMotion = (family: UpcomingFamily) =>
  family === "ingress" || family === "station-retrograde" || family === "station-direct" ||
  family === "combust-entry" || family === "combust-exit";

type StartClip = { text: string; duration: number; allowMotion: boolean };

export function sceneMilestones(scene: EventScene | undefined) {
  if (!scene) return [];
  const times = { event: scene.eventAtUtc, entry: scene.entryAtUtc, exact: scene.exactAtUtc, exit: scene.exitAtUtc };
  return (["event", "entry", "exact", "exit"] as const).flatMap((id) => {
    const at = Date.parse(times[id] ?? "");
    return Number.isFinite(at) ? [{ id, at }] : [];
  });
}

/** Unwrap the measured endpoint in the direction closest to Core's signed angle. */
export function aspectLongitudes(from: number, to: number, targetAngle: number) {
  const expected = from + targetAngle;
  const endpoint = to + 360 * Math.round((expected - to) / 360);
  return Array.from({ length: 49 }, (_, index) => from + (endpoint - from) * index / 48);
}

export class UpcomingEvents {
  active = false;
  origin: TabOrigin = "readings";
  deck: EventDeck | null = null;
  anchor = 0;
  language: "vi" | "en" = "en";
  failed = false;
  scrollTop = 0;
  listScrollTop: number | null = null;
  sceneSample: SkySample | null = null;
  sceneFailed = false;
  playback: {
    clipId: number;
    // "loading" and "ready" describe narration synthesized ahead of Play.
    state: "loading" | "ready" | "preparing" | "playing" | "paused" | "finished";
    text?: string;
    elapsed: number;
    duration: number;
    speechDuration: number;
    native: boolean;
  } | null = null;

  private id = 0;
  private cardId: string | null = null;
  private requestedCardId?: string;
  private topicId: string | null = null;
  private readonly samples = new Map<number, SkySample>();
  private deckLanguage: "vi" | "en" | null = null;
  private deckRequest: number | null = null;
  private sceneRequest: { id: number; at: number; cached: CachedSample; start?: StartClip } | null = null;
  private motionRequest: { id: number; at: number; remaining: number[] } | null = null;
  private playAfterPreload = false;
  private fallbackDuration = 0;
  private readonly nativeClock = new NarrationClock();
  private clockTime = 0;

  /** Supplies the spoken text so narration can be synthesized before Play. */
  speechFor?: (narrative: string, language: string) => { text: string; duration: number };
  private preloadTimer: ReturnType<typeof setTimeout> | null = null;
  private readonly send: (message: Record<string, unknown>) => void;
  private readonly notify: () => void;

  constructor(send: (message: Record<string, unknown>) => void, notify: () => void) {
    this.send = send;
    this.notify = notify;
  }

  get card() { return this.deck?.cards.find(({ id }) => id === this.cardId); }
  get topic() { return this.card?.topics.find(({ topicId }) => topicId === this.topicId); }
  get loading() { return this.deckRequest !== null; }
  get sceneLoading() { return this.sceneRequest !== null || this.motionRequest !== null; }
  get storyLanguage() { return this.deckLanguage ?? this.language; }
  get firstFutureCardId() {
    return this.deck?.cards.find(({ timing }) => timing === "future")?.id;
  }

  get motionSamples(): readonly [SkySample, SkySample, SkySample] | null {
    const exact = this.sceneSample;
    const neighbors = exact && skyMotionNeighbors(exact.utcMs);
    if (!exact || !neighbors) return null;
    const before = this.samples.get(neighbors[0]), after = this.samples.get(neighbors[1]);
    // The shared interpolator joins body arrays by identity and order.
    return before && after && [before, after].every(({ bodies }) =>
      bodies.length === exact.bodies.length && bodies.every(({ planet }, i) => planet === exact.bodies[i].planet),
    ) ? [before, exact, after] : null;
  }

  open(origin: TabOrigin, at: number, locale: string, eventId?: string) {
    const language = /^vi(?:$|[-_])/i.test(locale) ? "vi" : "en";
    if (!this.active && !this.card) {
      this.origin = origin;
      this.listScrollTop = null;
    }
    const changed = this.anchor !== at || this.language !== language;
    if (changed) {
      this.origin = origin;
      this.stopPlayback();
      this.cancelDeck();
      this.anchor = at;
      this.language = language;
    }
    this.requestedCardId = eventId;
    if (eventId && eventId !== this.cardId) this.closeCard();
    this.active = true;
    if (this.deck?.sky.utcMs !== at || this.deckLanguage !== language) this.load();
    else {
      this.failed = false;
      this.selectRequestedCard();
    }
    this.notify();
  }

  load() {
    if (this.loading) return;
    this.failed = false;
    this.deckRequest = ++this.id;
    this.send({ type: "upcoming.request", requestId: this.deckRequest, atUtcMs: this.anchor, language: this.language });
    this.notify();
  }

  receiveDeck(id: number, deck: EventDeck | null) {
    if (!this.active || this.deckRequest !== id) return;
    this.deckRequest = null;
    this.failed = deck?.sky.utcMs !== this.anchor;
    if (!this.failed && deck) {
      // Keep the lifecycle order Core supplies to Film and Home.
      this.deck = deck;
      this.deckLanguage = this.language;
      this.listScrollTop = null;
      this.selectRequestedCard();
      if (this.cardId && !this.card?.topics.length) this.closeCard();
      else if (this.card && !this.topic) this.selectTopic(this.card.topics[0].topicId);
      if (this.sceneSample && !sceneMilestones(this.card?.scene).some(({ at }) => at === this.sceneSample?.utcMs)) {
        this.sceneSample = null;
      }
    }
    this.notify();
  }

  private selectRequestedCard() {
    const id = this.requestedCardId;
    if (!id) return;
    if (this.cardId !== id) this.openCard(id);
    this.failed = this.cardId !== id;
  }

  openCard(id: string) {
    const card = this.deck?.cards.find((entry) => entry.id === id);
    if (!card?.topics.length) return;
    this.closeCard();
    this.cardId = id;
    this.topicId = card.topics[0].topicId;
    this.preload();
    this.notify();
  }

  selectTopic(id: string) {
    if (id === this.topicId || !this.card?.topics.some((topic) => topic.topicId === id)) return;
    this.stopPlayback();
    this.sceneFailed = false;
    this.topicId = id;
    this.scrollTop = 0;
    this.preload();
    this.notify();
  }

  play(text: string, duration: number, cached: CachedSample, allowMotion = true) {
    if (!this.active || !this.topic || !text) return;
    const milestones = sceneMilestones(this.card?.scene);
    const at = this.sceneSample?.utcMs ?? milestones.find(({ id }) => id === "exact")?.at ?? milestones[0]?.at;
    if (at !== undefined) this.showScene(at, cached, { text, duration, allowMotion });
  }

  showScene(at: number, cached: CachedSample, start?: StartClip) {
    this.stopPlayback(true);
    if (!sceneMilestones(this.card?.scene).some((time) => time.at === at)) return;
    this.sceneFailed = false;
    const sample = this.samples.get(at) ?? (this.deck?.sky.utcMs === at ? this.deck.sky : cached(at));
    this.sceneRequest = { id: ++this.id, at, cached, start };
    // Voice synthesis runs while the scene loads, so Play sounds immediately.
    if (start) this.startClip(start);
    if (sample) this.receiveScene(this.sceneRequest.id, [sample]);
    else this.send({ type: "upcoming.scene.request", requestId: this.sceneRequest.id, atUtcMs: at, includeTimeline: false });
    this.notify();
  }

  receiveScene(id: number, samples: SkySample[] | null) {
    if (!this.active) return;
    const motion = this.motionRequest;
    if (motion?.id === id) {
      this.motionRequest = null;
      const sample = samples?.find(({ utcMs }) => utcMs === motion.at);
      if (sample) {
        this.samples.set(sample.utcMs, sample);
        this.requestMotion(motion.remaining);
      } else this.finishMotion();
      return;
    }
    const request = this.sceneRequest;
    if (request?.id !== id) return;
    this.sceneRequest = null;
    const sample = samples?.find(({ utcMs }) => utcMs === request.at);
    const bodyIds = this.card?.scene?.bodyIds;
    if (!sample || !bodyIds?.length || bodyIds.some((bodyId) => !sample.bodies.some(({ planet }) => bodyId === planet))) {
      this.sceneFailed = true;
      if (request.start) this.stopPlayback();
    } else {
      this.samples.set(sample.utcMs, sample);
      this.sceneSample = sample;
      if (request.start) {
        const neighbors = request.start.allowMotion && upcomingShowsMotion(upcomingFamily(this.card)) && skyMotionNeighbors(request.at);
        const missing = neighbors ? neighbors.filter((at) => {
          const cached = this.samples.get(at) ?? (this.deck?.sky.utcMs === at ? this.deck.sky : request.cached(at));
          if (cached?.utcMs !== at) return true;
          this.samples.set(at, cached);
          return false;
        }) : [];
        if (missing.length) this.requestMotion(missing);
      }
    }
    this.notify();
  }

  private requestMotion(times: number[]) {
    const [at, ...remaining] = times;
    if (at === undefined) {
      this.finishMotion();
      return;
    }
    const id = ++this.id;
    this.motionRequest = { id, at, remaining };
    this.send({ type: "upcoming.scene.request", requestId: id, atUtcMs: at, includeTimeline: false });
  }

  private finishMotion() {
    this.cancelMotion();
    this.notify();
  }

  private startClip({ text, duration }: StartClip) {
    const preloaded = this.playback;
    if (preloaded?.text === text && (preloaded.state === "ready" || preloaded.state === "loading")) {
      if (preloaded.state === "ready") this.beginPreloaded(preloaded);
      else this.playAfterPreload = true;
      return;
    }
    const clipId = ++this.id;
    this.fallbackDuration = duration;
    this.nativeClock.sync(0, false, 1, this.clockTime, true);
    this.playback = { clipId, state: "preparing", elapsed: 0, duration, speechDuration: duration - 1.25, native: false };
    this.send({ type: "narration.playUpcoming", clipId, text, locale: this.storyLanguage });
  }

  /** Starts synthesis for the selected topic so Play can begin at once. */
  preload() {
    const topic = this.topic;
    const speech = topic && this.speechFor?.(topic.narrative, this.storyLanguage);
    if (!this.active || !speech?.text) return;
    if (this.playback?.text === speech.text && this.playback.state !== "finished") return;
    this.stopPlayback();
    const clipId = ++this.id;
    this.fallbackDuration = speech.duration;
    this.nativeClock.sync(0, false, 1, this.clockTime, true);
    this.playback = {
      clipId, state: "loading", elapsed: 0, duration: speech.duration,
      speechDuration: speech.duration - 1.25, native: false, text: speech.text,
    };
    this.send({ type: "narration.playUpcoming", clipId, text: speech.text, locale: this.storyLanguage, autoplay: false });
    // A reply that never arrives must not hide the Story forever.
    this.preloadTimer = setTimeout(() => this.receiveVoice(clipId, null), 20000);
  }

  private beginPreloaded(clip: NonNullable<UpcomingEvents["playback"]>) {
    if (clip.native) {
      clip.state = "preparing";
      this.send({ type: "narration.resumeUpcoming", clipId: clip.clipId });
    } else clip.state = "playing";
  }

  receiveVoice(clipId: number, plan: VoicePlan | null) {
    const clip = this.playback;
    if (!this.active || clip?.clipId !== clipId || clip.state === "finished") return;
    clip.native = plan !== null;
    clip.duration = plan?.duration ?? Math.max(this.fallbackDuration, clip.elapsed + 1.25);
    clip.speechDuration = plan?.speechDuration ?? clip.duration - 1.25;
    if (clip.state === "loading") {
      if (this.preloadTimer) clearTimeout(this.preloadTimer);
      this.preloadTimer = null;
      clip.state = "ready";
      if (this.playAfterPreload) {
        this.playAfterPreload = false;
        this.beginPreloaded(clip);
      }
    } else if (!plan && clip.state === "preparing") {
      // The first valid native clock tick starts the camera and Story highlighting.
      clip.state = "playing";
    }
    this.notify();
  }

  voiceClock(clipId: number, elapsed: number, playing: boolean) {
    const clip = this.playback;
    if (!this.active || !clip?.native || clip.clipId !== clipId || clip.state === "paused" || clip.state === "finished") return;
    const nativePosition = Math.max(0, Math.min(clip.duration, elapsed));
    if (nativePosition >= clip.duration - 0.01) {
      clip.elapsed = clip.duration;
      clip.state = "finished";
    } else if (playing) {
      if (clip.state === "preparing" && clip.elapsed > 0) {
        this.nativeClock.sync(clip.elapsed, true, 1, this.clockTime, true);
      }
      this.nativeClock.sync(nativePosition, true, 1, this.clockTime, true);
      clip.elapsed = Math.min(clip.duration, this.nativeClock.read(this.clockTime));
      clip.state = "playing";
    }
    this.notify();
  }

  pauseForActivity() {
    if (this.playback?.state === "playing") this.pauseOrResume();
    if (this.sceneLoading || this.playback?.state === "preparing" || this.playback?.state === "loading" || this.playback?.state === "ready") this.stopPlayback();
    this.cancelMotion();
  }

  pauseOrResume() {
    const clip = this.playback;
    if (!clip || (clip.state !== "playing" && clip.state !== "paused")) return;
    const pause = clip.state === "playing";
    clip.state = pause ? "paused" : clip.native ? "preparing" : "playing";
    if (clip.native) {
      if (pause) this.nativeClock.sync(clip.elapsed, false, 1, this.clockTime, true);
      this.send({ type: pause ? "narration.pauseUpcoming" : "narration.resumeUpcoming", clipId: clip.clipId });
    }
    this.notify();
  }

  advance(seconds: number) {
    this.clockTime += seconds * 1000;
    const clip = this.playback;
    if (clip?.state !== "playing") return;
    clip.elapsed = Math.min(clip.duration, clip.native ? this.nativeClock.read(this.clockTime) : clip.elapsed + seconds);
    if (!clip.native && clip.elapsed === clip.duration) clip.state = "finished";
  }

  stopPlayback(keepPreloaded = false) {
    this.cancelMotion();
    if (this.sceneRequest) {
      this.send({ type: "upcoming.scene.cancel", requestId: this.sceneRequest.id });
      this.sceneRequest = null;
    }
    const preloaded = this.playback?.state === "loading" || this.playback?.state === "ready";
    if (this.playback && !(keepPreloaded && preloaded)) {
      if (this.preloadTimer) clearTimeout(this.preloadTimer);
      this.preloadTimer = null;
      this.playAfterPreload = false;
      this.send({ type: "narration.stopUpcoming", clipId: this.playback.clipId });
      this.playback = null;
    }
  }

  private cancelMotion() {
    if (!this.motionRequest) return;
    this.send({ type: "upcoming.scene.cancel", requestId: this.motionRequest.id });
    this.motionRequest = null;
  }

  private cancelDeck() {
    if (this.deckRequest !== null) this.send({ type: "upcoming.cancel", requestId: this.deckRequest });
    this.deckRequest = null;
  }

  private closeCard() {
    this.stopPlayback();
    this.cardId = this.topicId = null;
    this.sceneSample = null;
    this.sceneFailed = false;
    this.scrollTop = 0;
    this.samples.clear();
  }

  suspend() {
    this.active = false;
    this.pauseForActivity();
    this.cancelDeck();
    this.notify();
  }

  back(): "article" | TabOrigin {
    if (this.card) {
      this.closeCard();
      this.notify();
      return "article";
    }
    this.suspend();
    return this.origin;
  }

  reset() {
    this.closeCard();
    this.suspend();
    this.deck = null;
    this.requestedCardId = undefined;
    this.deckLanguage = null;
    this.listScrollTop = null;
    this.anchor = 0;
    this.failed = false;
    this.origin = "readings";
  }
}
