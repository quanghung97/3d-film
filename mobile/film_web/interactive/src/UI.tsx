import { useEffect, useLayoutEffect, useRef, useState } from "react";
import { filmOverviewReadings, filmReadingSeconds, spokenFilmText } from "./film-manifest";
import { filmLabels, filmLocale } from "./film-locales";
import type { FilmChartPayload } from "./chart";
import { CinematicOverlay } from "./CinematicOverlay";
import { FilmOpeningOverlay } from "./FilmOpening";
import { groupsForChart, readingForChart, readingsForChart } from "./content";
import { audio } from "./audio";
import { backToSky, cycleReadingRate, goNext, goPrev, holdChartReading, isFilmPlaying, leaveFilmPlayback, narrationConfigForChart, orbit, replayReading, selectTarget, skipClosing, start, startAutoplay, takeManualCameraControl, togglePlayback } from "./engine";
import { fitFilmCameraFrame, PORTRAIT, type FilmCameraFrame, type FilmViewport } from "./layout";
import { applyCam, hitTargetAt, skyBodyLayout, skyLabelLayout, toScreen, type ChartHit } from "./project";
import { bodyPos } from "../../src/lib/astro";
import { C, bump, useTick, type Hover } from "./store";
import { normal, serif } from "../../src/lib/fonts";
import { CREDITS, PlanetCredits } from "./PlanetCredits";
import { sky, skyChart, toggleSky, transitView, type SkyNames } from "./film-sky";
import { SkyTimelinePanel } from "./SkyTimelinePanel";
import { FilmIcon, FilmPlayButton, narrationPreparing } from "./FilmControls";
import { FilmHeader } from "./FilmHeader";
import { nativeFilmState } from "./native-film";
import { filmReadingQuestion } from "./film-questions";
import { sceneMilestones } from "./upcoming-events";
import { ReadingPanel } from "./ReadingPanel";
import { UpcomingEventsPanel } from "./UpcomingEventsPanel";
import { upcomingLabels } from "./upcoming-locales";
import { upcoming } from "./film-upcoming";

declare global {
  interface Window {
    astaraFilmSetActive?: (active: boolean) => void;
    astaraFilmBack?: () => void;
    AstaraFilmChannel?: { postMessage: (message: string) => void };
  }
}

const INK = "#f0efec";
const SECONDARY = "#c3c2c9";

const hoverFor = (chart: FilmChartPayload, hit: ChartHit, x: number, y: number): Hover => {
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
  if (hit.kind === "nakshatra") {
    const reading = readingForChart(chart, `nakshatra-${hit.id}`);
    return reading ? { ...hit, label: reading.label, sub: filmLabels(chart.locale).mansions[chart.mode], x, y } : null;
  }
  const aspect = chart.aspects?.find((candidate) => candidate.id === hit.id);
  return { kind: hit.kind, id: hit.id, label: aspect ? `${aspect.sourcePlanet} → House ${aspect.targetHouseNumber}` : "Chart aspect", sub: aspect?.strength ? `Strength ${aspect.strength}` : "Tap to read", x, y };
};

