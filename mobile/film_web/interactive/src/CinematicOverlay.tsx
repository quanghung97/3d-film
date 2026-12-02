import { useEffect, useRef, useState } from "react";
import type { FilmChartPayload } from "./chart";
import type { FilmReading } from "./content";
import { C } from "./store";

type SceneBeat = "overview" | "opening" | "entry" | "wide" | "macro" | "aspect" | "macro-sun" | "closing" | "manual";
const sceneState = () => C as typeof C & { sceneBeat?: SceneBeat; sceneAspectId?: string | null };
const sceneBeatOf = () => sceneState().sceneBeat ?? "entry";

const transitionFor = (reading: FilmReading | null, beat: SceneBeat) => {
  if (beat === "macro-sun") return "solar";
  if (beat === "overview" || beat === "closing") return "dip-navy";
  if (beat === "opening") return "flare";
  if (beat === "aspect" || reading?.target.kind === "aspect") return "streak";
  if (reading?.target.kind === "period") return "day-night";
  if (beat === "manual") return reading?.target.kind === "body" || reading?.target.kind === "ascendant" ? "sweep" : "flare";
  if (beat === "entry") return "flare";
  if (beat === "wide") return "sweep";
  return "iris";
};

const targetAspects = (reading: FilmReading | null, chart: FilmChartPayload) => {
  if (!reading) return [];
  if (reading.target.kind === "aspect") {
    const id = reading.target.id;
    return (chart.aspects ?? []).filter((aspect) => aspect.id === id);
  }
  if (reading.target.kind === "house" && reading.target.houseNumber) {
    const houseNumber = reading.target.houseNumber;
    return (chart.aspects ?? []).filter((aspect) => aspect.targetHouseNumber === houseNumber);
  }
  const bodyId = reading.target.kind === "body" || reading.target.kind === "period"
    ? reading.target.bodyId ?? (reading.target.kind === "body" ? reading.target.id : "")
    : "";
  const body = chart.bodies.find((candidate) => candidate.id === bodyId);
  if (!body) return [];
  return (chart.aspects ?? []).filter((aspect) => aspect.sourcePlanet === body.planet);
};

const TransitionOverlay: React.FC<{ reading: FilmReading | null; beat: SceneBeat }> = ({ reading, beat }) => {
  const kind = transitionFor(reading, beat);
  const key = `${reading?.id ?? "overview"}:${beat}`;
  return <div key={key} className={`film-transition film-transition-${kind}`} aria-hidden="true">
    <span className="film-transition-streak" />
  </div>;
};

const BeatFlash: React.FC<{ reading: FilmReading | null; chart: FilmChartPayload; beat: SceneBeat; elapsed: number }> = ({ reading, chart, beat, elapsed }) => {
  const aspects = targetAspects(reading, chart);
  const sceneAspectId = sceneState().sceneAspectId;
  const [beatStart, setBeatStart] = useState(elapsed);
  useEffect(() => { setBeatStart(elapsed); }, [reading?.id, beat, sceneAspectId]);
  const beatAspects = sceneAspectId ? aspects.filter((aspect) => aspect.id === sceneAspectId) : aspects;
  if (beat !== "aspect" || !beatAspects.length || C.reduced) return null;

  const frame = Math.max(0, Math.round((elapsed - beatStart) * 24));
  let strength = 0;
  beatAspects.forEach((_, index) => {
    const hit = 26 + index * 10;
    const delta = frame - hit;
    if (delta >= 0 && delta < 30) strength = Math.max(strength, Math.exp(-delta / 5));
  });
  if (strength < 0.01) return null;
  return <div className="film-beat-flash" aria-hidden="true" style={{ opacity: strength }}>
    <div className="film-beat-flash-core" />
    <div className="film-beat-flash-vignette" />
  </div>;
};

const isSunReading = (reading: FilmReading | null, chart: FilmChartPayload) => {
  if (!reading || reading.target.kind !== "body" && reading.target.kind !== "period") return false;
  const bodyId = reading.target.bodyId ?? (reading.target.kind === "body" ? reading.target.id : "");
  return chart.bodies.find((body) => body.id === bodyId)?.planet === "Sun";
};

const SunCloseup: React.FC<{ active: boolean; playing: boolean; shotKey: string }> = ({ active, playing, shotKey }) => {
  const video = useRef<HTMLVideoElement>(null);
  const currentShot = useRef<string | null>(null);
  useEffect(() => {
    const element = video.current;
    if (!element) return;
    if (!active) {
      currentShot.current = null;
      element.pause();
      return;
    }
    if (currentShot.current !== shotKey) {
      element.currentTime = 0;
      currentShot.current = shotKey;
    }
    if (playing) void element.play().catch(() => {});
    else element.pause();
  }, [active, playing, shotKey]);

  return <div className={`film-sun-closeup${active ? " active" : ""}`} aria-hidden="true">
    <video ref={video} src="video/sun.mp4" muted playsInline loop preload={active ? "auto" : "none"} />
  </div>;
};

/** Ports the original film's shot transitions, aspect hit flashes and shared solar plasma insert. */
export const CinematicOverlay: React.FC<{ reading: FilmReading | null; chart: FilmChartPayload }> = ({ reading, chart }) => {
  const beat = sceneBeatOf();
  const elapsed = C.sceneT;
  const sun = isSunReading(reading, chart) && beat === "macro-sun" && !C.reduced;
  return <>
    <TransitionOverlay reading={reading} beat={beat} />
    <BeatFlash reading={reading} chart={chart} beat={beat} elapsed={elapsed} />
    <SunCloseup active={sun} playing={C.appActive && !C.playbackPaused} shotKey={reading?.id ?? "sun"} />
  </>;
};
