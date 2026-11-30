import "./layout";
import { StrictMode, useEffect, useRef, useState } from "react";
import { createRoot } from "react-dom/client";
import { Canvas } from "@react-three/fiber";
import { useSolarTextures } from "../../src/opening/SolarSystem";
import { useSkyTexture } from "../../src/opening/SkySphere";
import { useFontsReady } from "../../src/lib/fonts";
import { Scene3D } from "./Scene";
import { UI } from "./UI";
import { W, H, PORTRAIT } from "./layout";
import { clearFilmChart, setFilmChart, useFilmChart } from "./chart";
import { resetForChart } from "./engine";

declare global {
  interface Window {
    AstaraFilm?: { setChart: (payload: unknown) => void; clearChart: () => void };
    AstaraFilmChannel?: { postMessage: (message: string) => void };
  }
}

/** Khung 16:9 lớn nhất vừa cửa sổ (letterbox). */
const useStageSize = () => {
  const calc = () => { const s = Math.min(window.innerWidth / W, window.innerHeight / H); return { w: Math.floor(W * s), h: Math.floor(H * s), s }; };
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
  useEffect(() => {
    window.AstaraFilm = {
      setChart: (payload) => { setFilmChart(payload); resetForChart(); },
      clearChart: () => { resetForChart(); clearFilmChart(); },
    };
    window.AstaraFilmChannel?.postMessage("ready");
    return () => { delete window.AstaraFilm; };
  }, []);
  useEffect(() => {
    if (chart && ready) window.AstaraFilmChannel?.postMessage("chartRendered");
  }, [chart, ready]);
  return <div className="stage-wrap">
    <div className={`stage${PORTRAIT ? " portrait" : ""}`} ref={stage} style={{ width: w, height: h, touchAction: "none" }}>
      {chart && ready ? <>
        <Canvas style={{ position: "absolute", inset: 0 }} gl={{ antialias: true, powerPreference: "high-performance" }} camera={{ fov: 48, near: 0.05, far: 20000 }}>
          <Scene3D a={{ tex: tex!, sky: sky! }} chart={chart} />
        </Canvas>
        <UI stageRef={stage} scale={s} chart={chart} />
      </> : <div style={{ position: "absolute", inset: 0, display: "flex", alignItems: "center", justifyContent: "center", fontFamily: "JetBrains Mono, monospace", letterSpacing: 4, color: "#c3c2c9", fontSize: 14 }}>{chart ? "LOADING YOUR SKY…" : "WAITING FOR YOUR CHART…"}</div>}
    </div>
  </div>;
};

createRoot(document.getElementById("root")!).render(<StrictMode><App /></StrictMode>);