const useStageInput = (stageRef: React.RefObject<HTMLDivElement | null>, chart: FilmChartPayload, viewport: FilmViewport) => {
  const { width, height } = viewport;
  const pickRef = useRef<(x: number, y: number) => Hover>(() => null);
  pickRef.current = (x, y) => {
    if (!C.cam || C.drawer || upcoming.active) return null;
    const display = sky.active ? skyChart(chart) : chart;
    const target = hitTargetAt(x, y, display, C.cam, viewport, sky.active, C.showAspects || C.sceneAspectId !== null);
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
      return { x: ((event.clientX - rect.left) / rect.width) * width, y: ((event.clientY - rect.top) / rect.height) * height };
    };
    const spread = () => { const [a, b] = [...points.values()]; return Math.hypot(a.x - b.x, a.y - b.y); };
    const onDown = (event: PointerEvent) => {
      if (upcoming.active || isFilmPlaying() || (event.target as HTMLElement).closest(".hit, button")) return;
      points.set(event.pointerId, { x: event.clientX, y: event.clientY });
      element.setPointerCapture(event.pointerId);
      if (points.size === 1) { down = { x: event.clientX, y: event.clientY, moved: false }; cameraControlTaken = false; }
      if (points.size === 2) { pinchDistance = spread(); if (down) down.moved = true; }
    };
    const onMove = (event: PointerEvent) => {
      if (upcoming.active || isFilmPlaying()) return;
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
      if ((event.target as HTMLElement).closest(".hit, button")) { if (C.hover) { C.hover = null; bump(); } return; }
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
      if (!clicked || isFilmPlaying()) return;
      const point = local(event), hover = pickRef.current(point.x, point.y);
      if (sky.active && !upcoming.active) sky.select(hover?.kind === "body" ? hover.id : null);
      else if (!upcoming.active && hover) selectTarget(hover.kind, hover.id, chart);
    };
    const onCancel = (event: PointerEvent) => { points.delete(event.pointerId); if (!points.size) { down = null; cameraControlTaken = false; } };
    const onWheel = (event: WheelEvent) => {
      if (upcoming.active || C.drawer || isFilmPlaying() || (event.target as HTMLElement).closest(".hit, button")) return;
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
  }, [stageRef, chart, width, height]);
};

const SKY_LABEL_SIZE = PORTRAIT ? 25 : 19;

const SkyBodyLabels: React.FC<{ chart: FilmChartPayload; names: SkyNames; viewport: FilmViewport }> = ({ chart, names, viewport }) => {
  const measure = useRef<CanvasRenderingContext2D | null>(null);
  const widths = useRef(new Map<string, number>());
  if (!C.cam || C.mode !== "explore") return null;
  const positions = skyBodyLayout(chart, C.cam, viewport);
  if (!measure.current) {
    measure.current = document.createElement("canvas").getContext("2d");
    if (measure.current) measure.current.font = `${SKY_LABEL_SIZE}px ${serif.fontFamily}`;
  }
  const context = measure.current;
  if (!context) return null;
  const currentWidths = new Map(chart.bodies.map(({ id, planet }) => {
    const text = names.planets[planet] ?? planet;
    if (!widths.current.has(text)) widths.current.set(text, Math.ceil(context.measureText(text).width));
    return [id, widths.current.get(text)!];
  }));
  const labels = skyLabelLayout(positions, currentWidths, SKY_LABEL_SIZE, viewport);
  return <>{chart.bodies.map((body) => {
    const label = labels.get(body.id);
    const disc = positions.get(body.id)?.disc;
    if (!label || !disc) return null;
    const active = C.hover?.id === body.id || sky.selectedPlanet === body.id;
    return <div key={body.id} className={`plabel${active ? " film-body-label-active" : ""}`} lang={chart.locale}
      data-sky-body={body.id} data-sky-x={disc.x} data-sky-y={disc.y}
      style={{ fontSize: SKY_LABEL_SIZE, transform: `translate(${label.x}px, ${label.y}px)` }}>
      {names.planets[body.planet] ?? body.planet}
    </div>;
  })}</>;
};

