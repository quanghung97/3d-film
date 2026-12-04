import { useLayoutEffect, useMemo, useRef } from "react";
import { AdditiveBlending, CatmullRomCurve3, DoubleSide, TubeGeometry, Vector3, type Texture } from "three";
import { LIFT, R, lonToVec } from "../../src/lib/astro";
import { glowTexture } from "../../src/lib/textures";
import { signedSeparation, upcomingCombustOrb, type UpcomingStage } from "./upcoming-direction";
import { C } from "./store";
import { upcoming } from "./film-upcoming";
import type { SkySample } from "./sky-timeline";

const GOLD = "#ffd89a";
const CYAN = "#8ad9ff";
const VIOLET = "#c2a3ff";
const CENTER = new Vector3();
const PATH_SEGMENTS = 72;
const PATH_SIDES = 6;
const arcPoints = (from: number, span: number, radius: number, height = LIFT) =>
  Array.from({ length: 17 }, (_, index) => lonToVec(from + span * index / 16, radius, height));

function Halo({ at, size, color, opacity }: { at: Vector3; size: number; color: string; opacity: number }) {
  return <sprite position={at} scale={[size, size, 1]}>
    <spriteMaterial map={glowTexture()} color={color} transparent opacity={opacity} blending={AdditiveBlending} depthWrite={false} toneMapped={false} />
  </sprite>;
}

function LightPath({ points, color, reveal = 1, opacity = 0.8, width = 0.095, head = false }: {
  points: Vector3[]; color: string; reveal?: number; opacity?: number; width?: number; head?: boolean;
}) {
  const tube = useRef<TubeGeometry>(null);
  const curve = useMemo(() => new CatmullRomCurve3(points), [points]);
  useLayoutEffect(() => {
    tube.current?.setDrawRange(0, Math.floor(reveal * PATH_SEGMENTS) * PATH_SIDES * 6);
  }, [curve, reveal]);
  return <>
    <mesh>
      <tubeGeometry ref={tube} args={[curve, PATH_SEGMENTS, width, PATH_SIDES, false]} />
      <meshBasicMaterial color={color} transparent opacity={opacity} blending={AdditiveBlending} depthWrite={false} toneMapped={false} />
    </mesh>
    {head && reveal > 0.01 && <Halo at={curve.getPointAt(reveal)} size={4.4} color={color} opacity={0.78 * opacity} />}
  </>;
}

function IngressBoundary({ edge, crossing }: { edge: NonNullable<UpcomingStage["edge"]>; crossing: boolean }) {
  const [oldSign, newSign, divider] = useMemo(() => [
    arcPoints(edge.from * 30 + 1, 28, R + 2.9, 0.45),
    arcPoints(edge.to * 30 + 1, 28, R + 2.9, 0.45),
    [lonToVec(edge.longitude, R - 17, 0.6), lonToVec(edge.longitude, R + 13, 0.6)],
  ], [edge]);
  return <>
    <LightPath points={oldSign} color={CYAN} opacity={crossing ? 0.74 : 0.42} />
    <LightPath points={newSign} color={GOLD} opacity={crossing ? 0.94 : 0.65} />
    <LightPath points={divider} color={GOLD} opacity={0.82} width={0.14} />
    <Halo at={lonToVec(edge.longitude, R + 2.9, 0.65)} color={GOLD} opacity={0.65} size={6} />
  </>;
}

function StationTrace({ stage, motion, progress }: { stage: UpcomingStage; motion: readonly [SkySample, SkySample, SkySample] | null; progress: number }) {
  const [ticks, paths, station] = useMemo(() => {
    const longitude = stage.primary.longitude;
    const ticks = [-2, -1, 0, 1, 2].map((degree) =>
      [lonToVec(longitude + degree, R + 1.2, 0.5), lonToVec(longitude + degree, R + (degree === 0 ? 5.4 : 3.4), 0.5)]);
    const before = motion?.[0].bodies.find(({ planet }) => planet === stage.primary.id);
    const after = motion?.[2].bodies.find(({ planet }) => planet === stage.primary.id);
    const start = before ? signedSeparation(longitude, before.longitudeDeg) : 0;
    const end = after ? signedSeparation(longitude, after.longitudeDeg) : 0;
    // Give the tiny angular reversal a legible trace outside the exact orbit.
    const zoom = Math.max(1, 3.6 / Math.max(Math.abs(start), Math.abs(end), 0.001));
    const paths = [
      Math.abs(start) > 0.0001 ? arcPoints(longitude + start * zoom, -start * zoom, R + 5.9, 0.75) : null,
      Math.abs(end) > 0.0001 ? arcPoints(longitude, end * zoom, R + 6.9, 0.75) : null,
    ];
    return [ticks, paths, lonToVec(longitude, R + 5.35, 0.5)] as const;
  }, [stage, motion]);
  const retrograde = stage.family === "station-retrograde";
  return <>
    {ticks.map((points, i) => <LightPath key={i} points={points} color={i === 2 ? GOLD : CYAN} opacity={i === 2 ? 0.87 : 0.45} width={i === 2 ? 0.1 : 0.042} />)}
    <Halo at={station} color={GOLD} size={3.1} opacity={0.77} />
    {paths[0] && <LightPath points={paths[0]} color={retrograde ? CYAN : VIOLET} width={0.12} reveal={Math.min(1, progress * 2)} head={progress <= 0.5} />}
    {paths[1] && <LightPath points={paths[1]} color={retrograde ? VIOLET : CYAN} width={0.12} reveal={Math.max(0, progress * 2 - 1)} head={progress > 0.5} />}
  </>;
}

