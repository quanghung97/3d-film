import { useEffect, useMemo, useRef, useState } from "react";
import { useFrame, useThree } from "@react-three/fiber";
import { AdditiveBlending, Group, PerspectiveCamera, Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "../../interactive/src/chart";
import { PORTRAIT } from "../../interactive/src/layout";
import { colorOf, englishPlanetName } from "./config";
import { glowTexture, labelTexture } from "../lib/textures";

type Period = NonNullable<FilmChartPayload["lifePeriods"]>[number];
type TimelinePeriod = Period & { path: string; from: number; to: number };
const clamp = (value: number) => Math.max(0, Math.min(1, value));
const millis = (date: string) => Date.parse(`${date}T00:00:00Z`);
const majorPeriods = (periods: Period[]): TimelinePeriod[] => periods.flatMap((period, index) => {
  const path = `${index + 1}`;
  const from = millis(period.start), to = millis(period.end);
  return Number.isFinite(from) && Number.isFinite(to) && to > from ? [{ ...period, path, from, to }] : [];
});

const currentPeriod = (periods: TimelinePeriod[], target: FilmSceneTarget) => periods.find((period) => period.path === target.id) ?? null;

const Segment: React.FC<{
  period: TimelinePeriod;
  x0: number;
  x1: number;
  min: number;
  max: number;
  y: number;
  active: boolean;
  progress: number;
  family: string;
}> = ({ period, x0, x1, min, max, y, active, progress, family }) => {
  const start = x0 + (period.from - min) / (max - min) * (x1 - x0);
  const end = x0 + (period.to - min) / (max - min) * (x1 - x0);
  const width = Math.max(0.012, end - start);
  const color = colorOf(period.planet);
  const title = `${englishPlanetName(period.planet)} · ${new Date(period.from).getUTCFullYear()}–${new Date(period.to).getUTCFullYear()}`;
  const label = useMemo(() => labelTexture(title, family), [title, family]);
  return <group>
    <mesh position={[start + width / 2, y, 0]} renderOrder={20}>
      <planeGeometry args={[width, active ? 0.034 : 0.02]} />
      <meshBasicMaterial color={active ? "#ffe0a6" : color} transparent opacity={(active ? 0.9 : 0.4) * progress} blending={AdditiveBlending} depthTest={false} depthWrite={false} />
    </mesh>
    <sprite position={[start + width / 2, y + 0.052, 0]} scale={[Math.max(0.05, width * 0.9), 0.055, 1]} renderOrder={21}>
      <spriteMaterial map={label} color={active ? "#fff7e8" : "#c6d0e5"} transparent opacity={(active ? 0.94 : 0.65) * progress} depthTest={false} depthWrite={false} />
    </sprite>
    <sprite position={[start, y, 0]} scale={[0.018, 0.018, 1]} renderOrder={22}>
      <spriteMaterial map={glowTexture()} color={color} transparent opacity={0.72 * progress} blending={AdditiveBlending} depthTest={false} depthWrite={false} />
    </sprite>
    {active && <sprite position={[start + width * 0.5, y, 0]} scale={[0.06, 0.06, 1]} renderOrder={23}>
      <spriteMaterial map={glowTexture()} color="#fff0cf" transparent opacity={0.9 * progress} blending={AdditiveBlending} depthTest={false} depthWrite={false} />
    </sprite>}
  </group>;
};

/** A life-chapter rail built from the supplied period date ranges and active period path. */
export const LifeLineLayer: React.FC<{
  chart: FilmChartPayload;
  target: FilmSceneTarget | null;
  time: number;
  family: string;
  reduced?: boolean;
}> = ({ chart, target, time, family, reduced = false }) => {
  const root = useRef<Group>(null);
  const camera = useThree((state) => state.camera) as PerspectiveCamera;
  const allPeriods = useMemo(() => majorPeriods(chart.lifePeriods ?? []), [chart]);
  const forward = useMemo(() => new Vector3(), []);
  const roots = allPeriods;
  const selected = target?.kind === "period" ? currentPeriod(allPeriods, target) : null;
  const start = roots.length ? Math.min(...roots.map((period) => period.from)) : 0;
  const end = roots.length ? Math.max(...roots.map((period) => period.to)) : 0;
  const reference = millis(chart.referenceDate);
  const [startedAt, setStartedAt] = useState(time);
  useEffect(() => { setStartedAt(time); }, [target?.id]);
  useFrame(() => {
    if (!root.current) return;
    const distance = 40;
    camera.getWorldDirection(forward);
    root.current.position.copy(camera.position).addScaledVector(forward, distance);
    root.current.quaternion.copy(camera.quaternion);
    const halfHeight = distance * Math.tan((camera.fov * Math.PI) / 360);
    root.current.scale.set(halfHeight * camera.aspect, halfHeight, 1);
  });
  if (target?.kind !== "period" || !selected || !roots.length || end <= start) return null;
  const progress = reduced ? 1 : clamp((time - startedAt) / 0.65);
  const selectedPath = selected.path;
  const current = Number.isFinite(reference) && reference >= start && reference <= end;
  const currentX = -0.88 + (reference - start) / (end - start) * 1.76;
  const title = "LIFE CHAPTERS";
  const titleMap = useMemo(() => labelTexture(title, family), [title, family]);
  const titleY = PORTRAIT ? 0.5 : -0.34;
  const rootY = PORTRAIT ? 0.34 : -0.48;
  return <group ref={root}>
    <sprite position={[0, titleY, 0]} scale={[0.62, 0.065, 1]} renderOrder={19}>
      <spriteMaterial map={titleMap} color="#e4d9c8" transparent opacity={0.8 * progress} depthTest={false} depthWrite={false} />
    </sprite>
    <mesh position={[0, rootY, 0]} renderOrder={19}>
      <planeGeometry args={[1.76, 0.018]} />
      <meshBasicMaterial color="#73809a" transparent opacity={0.5 * progress} depthTest={false} depthWrite={false} />
    </mesh>
    {roots.map((period) => <Segment
      key={period.path}
      period={period}
      x0={-0.88}
      x1={0.88}
      min={start}
      max={end}
      y={rootY}
      active={selectedPath === period.path}
      progress={progress}
      family={family}
    />)}
    {current && <group position={[currentX, rootY, 0]} renderOrder={24}>
      <mesh><planeGeometry args={[0.006, 0.09]} /><meshBasicMaterial color="#ffffff" transparent opacity={0.85 * progress} depthTest={false} depthWrite={false} /></mesh>
      <sprite position={[0, 0.055, 0]} scale={[0.06, 0.06, 1]}>
        <spriteMaterial map={glowTexture()} color="#fff0cf" transparent opacity={0.9 * progress} blending={AdditiveBlending} depthTest={false} depthWrite={false} />
      </sprite>
      <sprite position={[0, 0.095, 0]} scale={[0.09, 0.04, 1]}>
        <spriteMaterial map={labelTexture("NOW", family)} color="#fff0cf" transparent opacity={0.92 * progress} depthTest={false} depthWrite={false} />
      </sprite>
    </group>}
  </group>;
};
