import { createContext, useContext, useEffect, useMemo, useRef, useState, type ReactNode } from "react";
import { Streamdown } from "streamdown";
import { filmOverviewReadings } from "./film-manifest";
import { supportedFilmLocale, filmLabels } from "./film-locales";
import "streamdown/styles.css";
import type { FilmChartPayload } from "./chart";
import { CinematicOverlay } from "./CinematicOverlay";
import { FilmOpeningOverlay } from "./FilmOpening";
import { groupsForChart, readingForChart, readingsForChart, type FilmReading } from "./content";
import { audio } from "./audio";
import { backToSky, cycleReadingRate, goNext, goPrev, isOverviewPlaying, narrationConfigForChart, orbit, replayReading, selectTarget, start, startAutoplay, takeManualCameraControl, togglePlayback } from "./engine";
import { PORTRAIT, H, W } from "./layout";
import { applyCam, hitTargetAt, toScreen } from "./project";
import { bodyPos } from "../../src/lib/astro";
import { C, bump, useTick, type Hover } from "./store";
import { normal, serif } from "../../src/lib/fonts";
import { PlanetCredits } from "./PlanetCredits";
import { sky, skyChart, toggleSky, type SkyNames } from "./film-sky";
import { skyLabels } from "./sky-locales";
import { SkyTimelinePanel } from "./SkyTimelinePanel";

declare global {
  interface Window {
    astaraFilmSetActive?: (active: boolean) => void;
    AstaraFilmChannel?: { postMessage: (message: string) => void };
  }
}

const INK = "#f0efec";
const SECONDARY = "#c3c2c9";
const GUTTER = PORTRAIT ? 58 : 72;

type MarkdownNode = { type: string; value?: string; tagName?: string; properties?: Record<string, unknown>; children?: MarkdownNode[] };
type PhraseRange = { start: number; end: number; wordStart: number; wordEnd: number };

const BLOCK_TAGS = new Set(["blockquote", "h1", "h2", "h3", "h4", "h5", "h6", "li", "p", "pre", "td", "th"]);
const FilmHighlightContext = createContext(-1);
const spokenWordsIn = (text: string, locale: string) =>
  Array.from(new Intl.Segmenter(locale, { granularity: "word" }).segment(text)).filter(({ isWordLike }) => isWordLike).length;

