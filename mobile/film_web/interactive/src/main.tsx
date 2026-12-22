import "./layout";
import { StrictMode, useEffect, useLayoutEffect, useMemo, useRef, useState } from "react";
import { createRoot } from "react-dom/client";
import { Canvas } from "@react-three/fiber";
import { useSolarTextures } from "../../src/opening/SolarSystem";
import { useSkyTexture } from "../../src/opening/SkySphere";
import { normal, useFontsReady } from "../../src/lib/fonts";
import { Scene3D } from "./Scene";
import { UI } from "./UI";
import { CENTERED_CAMERA_FRAME, W, H, PORTRAIT, RECOVERY_MODE, type FilmCameraFrame } from "./layout";
import { clearFilmChart, getFilmChart, setFilmChart, setFilmManifest, useFilmChart } from "./chart";
import { C, bump } from "./store";
import { resetSky, sky as skyTimeline, type SkyNames } from "./film-sky";
import type { SkySample } from "./sky-timeline";
import { upcoming } from "./film-upcoming";
import { releaseVoice, synthesizeVoice } from "./film-voice";
import { beginOpening, clearNarrationError, installNarrationPlan, installSingleNarrationPlan, resetForChart, restoreFilmPlayback, setFilmActive as setEngineActivity, setNarrationClock, setNarrationError as setFilmNarrationError } from "./engine";

const lineStyles = { blue: "#49ccff", green: "#89e178", white: "#f3f0dc", pink: "#ff8bcc" } as const;

declare global {
  interface Window {
    AstaraFilm?: {
      setChart: (payload: unknown, localOverview?: boolean) => void;
      clearChart: () => void;
      configureSky: (names: SkyNames | null) => void;
      configureUpcoming: (enabled: boolean) => void;
      setUpcomingTextScale: (scale: number) => void;
      receiveUpcoming: (requestId: number, deck: Parameters<typeof upcoming.receiveDeck>[1]) => void;
      receiveUpcomingScene: (requestId: number, samples: SkySample[] | null) => void;
      receiveUpcomingVoice: (clipId: number, plan: Parameters<typeof upcoming.receiveVoice>[1]) => void;
      setUpcomingClock: (clipId: number, elapsed: number, playing: boolean) => void;
      receiveSky: (requestId: number, samples: SkySample[] | null) => void;
      setManifest: (manifest: unknown, englishFallback?: boolean, generation?: number) => void;
      setFilmRequest: (status: typeof C.filmRequest) => void;
      setNarrationPlan: (plan: Parameters<typeof installNarrationPlan>[0]) => void;
      setSingleNarrationPlan: (plan: Parameters<typeof installSingleNarrationPlan>[0]) => void;
      setNarrationError: (message: string, filmId: string) => void;
      setNarrationClock: (seconds: number, playing: boolean, rate?: number, completed?: boolean, sentence?: number, buffering?: boolean) => void;
      beginOpening: (request: number) => void;
      restorePlayback: (filmId: string, seconds: number, playing: boolean) => void;
      synthesizeVoice: typeof synthesizeVoice;
      releaseVoice: typeof releaseVoice;
      resetNarrationForVoice: () => void;
      retryNarration: () => void;
      nativeAction?: (action: string, value?: unknown) => void;
      setLineStyle: (style: string) => void;
    };
    AstaraFilmChannel?: { postMessage: (message: string) => void };
  }
}

/** Scale the design units once and let the scene use the full WebView. */
const useStageSize = () => {
  const calc = () => {
    const scale = Math.min(window.innerWidth / W, window.innerHeight / H) || 1;
    return { width: window.innerWidth / scale, height: window.innerHeight / scale, scale };
  };
  const [size, setSize] = useState(calc);
  useEffect(() => { const on = () => setSize(calc()); window.addEventListener("resize", on); return () => window.removeEventListener("resize", on); }, []);
  return size;
};