const BodyLabels: React.FC<{ chart: FilmChartPayload; skyNames?: SkyNames | null; viewport: FilmViewport }> = ({ chart, skyNames, viewport }) => {
  if (!C.cam || C.mode !== "explore") return null;
  if (sky.active && !upcoming.active && skyNames) return <SkyBodyLabels chart={chart} names={skyNames} viewport={viewport} />;
  const direction = upcoming.active ? C.upcomingScene?.direction : undefined;
  if (direction?.eclipseMaximum) return null;
  applyCam(C.cam, viewport);
  return <>{chart.bodies.map((body) => {
    if (direction && !direction.focus.includes(body.id)) return null;
    const pos = bodyPos(body, chart);
    if (!pos) return null;
    const point = toScreen(pos, viewport);
    if (!point.ok || point.x < 0 || point.x > viewport.width || point.y < 0 || point.y > viewport.height) return null;
    const active = C.hover?.id === body.id || (upcoming.active && upcoming.card?.scene?.bodyIds.includes(body.id));
    return <div key={body.id} className={`plabel${direction ? " film-upcoming-body-label" : ""}${active ? " film-body-label-active" : ""}`} lang={skyNames ? chart.locale : undefined} data-sky-body={skyNames ? body.id : undefined} style={{ transform: `translate(${point.x + 16}px, ${point.y - 26}px)` }}>{skyNames?.planets[body.planet] ?? body.planet}</div>;
  })}</>;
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
      <button className="btn hit" data-film-focus-control onClick={() => startAutoplay(chart)}>{vi ? "↺ PHÁT LẠI PHIM" : "↺ REPLAY FILM"}</button>
      <button className="btn hit on" onClick={backToSky}>{vi ? "✦ KHÁM PHÁ BẦU TRỜI" : "✦ EXPLORE SKY"}</button>
    </div>
  </section>;
};

const ClosingControls: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => {
  const vi = chart.film?.locale === "vi";
  const label = C.playing ? (vi ? "Dừng cảnh kết" : "Pause closing shot") : (vi ? "Tiếp tục cảnh kết" : "Resume closing shot");
  return <div className="film-closing-controls hit" aria-label={vi ? "Điều khiển cảnh kết" : "Closing shot controls"}>
    <button className="btn hit" data-film-focus-control onClick={() => togglePlayback(chart)} aria-label={label}>{C.playing ? (vi ? "Ⅱ TẠM DỪNG" : "Ⅱ PAUSE") : (vi ? "▶ TIẾP TỤC" : "▶ RESUME")}</button>
    <button className="btn hit" onClick={skipClosing}>{vi ? "VỀ BẦU TRỜI →" : "SKIP TO SKY →"}</button>
  </div>;
};

const ExplorePanel: React.FC<{ chart: FilmChartPayload; onUpcoming?: () => void }> = ({ chart, onUpcoming }) => {
  const labels = filmLabels(chart.locale);
  return <section className="film-dock film-explore-panel" aria-label={labels.controls} lang={chart.locale}>
    <p className="film-explore-guide">{labels.gestures}</p>
    <div className="film-glass film-explore-actions hit">
      <FilmPlayButton chart={chart} />
      <button type="button" className="btn" data-film-all-readings
        onClick={() => { C.drawer = true; bump(); }}><FilmIcon name="list" />{labels.allReadings}</button>
      {onUpcoming && <button type="button" className="btn" data-film-upcoming-entry
        onClick={onUpcoming}><FilmIcon name="calendar" />{upcomingLabels(chart.locale).upcoming}</button>}
      <button type="button" className="btn film-icon-button" aria-label={labels.aspects} title={labels.aspects}
        aria-pressed={C.showAspects} onClick={() => { C.showAspects = !C.showAspects; bump(); }}><FilmIcon name="aspect" /></button>
      <button type="button" className="btn film-icon-button" aria-label={labels.sound} title={labels.sound}
        aria-pressed={!C.muted} onClick={() => { C.muted = !C.muted; audio.setMuted(C.muted); bump(); }}>
        <FilmIcon name={C.muted ? "mute" : "sound"} />
      </button>
    </div>
  </section>;
};

