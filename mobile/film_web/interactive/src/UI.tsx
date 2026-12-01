import { useEffect, useMemo, useRef, useState, type ReactNode } from "react";
import { Streamdown } from "streamdown";
import "streamdown/styles.css";
import type { FilmChartPayload } from "./chart";
import { CinematicOverlay } from "./CinematicOverlay";
import { FilmOpeningOverlay } from "./FilmOpening";
import { groupsForChart, readingForChart, readingsForChart, type FilmReading } from "./content";
import { audio } from "./audio";
import { backToSky, beginFilmExport, clearFilmExportError, goNext, goPrev, narrationConfigForChart, orbit, selectTarget, setFilmActive, start, startAutoplay, togglePlayback } from "./engine";
import { PORTRAIT, H, W } from "./layout";
import { applyCam, hitTargetAt, toScreen } from "./project";
import { bodyPos } from "../../src/lib/astro";
import { C, bump, useTick, type Hover } from "./store";
import { mono, sans } from "../../src/lib/fonts";
import { PlanetCredits } from "./PlanetCredits";

declare global {
  interface Window {
    astaraFilmSetActive?: (active: boolean) => void;
    AstaraFilmChannel?: { postMessage: (message: string) => void };
  }
}

const INK = "#f0efec";
const SECONDARY = "#c3c2c9";
const GUTTER = PORTRAIT ? 58 : 72;

const PHRASE_COMPONENTS = {
  "film-phrase-read": ({ children }: { children?: ReactNode }) => <span className="film-caption-phrase film-caption-phrase-read">{children}</span>,
  "film-phrase-current": ({ children }: { children?: ReactNode }) => <span className="film-caption-phrase film-caption-phrase-current">{children}</span>,
  "film-phrase-upcoming": ({ children }: { children?: ReactNode }) => <span className="film-caption-phrase film-caption-phrase-upcoming">{children}</span>,
};

const PHRASE_TAGS = {
  "film-phrase-read": [],
  "film-phrase-current": [],
  "film-phrase-upcoming": [],
};