/** Combustion tracks the separation in longitude on the wheel. */
function CombustBand({ stage, sample }: { stage: UpcomingStage; sample: SkySample }) {
  const body = sample.bodies.find(({ planet }) => planet === stage.primary.id);
  const sun = sample.bodies.find(({ planet }) => planet === "Sun");
  const card = upcoming.card;
  const orb = card && upcomingCombustOrb(card, body?.longitudeSpeedDegPerDay);
  const band = useMemo(() => orb && arcPoints(-orb, orb * 2, R - 3.35, 0.7), [orb]);
  const edges = useMemo(() => orb ? [-orb, orb].map((angle) => [lonToVec(angle, R - 6, 0.7), lonToVec(angle, R - 0.4, 0.7)]) : [], [orb]);
  if (!body || !sun) return null;
  const relative = signedSeparation(sun.longitudeDeg, body.longitudeDeg);
  const inside = orb !== undefined && Math.abs(relative) <= orb;
  return <group rotation-y={sun.longitudeDeg * Math.PI / 180}>
    {band && <LightPath points={band} color={GOLD} opacity={inside ? 0.93 : 0.48} width={0.14} />}
    {edges.map((points, i) => <LightPath key={i} points={points} color="#ffdf9f" opacity={0.75} />)}
    <Halo at={lonToVec(relative, R - 3.35, 0.7)} color={inside ? GOLD : CYAN} opacity={0.78} size={4.4} />
  </group>;
}

function LunarAxis({ stage, earth }: { stage: UpcomingStage; earth?: Texture }) {
  const points = useMemo(() => stage.sun && stage.moon
    ? stage.family === "new-moon" || stage.family === "solar-eclipse"
      ? [CENTER, stage.sun.point] : [stage.sun.point, CENTER, stage.moon.point]
    : null, [stage]);
  if (!points) return null;
  return <>
    <LightPath points={points} color="#bddeff" opacity={0.48} width={0.087} />
    <mesh>
      <sphereGeometry args={[1.22, 32, 24]} />
      <meshBasicMaterial map={earth} color={earth ? "#b4d2ff" : "#468bd0"} />
    </mesh>
    <Halo at={CENTER} color="#7aa9ff" opacity={0.48} size={5.2} />
  </>;
}

export function UpcomingSceneEffects({ scene, tex }: { scene: NonNullable<typeof C.upcomingScene>; tex: Record<string, unknown> }) {
  const { stage, direction, motion, motionProgress, sample } = scene;
  const { arc, edge } = stage;
  return <>
    {arc && direction.linkProgress > 0 && <LightPath points={arc} color={GOLD} reveal={direction.linkProgress} width={0.27}
      opacity={stage.phase === "exit" ? 0.54 : stage.phase === "entry" ? 0.75 : 0.92} head={!C.reduced} />}
    {edge && <IngressBoundary edge={edge} crossing={direction.shot === "ingress-crossing"} />}
    {direction.orbitPath && <StationTrace stage={stage} motion={motion} progress={motionProgress} />}
    {direction.showAxis && (stage.family === "combust-entry" || stage.family === "combust-exit")
      && <CombustBand stage={stage} sample={sample} />}
    {direction.showAxis && ["new-moon", "full-moon", "solar-eclipse", "lunar-eclipse"].includes(stage.family)
      && <LunarAxis stage={stage} earth={tex.earth as Texture | undefined} />}
  </>;
}

const moonVertex = /* glsl */ `
varying vec2 vUv;
varying vec3 vDirection;
void main() {
  vUv = uv;
  vDirection = normalize(mat3(modelMatrix) * normal);
  gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
}`;