const Drawer: React.FC<{ chart: FilmChartPayload; onUpcoming?: () => void }> = ({ chart, onUpcoming }) => {
  const groups = groupsForChart(chart);
  const labels = filmLabels(chart.locale);
  return <div className="drawer hit" lang={filmLocale(chart.locale)}>
    <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
      <div className="film-drawer-title">{labels.allReadings} · {readingsForChart(chart).length}</div>
      <button className="btn hit" onClick={() => { C.drawer = false; bump(); }}>{labels.close}</button>
    </div>
    {filmOverviewReadings(chart.film).length > 0 && <section>
      <div className="grid">
        <button className="chip hit" disabled={narrationPreparing(chart)} onClick={() => startAutoplay(chart, 0, true)}>
          <span>{labels.overviewFilm}</span>
        </button>
      </div>
    </section>}
    {onUpcoming && <button className="chip hit" data-film-upcoming-entry onClick={onUpcoming}>{upcomingLabels(chart.locale).upcoming}</button>}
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

const HoverChip: React.FC<{ viewport: FilmViewport }> = ({ viewport }) => {
  const hover = C.hover;
  if (!hover) return null;
  return <div className="film-glass" style={{ position: "absolute", left: Math.min(hover.x + 18, viewport.width - 440), top: Math.min(hover.y + 18, viewport.height - 100), padding: "10px 16px", borderRadius: 12, fontFamily: normal.fontFamily, fontSize: PORTRAIT ? 20 : 16, letterSpacing: 1.5, color: INK, maxWidth: 430, pointerEvents: "none" }}>
    {hover.label}<div style={{ color: SECONDARY, fontSize: PORTRAIT ? 16 : 13, marginTop: 4 }}>{hover.sub}</div>
  </div>;
};

export const UI: React.FC<{
  nativeChrome?: boolean; stageRef: React.RefObject<HTMLDivElement | null>; scale: number; viewport: FilmViewport;
  chart: FilmChartPayload; skyNames: SkyNames | null; upcomingEnabled: boolean;
  focused: boolean; setFocused: (focused: boolean) => void;
  setDockFrame: (frame: FilmCameraFrame) => void;
}> = ({ nativeChrome, stageRef, scale, viewport, chart, skyNames, upcomingEnabled, focused, setFocused, setDockFrame }) => {
  const layerRef = useRef<HTMLDivElement>(null);
  const [creditsOpen, setCreditsOpen] = useState(false);
  const [captionVisible, setCaptionVisible] = useState(true);
  const [captionExpanded, setCaptionExpanded] = useState(false);
  const [skyOptionsOpen, setSkyOptionsOpen] = useState(false);
  useTick();
  useStageInput(stageRef, chart, viewport);
  const showingTransits = transitView();
  const showingUpcoming = upcoming.active;
  const showingSky = sky.active && !showingUpcoming;
  useEffect(() => {
    if (!showingSky) setSkyOptionsOpen(false);
  }, [showingSky]);
  useEffect(() => {
    if (!chart.film || showingTransits) return;
    window.AstaraFilmChannel?.postMessage(JSON.stringify({
      type: "narration.prepare",
      locale: chart.film.locale,
      ...narrationConfigForChart(chart),
    }));
  }, [chart, showingTransits]);
  const enterUpcoming = (origin: "sky" | "readings") => {
    if (!C.appActive) return;
    backToSky();
    sky.suspend();
    C.drawer = false;
    upcoming.open(origin, origin === "sky" ? sky.confirmedUtcMs ?? Date.now() : Date.now(), chart.locale);
  };
  const goToSky = () => {
    const at = upcoming.anchor;
    const sample = upcoming.deck?.sky;
    upcoming.suspend();
    if (!sky.active || !sky.frame()) sky.open(sky.confirmedUtcMs ?? at, sample);
  };
  const backFromUpcoming = () => {
    const destination = upcoming.back();
    if (destination === "sky") goToSky();
    if (destination === "readings") {
      sky.close();
      C.drawer = true;
      bump();
    }
  };

  const backRef = useRef<() => void>(() => {});
  backRef.current = () => {
    if (creditsOpen) setCreditsOpen(false);
    else if (focused) setFocused(false);
    else if (upcoming.active) backFromUpcoming();
    else if (skyOptionsOpen) setSkyOptionsOpen(false);
    else if (sky.active) toggleSky();
    else if (C.drawer) { C.drawer = false; bump(); }
    else if (nativeChrome && (C.mode === "read" || C.sceneBeat === "opening" || C.sceneBeat === "closing")) leaveFilmPlayback();
    else if (C.mode === "read") backToSky();
  };
  const handlesBack = creditsOpen || focused || showingTransits || C.drawer || C.mode === "read" ||
    Boolean(nativeChrome && (C.sceneBeat === "opening" || C.sceneBeat === "closing"));
  useEffect(() => {
    window.astaraFilmBack = () => backRef.current();
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === "Escape") {
        backRef.current();
        return;
      }
      if (creditsOpen || transitView() || (event.target instanceof Element && event.target.closest("input, button, select, [tabindex]"))) return;
      if (event.key === "ArrowRight") goNext(chart);
      else if (event.key === "ArrowLeft") goPrev(chart);
    };
    window.addEventListener("keydown", onKeyDown);
    return () => {
      delete window.astaraFilmBack;
      window.removeEventListener("keydown", onKeyDown);
    };
  }, [chart, creditsOpen]);
  useEffect(() => {
    window.AstaraFilmChannel?.postMessage(JSON.stringify({ type: "film.back", enabled: handlesBack }));
  }, [handlesBack]);
  const reading = C.readingId ? readingForChart(chart, C.readingId) : null;
  const opening = Boolean(!showingTransits && chart.film && C.sceneBeat === "opening");
  const closing = Boolean(!showingTransits && chart.film && C.sceneBeat === "closing");
  const detailPreview = useRef<string | null>(null);
  const upcomingCard = upcoming.card;
  useEffect(() => {
    if (!upcomingCard || upcomingCard.id !== detailPreview.current) return;
    detailPreview.current = null;
    const milestones = sceneMilestones(upcomingCard.scene);
    const preview = milestones.find(({ id }) => id === "exact") ?? milestones[0];
    if (preview) upcoming.showScene(preview.at, (at) => sky.exactSample(at));
  }, [upcomingCard]);
  const nativeAction = useRef<(action: string, value: unknown) => void>(() => {});
  const nativeState = useRef("");
  nativeAction.current = (action, value) => {
    const post = (body: Record<string, unknown>) => window.AstaraFilmChannel?.postMessage(JSON.stringify(body));
    if (action === "frame" && Array.isArray(value) && value.length === 4 && value.every(Number.isFinite)) {
      setDockFrame(fitFilmCameraFrame(value[0], value[1], value[2], value[3]));
      return;
    }
    if (!C.appActive) return;
    const exact = (at: number) => sky.exactSample(at);
    switch (action) {
      case "play": togglePlayback(chart); break;
      case "replayFilm": startAutoplay(chart); break;
      case "playOverview": startAutoplay(chart, 0, true); break;
      case "retryFilm": window.AstaraFilmChannel?.postMessage("retryManifest"); break;
      case "overview": leaveFilmPlayback(); break;
      case "readings":
        if (value === true && isFilmPlaying()) break;
        C.drawer = value === true; bump(); break;
      case "reading":
        if (typeof value === "string" && !isFilmPlaying()) {
          if (showingTransits) toggleSky();
          C.drawer = false; start(value, chart); bump();
        }
        break;
      case "previous": goPrev(chart); break;
      case "next": goNext(chart); break;
      case "holdReading": holdChartReading(); break;
      case "replayReading": if (reading) replayReading(reading, chart); break;
      case "speed": cycleReadingRate(chart); break;
      case "aspects":
        C.showAspects = !C.showAspects;
        if (!C.showAspects && C.hover?.kind === "aspect") C.hover = null;
        bump(); break;
      case "mute": C.muted = !C.muted; audio.setMuted(C.muted); bump(); break;
      case "focus": setFocused(value === true); break;
      case "sky":
        if (isFilmPlaying()) break;
        if (upcoming.active) goToSky();
        else if (!sky.active) { backToSky(); toggleSky(); }
        break;
      case "chart":
        if (showingTransits) toggleSky();
        break;
      case "skyNow": sky.choose(Date.now()); break;
      case "skyDate": if (typeof value === "number") sky.choose(value); break;
      case "skySeek": if (typeof value === "number") sky.seek(value, true); break;
      case "skyPreview": if (typeof value === "number") sky.seek(value); break;
      case "skyPlay": sky.playing ? sky.pause() : sky.play(); break;
      case "skyLoad": sky.loadTimeline(); break;
      case "skyRetry": sky.retry(); break;
      case "skyPlanet": if (value === null || typeof value === "string") sky.select(value); break;
      case "upcoming": if (!upcoming.active && !isFilmPlaying()) enterUpcoming(sky.active ? "sky" : "readings"); break;
      case "openUpcomingEvent": {
        if (typeof value !== "object" || value === null) break;
        const { id, at, language } = value as { id?: unknown; at?: unknown; language?: unknown };
        if (typeof id !== "string" || !id || typeof at !== "number" || !Number.isSafeInteger(at) || typeof language !== "string") break;
        backToSky();
        sky.suspend();
        detailPreview.current = id;
        upcoming.open("readings", at, language, id);
        break;
      }
      case "upcomingBack": backFromUpcoming(); break;
      case "upcomingRetry": upcoming.load(); break;
      case "event": if (typeof value === "string") upcoming.openCard(value); break;
      case "topic": if (typeof value === "string") upcoming.selectTopic(value); break;
      case "eventScene":
        if (typeof value === "number" && sceneMilestones(upcoming.card?.scene).some(({ at }) => at === value)) upcoming.showScene(value, exact);
        break;
      case "eventPlay": {
        const topic = upcoming.topic;
        if (!topic) break;
        if (upcoming.playback?.state === "playing" || upcoming.playback?.state === "paused") upcoming.pauseOrResume();
        else {
          const normalText = spokenFilmText(topic.narrative);
          upcoming.play(normalText, filmReadingSeconds(normalText, upcoming.storyLanguage), exact, !C.reduced);
        }
        break;
      }
      case "voice":
        sky.pause(false); upcoming.stopPlayback(); bump();
        window.AstaraFilmChannel?.postMessage("voiceSettings");
        break;
      case "credits":
        sky.pause(false); upcoming.stopPlayback();
        post({ type: "film.credits", entries: CREDITS });
        break;
      case "ask":
        if (upcoming.active && upcoming.deck && upcoming.card && upcoming.topic?.canAsk) {
          post({ type: "film.ask.upcoming", atUtcMs: upcoming.deck.sky.utcMs, eventId: upcoming.card.id, topicId: upcoming.topic.topicId });
        } else if (!upcoming.active) {
          const entry = reading ?? readingForChart(chart, "overview");
          if (entry) post({ type: "film.ask.reading", question: filmReadingQuestion(entry, chart), mode: chart.mode });
        }
        break;
      case "skipClosing": skipClosing(); break;
    }
  };
  useEffect(() => {
    if (!nativeChrome || !window.AstaraFilm) return;
    const api = window.AstaraFilm;
    api.nativeAction = (action, value) => nativeAction.current(action, value);
    return () => { delete api.nativeAction; nativeState.current = ""; };
  }, [nativeChrome]);
  useEffect(() => {
    if (!nativeChrome) return;
    const serialized = JSON.stringify({ ...nativeFilmState(chart, skyNames, upcomingEnabled), focused, locked: isFilmPlaying() });
    if (serialized !== nativeState.current) {
      nativeState.current = serialized;
      window.AstaraFilmChannel?.postMessage(serialized);
    }
  });
  const dock = showingUpcoming ? "upcoming" : showingSky && skyNames ? "sky" : C.mode === "read" && reading ? "reading" : "explore";
  useLayoutEffect(() => {
    const layer = layerRef.current;
    if (nativeChrome || !PORTRAIT || focused || opening || closing || !layer) return;
    const header = layer.querySelector<HTMLElement>(".film-header");
    const panel = layer.querySelector<HTMLElement>(".film-dock");
    if (!header || !panel) return;

    let previous: FilmCameraFrame | undefined;
    const updateFrame = () => {
      const frame = fitFilmCameraFrame(
        layer.clientWidth, layer.clientHeight, header.offsetTop + header.offsetHeight, panel.offsetTop,
      );
      if (previous?.lift === frame.lift && previous.zoom === frame.zoom) return;
      previous = frame;
      setDockFrame(frame);
    };
    updateFrame();
    const observer = new ResizeObserver(updateFrame);
    observer.observe(layer);
    observer.observe(header);
    observer.observe(panel);
    return () => observer.disconnect();
  }, [dock, focused, nativeChrome, opening, closing, setDockFrame]);

  const closingCardVisible = closing && !C.playing && C.closingFinished;
  const closingHold = closing && !C.closingFinished;
  const paused = C.playbackPaused || !C.appActive;
  if (nativeChrome) return <div className={`layer${PORTRAIT ? " portrait" : ""}${paused ? " film-paused" : ""}`}
    style={{ width: viewport.width, height: viewport.height, transform: `scale(${scale})` }}>
    {!showingTransits && <CinematicOverlay reading={reading} chart={chart} />}
    {opening && <FilmOpeningOverlay chart={chart} elapsed={C.sceneT} />}
    {!opening && !closing && <BodyLabels chart={showingTransits ? skyChart(chart) : chart}
      skyNames={showingTransits ? skyNames : null} viewport={viewport} />}
  </div>;
  return <div ref={layerRef} className={`layer${PORTRAIT ? " portrait" : ""}${paused ? " film-paused" : ""}`}
    data-film-focused={focused || undefined} data-film-inactive={!C.appActive || undefined}
    style={{ width: viewport.width, height: viewport.height, transform: `scale(${scale})`, "--film-inverse-scale": 1 / scale } as React.CSSProperties}>
    <div className="film-controls">
      {!opening && <div className="film-vignette" aria-hidden="true" />}
      {!showingTransits && <CinematicOverlay reading={reading} chart={chart} />}
      {opening && <FilmOpeningOverlay chart={chart} elapsed={C.sceneT} />}
      {(focused || !opening && !closing) &&
        <FilmHeader chart={chart} focused={focused} skyEnabled={skyNames !== null} onReturnToSky={goToSky}
          onToggleFocus={() => setFocused(!focused)}
          onUpcoming={upcomingEnabled ? () => enterUpcoming("sky") : undefined}
          onOpenCredits={() => { sky.pause(false); upcoming.stopPlayback(); setCreditsOpen(true); }} />}
      {!opening && !closing && <>
        <BodyLabels chart={showingTransits ? skyChart(chart) : chart} skyNames={showingTransits ? skyNames : null} viewport={viewport} />
        {showingUpcoming
          ? <UpcomingEventsPanel locale={chart.locale} names={skyNames} focused={focused} onBack={backFromUpcoming} />
          : showingSky && skyNames
            ? <SkyTimelinePanel locale={chart.locale} names={skyNames} optionsOpen={skyOptionsOpen} focused={focused} onOptionsOpen={setSkyOptionsOpen} />
            : <>
              {C.mode === "read" && reading
                ? <ReadingPanel reading={reading} chart={chart} visible={captionVisible && !focused} expanded={captionExpanded}
                    onToggle={() => setCaptionVisible((visible) => !visible)} onExpand={() => setCaptionExpanded((expanded) => !expanded)} />
                : <ExplorePanel chart={chart} onUpcoming={upcomingEnabled ? () => enterUpcoming("readings") : undefined} />}
              {C.hover && !C.drawer && <HoverChip viewport={viewport} />}
              {C.drawer && <Drawer chart={chart} onUpcoming={upcomingEnabled ? () => enterUpcoming("readings") : undefined} />}
            </>}
      </>}
      {creditsOpen && <PlanetCredits onClose={() => setCreditsOpen(false)} />}
      {closingHold && <ClosingControls chart={chart} />}
      {closingCardVisible && <FilmClosingCard chart={chart} />}
      {import.meta.env.DEV && new URLSearchParams(location.search).has("debug") && <div style={{ position: "absolute", left: 12, bottom: 12, color: "#7f7", fontFamily: normal.fontFamily }}>{C.fps.toFixed(0)} fps · {C.mode}</div>}
    </div>
  </div>;
};
