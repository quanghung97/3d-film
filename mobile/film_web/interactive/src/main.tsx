import "./layout";
import { StrictMode, useEffect, useRef, useState } from "react";
import { createRoot } from "react-dom/client";
import { Canvas } from "@react-three/fiber";
import { useSolarTextures } from "../../src/opening/SolarSystem";
import { useSkyTexture } from "../../src/opening/SkySphere";
import { normal, useFontsReady } from "../../src/lib/fonts";
import { Scene3D } from "./Scene";
import { UI } from "./UI";
import { W, H, PORTRAIT } from "./layout";
import { clearFilmChart, getFilmChart, setFilmChart, setFilmManifest, useFilmChart } from "./chart";
import { C, bump } from "./store";
import { releaseVietnameseVoice, synthesizeVietnameseVoice } from "./film-voice";
import { installNarrationPlan, installSingleNarrationPlan, resetForChart, setFilmActive as setEngineActivity, setNarrationClock, setNarrationError as setFilmNarrationError } from "./engine";

declare global {
  interface Window {
    AstaraFilm?: {
      setChart: (payload: unknown) => void;
      clearChart: () => void;
      setManifest: (manifest: unknown) => void;
      setFilmRequest: (status: typeof C.filmRequest) => void;
      setNarrationPlan: (plan: Parameters<typeof installNarrationPlan>[0]) => void;
      setSingleNarrationPlan: (plan: Parameters<typeof installSingleNarrationPlan>[0]) => void;
      setNarrationError: (message: string, filmId: string) => void;
      setNarrationClock: (seconds: number, playing: boolean, rate?: number) => void;
      synthesizeVietnameseVoice: typeof synthesizeVietnameseVoice;
      releaseVietnameseVoice: typeof releaseVietnameseVoice;
      resetNarrationForVoice: () => void;
    };
    AstaraFilmChannel?: { postMessage: (message: string) => void };
  }
}

/** Khung 16:9 lớn nhất vừa cửa sổ (letterbox). */
const useStageSize = () => {
  const calc = () => { const s = Math.min(window.innerWidth / W, window.innerHeight / H); return { w: W * s, h: H * s, s }; };
  const [size, setSize] = useState(calc);
  useEffect(() => { const on = () => setSize(calc()); window.addEventListener("resize", on); return () => window.removeEventListener("resize", on); }, []);
  return size;
};

const App: React.FC = () => {
  const chart = useFilmChart();
  const tex = useSolarTextures(), sky = useSkyTexture();
  const fonts = useFontsReady();
  const ready = !!(tex && sky && fonts);
  const { w, h, s } = useStageSize();
  const stage = useRef<HTMLDivElement>(null);
  const [filmActive, setFilmActive] = useState(true);
  useEffect(() => {
    const syncRenderState = () => {
      setFilmActive(C.appActive);
    };
    window.addEventListener("astara-film-render-state", syncRenderState);
    window.astaraFilmSetActive = setEngineActivity;
    syncRenderState();
    return () => {
      window.removeEventListener("astara-film-render-state", syncRenderState);
      delete window.astaraFilmSetActive;
    };
  }, []);
  useEffect(() => {
    window.AstaraFilm = {
      setChart: (payload) => { C.filmRequest = "idle"; setFilmChart(payload); resetForChart(); },
      clearChart: () => { C.filmRequest = "idle"; resetForChart(); clearFilmChart(); },
      setManifest: (manifest) => {
        try {
          const oldFilm = getFilmChart()?.film;
          setFilmManifest(manifest);
          if (oldFilm && oldFilm !== getFilmChart()?.film) resetForChart();
          C.filmRequest = "idle";
        } catch (error) {
          console.warn("Film manifest rejected", error);
          C.filmRequest = "failed";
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
      synthesizeVietnameseVoice,
      releaseVietnameseVoice,
      resetNarrationForVoice: resetForChart,
    };
    return () => { releaseVietnameseVoice(); delete window.AstaraFilm; };
  }, []);
  useEffect(() => {
    // Keep the host's chart-send handshake independent of chart state updates.
    window.AstaraFilmChannel?.postMessage("ready");
  }, []);
  useEffect(() => {
    if (chart && ready) window.AstaraFilmChannel?.postMessage("chartRendered");
  }, [chart, ready]);
  return <div className="stage-wrap">
    <div className={`stage${PORTRAIT ? " portrait" : ""}`} ref={stage} style={{ width: w, height: h, touchAction: "none" }}>
      {chart && ready ? <>
        <Canvas frameloop={filmActive ? "always" : "never"} style={{ position: "absolute", inset: 0 }} gl={{ antialias: true, powerPreference: "high-performance" }} camera={{ fov: 48, near: 0.05, far: 20000 }}>
          <Scene3D a={{ tex: tex!, sky: sky! }} chart={chart} />
        </Canvas>
        <UI stageRef={stage} scale={s} chart={chart} />
      </> : <div style={{ position: "absolute", inset: 0, display: "flex", alignItems: "center", justifyContent: "center", fontFamily: normal.fontFamily, letterSpacing: 4, color: "#c3c2c9", fontSize: 14 }}>{chart ? "LOADING YOUR SKY…" : "WAITING FOR YOUR CHART…"}</div>}
    </div>
  </div>;
};

createRoot(document.getElementById("root")!).render(<StrictMode><App /></StrictMode>);