const phraseWords = (phrase: string) =>
  phrase.replace(/[\*_~`#>\[\]()]/g, "").trim().split(/\s+/).filter(Boolean).length;

const AnimatedCopy: React.FC<{ readingId: string; text: string; autoplay: boolean; elapsed: number }> = ({ readingId, text, autoplay, elapsed }) => {
  const phrases = useMemo(() => {
    const result: { text: string; words: number; wrap: boolean }[] = [];
    for (const paragraph of text.split(/(\n[ \t]*\n+)/g)) {
      if (/^\n/.test(paragraph)) {
        result.push({ text: paragraph, words: 0, wrap: false });
        continue;
      }
      for (const phrase of paragraph.match(/[^.!?]+[.!?]+(?:\s+|$)|[^.!?]+$/gs) ?? [paragraph]) {
        result.push({ text: phrase, words: phraseWords(phrase), wrap: true });
      }
    }
    return result;
  }, [text]);
  const totalWords = phrases.reduce((total, phrase) => total + phrase.words, 0);
  const narrating = autoplay && C.narrationMode && C.speechDuration > 0 && totalWords > 0;
  const spokenWords = narrating
    ? Math.min(totalWords, Math.max(0, elapsed / C.speechDuration) * totalWords)
    : -1;
  let wordCursor = 0;
  const highlightedText = phrases.map(({ text: phrase, words, wrap }) => {
    const end = wordCursor + words;
    const state = spokenWords < 0
      ? "upcoming"
      : spokenWords >= end
        ? "read"
        : spokenWords >= wordCursor
          ? "current"
          : "upcoming";
    wordCursor = end;
    if (!wrap) return phrase;
    return `<film-phrase-${state}>${phrase}</film-phrase-${state}>`;
  }).join("");
  return <div className="film-caption-copy" aria-label={text}>
    <Streamdown
      key={readingId}
      className="film-caption-markdown"
      mode="streaming"
      allowedTags={PHRASE_TAGS}
      components={PHRASE_COMPONENTS}
      animated={false}
      isAnimating={false}
    >
      {highlightedText}
    </Streamdown>
  </div>;
};

const hoverFor = (chart: FilmChartPayload, hit: { kind: "body" | "house" | "aspect"; id: string }, x: number, y: number): Hover => {
  if (hit.kind === "body") {
    const body = chart.bodies.find((candidate) => candidate.id === hit.id)!;
    return { kind: hit.kind, id: hit.id, label: body.planet, sub: [body.sign, body.degree, body.houseNumber ? `House ${body.houseNumber}` : undefined].filter(Boolean).join(" · "), x, y };
  }
  if (hit.kind === "house") {
    const house = chart.houses?.find((candidate) => candidate.number === Number(hit.id));
    const planets = house?.planets ?? chart.bodies.filter((body) => body.houseNumber === Number(hit.id)).map((body) => body.planet);
    return { kind: hit.kind, id: hit.id, label: house?.sign ? `House ${hit.id} · ${house.sign}` : `House ${hit.id}`, sub: planets.length ? planets.join(" · ") : "No listed planets", x, y };
  }
  const aspect = chart.aspects?.find((candidate) => candidate.id === hit.id);
  return { kind: hit.kind, id: hit.id, label: aspect ? `${aspect.sourcePlanet} → House ${aspect.targetHouseNumber}` : "Chart aspect", sub: aspect?.strength ? `Strength ${aspect.strength}` : "Tap to read", x, y };
};

const useStageInput = (stageRef: React.RefObject<HTMLDivElement | null>, chart: FilmChartPayload) => {
  const pickRef = useRef<(x: number, y: number) => Hover>(() => null);
  pickRef.current = (x, y) => {
    if (!C.cam || C.drawer) return null;
    const target = hitTargetAt(x, y, chart, C.cam);
    return target ? hoverFor(chart, target, x, y) : null;
  };

  useEffect(() => {
    const element = stageRef.current;
    if (!element) return;
    const points = new Map<number, { x: number; y: number }>();
    let down: { x: number; y: number; moved: boolean } | null = null;
    let pinchDistance = 0;
    const local = (event: PointerEvent | WheelEvent) => {
      const rect = element.getBoundingClientRect();
      return { x: ((event.clientX - rect.left) / rect.width) * W, y: ((event.clientY - rect.top) / rect.height) * H };
    };
    const spread = () => { const [a, b] = [...points.values()]; return Math.hypot(a.x - b.x, a.y - b.y); };
    const onDown = (event: PointerEvent) => {
      if (C.exporting) return;
      if ((event.target as HTMLElement).closest(".hit")) return;
      points.set(event.pointerId, { x: event.clientX, y: event.clientY });
      element.setPointerCapture(event.pointerId);
      if (points.size === 1) down = { x: event.clientX, y: event.clientY, moved: false };
      if (points.size === 2) { pinchDistance = spread(); if (down) down.moved = true; }
    };
    const onMove = (event: PointerEvent) => {
      if (C.exporting) { points.clear(); down = null; return; }
      const previous = points.get(event.pointerId);
      if (previous) {
        const dx = event.clientX - previous.x, dy = event.clientY - previous.y;
        points.set(event.pointerId, { x: event.clientX, y: event.clientY });
        if (points.size === 2) { const distance = spread(); if (C.mode === "explore") orbit.zoom((pinchDistance - distance) * 5); pinchDistance = distance; return; }
        if (down && !down.moved && Math.hypot(event.clientX - down.x, event.clientY - down.y) > 6) down.moved = true;
        if (down?.moved && C.mode === "explore") { orbit.drag(dx, dy); C.hover = null; bump(); element.style.cursor = "grabbing"; }
        return;
      }
      if (event.pointerType !== "mouse") return;
      if ((event.target as HTMLElement).closest(".hit")) { if (C.hover) { C.hover = null; bump(); } return; }
      const point = local(event), hover = pickRef.current(point.x, point.y);
      const changed = hover?.id !== C.hover?.id || hover?.kind !== C.hover?.kind;
      C.hover = hover;
      element.style.cursor = hover ? "pointer" : C.mode === "explore" ? "grab" : "default";
      if (changed) { if (hover) audio.blip("sfx/tick.mp3", 0.06, 1.2); bump(); }
    };
    const onUp = (event: PointerEvent) => {
      if (C.exporting) { points.clear(); down = null; return; }
      if (!points.has(event.pointerId)) return;
      points.delete(event.pointerId);
      if (points.size || !down) return;
      const clicked = !down.moved;
      down = null;
      element.style.cursor = C.mode === "explore" ? "grab" : "default";
      if (!clicked) return;
      const point = local(event), hover = pickRef.current(point.x, point.y);
      if (hover) selectTarget(hover.kind, hover.id, chart);
    };
    const onCancel = (event: PointerEvent) => { points.delete(event.pointerId); if (!points.size) down = null; };
    const onWheel = (event: WheelEvent) => { if (C.exporting) return; if (C.mode === "explore" && !C.drawer) { event.preventDefault(); orbit.zoom(event.deltaY); } };
    const onLeave = () => { if (C.exporting) return; C.hover = null; bump(); };
    element.addEventListener("pointerdown", onDown);
    element.addEventListener("pointermove", onMove);
    element.addEventListener("pointerup", onUp);
    element.addEventListener("pointercancel", onCancel);
    element.addEventListener("wheel", onWheel, { passive: false });
    element.addEventListener("pointerleave", onLeave);
    return () => {
      element.removeEventListener("pointerdown", onDown);
      element.removeEventListener("pointermove", onMove);
      element.removeEventListener("pointerup", onUp);
      element.removeEventListener("pointercancel", onCancel);
      element.removeEventListener("wheel", onWheel);
      element.removeEventListener("pointerleave", onLeave);
    };
  }, [stageRef, chart]);
};

const Header: React.FC<{ chart: FilmChartPayload; onOpenCredits: () => void }> = ({ chart, onOpenCredits }) => <div className="hit film-header" style={{ position: "absolute", left: GUTTER, right: GUTTER, top: PORTRAIT ? 58 : 54, pointerEvents: "auto", fontFamily: mono.fontFamily, letterSpacing: 3 }}>
  <div>
    <div style={{ color: INK, fontSize: PORTRAIT ? 23 : 19 }}>ASTARA FILM</div>
    <div style={{ color: SECONDARY, fontSize: PORTRAIT ? 18 : 14, marginTop: 12 }}>{chart.mode.toUpperCase()} CHART · {chart.referenceDate}</div>
  </div>
  <div className="film-header-actions">
    <button className="btn hit film-credit-toggle" onClick={onOpenCredits}>MODEL CREDITS</button>
  </div>
</div>;

const ExportButton: React.FC<{ reading: Pick<FilmReading, "id" | "label">; chart: FilmChartPayload }> = ({ reading, chart }) => <button
  className="btn hit film-export-button"
  disabled={!C.narrationReady || C.exporting}
  onClick={() => {
    beginFilmExport();
    const narration = reading.id === "overview" ? narrationConfigForChart(chart) : null;
    window.AstaraFilmChannel?.postMessage(JSON.stringify({
      type: "export.request",
      readingId: reading.id,
      openingDuration: narration?.openingDuration ?? 0,
      closingDuration: narration?.closingDuration ?? 0,
    }));
  }}
>
  ↓ EXPORT VIDEO
</button>;

const ExportStatus: React.FC = () => {
  if (C.exporting) return <div className="film-export-status hit" role="status">
    <div>RENDERING VIDEO · {Math.round(C.exportProgress * 100)}%</div>
    <progress max={1} value={C.exportProgress} />
    <button className="btn hit" onClick={() => window.AstaraFilmChannel?.postMessage(JSON.stringify({ type: "export.cancel" }))}>CANCEL</button>
  </div>;
  if (C.exportError) return <div className="film-export-error hit" role="alert">
    <span>{C.exportError}</span>
    <button className="btn hit" onClick={clearFilmExportError}>CLOSE</button>
  </div>;
  return null;
};

const BodyLabels: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => {
  if (!C.cam || C.mode !== "explore") return null;
  applyCam(C.cam);
  return <>{chart.bodies.map((body) => {
    const pos = bodyPos(body, chart);
    if (!pos) return null;
    const point = toScreen(pos);
    const below = PORTRAIT ? point.y > 1120 : false;
    if (!point.ok || point.x < 0 || point.x > W || point.y < 0 || point.y > H || below) return null;
    const active = C.hover?.id === body.id;
    return <div key={body.id} className="plabel" style={{ transform: `translate(${point.x + 16}px, ${point.y - 26}px)`, fontSize: PORTRAIT ? 20 : 14, color: active ? INK : undefined }}>{body.planet}</div>;
  })}</>;
};

const ReadingPanel: React.FC<{ reading: FilmReading; chart: FilmChartPayload }> = ({ reading, chart }) => {
  const titleSize = PORTRAIT ? 48 : 38;
  const position: React.CSSProperties = PORTRAIT
    ? { position: "absolute", left: GUTTER, right: GUTTER, bottom: 218 }
    : { position: "absolute", left: 1060, right: 96, top: 190 };
  return <section className="hit film-reading" style={{ ...position, pointerEvents: "auto" }} aria-label="Chart reading">
    <div className="film-caption-kicker" style={{ color: SECONDARY, fontFamily: mono.fontFamily, fontSize: PORTRAIT ? 20 : 17, letterSpacing: 3 }}>{reading.kicker}</div>
    <h1 className="film-caption-title" style={{ color: INK, fontFamily: sans.fontFamily, fontWeight: 700, fontSize: titleSize, lineHeight: 1.22, margin: "14px 0 0", textShadow: "0 2px 25px #02030a" }}>{reading.label}</h1>
    <div className="film-caption-data" style={{ marginTop: 16, color: "#e1d7c6", fontFamily: mono.fontFamily, fontSize: PORTRAIT ? 22 : 18, letterSpacing: 1.5 }}>{reading.data}</div>
    <div style={{ margin: "22px 0 0", color: SECONDARY, fontFamily: sans.fontFamily, fontSize: PORTRAIT ? 29 : 23, lineHeight: 1.55, textShadow: "0 1px 12px #02030a" }}>
      <AnimatedCopy readingId={reading.id} text={reading.text} autoplay={C.playing || C.playbackPaused} elapsed={C.readingElapsed} />
    </div>
    <div style={{ display: "flex", gap: 12, flexWrap: "wrap", marginTop: 24 }}>
      <ExportButton reading={reading} chart={chart} />
      <button className="btn hit" onClick={backToSky}>✕ SKY</button>
      <button className="btn hit" onClick={() => start(reading.id, chart)}>↺ REPLAY</button>
      <button className={`btn hit ${C.playing ? "on" : ""}`} onClick={() => togglePlayback(chart)} aria-label={C.playing ? "Pause film" : "Play film"}>{C.playing ? "Ⅱ PAUSE" : "▶ PLAY"}</button>
      <button className="btn hit" onClick={() => goPrev(chart)} aria-label="Previous reading">◀</button>
      <button className="btn hit on" onClick={() => goNext(chart)} aria-label="Next reading">NEXT →</button>
    </div>
  </section>;
};

const FilmClosingCard: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => {
  const sun = chart.bodies.find((body) => body.planet.toLowerCase() === "sun");
  const aspectCount = chart.aspects?.length ?? 0;
  const summary = [
    `${chart.bodies.length} planetary placements`,
    aspectCount ? `${aspectCount} recorded aspects` : undefined,
    chart.ascendant ? `Ascendant in ${chart.ascendant.sign}` : undefined,
  ].filter(Boolean).join(" · ");
  return <section className="film-closing-card" aria-label="Film closing">
    <div className="film-caption-kicker">A SKY MADE PERSONAL</div>
    <h1>{sun ? `Sun in ${sun.sign}` : `${chart.mode} chart`}</h1>
    <div className="film-closing-date">{chart.referenceDate}</div>
    <p>{summary}</p>
    <div className="film-closing-actions">
      <button className="btn hit" onClick={() => startAutoplay(chart)}>↺ REPLAY FILM</button>
      <button className="btn hit on" onClick={backToSky}>✦ EXPLORE SKY</button>
    </div>
  </section>;
};

const ClosingControls: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => <div className="film-closing-controls hit" aria-label="Closing shot controls">
  <button className="btn hit" onClick={() => togglePlayback(chart)} aria-label={C.playing ? "Pause closing shot" : "Resume closing shot"}>{C.playing ? "Ⅱ PAUSE" : "▶ RESUME"}</button>
  <button className="btn hit" onClick={backToSky}>SKIP TO SKY →</button>
</div>;

const OpeningResumeControl: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => <div className="film-opening-controls hit" aria-label="Film opening paused">
  <button className="btn hit on" onClick={() => togglePlayback(chart)} aria-label="Resume Film opening">▶ RESUME FILM</button>
</div>;

const ExplorePanel: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => <div className="hit" style={PORTRAIT
  ? { position: "absolute", left: GUTTER, right: GUTTER, bottom: 240, pointerEvents: "auto" }
  : { position: "absolute", left: 1120, right: 96, top: 210, pointerEvents: "auto" }}>
  <div style={{ color: "rgba(255,226,190,0.9)", fontFamily: mono.fontFamily, fontSize: PORTRAIT ? 24 : 20, letterSpacing: 6 }}>YOUR SKY</div>
  <h1 style={{ fontFamily: sans.fontFamily, fontWeight: 700, fontSize: PORTRAIT ? 49 : 40, lineHeight: 1.2, margin: "16px 0", textShadow: "0 2px 25px #02030a" }}>A chart built from your details.</h1>
  <p style={{ color: SECONDARY, fontFamily: sans.fontFamily, fontSize: PORTRAIT ? 29 : 23, lineHeight: 1.55, margin: 0 }}>Tap a planet to explore its placement. Tap a gold-white zodiac glyph or Roman house number to open that house reading, or browse every detail in All Readings.</p>
  <div style={{ color: "#8d8d99", fontFamily: mono.fontFamily, fontSize: PORTRAIT ? 18 : 15, letterSpacing: 2, marginTop: 18 }}>{PORTRAIT ? "SWIPE TO ROTATE · PINCH TO ZOOM" : "DRAG TO ROTATE · SCROLL TO ZOOM"}</div>
  <div style={{ display: "flex", gap: 12, flexWrap: "wrap", marginTop: 30 }}>
    <button className={`btn hit ${C.playing ? "on" : ""}`} onClick={() => togglePlayback(chart)} aria-label={C.playing ? "Pause film" : "Play film"}>{C.playing ? "Ⅱ PAUSE FILM" : "▶ PLAY FILM"}</button>
    <button className="btn hit" onClick={() => { C.drawer = true; bump(); }}>☰ ALL READINGS</button>
    <button className={`btn hit ${C.showAspects ? "on" : ""}`} onClick={() => { C.showAspects = !C.showAspects; bump(); }}>✦ ASPECTS</button>
    <button className="btn hit" onClick={() => { C.muted = !C.muted; audio.setMuted(C.muted); bump(); }} aria-label={C.muted ? "Unmute" : "Mute"}>{C.muted ? "🔇" : "🔊"}</button>
  </div>
</div>;

const Drawer: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => {
  const groups = groupsForChart(chart);
  return <div className="drawer hit">
    <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
      <div style={{ fontFamily: mono.fontFamily, fontSize: PORTRAIT ? 24 : 20, letterSpacing: 4, color: SECONDARY }}>ALL READINGS · {readingsForChart(chart).length}</div>
      <button className="btn hit" onClick={() => { C.drawer = false; bump(); }}>✕ CLOSE</button>
    </div>
    {groups.map((group) => <section key={group.title}>
      <h3>{group.title}</h3>
      <div className="grid">{group.ids.map((id) => {
        const reading = readingForChart(chart, id);
        if (!reading) return null;
        return <button key={id} className="chip hit" onClick={() => start(id, chart)}>
          <small>{reading.kicker}</small><span>{reading.label}</span>
        </button>;
      })}</div>
    </section>)}
  </div>;
};

const HoverChip: React.FC = () => {
  const hover = C.hover;
  if (!hover) return null;
  return <div style={{ position: "absolute", left: Math.min(hover.x + 18, W - 440), top: Math.min(hover.y + 18, H - 100), padding: "10px 16px", borderRadius: 12, background: "rgba(6,9,24,0.88)", border: "1px solid rgba(144,133,233,0.65)", fontFamily: mono.fontFamily, fontSize: PORTRAIT ? 20 : 16, letterSpacing: 1.5, color: INK, maxWidth: 430, pointerEvents: "none" }}>
    {hover.label}<div style={{ color: SECONDARY, fontSize: PORTRAIT ? 16 : 13, marginTop: 4 }}>{hover.sub}</div>
  </div>;
};

export const UI: React.FC<{ stageRef: React.RefObject<HTMLDivElement | null>; scale: number; chart: FilmChartPayload }> = ({ stageRef, scale, chart }) => {
  const [creditsOpen, setCreditsOpen] = useState(false);
  useTick();
  useStageInput(stageRef, chart);
  useEffect(() => {
    window.AstaraFilmChannel?.postMessage(JSON.stringify({
      type: "narration.prepare",
      locale: chart.locale,
      ...narrationConfigForChart(chart),
    }));
  }, [chart]);
  useEffect(() => {
    let active = true;
    setFilmActive(true);
    bump();
    const setActive = (next: boolean) => {
      if (next === active) return;
      active = next;
      setFilmActive(next);
      bump();
    };
    window.astaraFilmSetActive = setActive;
    return () => { setFilmActive(false); delete window.astaraFilmSetActive; };
  }, []);
  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if (C.exporting) {
        const cancelButton = (event.target as HTMLElement).closest(".film-export-status button");
        if (!cancelButton) event.preventDefault();
        return;
      }
      if ((event.target as HTMLElement).tagName === "INPUT") return;
      if (creditsOpen && event.key !== "Escape") return;
      if (event.key === "Escape") {
        if (creditsOpen) setCreditsOpen(false);
        else if (C.drawer) { C.drawer = false; bump(); }
        else if (C.mode === "read") backToSky();
      } else if (event.key === "ArrowRight") goNext(chart);
      else if (event.key === "ArrowLeft") goPrev(chart);
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [chart, creditsOpen]);
  useEffect(() => {
    const stage = stageRef.current;
    if (!stage) return;
    const previousTouchAction = stage.style.touchAction;
    if (creditsOpen) stage.style.touchAction = "pan-y";
    return () => { stage.style.touchAction = previousTouchAction; };
  }, [creditsOpen, stageRef]);

  const reading = C.readingId ? readingForChart(chart, C.readingId) : null;
  const opening = C.sceneBeat === "opening";
  const closing = C.sceneBeat === "closing";
  const closingCardVisible = closing && !C.playing && C.closingFinished;
  const closingHold = closing && !C.closingFinished;
  const paused = C.playbackPaused || !C.appActive;
  return <div className={`layer${PORTRAIT ? " portrait" : ""}${paused ? " film-paused" : ""}`} style={{ width: W, height: H, transform: `scale(${scale})` }}>
    <div className="film-controls" inert={C.exporting}>
      {!opening && <div style={{ position: "absolute", inset: 0, background: `radial-gradient(ellipse at ${PORTRAIT ? "50% 30%" : "40% 55%"}, rgba(30,52,110,0.28), rgba(2,3,10,0.52) 72%)`, pointerEvents: "none" }} />}
      <CinematicOverlay reading={reading} chart={chart} />
      {opening && <FilmOpeningOverlay chart={chart} elapsed={C.sceneT} />}
      {opening && C.playbackPaused && C.appActive && <OpeningResumeControl chart={chart} />}
      {!opening && !closing && <>
        <Header chart={chart} onOpenCredits={() => setCreditsOpen(true)} />
        <BodyLabels chart={chart} />
        {C.mode === "read" && reading ? <ReadingPanel key={reading.id} reading={reading} chart={chart} /> : <ExplorePanel chart={chart} />}
        {C.hover && !C.drawer && <HoverChip />}
        {C.drawer && <Drawer chart={chart} />}
      </>}
      {creditsOpen && <PlanetCredits onClose={() => setCreditsOpen(false)} />}
      {closingHold && <ClosingControls chart={chart} />}
      {closingCardVisible && <FilmClosingCard chart={chart} />}
      {import.meta.env.DEV && new URLSearchParams(location.search).has("debug") && <div style={{ position: "absolute", left: 12, bottom: 12, color: "#7f7", fontFamily: mono.fontFamily }}>{C.fps.toFixed(0)} fps · {C.mode}</div>}
    </div>
    <ExportStatus />
  </div>;
};
