import type { FilmSceneTarget } from "./chart";
import type { AudioEvent } from "./audio";
import { METEOR_HOLD_FRAME, METEOR_SWEEP_FRAME, METEOR_ZOOM_FRAME, OPENING_CHAPTER_FRAME, OPENING_FPS, OPENING_FRAMES } from "./opening_meteors";

export type FilmSceneBeat = "opening" | "entry" | "wide" | "macro" | "macro-sun" | "aspect" | "dignity" | "closing";

export type FilmSfxCue = {
  kind: FilmSceneTarget["kind"];
  beat: FilmSceneBeat;
  ordinal: number;
  hasAspect?: boolean;
  status?: string;
  statusCategory?: string;
  combustType?: string;
  isCombust?: boolean;
};

const variant = (base: string, ordinal: number) => {
  const index = Math.abs(ordinal) % 3;
  return index === 0 ? base : `${base}${index + 1}`;
};

const event = (name: string, at: number, vol: number, dur: number, ordinal = 0, rate = 1): AudioEvent => ({
  src: `sfx/${name}.mp3`, at, vol, dur, rate: rate + (Math.abs(ordinal) % 5) * 0.025,
});

const dignityEvent = (status: string | undefined, statusCategory: string | undefined, combustType: string | undefined, isCombust: boolean | undefined, ordinal: number): AudioEvent | null => {
  const normalized = status?.trim().toLowerCase().replace(/[ _-]+/g, " ");
  const normalizedCategory = statusCategory?.trim().toLowerCase().replace(/[ _-]+/g, " ");
  const normalizedCombustType = combustType?.trim().toLowerCase().replace(/[ _-]+/g, " ");
  const cue = normalizedCombustType?.includes("cazimi") || normalized?.includes("cazimi") || normalizedCategory?.includes("cazimi")
    ? ["fire", 0.4] as const
    : isCombust || normalizedCombustType?.includes("combust") || normalized?.includes("combust") || normalizedCategory?.includes("combust")
      ? ["sizzle", 0.22] as const
      : normalized?.includes("exalt") || normalizedCategory?.includes("exalt")
        ? ["exalt", 0.3] as const
        : normalized?.includes("own") || normalizedCategory?.includes("own")
          ? ["own", 0.26] as const
          : normalized?.includes("debilitat") || normalizedCategory?.includes("debilitat")
            ? ["fall", 0.32] as const
            : null;
  return cue ? event(cue[0], 0.45, cue[1], 4, ordinal) : null;
};

/** Shared film sound cues, timed relative to a chart-driven camera beat. */
export const sfxEventsForScene = ({ beat, ordinal, hasAspect, status, statusCategory, combustType, isCombust }: FilmSfxCue): AudioEvent[] => {
  const turn = Math.abs(ordinal);
  switch (beat) {
    case "opening":
      return [event("riser", 0, 0.13, 2.16, turn), event(variant("shimmer", turn), 1.1, 0.1, 2.16, turn)];
    case "entry":
      return [event(variant("whoosh", turn), 0, 0.13, 2.16, turn)];
    case "wide":
      return turn % 2 === 0
        ? [event(variant("shimmer", turn >> 1), 0.5, 0.1, 2.16, turn)]
        : [];
    case "macro":
      return [event("swell", 0.25, 0.18, 3, turn)];
    case "macro-sun":
      return [event("swell", 0, 0.18, 3, turn), event("fire", 0.42, 0.28, 4, turn)];
    case "aspect":
      return hasAspect
        ? [
          event("drone", 0, 0.2, 7.9, turn),
          event(variant("beam", turn), 0.16, 0.18, 1.42, turn),
          event(variant("impact", turn), 1.08, 0.3, 2, turn),
        ]
        : [event("drone", 0, 0.15, 4, turn)];
    case "dignity": {
      const cue = dignityEvent(status, statusCategory, combustType, isCombust, turn);
      return cue ? [cue] : [];
    }
    case "closing":
      return [event("brake", 0, 0.12, 2.16, turn), event(variant("bell", turn), 0.38, 0.15, 5.8, turn)];
  }
};

/** Shared SFX for user-selected readings outside the autoplay timeline. */
export const sfxEventsForTarget = (target: FilmSceneTarget, ordinal = 0): AudioEvent[] => {
  const beat: FilmSceneBeat = target.kind === "overview" ? "wide" : target.kind === "aspect" ? "aspect" : "entry";
  return sfxEventsForScene({ kind: target.kind, beat, ordinal, hasAspect: target.kind === "aspect" });
};

/** Source-aligned generic opening cues for the procedural chart intro. */
export const sfxEventsForOpening = (tocRows = 5): AudioEvent[] => {
  const ticks = Math.max(0, Math.min(6, Math.trunc(tocRows)));
  return [
    { src: "sfx/pad.mp3", at: 0, vol: 0.28, dur: 24.83, fadeIn: 0.8, fadeOut: 0.8 },
    event("rewind", 0.5, 0.14, 3.26),
    event("brake", 3.6, 0.12, 0.6),
    event("bell", 3.6, 0.15, 5.8),
    event("whoosh", 4, 0.13, 1.6),
    { src: "sfx/whoosh.mp3", at: 8.7, vol: 0.13, rate: 0.7, dur: 1 },
    { src: "sfx/drone.mp3", at: 9.2, vol: 0.11, dur: 15.63, fadeIn: 1.2, fadeOut: 0.8 },
    event("bell", 14.48, 0.12, 5.8),
    ...Array.from({ length: ticks }, (_, index) => event("tick", (OPENING_CHAPTER_FRAME + 8 + index * 9) / OPENING_FPS, 0.13, 0.39, index, 1 + index * 0.08)),
    event("whoosh2", METEOR_SWEEP_FRAME / OPENING_FPS, 0.12, (METEOR_HOLD_FRAME - METEOR_SWEEP_FRAME) / OPENING_FPS),
    event("brake", METEOR_HOLD_FRAME / OPENING_FPS, 0.1, 0.32),
    event("riser", METEOR_ZOOM_FRAME / OPENING_FPS, 0.09, (OPENING_FRAMES - METEOR_ZOOM_FRAME) / OPENING_FPS),
  ];
};
