import { useEffect, useMemo, useState } from "react";
import { AdditiveBlending, BufferGeometry, DoubleSide, Float32BufferAttribute, RingGeometry, Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "../../interactive/src/chart";
import { R, SIGN_GLYPHS, bodyLongitude, bodyPos, lonToVec, signIndex } from "../lib/astro";
import { glowTexture, glyphStrokeTexture } from "../lib/textures";
import { colorOf } from "./config";
import { ZODIAC_SIGNATURES } from "./zodiacSignatures";

export type WheelStyle = "mandala" | "orrery" | "horizon" | "tunnel" | "spiral" | "constell";
type SceneBeat = "overview" | "opening" | "entry" | "wide" | "macro" | "macro-sun" | "aspect" | "closing" | "manual";

const ELEMENT = ["#ff8a5c", "#9fd18b", "#f2d27a", "#7fb6ff"];
const signColor = (index: number) => ELEMENT[index % 4];
const clamp = (value: number) => Math.max(0, Math.min(1, value));
const smooth = (value: number) => { const t = clamp(value); return t * t * (3 - 2 * t); };
const hash = (value: string) => [...value].reduce((sum, char) => (sum * 31 + char.charCodeAt(0)) >>> 0, 7);

/** Selects a chart-specific wide shot without assuming a fixed screenplay or chart owner. */
export const wheelStyleFor = (chart: FilmChartPayload, target: FilmSceneTarget | null, beat: SceneBeat): WheelStyle | null => {
  if (!target) return null;
  if (beat === "closing") return chart.mode === "vedic" ? "constell" : "mandala";
  if (beat !== "wide" && beat !== "overview") return null;
  if (target.kind === "overview") return "mandala";
  if (target.kind === "house") return "horizon";
  if (target.kind === "aspect") return "tunnel";
  if (target.kind === "period") return "spiral";
  const choices: WheelStyle[] = chart.mode === "vedic"
    ? ["orrery", "horizon", "tunnel", "spiral", "constell"]
    : ["orrery", "horizon", "tunnel", "spiral"];
  return choices[hash(target.id) % choices.length];
};

const Glow: React.FC<{ pos: Vector3; color: string; size: number; opacity: number }> = ({ pos, color, size, opacity }) => (
  <sprite position={pos} scale={[size, size, 1]}>
    <spriteMaterial map={glowTexture()} color={color} transparent opacity={opacity} blending={AdditiveBlending} depthWrite={false} />
  </sprite>
);

const LineSegments: React.FC<{ points: number[]; color: string; opacity: number }> = ({ points, color, opacity }) => {
  const geometry = useMemo(() => {
    const result = new BufferGeometry();
    result.setAttribute("position", new Float32BufferAttribute(points, 3));
    return result;
  }, [points]);
  return <lineSegments geometry={geometry}><lineBasicMaterial color={color} transparent opacity={opacity} blending={AdditiveBlending} depthWrite={false} /></lineSegments>;
};

const Connection: React.FC<{ from: Vector3; to: Vector3; color: string; opacity: number }> = ({ from, to, color, opacity }) => {
  const points = useMemo(() => [...from.toArray(), ...to.toArray()], [from.x, from.y, from.z, to.x, to.y, to.z]);
  return <LineSegments points={points} color={color} opacity={opacity} />;
};

const MandalaWedge: React.FC<{ index: number; time: number; open: number }> = ({ index, time, open }) => {
  const geometry = useMemo(() => {
    const start = index * Math.PI / 6 + 0.018;
    const angle = Math.PI / 6 - 0.036;
    const closed = new RingGeometry(9, 9, 42, 1, start, angle);
    closed.morphAttributes.position = [new RingGeometry(9, R, 42, 1, start, angle).attributes.position];
    return closed;
  }, [index]);
  useEffect(() => () => geometry.dispose(), [geometry]);
  return <>
      <mesh args={[geometry]} morphTargetInfluences-0={open} rotation={[-Math.PI / 2, 0, 0]} position={[0, 0.04 + index * 0.002, 0]}>
        <meshBasicMaterial color={signColor(index)} transparent opacity={0.2 + 0.06 * Math.sin(time + index)} side={DoubleSide} blending={AdditiveBlending} depthWrite={false} />
      </mesh>
      <sprite position={lonToVec(index * 30 + 15, 50, 1.4)} scale={[5 * open, 5 * open, 1]}>
        <spriteMaterial map={glyphStrokeTexture(index, ZODIAC_SIGNATURES[index].strokes)} color={signColor(index)} transparent opacity={0.88 * open} depthWrite={false} />
      </sprite>
  </>;
};

// The camera orbits the chart; keep the colored sectors on their zodiac longitudes.
const Mandala: React.FC<{ time: number; progress: number }> = ({ time, progress }) => <group>
  {SIGN_GLYPHS.map((glyph, index) => <MandalaWedge key={glyph} index={index} time={time} open={smooth((progress - index * 0.025) / 0.28)} />)}
</group>;

const Orrery: React.FC<{ chart: FilmChartPayload; time: number; progress: number }> = ({ chart, time, progress }) => {
  const rings = [
    { radius: R, tilt: [0, 0, 0] as [number, number, number], spin: 0.012, color: "#a9bfff" },
    { radius: R * 0.72, tilt: [0.42, 0, 0.18] as [number, number, number], spin: -0.018, color: "#ffc0d5" },
    { radius: R * 1.18, tilt: [-0.28, 0, -0.12] as [number, number, number], spin: 0.009, color: "#e8d9b4" },
  ];
  return <group>
    {rings.map((ring, index) => <group key={index} rotation={[ring.tilt[0] * progress, time * ring.spin, ring.tilt[2] * progress]}>
      <mesh rotation={[Math.PI / 2, 0, 0]}><torusGeometry args={[ring.radius, 0.055, 6, 220]} /><meshBasicMaterial color={ring.color} transparent opacity={0.5} blending={AdditiveBlending} depthWrite={false} /></mesh>
      {Array.from({ length: index === 2 ? 27 : 12 }, (_, i) => <Glow key={i} pos={lonToVec((i * 360) / (index === 2 ? 27 : 12), ring.radius)} color={ring.color} size={index === 2 ? 1 : 1.5} opacity={0.68} />)}
    </group>)}
    {chart.bodies.map((body) => {
      const pos = bodyPos(body, chart);
      return pos ? <Glow key={body.id} pos={pos.clone().setY(2.3)} color={colorOf(body.planet)} size={2.3} opacity={0.85} /> : null;
    })}
  </group>;
};

const Horizon: React.FC<{ time: number; progress: number }> = ({ time, progress }) => <group>
  {SIGN_GLYPHS.map((glyph, index) => {
    const point = lonToVec(index * 30 + 15, R, 0);
    const height = 4 * smooth((progress - index * 0.025) / 0.3);
    return <group key={glyph}>
      <mesh position={[point.x, height / 2, point.z]} scale-y={height}>
        <cylinderGeometry args={[0.025, 0.025, 1, 6]} />
        <meshBasicMaterial color={signColor(index)} transparent opacity={0.56} blending={AdditiveBlending} depthWrite={false} />
      </mesh>
      <sprite position={[point.x, height + 1.8, point.z]} scale={[3, 3, 1]}>
        <spriteMaterial map={glyphStrokeTexture(index, ZODIAC_SIGNATURES[index].strokes)} color={signColor(index)} transparent opacity={height > 0.1 ? 0.92 : 0} depthWrite={false} />
      </sprite>
      <Glow pos={point.clone().setY(0.3)} color={signColor(index)} size={1.1 + 0.25 * Math.sin(time + index)} opacity={0.62} />
    </group>;
  })}
</group>;

const Tunnel: React.FC<{ time: number; progress: number }> = ({ time, progress }) => <group>
  {SIGN_GLYPHS.map((glyph, index) => {
    const angle = (index * 30 + 15) * Math.PI / 180;
    const point = lonToVec(index * 30 + 15, R * 0.9, 0);
    const radius = 6 * smooth((progress - index * 0.02) / 0.32);
    return <group key={glyph} position={point} rotation={[0, angle - Math.PI / 2 + time * 0.025, 0]}>
      <mesh><torusGeometry args={[radius, 0.045, 6, 72, Math.PI]} /><meshBasicMaterial color={signColor(index)} transparent opacity={0.68} blending={AdditiveBlending} depthWrite={false} /></mesh>
      <sprite position={[0, radius + 1.7, 0]} scale={[3, 3, 1]}><spriteMaterial map={glyphStrokeTexture(index, ZODIAC_SIGNATURES[index].strokes)} color={signColor(index)} transparent opacity={progress} depthWrite={false} /></sprite>
    </group>;
  })}
</group>;

const spiralLift = (longitude: number, progress: number) => ((longitude % 360) / 360) * 20 * progress;
const Spiral: React.FC<{ time: number; progress: number }> = ({ time, progress }) => {
  const points = useMemo(() => {
    const values: number[] = [];
    for (let degree = 0; degree < 360; degree++) {
      values.push(...lonToVec(degree, R, ((degree % 360) / 360) * 20).toArray());
      values.push(...lonToVec(degree + 1, R, (((degree + 1) % 360) / 360) * 20).toArray());
    }
    return values;
  }, []);
  return <group rotation={[0, time * 0.012, 0]} scale={[1, progress, 1]}>
    <LineSegments points={points} color="#bcd0ff" opacity={0.74} />
    {SIGN_GLYPHS.map((glyph, index) => {
      const longitude = index * 30 + 15;
      return <sprite key={glyph} position={lonToVec(longitude, R + 3, spiralLift(longitude, 1))} scale={[2.8, 2.8, 1]}>
        <spriteMaterial map={glyphStrokeTexture(index, ZODIAC_SIGNATURES[index].strokes)} color={signColor(index)} transparent opacity={0.94} depthWrite={false} />
      </sprite>;
    })}
  </group>;
};

const Constell: React.FC<{ chart: FilmChartPayload; time: number; progress: number }> = ({ chart, time, progress }) => {
  const span = 360 / 27;
  const points = useMemo(() => {
    const values: number[] = [];
    for (let index = 0; index < 27; index++) {
      values.push(...lonToVec(index * span + span / 2, R + 7).toArray());
      values.push(...lonToVec((index + 1) * span + span / 2, R + 7).toArray());
    }
    return values;
  }, [span]);
  const visible = Math.floor(27 * smooth(progress));
  const visiblePoints = useMemo(() => points.slice(0, visible * 6), [points, visible]);
  return <group rotation={[0, time * 0.009, 0]}>
    <LineSegments points={visiblePoints} color="#e8d9b4" opacity={0.42} />
    {Array.from({ length: visible }, (_, index) => <Glow key={index} pos={lonToVec(index * span + span / 2, R + 7)} color="#fff2d6" size={1.5 + 0.25 * Math.sin(time * 2 + index)} opacity={0.88} />)}
    {chart.bodies.map((body) => {
      const lon = bodyLongitude(body);
      if (lon === null) return null;
      const mansion = Math.floor(lon / span);
      return <Connection key={body.id} from={lonToVec(lon, R, 1.6)} to={lonToVec(mansion * span + span / 2, R + 7)} color={colorOf(body.planet)} opacity={0.45 * smooth((progress - 0.35) / 0.35)} />;
    })}
  </group>;
};

/** Six reusable chart-wheel patterns. Nakshatra constellations require Vedic chart data. */
export const WheelStyleLayer: React.FC<{
  chart: FilmChartPayload;
  target: FilmSceneTarget | null;
  beat: SceneBeat;
  time: number;
  reduced?: boolean;
}> = ({ chart, target, beat, time, reduced = false }) => {
  const style = wheelStyleFor(chart, target, beat);
  const [startedAt, setStartedAt] = useState(time);
  useEffect(() => { setStartedAt(time); }, [style, target?.id, beat]);
  if (!style || (style === "constell" && chart.mode !== "vedic")) return null;
  const progress = reduced ? 1 : smooth((time - startedAt) / 0.9);
  switch (style) {
    case "mandala": return <Mandala time={time} progress={progress} />;
    case "orrery": return <Orrery chart={chart} time={time} progress={progress} />;
    case "horizon": return <Horizon time={time} progress={progress} />;
    case "tunnel": return <Tunnel time={time} progress={progress} />;
    case "spiral": return <Spiral time={time} progress={progress} />;
    case "constell": return <Constell chart={chart} time={time} progress={progress} />;
  }
};