function useCameraFrame(target: FilmCameraFrame | null) {
  const current = useRef<FilmCameraFrame | null>(null);
  const [frame, setFrame] = useState(CENTERED_CAMERA_FRAME);
  useLayoutEffect(() => {
    if (!target) return;
    const previous = current.current;
    if (!previous || C.reduced) {
      current.current = target;
      setFrame(target);
      return;
    }
    const { lift, zoom } = previous;
    const liftChange = target.lift - lift;
    const zoomChange = target.zoom - zoom;
    if (!liftChange && !zoomChange) return;

    const started = performance.now();
    let request = requestAnimationFrame(animate);
    function animate(now: number) {
      const progress = Math.min(1, (now - started) / 240);
      const eased = 1 - (1 - progress) ** 3;
      current.current = {
        lift: lift + liftChange * eased,
        zoom: zoom + zoomChange * eased,
      };
      setFrame(current.current);
      if (progress < 1) request = requestAnimationFrame(animate);
    }
    return () => cancelAnimationFrame(request);
  }, [target]);
  return frame;
}

const App: React.FC = () => {
  const nativeChrome = new URLSearchParams(location.search).get("chrome") === "native";
  const chart = useFilmChart();
  const tex = useSolarTextures(), sky = useSkyTexture();
  const assets = useMemo(() => tex && sky ? { tex, sky } : null, [tex, sky]);
  const fonts = useFontsReady();
  const ready = !!(assets && fonts);
  const stageSize = useStageSize();
  const [focused, setFocused] = useState(false);
  const [dockFrame, setDockFrame] = useState<FilmCameraFrame | null>(null);
  const cameraFrame = useCameraFrame(focused ? CENTERED_CAMERA_FRAME : dockFrame);
  const viewport = useMemo(() => ({ ...stageSize, cameraFrame }), [stageSize, cameraFrame]);
  const stage = useRef<HTMLDivElement>(null);
  const [filmActive, setFilmActive] = useState(true);
  const [pixelRatio, setPixelRatio] = useState(() => RECOVERY_MODE ? 1 : Math.min(2, Math.max(1, window.devicePixelRatio)));
  const [skyNames, setSkyNames] = useState<SkyNames | null>(null);
  const [upcomingEnabled, setUpcomingEnabled] = useState(false);
  useEffect(() => {
    if (!chart) {
      setFocused(false);
      setDockFrame(null);
    }
  }, [chart]);
  useEffect(() => {
    const syncRenderState = () => {
      setFilmActive(C.appActive);
    };
    window.addEventListener("astara-film-render-state", syncRenderState);
    window.astaraFilmSetActive = (active) => {
      if (!active) {
        skyTimeline.pause(false);
        upcoming.pauseForActivity();
      }
      setEngineActivity(active);
    };
    syncRenderState();
    return () => {
      window.removeEventListener("astara-film-render-state", syncRenderState);
      delete window.astaraFilmSetActive;
    };
  }, []);
  useEffect(() => {
    window.AstaraFilm = {
      setChart: (payload, localOverview) => {
        C.filmRequest = "idle";
        C.showAspects = !nativeChrome;
        resetSky();
        setFilmChart(payload, localOverview);
        resetForChart();
      },
      clearChart: () => { C.filmRequest = "idle"; resetSky(); resetForChart(); clearFilmChart(); },
      configureSky: setSkyNames,
      configureUpcoming: setUpcomingEnabled,
      setLineStyle: (style) => {
        if (!Object.hasOwn(lineStyles, style)) return;
        C.lineColor = lineStyles[style as keyof typeof lineStyles];
        bump();
      },
      setUpcomingTextScale: (scale) => document.documentElement.style.setProperty("--film-story-text-scale", String(scale)),
      receiveUpcoming: (id, deck) => upcoming.receiveDeck(id, deck),
      receiveUpcomingScene: (id, samples) => upcoming.receiveScene(id, samples),
      receiveUpcomingVoice: (id, plan) => upcoming.receiveVoice(id, plan),
      setUpcomingClock: (id, elapsed, playing) => upcoming.voiceClock(id, elapsed, playing),
      receiveSky: (requestId, samples) => skyTimeline.receive(requestId, samples),
      setManifest: (manifest, englishFallback, generation) => {
        try {
          const oldFilm = getFilmChart()?.film;
          setFilmManifest(manifest, englishFallback);
          if (oldFilm && oldFilm !== getFilmChart()?.film) resetForChart();
          C.filmRequest = "idle";
        } catch (error) {
          console.warn("Film manifest rejected", error);
          C.filmRequest = "failed";
          if (generation !== undefined) {
            window.AstaraFilmChannel?.postMessage(JSON.stringify({ type: "film.manifestRejected", generation }));
          }
        }
        bump();
      },
      setFilmRequest: (status) => { C.filmRequest = status; bump(); },
      setNarrationPlan: (plan) => {
        const chart = getFilmChart();
        if (chart) installNarrationPlan(plan, chart);
      },
      setSingleNarrationPlan: (plan) => {
        const chart = getFilmChart();
        if (chart) installSingleNarrationPlan(plan, chart);
      },
      setNarrationError: (message, filmId) => {
        if (getFilmChart()?.film?.id === filmId) setFilmNarrationError(message);
      },
      setNarrationClock,
      beginOpening,
      restorePlayback: (filmId, seconds, playing) => {
        const chart = getFilmChart();
        if (chart) restoreFilmPlayback(chart, filmId, seconds, playing);
      },
      synthesizeVoice,
      releaseVoice,
      resetNarrationForVoice: resetForChart,
      retryNarration: clearNarrationError,
    };
    return () => { resetSky(); releaseVoice(); delete window.AstaraFilm; };
  }, []);
  useEffect(() => {
    // Keep the host's chart-send handshake independent of chart state updates.
    window.AstaraFilmChannel?.postMessage("ready");
  }, []);
  useEffect(() => {
    if (chart && ready) window.AstaraFilmChannel?.postMessage("chartRendered");
  }, [chart, ready]);
  useEffect(() => {
    const element = stage.current;
    const lost = (event: Event) => {
      if (!(event.target instanceof HTMLCanvasElement) || !element?.contains(event.target)) return;
      event.preventDefault();
      window.AstaraFilmChannel?.postMessage(JSON.stringify({ type: "film.rendererLost" }));
    };
    element?.addEventListener("webglcontextlost", lost, true);
    return () => element?.removeEventListener("webglcontextlost", lost, true);
  }, []);
  return <div className={`stage${PORTRAIT ? " portrait" : ""}`} ref={stage}>
    {chart && assets && ready ? <>
      <Canvas className="film-canvas" dpr={pixelRatio} frameloop={filmActive ? "always" : "never"} style={{ position: "absolute", inset: 0 }} gl={{ antialias: true, powerPreference: "high-performance" }} camera={{ fov: 48, near: 0.05, far: 20000 }}>
        <Scene3D a={assets} chart={chart} viewport={viewport} onPixelRatioChange={setPixelRatio} />
      </Canvas>
      <UI nativeChrome={nativeChrome} stageRef={stage} viewport={viewport} scale={viewport.scale} chart={chart} skyNames={skyNames}
        upcomingEnabled={upcomingEnabled} focused={focused} setFocused={setFocused} setDockFrame={setDockFrame} />
    </> : <div style={{ position: "absolute", inset: 0, display: "flex", alignItems: "center", justifyContent: "center", fontFamily: normal.fontFamily, letterSpacing: 4, color: "#c3c2c9", fontSize: 14 }}>{chart ? "LOADING YOUR SKY…" : "WAITING FOR YOUR CHART…"}</div>}
  </div>;
};

createRoot(document.getElementById("root")!).render(<StrictMode><App /></StrictMode>);
