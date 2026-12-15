import { useEffect, useMemo, useState } from "react";
import { AdditiveBlending, Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "../../interactive/src/chart";
import { ascendantLongitude, bodyLongitude, bodyPos, englishSignName, lonToVec } from "../lib/astro";
import { glowTexture, labelTexture } from "../lib/textures";
import { colorOf, englishPlanetName, planetKey } from "./config";

type SceneBeat = "overview" | "opening" | "entry" | "wide" | "macro" | "macro-sun" | "aspect" | "closing" | "manual";
type Pillar = { id: string; name: string; sign: string; degree?: string; pos: Vector3; color: string };
const PRIORITY = ["Sun", "Moon", "Mercury", "Venus", "Mars", "Jupiter", "Saturn", "North Node", "South Node", "Uranus", "Neptune", "Pluto"];
const clamp = (value: number) => Math.max(0, Math.min(1, value));
const smooth = (value: number) => { const t = clamp(value); return t * t * (3 - 2 * t); };

export const chartPillars = (chart: FilmChartPayload): Pillar[] => {
  const bodies = [...chart.bodies].sort((a, b) => {
    const left = PRIORITY.indexOf(planetKey(a.planet)), right = PRIORITY.indexOf(planetKey(b.planet));
    return (left < 0 ? PRIORITY.length : left) - (right < 0 ? PRIORITY.length : right);
  });
  const anchors: Pillar[] = [];
  const ascendant = chart.birthTimeVerified && chart.ascendant ? chart.ascendant : undefined;
  const ascLon = ascendant ? ascendantLongitude(chart) : null;
  if (ascendant && ascLon !== null) {
    anchors.push({
      id: "ascendant",
      name: "ASCENDANT",
      sign: englishSignName(ascendant.sign),
      degree: ascendant.degree,
      pos: lonToVec(ascLon, 48, 1.6),
      color: "#8fd8ff",
    });
  }
  for (const body of bodies) {
    if (anchors.length >= 3) break;
    const position = bodyPos(body, chart);
    if (!position || anchors.some((anchor) => anchor.id === body.id)) continue;
    anchors.push({ id: body.id, name: englishPlanetName(body.planet), sign: englishSignName(body.sign), degree: body.degree, pos: position, color: colorOf(body.planet) });
  }
  return anchors;
};

export const pillarLabelTexture = (pillar: Pillar, family: string) =>
  labelTexture(`${pillar.name} · ${pillar.sign.toUpperCase()}${pillar.degree ? ` · ${pillar.degree}` : ""}`, family);

const PillarLight: React.FC<{ pillar: Pillar; index: number; active: boolean; time: number; family: string; progress: number }> = ({ pillar, index, active, time, family, progress }) => {
  const height = 9 + index * 2.4;
  const rise = smooth((progress - index * 0.22) / 0.42);
  const opacity = rise * (active ? 1 : 0.62);
  const label = useMemo(() => pillarLabelTexture(pillar, family), [pillar, family]);
  const column = useMemo(() => new Vector3(pillar.pos.x, pillar.pos.y + (height * rise) / 2, pillar.pos.z), [pillar.pos.x, pillar.pos.y, pillar.pos.z, height, rise]);
  const crown = useMemo(() => pillar.pos.clone().add(new Vector3(0, height * rise, 0)), [pillar.pos.x, pillar.pos.y, pillar.pos.z, height, rise]);
  return <group>
    <mesh position={column} scale-y={height * rise}>
      <cylinderGeometry args={[0.025, 0.018, 1, 6]} />
      <meshBasicMaterial color={pillar.color} transparent opacity={0.48 * opacity} blending={AdditiveBlending} depthWrite={false} />
    </mesh>
    <sprite position={pillar.pos} scale={[active ? 5.6 : 4.2, active ? 5.6 : 4.2, 1]}>
      <spriteMaterial map={glowTexture()} color={pillar.color} transparent opacity={(0.52 + 0.12 * Math.sin(time * 2 + index)) * opacity} blending={AdditiveBlending} depthWrite={false} />
    </sprite>
    <sprite position={[crown.x, crown.y + 1.8, crown.z]} scale={[18, 2.25, 1]}>
      <spriteMaterial map={label} color={active ? "#ffffff" : "#d7dced"} transparent opacity={0.92 * opacity} depthWrite={false} />
    </sprite>
  </group>;
};

/** A chart-specific three-placement montage using only supplied planetary and Ascendant positions. */
export const Pillars: React.FC<{
  chart: FilmChartPayload;
  target: FilmSceneTarget | null;
  beat: SceneBeat;
  time: number;
  family: string;
  reduced?: boolean;
}> = ({ chart, target, beat, time, family, reduced = false }) => {
  const anchors = useMemo(() => chartPillars(chart), [chart]);
  const [startedAt, setStartedAt] = useState(time);
  useEffect(() => { setStartedAt(time); }, [target?.id, beat]);
  if (beat !== "wide" || !target || !["overview", "body"].includes(target.kind) || !anchors.length) return null;
  const progress = reduced ? 1 : smooth((time - startedAt) / 0.9);
  const selectedId = target.bodyId ?? (target.kind === "body" ? target.id : null);
  return <group>
    {anchors.map((pillar, index) => <PillarLight
      key={pillar.id}
      pillar={pillar}
      index={index}
      active={!selectedId || pillar.id === selectedId}
      time={time}
      family={family}
      progress={progress}
    />)}
  </group>;
};