const moonFragment = /* glsl */ `
uniform sampler2D surface;
uniform vec3 sunDirection;
uniform int shadow;
varying vec2 vUv;
varying vec3 vDirection;
void main() {
  vec3 direction = normalize(vDirection);
  vec3 rock = texture2D(surface, vUv).rgb;
  float day = smoothstep(-0.09, 0.93, dot(direction, sunDirection));
  vec3 light = vec3(0.075, 0.09, 0.13) + vec3(1.02, 0.99, 0.91) * day;
  if (shadow == 1) light = mix(light, vec3(0.65, 0.14, 0.05), 0.94);
  if (shadow == 2) {
    float edge = smoothstep(0.06, 0.52, length(direction.xy - vec2(0.58, 0.16)));
    light = mix(vec3(0.39, 0.071, 0.026), light, edge);
  }
  gl_FragColor = vec4(rock * light, 1.0);
  #include <tonemapping_fragment>
  #include <colorspace_fragment>
}`;

export function PhaseMoon({ at, radius, texture, sunDirection, shadow = 0 }: {
  at: Vector3; radius: number; texture: Texture; sunDirection: Vector3; shadow?: number;
}) {
  const uniforms = useMemo(() => ({
    surface: { value: texture }, sunDirection: { value: sunDirection }, shadow: { value: shadow },
  }), [texture, sunDirection, shadow]);
  return <mesh position={at} rotation={[0.05, -0.3, 0.14]}>
    <sphereGeometry args={[radius, 64, 44]} />
    <shaderMaterial key={shadow} uniforms={uniforms} vertexShader={moonVertex} fragmentShader={moonFragment} />
  </mesh>;
}

/** The chart gives way to a schematic of the recorded maximum. */
export function EclipseMaximum({ stage, tex }: { stage: UpcomingStage; tex: Record<string, unknown> }) {
  const solar = stage.family === "solar-eclipse";
  const subtype = stage.eclipseSubtype;
  const moon = tex.moon as Texture;
  const sun = tex.sun as Texture;
  const sunCenter = useMemo(() => new Vector3(0, 0.25, -3.4), []);
  const face = useMemo(() => new Vector3(0.16, 0.08, 1).normalize(), []);
  const annular = subtype === "Annular";
  const partial = subtype === "Partial";
  const occultingRadius = annular ? 2.27 : subtype === "Hybrid" ? 2.69 : 2.94;
  const disc = useMemo(() => new Vector3(partial ? 1.74 : 0, partial ? 0.78 : 0.25, 0), [partial]);
  const corona = useMemo(() => {
    if (!solar) return null;
    return arcPoints(0, 360, 3.31, 0).map(({ x, z }) => new Vector3(x, 0.25 - z, -3.32));
  }, [solar]);
  if (!solar) return <>
    <Halo at={CENTER} color="#ba4e37" opacity={0.31} size={9.0} />
    <Halo at={CENTER} color="#7b5daa" opacity={0.18} size={14} />
    <PhaseMoon at={CENTER} radius={3.05} texture={moon} sunDirection={face} shadow={partial ? 2 : 1} />
  </>;
  return <>
    <Halo at={sunCenter} color="#fc7d44" opacity={0.45} size={12.5} />
    <Halo at={sunCenter} color="#ffd7a5" opacity={0.64} size={8.1} />
    <mesh position={sunCenter} rotation={[0.2, 0.33, 0.05]}>
      <sphereGeometry args={[3.25, 64, 44]} />
      <meshBasicMaterial map={sun} color="#ffdeb0" toneMapped={false} />
    </mesh>
    <mesh position={[0, 0.25, -3.23]}>
      <ringGeometry args={[3.21, 3.41, 96]} />
      <meshBasicMaterial color={annular ? "#ff9f55" : "#ffe6bd"} transparent opacity={0.76}
        side={DoubleSide} blending={AdditiveBlending} depthWrite={false} toneMapped={false} />
    </mesh>
    {!annular && !partial && <mesh position={[0, 0.25, -3.19]}>
      <ringGeometry args={[3.54, 3.79, 96]} />
      <meshBasicMaterial color="#ffeccf" transparent opacity={0.43} side={DoubleSide}
        blending={AdditiveBlending} depthWrite={false} toneMapped={false} />
    </mesh>}
    {corona && <LightPath points={corona} color="#ffebcc" width={0.07} opacity={0.78} />}
    <mesh position={disc}>
      <sphereGeometry args={[occultingRadius, 64, 44]} />
      <meshBasicMaterial color="#070812" toneMapped={false} />
    </mesh>
  </>;
}
