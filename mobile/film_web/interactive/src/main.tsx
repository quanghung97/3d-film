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
import { clearFilmChart, setFilmChart, useFilmChart } from "./chart";
import { C } from "./store";
import { beginFilmExportCapture, endFilmExport, installNarrationPlan, installSingleNarrationPlan, resetForChart, setFilmExportError, setFilmExportProgress, setFilmReadingTimeForExport, setNarrationClock, setNarrationError as setFilmNarrationError, startInitialOverview } from "./engine";
import html2canvas from "html2canvas";

type FilmExportConfig = {
  token: string;
  readingId: string;
  totalFrames: number;
  durationSeconds: number;
  speechDuration: number;
  readingDuration: number;
  openingDuration: number;
  closingDuration: number;
  fps: number;
  width: number;
  height: number;
  origin: string;
};

declare global {
  interface Window {
    AstaraFilm?: {
      setChart: (payload: unknown) => void;
      clearChart: () => void;
      setNarrationPlan: (plan: Parameters<typeof installNarrationPlan>[0], playInitialOverview: boolean) => void;
      setSingleNarrationPlan: (plan: Parameters<typeof installSingleNarrationPlan>[0]) => void;
      setNarrationError: (message: string, playInitialOverview: boolean) => void;
      setNarrationClock: (seconds: number, playing: boolean) => void;
      startExport: (config: FilmExportConfig) => void;
      finishExport: () => void;
      cancelExport: () => void;
      setExportError: (message: string) => void;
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
  const [exportActive, setExportActive] = useState(false);
  const exportAbort = useRef<AbortController | null>(null);
  const [exportMode, setExportMode] = useState(false);
  const [exportConfig, setExportConfig] = useState<FilmExportConfig | null>(null);
  useEffect(() => {
    const syncRenderState = () => {
      setFilmActive(C.appActive);
      setExportActive(C.exporting);
    };
    window.addEventListener("astara-film-render-state", syncRenderState);
    syncRenderState();
    return () => window.removeEventListener("astara-film-render-state", syncRenderState);
  }, []);
  useEffect(() => {
    window.AstaraFilm = {
      setChart: (payload) => { setFilmChart(payload); resetForChart(); },
      clearChart: () => { resetForChart(); clearFilmChart(); },
      setNarrationPlan: (plan, playInitialOverview) => {
        installNarrationPlan(plan);
        if (playInitialOverview) startInitialOverview(chart!);
      },
      setSingleNarrationPlan: (plan) => installSingleNarrationPlan(plan, chart!),
      setNarrationError: (message, playInitialOverview) => {
        setFilmNarrationError(message);
        if (chart && playInitialOverview) startInitialOverview(chart);
      },
      setNarrationClock,
      startExport: (config) => {
        beginFilmExportCapture();
        setExportConfig(config);
        setExportMode(true);
      },
      finishExport: () => {
        exportAbort.current?.abort();
        exportAbort.current = null;
        setExportConfig(null);
        setExportMode(false);
        endFilmExport();
      },
      cancelExport: () => {
        exportAbort.current?.abort();
        exportAbort.current = null;
        setExportConfig(null);
        setExportMode(false);
        endFilmExport();
      },
      setExportError: (message) => {
        exportAbort.current?.abort();
        exportAbort.current = null;
        setExportConfig(null);
        setExportMode(false);
        setFilmExportError(message);
      },
    };
    return () => { delete window.AstaraFilm; };
  }, [chart]);
  useEffect(() => {
    // Keep the host's chart-send handshake independent of chart state updates.
    window.AstaraFilmChannel?.postMessage("ready");
  }, []);
  useEffect(() => {
    if (chart && ready) window.AstaraFilmChannel?.postMessage("chartRendered");
  }, [chart, ready]);
  useEffect(() => {
    if (!exportMode || !exportConfig || !chart) return;
    const controller = new AbortController();
    exportAbort.current = controller;
    const nextFrame = () => new Promise<void>((resolve) => requestAnimationFrame(() => resolve()));
    const send = (message: Record<string, unknown>) => window.AstaraFilmChannel?.postMessage(JSON.stringify(message));
    const capture = async () => {
      try {
        await nextFrame();
        await nextFrame();
        await nextFrame();
        if (controller.signal.aborted) return;
        send({ type: "export.captureReady" });
        const element = stage.current;
        if (!element) throw new Error("Film stage is unavailable.");
        const stageBounds = element.getBoundingClientRect();
        const stageWidth = stageBounds.width;
        const stageHeight = stageBounds.height;
        const scale = Math.max(
          exportConfig.width / stageWidth,
          exportConfig.height / stageHeight,
        ) + 0.01 / Math.min(stageWidth, stageHeight);
        const frame = document.createElement("canvas");
        frame.width = exportConfig.width;
        frame.height = exportConfig.height;
        const context = frame.getContext("2d");
        if (!context) throw new Error("Film frame canvas is unavailable.");
        for (let index = 0; index < exportConfig.totalFrames; index++) {
          if (controller.signal.aborted) return;
          const clipTime = Math.min(
            index / exportConfig.fps,
            Math.max(0, exportConfig.durationSeconds - 1 / exportConfig.fps),
          );
          setFilmReadingTimeForExport(
            exportConfig.readingId,
            clipTime,
            exportConfig.speechDuration,
            exportConfig.readingDuration,
            chart,
            exportConfig.openingDuration,
            exportConfig.closingDuration,
          );
          await nextFrame();
          await nextFrame();
          const rendered = await html2canvas(element, {
            backgroundColor: "#02030a",
            logging: false,
            scale,
            useCORS: true,
            height: stageHeight,
            width: stageWidth,
            onclone: (documentClone) => {
              const cloneStage = documentClone.querySelector(".stage") as HTMLElement | null;
              if (!cloneStage) return;
              cloneStage.classList.add("film-export-frame");
            },
          });
          if (rendered.width < exportConfig.width || rendered.height < exportConfig.height) {
            throw new Error("Film capture returned an undersized frame.");
          }
          context.clearRect(0, 0, frame.width, frame.height);
          context.drawImage(
            rendered,
            (rendered.width - frame.width) / 2,
            (rendered.height - frame.height) / 2,
            frame.width,
            frame.height,
            0,
            0,
            frame.width,
            frame.height,
          );
          const blob = await new Promise<Blob>((resolve, reject) => {
            frame.toBlob((value) => value ? resolve(value) : reject(new Error("Could not encode a Film frame.")), "image/jpeg", 0.9);
          });
          const response = await fetch(
            `${exportConfig.origin}/_film-export/${exportConfig.token}/frame?index=${index}`,
            { method: "POST", headers: { "content-type": "image/jpeg" }, body: blob, signal: controller.signal },
          );
          if (!response.ok) throw new Error("The video encoder rejected a Film frame.");
          if (index % 4 === 0 || index + 1 === exportConfig.totalFrames) {
            setFilmExportProgress((index + 1) / exportConfig.totalFrames);
            send({ type: "export.progress", progress: (index + 1) / exportConfig.totalFrames });
          }
        }
        send({ type: "export.complete" });
      } catch (error) {
        if (!controller.signal.aborted) {
          console.error("Film export capture failed", error);
          send({ type: "export.failed", message: "Could not capture the Film video." });
        }
      }
    };
    void capture();
    return () => {
      controller.abort();
      if (exportAbort.current === controller) exportAbort.current = null;
    };
  }, [chart, exportConfig, exportMode]);
  return <div className="stage-wrap">
    <div className={`stage${PORTRAIT ? " portrait" : ""}${exportMode ? " film-export-capture" : ""}`} ref={stage} style={{ width: w, height: h, touchAction: "none" }}>
      {chart && ready ? <>
        {(filmActive || exportActive) && <Canvas key={exportMode ? "export-canvas" : "preview-canvas"} dpr={exportMode ? W / Math.max(1, w) : undefined} style={{ position: "absolute", inset: 0 }} gl={{ antialias: true, powerPreference: "high-performance", preserveDrawingBuffer: exportMode }} camera={{ fov: 48, near: 0.05, far: 20000 }}>
          <Scene3D a={{ tex: tex!, sky: sky! }} chart={chart} />
        </Canvas>}
        <UI stageRef={stage} scale={s} chart={chart} />
      </> : <div style={{ position: "absolute", inset: 0, display: "flex", alignItems: "center", justifyContent: "center", fontFamily: normal.fontFamily, letterSpacing: 4, color: "#c3c2c9", fontSize: 14 }}>{chart ? "LOADING YOUR SKY…" : "WAITING FOR YOUR CHART…"}</div>}
    </div>
  </div>;
};

createRoot(document.getElementById("root")!).render(<StrictMode><App /></StrictMode>);