const readingPlainText = (markdown: string) => markdown
  .replace(/```[\s\S]*?```/g, " ")
  .replace(/!\[([^\]]*)\]\([^)]+\)/g, "$1")
  .replace(/\[([^\]]+)\]\([^)]+\)/g, "$1")
  .replace(/(^|\s)[#>*_~`]+/g, "$1 ")
  .replace(/[*_~`]+/g, "")
  .replace(/(^|\n)\s*(?:[-+*]|\d+[.)])\s+/g, "$1")
  .replace(/\s+/g, " ")
  .trim();

const markdownPhraseHighlight = (locale = "en") => (root: MarkdownNode) => {
  const offsets = new WeakMap<MarkdownNode, number>();
  let plainText = "";
  const separateBlock = () => {
    if (plainText.length > 0 && !/\n\s*\n$/.test(plainText)) plainText += "\n\n";
  };
  const collectText = (node: MarkdownNode, inCodeBlock = false) => {
    if (inCodeBlock || (node.type === "element" && node.tagName === "pre")) return;
    if (node.type === "text" && typeof node.value === "string") {
      offsets.set(node, plainText.length);
      plainText += node.value;
      return;
    }
    const block = node.type === "element" && BLOCK_TAGS.has(node.tagName ?? "");
    if (block) separateBlock();
    for (const child of node.children ?? []) collectText(child);
    if (block) separateBlock();
  };
  collectText(root);

  const ranges: PhraseRange[] = [];
  let textOffset = 0;
  let wordOffset = 0;
  for (const paragraph of plainText.split(/(\n[ \t]*\n+)/g)) {
    if (/^\n/.test(paragraph) || !paragraph.trim()) {
      textOffset += paragraph.length;
      continue;
    }
    for (const { segment: phrase, index } of new Intl.Segmenter(locale, { granularity: "sentence" }).segment(paragraph)) {
      const words = spokenWordsIn(phrase, locale);
      if (words > 0) {
        const start = textOffset + index;
        ranges.push({ start, end: start + phrase.length, wordStart: wordOffset, wordEnd: wordOffset + words });
        wordOffset += words;
      }
    }
    textOffset += paragraph.length;
  }

  const wrapTextNode = (node: MarkdownNode): MarkdownNode[] => {
    if (node.type !== "text" || typeof node.value !== "string") return [node];
    const offset = offsets.get(node);
    if (offset === undefined) return [node];
    const value = node.value;
    const pieces: MarkdownNode[] = [];
    let cursor = 0;
    for (const range of ranges) {
      const start = Math.max(offset, range.start);
      const end = Math.min(offset + value.length, range.end);
      if (start >= end) continue;
      const localStart = start - offset;
      const localEnd = end - offset;
      if (localStart > cursor) pieces.push({ type: "text", value: value.slice(cursor, localStart) });
      pieces.push({
        type: "element",
        tagName: "film-phrase",
        properties: { "data-start": range.wordStart, "data-end": range.wordEnd },
        children: [{ type: "text", value: value.slice(localStart, localEnd) }],
      });
      cursor = localEnd;
    }
    if (cursor < value.length) pieces.push({ type: "text", value: value.slice(cursor) });
    return pieces.length ? pieces : [node];
  };
  const transform = (node: MarkdownNode): MarkdownNode[] => {
    if (node.type === "element" && node.tagName === "pre") return [node];
    if (node.type === "text") return wrapTextNode(node);
    if (node.children) node.children = node.children.flatMap(transform);
    return [node];
  };
  root.children = (root.children ?? []).flatMap(transform);
};

const FilmPhrase: React.FC<{ children?: ReactNode; "data-start"?: unknown; "data-end"?: unknown; dataStart?: unknown; dataEnd?: unknown }> = (props) => {
  const spokenWords = useContext(FilmHighlightContext);
  const start = Number(props["data-start"] ?? props.dataStart ?? 0);
  const end = Number(props["data-end"] ?? props.dataEnd ?? start);
  const state = spokenWords < 0 ? "upcoming" : spokenWords >= end ? "read" : spokenWords >= start ? "current" : "upcoming";
  return <span className={`film-caption-phrase film-caption-phrase-${state}`}>{props.children}</span>;
};

const PHRASE_COMPONENTS = {
  "film-phrase": FilmPhrase,
  strong: ({ children }: { children?: ReactNode }) => <strong>{children}</strong>,
  em: ({ children }: { children?: ReactNode }) => <em>{children}</em>,
};
const PHRASE_TAGS = { "film-phrase": ["data-start", "data-end"] };
const AnimatedCopy: React.FC<{ readingId: string; text: string; autoplay: boolean; elapsed: number; locale: string }> = ({ readingId, text, autoplay, elapsed, locale }) => {
  const totalWords = useMemo(() => spokenWordsIn(readingPlainText(text), locale), [text, locale]);
  const phrasePlugins = useMemo(() => [() => markdownPhraseHighlight(locale)], [locale]);
  const narrating = autoplay && C.narrationMode && C.speechDuration > 0 && totalWords > 0;
  const spokenWords = narrating
    ? Math.min(totalWords, Math.max(0, elapsed / C.speechDuration) * totalWords)
    : -1;
  return <FilmHighlightContext.Provider value={spokenWords}>
    <div className="film-caption-copy" lang={locale} aria-label={text}>
      <Streamdown
        key={readingId}
        className="film-caption-markdown"
        mode="streaming"
        rehypePlugins={phrasePlugins}
        allowedTags={PHRASE_TAGS}
        components={PHRASE_COMPONENTS}
        animated={false}
        isAnimating={false}
      >
        {text}
      </Streamdown>
    </div>
  </FilmHighlightContext.Provider>;
};

const hoverFor = (chart: FilmChartPayload, hit: { kind: "ascendant" | "body" | "house" | "aspect"; id: string }, x: number, y: number): Hover => {
  if (hit.kind === "ascendant") {
    const ascendant = chart.ascendant;
    const reading = readingForChart(chart, "ascendant");
    return { kind: hit.kind, id: hit.id, label: "ASC", sub: [ascendant?.sign, ascendant?.degree, reading?.label.replace("ASC in ", "")].filter(Boolean).join(" · "), x, y };
  }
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
    const display = sky.active ? skyChart(chart) : chart;
    const target = hitTargetAt(x, y, display, C.cam, sky.active);
    return target ? hoverFor(display, target, x, y) : null;
  };

  useEffect(() => {
    const element = stageRef.current;
    if (!element) return;
    const points = new Map<number, { x: number; y: number }>();
    let down: { x: number; y: number; moved: boolean } | null = null;
    let pinchDistance = 0;
    let cameraControlTaken = false;
    const local = (event: PointerEvent | WheelEvent) => {
      const rect = element.getBoundingClientRect();
      return { x: ((event.clientX - rect.left) / rect.width) * W, y: ((event.clientY - rect.top) / rect.height) * H };
    };
    const spread = () => { const [a, b] = [...points.values()]; return Math.hypot(a.x - b.x, a.y - b.y); };
    const onDown = (event: PointerEvent) => {
      if (isOverviewPlaying() || (event.target as HTMLElement).closest(".hit")) return;
      points.set(event.pointerId, { x: event.clientX, y: event.clientY });
      element.setPointerCapture(event.pointerId);
      if (points.size === 1) { down = { x: event.clientX, y: event.clientY, moved: false }; cameraControlTaken = false; }
      if (points.size === 2) { pinchDistance = spread(); if (down) down.moved = true; }
    };
    const onMove = (event: PointerEvent) => {
      if (isOverviewPlaying()) return;
      const previous = points.get(event.pointerId);
      if (previous) {
        const dx = event.clientX - previous.x, dy = event.clientY - previous.y;
        points.set(event.pointerId, { x: event.clientX, y: event.clientY });
        if (points.size === 2) {
          if (!cameraControlTaken) { takeManualCameraControl(); cameraControlTaken = true; }
          const distance = spread();
          orbit.zoom((pinchDistance - distance) * 5);
          pinchDistance = distance;
          return;
        }
        if (down && !down.moved && Math.hypot(event.clientX - down.x, event.clientY - down.y) > 6) down.moved = true;
        if (down?.moved) {
          if (!cameraControlTaken) { takeManualCameraControl(); cameraControlTaken = true; }
          orbit.drag(dx, dy);
          C.hover = null;
          bump();
          element.style.cursor = "grabbing";
        }
        return;
      }
      if (event.pointerType !== "mouse") return;
      if ((event.target as HTMLElement).closest(".hit")) { if (C.hover) { C.hover = null; bump(); } return; }
      const point = local(event), hover = pickRef.current(point.x, point.y);
      const changed = hover?.id !== C.hover?.id || hover?.kind !== C.hover?.kind;
      C.hover = hover;
      element.style.cursor = hover ? "pointer" : "grab";
      if (changed) { if (hover) audio.blip("sfx/tick.mp3", 0.06, 1.2); bump(); }
    };
    const onUp = (event: PointerEvent) => {
      if (!points.has(event.pointerId)) return;
      points.delete(event.pointerId);
      if (points.size || !down) return;
      const clicked = !down.moved;
      down = null;
      element.style.cursor = "grab";
      cameraControlTaken = false;
      if (!clicked || isOverviewPlaying()) return;
      const point = local(event), hover = pickRef.current(point.x, point.y);
      if (sky.active) sky.select(hover?.kind === "body" ? hover.id : null);
      else if (hover) selectTarget(hover.kind, hover.id, chart);
    };
    const onCancel = (event: PointerEvent) => { points.delete(event.pointerId); if (!points.size) { down = null; cameraControlTaken = false; } };
    const onWheel = (event: WheelEvent) => {
      if (C.drawer || isOverviewPlaying()) return;
      event.preventDefault();
      takeManualCameraControl();
      orbit.zoom(event.deltaY);
    };
    const onLeave = () => { C.hover = null; bump(); };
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

const Header: React.FC<{ chart: FilmChartPayload; skyNames: SkyNames | null; onOpenCredits: () => void }> = ({ chart, skyNames, onOpenCredits }) => <div className="hit film-header" style={{ position: "absolute", left: GUTTER, right: GUTTER, top: PORTRAIT ? 58 : 54, pointerEvents: "auto", fontFamily: normal.fontFamily, letterSpacing: 3 }}>
  <div>
    <div style={{ color: INK, fontSize: PORTRAIT ? 23 : 19 }}>ASTARA FILM</div>
    <div style={{ color: SECONDARY, fontSize: PORTRAIT ? 18 : 14, marginTop: 12 }}>{sky.active ? "SIDEREAL LAHIRI" : `${chart.mode.toUpperCase()} CHART · ${chart.referenceDate}`}</div>
  </div>
  <div className="film-header-actions">
    {supportedFilmLocale(chart.locale) && !!window.AstaraFilmChannel && !C.playing && !C.playbackPaused && C.mode === "explore" && (
      <button className="btn hit film-voice-toggle" onClick={() => { sky.pause(false); window.AstaraFilmChannel?.postMessage("voiceSettings"); }} aria-label={filmLabels(chart.locale).voice}>{filmLabels(chart.locale).voice}</button>
    )}
    {skyNames && !C.playing && !C.playbackPaused && C.mode === "explore" && (
      <button className="btn hit film-sky-toggle" lang={chart.locale} aria-pressed={sky.active} disabled={!C.appActive} onClick={toggleSky}>
        {sky.active ? skyLabels(chart.locale).chart : skyLabels(chart.locale).sky}
      </button>
    )}
    <button className="btn hit film-credit-toggle" onClick={onOpenCredits} aria-label="Model credits" title="Model credits">
      <svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">
        <circle cx="12" cy="12" r="9.25" fill="none" stroke="currentColor" strokeWidth="1.4" />
        <path d="M12 10.7v5.7" fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" />
        <circle cx="12" cy="7.2" r="0.85" fill="currentColor" />
      </svg>
    </button>
  </div>
</div>;

const BodyLabels: React.FC<{ chart: FilmChartPayload; skyNames?: SkyNames | null }> = ({ chart, skyNames }) => {
  if (!C.cam || C.mode !== "explore") return null;
  applyCam(C.cam);
  return <>{chart.bodies.map((body) => {
    const pos = bodyPos(body, chart);
    if (!pos) return null;
    const point = toScreen(pos);
    const below = PORTRAIT ? point.y > 1120 : false;
    if (!point.ok || point.x < 0 || point.x > W || point.y < 0 || point.y > H || below) return null;
    const active = C.hover?.id === body.id || (sky.active && sky.selectedPlanet === body.id);
    return <div key={body.id} className="plabel" lang={skyNames ? chart.locale : undefined} data-sky-body={skyNames ? body.id : undefined} style={{ transform: `translate(${point.x + 16}px, ${point.y - 26}px)`, fontSize: PORTRAIT ? 20 : 14, color: active ? INK : undefined }}>{skyNames?.planets[body.planet] ?? body.planet}</div>;
  })}</>;
};

const narrationPreparing = (chart: FilmChartPayload) => Boolean(
  window.AstaraFilmChannel && chart.film
  && !C.narrationReady && !C.narrationError,
);

const playbackLabel = (locale: string, preparing: boolean) => {
  const labels = filmLabels(locale);
  if (preparing) return labels.preparing;
  if (C.playing) return labels.pause;
  if (C.narrationError) return labels.withoutVoice;
  return labels.play;
};

const ReadingPanel: React.FC<{ reading: FilmReading; chart: FilmChartPayload }> = ({ reading, chart }) => {
  const titleSize = PORTRAIT ? 48 : 38;
  const vi = reading.locale === "vi";
  const locale = reading.locale ?? "en";
  const preparing = narrationPreparing(chart);
  const sceneControlsDisabled = isOverviewPlaying();
  const playLabel = playbackLabel(locale, preparing);
  const playText = preparing || C.narrationError ? playLabel
    : C.playing ? (vi ? "Ⅱ TẠM DỪNG" : "Ⅱ PAUSE") : (vi ? "▶ PHÁT" : "▶ PLAY");
  const position: React.CSSProperties = PORTRAIT
    ? { position: "absolute", left: GUTTER, right: GUTTER, bottom: 218 }
    : { position: "absolute", left: 1060, right: 96, top: 190 };
  return <section className={`hit film-reading${reading.ruleScene ? " film-editorial-reading" : ""}`} style={{ ...position, pointerEvents: "auto" }} aria-label={vi ? "Lời luận giải" : "Chart reading"}>
    {reading.kicker && <div className="film-caption-kicker" style={{ color: SECONDARY, fontFamily: normal.fontFamily, fontSize: PORTRAIT ? 20 : 17, letterSpacing: 3 }}>{reading.kicker}</div>}
    <h1 className="film-caption-title" style={{ color: INK, fontFamily: serif.fontFamily, fontWeight: 700, fontSize: titleSize, lineHeight: 1.22, margin: "14px 0 0", textShadow: "0 2px 25px #02030a" }}>{reading.label}</h1>
    {reading.data && <div className="film-caption-data" style={{ marginTop: 16, color: "#e1d7c6", fontFamily: normal.fontFamily, fontSize: PORTRAIT ? 22 : 18, letterSpacing: 1.5 }}>{reading.data}</div>}
    <div style={{ margin: "22px 0 0", color: SECONDARY, fontFamily: serif.fontFamily, fontSize: PORTRAIT ? 29 : 23, lineHeight: 1.55, textShadow: "0 1px 12px #02030a" }}>
      <AnimatedCopy readingId={reading.id} text={reading.text} autoplay={C.playing || C.playbackPaused} elapsed={C.readingElapsed} locale={locale} />
    </div>
    <div style={{ display: "flex", gap: 12, flexWrap: "wrap", marginTop: 24 }}>
      <button className="btn hit" disabled={sceneControlsDisabled} onClick={backToSky}>{vi ? "✕ BẦU TRỜI" : "✕ SKY"}</button>
      <button className="btn hit" disabled={sceneControlsDisabled} onClick={() => replayReading(reading, chart)}>{vi ? "↺ ĐỌC LẠI" : "↺ REPLAY"}</button>
      {chart.film && <button className={`btn hit ${C.playing ? "on" : ""}`} disabled={preparing} onClick={() => togglePlayback(chart)} aria-label={playLabel}>{playText}</button>}
      <button className="btn hit" disabled={sceneControlsDisabled} onClick={() => goPrev(chart)} aria-label={vi ? "Đoạn trước" : "Previous reading"}>◀</button>
      <button className={`btn hit${sceneControlsDisabled ? "" : " on"}`} disabled={sceneControlsDisabled} onClick={() => goNext(chart)} aria-label={vi ? "Đoạn tiếp theo" : "Next reading"}>{vi ? "TIẾP →" : "NEXT →"}</button>
      {reading.ruleScene && <button className="btn hit" onClick={() => cycleReadingRate(chart)} aria-label={vi ? "Đổi tốc độ đọc" : "Change reading speed"}>{C.readingRate}×</button>}
    </div>
  </section>;
};

const FilmClosingCard: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => {
  const vi = chart.film?.locale === "vi";
  const sun = chart.bodies.find((body) => body.planet.toLowerCase() === "sun");
  const aspectCount = chart.aspects?.length ?? 0;
  const summary = [
    vi ? `${chart.bodies.length} vị trí hành tinh` : `${chart.bodies.length} planetary placements`,
    aspectCount ? (vi ? `${aspectCount} góc chiếu` : `${aspectCount} recorded aspects`) : undefined,
    chart.ascendant ? (vi ? `Cung Mọc ${chart.ascendant.sign}` : `Ascendant in ${chart.ascendant.sign}`) : undefined,
  ].filter(Boolean).join(" · ");
  return <section className="film-closing-card" aria-label={vi ? "Kết phim" : "Film closing"}>
    <div className="film-caption-kicker">{vi ? "BẦU TRỜI CỦA RIÊNG BẠN" : "A SKY MADE PERSONAL"}</div>
    <h1>{vi ? (sun ? `Mặt Trời ở ${sun.sign}` : "Lá số Vệ Đà") : (sun ? `Sun in ${sun.sign}` : `${chart.mode} chart`)}</h1>
    <div className="film-closing-date">{chart.referenceDate}</div>
    <p>{summary}</p>
    <div className="film-closing-actions">
      <button className="btn hit" onClick={() => startAutoplay(chart)}>{vi ? "↺ PHÁT LẠI PHIM" : "↺ REPLAY FILM"}</button>
      <button className="btn hit on" onClick={backToSky}>{vi ? "✦ KHÁM PHÁ BẦU TRỜI" : "✦ EXPLORE SKY"}</button>
    </div>
  </section>;
};

const ClosingControls: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => {
  const vi = chart.film?.locale === "vi";
  const label = C.playing ? (vi ? "Dừng cảnh kết" : "Pause closing shot") : (vi ? "Tiếp tục cảnh kết" : "Resume closing shot");
  return <div className="film-closing-controls hit" aria-label={vi ? "Điều khiển cảnh kết" : "Closing shot controls"}>
    <button className="btn hit" onClick={() => togglePlayback(chart)} aria-label={label}>{C.playing ? (vi ? "Ⅱ TẠM DỪNG" : "Ⅱ PAUSE") : (vi ? "▶ TIẾP TỤC" : "▶ RESUME")}</button>
    <button className="btn hit" onClick={backToSky}>{vi ? "VỀ BẦU TRỜI →" : "SKIP TO SKY →"}</button>
  </div>;
};

const FilmPlayButton: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => {
  const labels = filmLabels(chart.locale);
  if (!chart.film) {
    if (!chart.birthTimeVerified || C.filmRequest === "unavailable")
      return <span role="status">{labels.unavailable}</span>;
    const failed = C.filmRequest === "failed";
    return <button className="btn hit" disabled={!failed} onClick={() => window.AstaraFilmChannel?.postMessage("retryManifest")}>{failed ? labels.retry : labels.pending}</button>;
  }
  const preparing = narrationPreparing(chart);
  const label = playbackLabel(chart.locale, preparing);
  return <button className={`btn hit ${C.playing ? "on" : ""}`} disabled={preparing} onClick={() => togglePlayback(chart)} aria-label={label}>{label}</button>;
};

const ExplorePanel: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => <div className="hit" style={PORTRAIT
  ? { position: "absolute", left: GUTTER, right: GUTTER, bottom: 240, pointerEvents: "auto" }
  : { position: "absolute", left: 1120, right: 96, top: 210, pointerEvents: "auto" }}>
  <div style={{ color: "rgba(255,226,190,0.9)", fontFamily: normal.fontFamily, fontSize: PORTRAIT ? 24 : 20, letterSpacing: 6 }}>YOUR SKY</div>
  <h1 style={{ fontFamily: serif.fontFamily, fontWeight: 700, fontSize: PORTRAIT ? 49 : 40, lineHeight: 1.2, margin: "16px 0", textShadow: "0 2px 25px #02030a" }}>A chart built from your details.</h1>
  <p style={{ color: SECONDARY, fontFamily: serif.fontFamily, fontSize: PORTRAIT ? 29 : 23, lineHeight: 1.55, margin: 0 }}>Tap ASC or a planet to explore its placement. Tap a gold-white zodiac glyph or Roman house number to open that house reading, or browse every detail in All Readings.</p>
  <div style={{ color: "#8d8d99", fontFamily: normal.fontFamily, fontSize: PORTRAIT ? 18 : 15, letterSpacing: 2, marginTop: 18 }}>{PORTRAIT ? "SWIPE TO ROTATE · PINCH TO ZOOM" : "DRAG TO ROTATE · SCROLL TO ZOOM"}</div>
  <div style={{ display: "flex", gap: 12, flexWrap: "wrap", marginTop: 30 }}>
    <FilmPlayButton chart={chart} />
    <button className="btn hit" onClick={() => { C.drawer = true; bump(); }}>☰ ALL READINGS</button>
    <button className={`btn hit ${C.showAspects ? "on" : ""}`} onClick={() => { C.showAspects = !C.showAspects; bump(); }}>✦ ASPECTS</button>
    <button className="btn hit" onClick={() => { C.muted = !C.muted; audio.setMuted(C.muted); bump(); }} aria-label={C.muted ? "Unmute" : "Mute"}>{C.muted ? "🔇" : "🔊"}</button>
  </div>
</div>;

const Drawer: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => {
  const groups = groupsForChart(chart);
  const overviewLabel = filmLabels(chart.locale).overviewFilm;
  return <div className="drawer hit">
    <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
      <div style={{ fontFamily: normal.fontFamily, fontSize: PORTRAIT ? 24 : 20, letterSpacing: 4, color: SECONDARY }}>ALL READINGS · {readingsForChart(chart).length}</div>
      <button className="btn hit" onClick={() => { C.drawer = false; bump(); }}>✕ CLOSE</button>
    </div>
    {filmOverviewReadings(chart.film).length > 0 && <section>
      <div className="grid">
        <button className="chip hit" disabled={narrationPreparing(chart)} onClick={() => startAutoplay(chart, 0, true)}>
          <span>{overviewLabel}</span>
        </button>
      </div>
    </section>}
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
  return <div style={{ position: "absolute", left: Math.min(hover.x + 18, W - 440), top: Math.min(hover.y + 18, H - 100), padding: "10px 16px", borderRadius: 12, background: "rgba(6,9,24,0.88)", border: "1px solid rgba(144,133,233,0.65)", fontFamily: normal.fontFamily, fontSize: PORTRAIT ? 20 : 16, letterSpacing: 1.5, color: INK, maxWidth: 430, pointerEvents: "none" }}>
    {hover.label}<div style={{ color: SECONDARY, fontSize: PORTRAIT ? 16 : 13, marginTop: 4 }}>{hover.sub}</div>
  </div>;
};

export const UI: React.FC<{ stageRef: React.RefObject<HTMLDivElement | null>; scale: number; chart: FilmChartPayload; skyNames: SkyNames | null }> = ({ stageRef, scale, chart, skyNames }) => {
  const [creditsOpen, setCreditsOpen] = useState(false);
  useTick();
  useStageInput(stageRef, chart);
  useEffect(() => {
    if (!chart.film) return;
    window.AstaraFilmChannel?.postMessage(JSON.stringify({
      type: "narration.prepare",
      locale: chart.film.locale,
      ...narrationConfigForChart(chart),
    }));
  }, [chart]);
  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if ((event.target as HTMLElement).tagName === "INPUT") return;
      if (creditsOpen && event.key !== "Escape") return;
      if (event.key === "Escape") {
        if (creditsOpen) setCreditsOpen(false);
        else if (sky.active) toggleSky();
        else if (C.drawer) { C.drawer = false; bump(); }
        else if (C.mode === "read") backToSky();
      } else if (sky.active) return;
      else if (event.key === "ArrowRight") goNext(chart);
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
  const opening = Boolean(!sky.active && chart.film && C.sceneBeat === "opening");
  const closing = Boolean(!sky.active && chart.film && C.sceneBeat === "closing");
  const closingCardVisible = closing && !C.playing && C.closingFinished;
  const closingHold = closing && !C.closingFinished;
  const paused = C.playbackPaused || !C.appActive;
  return <div className={`layer${PORTRAIT ? " portrait" : ""}${paused ? " film-paused" : ""}`} style={{ width: W, height: H, transform: `scale(${scale})` }}>
    <div className="film-controls">
      {!opening && <div style={{ position: "absolute", inset: 0, background: `radial-gradient(ellipse at ${PORTRAIT ? "50% 30%" : "40% 55%"}, rgba(30,52,110,0.28), rgba(2,3,10,0.52) 72%)`, pointerEvents: "none" }} />}
      {!sky.active && <CinematicOverlay reading={reading} chart={chart} />}
      {opening && <FilmOpeningOverlay chart={chart} elapsed={C.sceneT} />}
      {!opening && !closing && <>
        <Header chart={chart} skyNames={skyNames} onOpenCredits={() => { sky.pause(false); setCreditsOpen(true); }} />
        <BodyLabels chart={sky.active ? skyChart(chart) : chart} skyNames={sky.active ? skyNames : null} />
        {sky.active && skyNames
          ? <SkyTimelinePanel locale={chart.locale} names={skyNames} />
          : <>
            {C.mode === "read" && reading ? <ReadingPanel key={reading.id} reading={reading} chart={chart} /> : <ExplorePanel chart={chart} />}
            {C.hover && !C.drawer && <HoverChip />}
            {C.drawer && <Drawer chart={chart} />}
          </>}
      </>}
      {creditsOpen && <PlanetCredits onClose={() => setCreditsOpen(false)} />}
      {closingHold && <ClosingControls chart={chart} />}
      {closingCardVisible && <FilmClosingCard chart={chart} />}
      {import.meta.env.DEV && new URLSearchParams(location.search).has("debug") && <div style={{ position: "absolute", left: 12, bottom: 12, color: "#7f7", fontFamily: normal.fontFamily }}>{C.fps.toFixed(0)} fps · {C.mode}</div>}
    </div>
  </div>;
};
