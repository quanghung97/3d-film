import { useEffect, useState } from "react";
import { AdditiveBlending, Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "../../interactive/src/chart";
import { bodyPos } from "../lib/astro";
import { glowTexture, labelTexture, ringTexture, streakTexture } from "../lib/textures";
import { englishPlanetName } from "./config";

type Body = FilmChartPayload["bodies"][number] & {
  motion?: string;
  status?: string;
  statusCategory?: string;
  isCombust?: boolean;
  combustType?: string | null;
  sunDistance?: number;
};
export type DignityKind = "debilitated" | "exalted" | "own" | "combust" | "cazimi";
type SceneBeat = "overview" | "opening" | "entry" | "wide" | "macro" | "macro-sun" | "aspect" | "closing" | "manual";

const contains = (value: string | undefined, pattern: RegExp) => !!value && pattern.test(value.trim().toLowerCase());

/** Only explicit planetary dignity labels produce a dignity effect; generic strong/weak categories stay neutral. */
export const dignityKindsFor = (source: FilmChartPayload["bodies"][number]): DignityKind[] => {
  const body = source as Body;
  const result: DignityKind[] = [];
  if (contains(body.status, /debilitat/)) result.push("debilitated");
  if (contains(body.status, /exalt/)) result.push("exalted");
  if (contains(body.status, /\bown\b|own sign/)) result.push("own");
  const combust = body.isCombust === true || !!body.combustType;
  if (combust && contains(body.combustType ?? undefined, /cazimi/)) result.push("cazimi");
  else if (combust) result.push("combust");
  return result;
};

export const isRetrograde = (source: FilmChartPayload["bodies"][number]) =>
  contains((source as Body).motion, /^(r|retrograde)$/);

const LABELS: Record<DignityKind, { en: string; color: string }> = {
  debilitated: { en: "DEBILITATED", color: "#adc8e8" },
  exalted: { en: "EXALTED", color: "#ffd88a" },
  own: { en: "OWN SIGN", color: "#d9e4f5" },
  combust: { en: "COMBUST", color: "#ffe7c2" },
  cazimi: { en: "CAZIMI", color: "#fff3d6" },
};

const Sprite: React.FC<{ map: ReturnType<typeof glowTexture>; pos: Vector3; size: number | [number, number]; color: string; opacity: number; rotation?: number; visible?: boolean; foreground?: boolean }> = ({ map, pos, size, color, opacity, rotation = 0, visible = true, foreground = false }) => (
  <sprite position={pos} visible={visible} renderOrder={foreground ? 0 : -1} scale={Array.isArray(size) ? [size[0], size[1], 1] : [size, size, 1]}>
    <spriteMaterial map={map} color={color} transparent={foreground} opacity={Math.max(0, opacity)} blending={AdditiveBlending} depthWrite={false} rotation={rotation} />
  </sprite>
);

const BodyStatus: React.FC<{
  body: FilmChartPayload["bodies"][number];
  chart: FilmChartPayload;
  time: number;
  camPos: Vector3;
  family: string;
  progress: number;
  showLabels: boolean;
}> = ({ body: source, chart, time, camPos, family, progress, showLabels }) => {
  const body = source as Body;
  const pos = bodyPos(body, chart);
  if (!pos) return null;
  const radius = body.planet.toLowerCase() === "sun" ? 1.35 : 0.8;
  const toCam = camPos.clone().sub(pos).normalize();
  const front = pos.clone().addScaledVector(toCam, radius * 1.05);
  const back = pos.clone().addScaledVector(toCam, -radius * 0.45);
  const kinds = dignityKindsFor(body);
  const retrograde = isRetrograde(body);
  const sun = chart.bodies.find((candidate) => candidate.planet.trim().toLowerCase() === "sun");
  const sunPos = sun ? bodyPos(sun, chart) : null;
  const side = sunPos ? sunPos.clone().sub(pos).setY(0).normalize() : toCam.clone().setY(0).normalize();
  const blaze = front.clone().addScaledVector(side, radius * 1.25);
  const retroLabel = labelTexture("RETROGRADE", family);

  return <group>
    {kinds.map((kind) => {
      const info = LABELS[kind];
      const label = labelTexture(`${englishPlanetName(body.planet)} · ${info.en}`, family);
      if (kind === "debilitated") return <group key={kind}>
        <Sprite map={streakTexture()} pos={front} size={[radius * 0.3, radius * 5.4]} color={info.color} opacity={0.62 * progress} rotation={time * 0.12} />
        <Sprite map={label} pos={front.clone().addScaledVector(toCam, radius * 0.2)} size={[radius * 17, radius * 2.2]} color={info.color} opacity={0.88 * progress} visible={showLabels} foreground />
      </group>;
      if (kind === "exalted") return <group key={kind}>
        <Sprite map={glowTexture()} pos={back} size={radius * 5.5} color={info.color} opacity={0.6 * progress} />
        <Sprite map={ringTexture()} pos={front} size={radius * (2.6 + progress)} color={info.color} opacity={0.92 * progress} />
        <Sprite map={ringTexture()} pos={front} size={radius * (3.4 + progress * 1.8)} color={info.color} opacity={0.56 * progress} rotation={time * 0.2} />
        <Sprite map={label} pos={front.clone().addScaledVector(toCam, radius * 0.35)} size={[radius * 14, radius * 1.8]} color={info.color} opacity={0.88 * progress} visible={showLabels} foreground />
      </group>;
      if (kind === "own") return <group key={kind}>
        <Sprite map={ringTexture()} pos={front} size={radius * 3.1} color={info.color} opacity={0.82 * progress} />
        <Sprite map={glowTexture()} pos={back} size={radius * 3.6} color={info.color} opacity={0.22 * progress} />
        <Sprite map={label} pos={front.clone().addScaledVector(toCam, radius * 0.35)} size={[radius * 13, radius * 1.8]} color={info.color} opacity={0.88 * progress} visible={showLabels} foreground />
      </group>;
      if (kind === "combust") return <group key={kind}>
        <Sprite map={glowTexture()} pos={blaze} size={radius * 7} color={info.color} opacity={0.84 * progress} />
        <Sprite map={glowTexture()} pos={blaze} size={radius * 2.4} color="#ffffff" opacity={0.9 * progress} />
        <Sprite map={streakTexture()} pos={blaze} size={[radius * 12, radius * 0.26]} color={info.color} opacity={0.58 * progress} />
        <Sprite map={label} pos={front.clone().addScaledVector(toCam, radius * 0.55)} size={[radius * 16, radius * 2]} color={info.color} opacity={0.9 * progress} visible={showLabels} foreground />
      </group>;
      return <group key={kind}>
        <Sprite map={glowTexture()} pos={back} size={radius * 13} color="#ffcf7a" opacity={0.92 * progress} />
        <Sprite map={glowTexture()} pos={back} size={radius * 6} color="#fff6e0" opacity={progress} />
        {[0, 0.52, 1.04, 1.56].map((angle) => <Sprite key={angle} map={streakTexture()} pos={front} size={[radius * 11, radius * 0.34]} color="#fff0c8" opacity={0.58 * progress} rotation={angle} />)}
        <Sprite map={label} pos={front.clone().addScaledVector(toCam, radius * 0.55)} size={[radius * 10, radius * 1.8]} color={info.color} opacity={0.96 * progress} visible={showLabels} foreground />
      </group>;
    })}
    {retrograde && <group>
      <Sprite map={ringTexture()} pos={front} size={radius * 4.6} color="#b9b1ff" opacity={0.78 * progress} rotation={-time * 0.28} />
      <Sprite map={streakTexture()} pos={front} size={[radius * 8, radius * 0.28]} color="#c6baff" opacity={0.62 * progress} rotation={-0.38} />
      <Sprite map={retroLabel} pos={front.clone().addScaledVector(toCam, radius * 0.48)} size={[radius * 13, radius * 1.8]} color="#d5cbff" opacity={0.9 * progress} visible={showLabels} foreground />
    </group>}
  </group>;
};

const focusedBody = (chart: FilmChartPayload, target: FilmSceneTarget | null) => {
  if (!target) return null;
  const bodyId = target.bodyId ?? (target.kind === "body" ? target.id : undefined);
  if (bodyId) return chart.bodies.find((body) => body.id === bodyId) ?? null;
  if (target.kind === "period") {
    const period = chart.lifePeriods?.find((entry) => entry.planet === target.id);
    return chart.bodies.find((body) => body.planet === period?.planet) ?? null;
  }
  return null;
};

/** Close-up overlays use only explicit chart dignity and motion metadata. */
export const DignityLayer: React.FC<{
  chart: FilmChartPayload;
  target: FilmSceneTarget | null;
  beat: SceneBeat;
  time: number;
  camPos: Vector3;
  family: string;
  reduced?: boolean;
}> = ({ chart, target, beat, time, camPos, family, reduced = false }) => {
  const body = focusedBody(chart, target);
  const active = beat === "macro" || beat === "macro-sun" || beat === "manual";
  const [startedAt, setStartedAt] = useState(time);
  useEffect(() => { setStartedAt(time); }, [target?.id, beat]);
  if (!active || !body || (!dignityKindsFor(body).length && !isRetrograde(body))) return null;
  const progress = reduced ? 1 : Math.max(0, Math.min(1, (time - startedAt) / 0.65));
  const showLabels = beat !== "macro" && beat !== "macro-sun";
  return <BodyStatus body={body} chart={chart} time={time} camPos={camPos} family={family} progress={progress} showLabels={showLabels} />;
};
