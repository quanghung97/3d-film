import { useFrame, useThree } from "@react-three/fiber";
import { useEffect, useLayoutEffect, useMemo, useRef, useState } from "react";
import { AdditiveBlending, DoubleSide, Matrix4, Quaternion, type BufferGeometry, type Texture, Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "./chart";
import { C, useTick } from "./store";
import { W } from "./layout";
import { step } from "./engine";
import { Orbit, setCamera, type FilmCam } from "./cam";
import { FilmClosingScene, FilmOpeningScene } from "./FilmOpening";
import { BODY_RADII, R, bodyLongitude, bodyPos, ascendantLongitude, houseMid, lonToVec } from "../../src/lib/astro";
import { ZodiacRing, Bokeh } from "../../src/fullfilm/ZodiacRing";
import { Nakshatra, nakAnchor } from "../../src/fullfilm/Nakshatra";
import { colorOf, planetKey, type Link } from "../../src/fullfilm/config";
import { AspectDanceLayer, AspectLinks, curveFor } from "../../src/fullfilm/Links";
import { DignityLayer } from "../../src/fullfilm/Dignity";
import { LifeLineLayer } from "../../src/fullfilm/LifeLine";
import { Pillars } from "../../src/fullfilm/Pillars";
import { WheelStyleLayer } from "../../src/fullfilm/WheelStyles";
import { SkySphere, spaceSkyMatrix } from "../../src/opening/SkySphere";
import { glowTexture } from "../../src/lib/textures";
import { mono } from "../../src/lib/fonts";
import { focusPointForTarget } from "./project";
import { PlanetModelInstance, usePlanetModel } from "./PlanetModel";
import { NakshatraRelicRing } from "./NakshatraRelicRing";
import { StellarParticles, createLineGlitter } from "../../src/fullfilm/StellarParticles";

const SKY = spaceSkyMatrix();
const UP = new Vector3(0, 1, 0);
const TEXTURES: Record<string, string> = {
  Sun: "sun", Moon: "moon", Mercury: "mercury", Venus: "venus", Mars: "mars", Jupiter: "jupiter",
  Saturn: "saturn", Uranus: "uranus", Neptune: "neptune",
};
const PLANET_MODELS: Record<string, string> = {
  Sun: "sun-hero.glb", Moon: "moon.glb", Mercury: "mercury.glb", Venus: "venus.glb", Mars: "mars.glb",
  Jupiter: "jupiter.glb", Saturn: "saturn.glb",
};

export type Assets = { tex: Record<string, unknown>; sky: Texture; usd?: unknown; sat?: unknown };

const Glow: React.FC<{ pos: Vector3; color: string; size: number; opacity: number }> = ({ pos, color, size, opacity }) =>
  <sprite position={pos} scale={[size, size, 1]}>
    <spriteMaterial map={glowTexture()} color={color} transparent opacity={opacity} blending={AdditiveBlending} depthWrite={false} />
  </sprite>;

const FocusVfx: React.FC<{ id: string; pos: Vector3; color: string; time: number }> = ({ id, pos, color, time }) => {
  const sparks = useMemo(() => Array.from({ length: 6 }, (_, index) => {
    const seed = [...id].reduce((value, char) => (value * 31 + char.charCodeAt(0)) >>> 0, index + 1);
    const angle = (seed % 360) * Math.PI / 180;
    const radius = 1.8 + ((seed >>> 4) % 13) / 10;
    return new Vector3(Math.cos(angle) * radius, ((seed >>> 8) % 9 - 4) * 0.18, Math.sin(angle) * radius);
  }), [id]);
  const phaseFor = (offset: number) => C.reduced ? 0.28 : ((time + offset) % 2.4) / 2.4;
  const pulse = (offset: number) => {
    const phase = phaseFor(offset);
    return { scale: C.reduced ? 3.2 : 1.1 + phase * 5.2, opacity: C.reduced ? 0.42 : Math.sin(phase * Math.PI) * 0.76 };
  };
  const first = pulse(0), second = pulse(1.2);
  return <group position={pos}>
    <group rotation={[-Math.PI / 2, 0, 0]}>
      {[first, second].map((ring, index) => <mesh key={index} scale={ring.scale} position={[0, 0, index * 0.025]}>
        <ringGeometry args={[1, 1.035, 56]} />
        <meshBasicMaterial color={color} transparent opacity={ring.opacity} blending={AdditiveBlending} depthWrite={false} side={DoubleSide} />
      </mesh>)}
    </group>
    <group rotation-y={C.reduced ? 0 : time * 0.42}>
      {sparks.map((spark, index) => <Glow key={index} pos={spark} color={color} size={index % 2 ? 0.42 : 0.64} opacity={C.reduced ? 0.45 : 0.38 + Math.sin(time * 2.6 + index) * 0.16} />)}
    </group>
  </group>;
};

const SunFlares: React.FC<{ radius: number; active: boolean }> = ({ radius, active }) => {
  return <group>
    {/* The original film uses a plasma close-up and soft corona, not geometric spike meshes. */}
    <Glow pos={new Vector3()} color="#ffbf67" size={radius * (active ? 18 : 12)} opacity={active ? 0.54 : 0.28} />
  </group>;
};

const ChartPlanet: React.FC<{ body: FilmChartPayload["bodies"][number]; pos: Vector3; camPos: Vector3; tex: Record<string, unknown>; time: number; active: boolean; readingTarget: boolean }> = ({ body, pos, camPos, tex, time, active, readingTarget }) => {
  const planet = planetKey(body.planet);
  const radius = BODY_RADII[planet] ?? 0.72;
  const texture = tex[TEXTURES[planet] ?? ""] as Texture | undefined;
  const node = planet === "North Node" || planet === "South Node";
  const sun = planet === "Sun";
  const color = colorOf(body.planet);
  const targetKind = C.activeTarget?.kind;
  const readingModel = readingTarget && (targetKind === "body" || targetKind === "period" || targetKind === "aspect") && ["entry", "macro", "macro-sun", "aspect", "manual"].includes(C.sceneBeat);
  const modelFile = PLANET_MODELS[planet];
  const modelExtent = radius * (planet === "Saturn" ? 4.6 : 2);
  const model = usePlanetModel(readingModel && modelFile ? `/models/${modelFile}` : null, modelExtent);
  const keyLightPos = model ? camPos.clone().sub(pos).normalize().multiplyScalar(radius * 3) : null;
  return <group>
    {model
      ? <group position={pos}>
        {!sun && keyLightPos && <pointLight position={keyLightPos} color="#fff1de" intensity={3.5} distance={radius * 12} decay={2} />}
        <group rotation={[0.2, time * 0.06, 0]}><PlanetModelInstance asset={model} time={time} reduced={C.reduced} /></group>
      </group>
      : node
        ? <mesh position={pos}><sphereGeometry args={[radius, 32, 24]} /><meshBasicMaterial color={planet === "North Node" ? "#090713" : "#292338"} /></mesh>
        : <mesh position={pos} rotation={[0.2, time * 0.06, 0]}>
          <sphereGeometry args={[radius, 48, 32]} />
          {sun
            ? <meshBasicMaterial map={texture} color="#fff0cf" toneMapped={false} />
            : <meshStandardMaterial map={texture} color={texture ? "#ffffff" : color} roughness={0.8} metalness={0.02} emissive={color} emissiveIntensity={0.1 + (active ? 0.18 : 0)} />}
        </mesh>}
    {planet === "Saturn" && !model && <mesh position={pos} rotation={[1.18, 0.25, 0.15]}>
      <ringGeometry args={[radius * 1.35, radius * 2.15, 80]} />
      <meshBasicMaterial color="#ddcba4" transparent opacity={0.62} side={DoubleSide} depthWrite={false} />
    </mesh>}
    <mesh position={[pos.x, pos.y / 2, pos.z]}>
      <cylinderGeometry args={[0.008, 0.008, pos.y, 6]} />
      <meshBasicMaterial color={color} transparent opacity={0.2 + (active ? 0.38 : 0.14)} />
    </mesh>
    <Glow pos={pos} color={color} size={radius * (node ? 7 : sun ? 8 : 5)} opacity={(node ? 0.48 : sun ? 0.42 : 0.14) + (active ? 0.3 : 0)} />
    {sun && <group position={pos}><SunFlares radius={radius} active={active} /></group>}
    {sun && <pointLight position={pos} color="#ffe2be" intensity={4} distance={150} decay={2} />}
  </group>;
};

const aspectLinks = (chart: FilmChartPayload): Link[] => (chart.aspects ?? []).map((aspect) => ({
  id: aspect.id,
  from: aspect.sourcePlanet,
  to: aspect.targetHouseNumber,
  kind: "aspect",
}));
const sceneAspectIdsFromState = () => C.sceneAspectIds;
const ASPECT_GOLD = "#ffd366";

const AspectPath: React.FC<{ positions: Float32Array; pointCount: number; color: string; opacity: number }> = ({ positions, pointCount, color, opacity }) => {
  const geometry = useRef<BufferGeometry>(null);
  useLayoutEffect(() => { geometry.current?.setDrawRange(0, pointCount); }, [pointCount]);
  return <line>
    <bufferGeometry ref={geometry}>
      <bufferAttribute attach="attributes-position" args={[positions, 3]} />
    </bufferGeometry>
    <lineBasicMaterial color={color} transparent opacity={opacity} blending={AdditiveBlending} depthWrite={false} />
  </line>;
};

const AspectShockwave: React.FC<{ ends: [Vector3, Vector3]; color: string; time: number; revealComplete: boolean }> = ({ ends, color, time, revealComplete }) => {
  const phase = C.reduced ? 0.35 : revealComplete ? ((time - 22 / 24) % 0.9 + 0.9) % 0.9 / 0.9 : 0;
  const opacity = revealComplete ? (C.reduced ? 0.3 : (1 - phase) * 0.7) : 0;
  const scale = C.reduced ? 0.72 : 0.28 + phase * 1.45;
  return <>{ends.map((pos, index) => <group key={index} position={pos} rotation={[-Math.PI / 2, 0, 0]}>
    <mesh scale={scale}>
      <ringGeometry args={[1, 1.04, 48]} />
      <meshBasicMaterial color={color} transparent opacity={opacity} blending={AdditiveBlending} depthWrite={false} side={DoubleSide} />
    </mesh>
  </group>)}</>;
};

const AllAspects: React.FC<{ chart: FilmChartPayload; t: number; hover: string | null }> = ({ chart, t, hover }) => {
  const links = useMemo(() => aspectLinks(chart), [chart]);
  const curves = useMemo(() => links.flatMap((link, index) => {
    const curve = curveFor(link, chart);
    if (!curve) return [];
    const pts = curve.getSpacedPoints(48);
    return [{ link, id: link.id, color: ASPECT_GOLD, pts, glitter: createLineGlitter(pts, 30, index + 1), positions: new Float32Array(pts.flatMap((point) => [point.x, point.y, point.z])) }];
  }), [chart, links]);
  const hasAspectBeat = C.sceneBeat === "aspect" || C.sceneBeat === "manual" && C.activeTarget?.kind === "aspect";
  const configuredAspectIds = sceneAspectIdsFromState();
  const activeAspectIds = hasAspectBeat
    ? configuredAspectIds.length > 0 ? configuredAspectIds : C.sceneAspectId ? [C.sceneAspectId] : C.activeTarget?.kind === "aspect" ? [C.activeTarget.id] : []
    : C.showAspects && C.mode === "explore" ? links.map((link) => link.id) : [];
  const activeAspectSet = new Set(activeAspectIds);
  const activeLinks = activeAspectIds.flatMap((id) => {
    const link = links.find((candidate) => candidate.id === id);
    return link ? [link] : [];
  });
  const aspectKey = activeAspectIds.join(",");
  const detailedBeat = activeLinks.length > 0 && (C.sceneBeat === "aspect" || C.activeTarget?.kind === "aspect" && C.sceneBeat === "manual");
  const [aspectStartedAt, setAspectStartedAt] = useState(t);
  useEffect(() => { setAspectStartedAt(t); }, [aspectKey, C.sceneBeat]);
  const linkLength = Math.max(72, activeLinks.length * 10 + 36);
  return <>
    {curves.map(({ id, pts, positions, color, glitter }, i) => {
    const readingAspect = activeAspectIds.length > 0;
    const on = hover === id || activeAspectSet.has(id);
    const beatProgress = C.reduced ? 1 : Math.min(1, Math.max(0, (t - aspectStartedAt) / (22 / 24)));
    const reveal = readingAspect && on ? beatProgress : 1;
    const pointCount = readingAspect && on && !C.reduced ? Math.max(2, Math.ceil(reveal * pts.length)) : pts.length;
    const k = readingAspect && on ? reveal : ((t * 0.18 + i * 0.137) % 1 + 1) % 1;
    const tip = pts[Math.min(pointCount - 1, Math.floor((pointCount - 1) * reveal))];
      const glitterOpacity = on ? 0.95 : readingAspect || hover ? 0.16 : 0.5;
    if (detailedBeat && activeAspectSet.has(id)) return null;
    return <group key={id}>
      <AspectPath positions={positions} pointCount={pointCount} color={color} opacity={on ? 0.95 : readingAspect || hover ? 0.12 : 0.34} />
      <StellarParticles particles={glitter} opacity={glitterOpacity} progress={on && readingAspect ? reveal : 1} reduced={C.reduced} />
      {[0, 0.13, 0.26].map((trail, index) => {
        const progress = readingAspect && on ? Math.max(0, k - trail) * (pts.length - 1) : ((k - trail + 1) % 1) * (pts.length - 1);
        return <Glow key={index} pos={on && index === 0 ? tip : pts[Math.floor(progress)]} color={color} size={on ? 2.8 - index * 0.45 : 1.4} opacity={on ? 1 - index * 0.22 : 0.55 - index * 0.12} />;
      })}
      {on && <AspectShockwave ends={[pts[0], pts[pts.length - 1]]} color={color} time={C.sceneT} revealComplete={C.reduced || C.sceneT >= 22 / 24} />}
    </group>;
    })}
    {detailedBeat && <AspectLinks
      links={activeLinks}
      chart={chart}
      local={C.reduced ? 80 : Math.max(0, (t - aspectStartedAt) * 24)}
      len={linkLength}
      t={t}
      family={mono.fontFamily}
      cam={C.cam?.pos ?? new Vector3(0, 0, 100)}
    />}
  </>;
};

const targetBody = (target: FilmSceneTarget | null, chart: FilmChartPayload) => {
  if (!target) return null;
  if (target.kind === "body") return chart.bodies.find((body) => body.id === (target.bodyId ?? target.id)) ?? null;
  if (target.kind === "aspect") {
    const aspect = chart.aspects?.find((candidate) => candidate.id === target.id);
    return chart.bodies.find((body) => body.planet === aspect?.sourcePlanet) ?? null;
  }
  if (target.kind === "period") {
    const period = chart.lifePeriods?.find((candidate) => `${candidate.planet}:${candidate.start}` === target.id || candidate.planet === target.id);
    return chart.bodies.find((body) => body.id === target.bodyId) ?? chart.bodies.find((body) => body.planet === period?.planet) ?? null;
  }
  return null;
};

const LiveChart: React.FC<{ a: Assets; chart: FilmChartPayload; cam: FilmCam }> = ({ a, chart, cam }) => {
  const t = C.sceneT;
  const hover = C.hover;
  const target = C.activeTarget;
  const sceneAspectIds = sceneAspectIdsFromState();
  const focusedBody = targetBody(target, chart);
  const hoveredBody = hover?.kind === "body" ? chart.bodies.find((body) => body.id === hover.id) ?? null : null;
  const bodyOn = (body: FilmChartPayload["bodies"][number]) => body.id === focusedBody?.id || body.id === hoveredBody?.id;
  const houseGlow: Record<number, number> = {};
  if (target?.kind === "house" && target.houseNumber) houseGlow[target.houseNumber] = 0.9;
  if (hover?.kind === "house") houseGlow[Number(hover.id)] = 0.85;
  if (target?.kind === "aspect") {
    const house = chart.aspects?.find((aspect) => aspect.id === target.id)?.targetHouseNumber;
    if (house) houseGlow[house] = 0.85;
  }
  if (hover?.kind === "aspect") {
    const house = chart.aspects?.find((aspect) => aspect.id === hover.id)?.targetHouseNumber;
    if (house) houseGlow[house] = 0.85;
  }

  const focusLongitude = focusedBody ? bodyLongitude(focusedBody) : null;
  const focusPos = focusedBody ? bodyPos(focusedBody, chart) : null;
  const effectPos = target ? focusPointForTarget(target, chart) : null;
  const effectColor = focusedBody ? colorOf(focusedBody.planet) : "#b39aff";
  const nakScale = 0.34;
  const q = useMemo(() => new Quaternion().setFromRotationMatrix(new Matrix4().lookAt(cam.pos, cam.look, UP)), [cam.pos.x, cam.pos.y, cam.pos.z, cam.look.x, cam.look.y, cam.look.z]);
  const nakPos = useMemo(() => {
    if (!focusPos || focusLongitude === null) return null;
    return focusPos.clone().sub(nakAnchor(focusLongitude).multiplyScalar(nakScale).applyQuaternion(q));
  }, [focusPos?.x, focusPos?.y, focusPos?.z, focusLongitude, q]);
  const ascLon = ascendantLongitude(chart);
  const ascPos = ascLon === null ? null : lonToVec(ascLon, R, 1.6);

  return <>
    <SkySphere tex={a.sky} matrix={SKY} exposure={0.13} />
    <ambientLight intensity={0.28} />
    <ZodiacRing chart={chart} houseGlow={houseGlow} focusLon={focusLongitude ?? undefined} selectedTarget={target} reduced={C.reduced} camPos={cam.pos} t={t} strength={0.9} />
    {chart.mode === "vedic" && <NakshatraRelicRing chart={chart} />}
    <WheelStyleLayer chart={chart} target={target} beat={C.sceneBeat} time={t} reduced={C.reduced} />
    <Bokeh t={t} o={0.45} reduced={C.reduced} />
    {chart.bodies.map((body) => {
      const pos = bodyPos(body, chart);
      const isReadingTarget = (target?.kind === "body" || target?.kind === "period" || target?.kind === "aspect") && body.id === focusedBody?.id;
      return pos ? <ChartPlanet key={body.id} body={body} pos={pos} camPos={cam.pos} tex={a.tex} time={t} active={bodyOn(body)} readingTarget={isReadingTarget} /> : null;
    })}
    {target && effectPos && <FocusVfx id={target.id} pos={effectPos} color={effectColor} time={t} />}
    {ascPos && <group><mesh position={ascPos}><sphereGeometry args={[0.42, 24, 18]} /><meshBasicMaterial color="#c0e9ff" /></mesh><Glow pos={ascPos} color="#8fd8ff" size={4} opacity={0.82} /></group>}
    {hoveredBody && (() => {
      const pos = bodyPos(hoveredBody, chart);
      return pos ? <Glow pos={pos} color={colorOf(hoveredBody.planet)} size={5.5} opacity={0.8} /> : null;
    })()}
    {focusedBody && nakPos && chart.mode === "vedic" && focusLongitude !== null && C.sceneBeat !== "macro" && C.sceneBeat !== "macro-sun" &&
      <group position={nakPos} quaternion={q} scale={nakScale}><Nakshatra lon={focusLongitude} mode={chart.mode} progress={C.reduced ? 1 : Math.min(1, C.sceneT / 1.2)} color={colorOf(focusedBody.planet)} family={mono.fontFamily} /></group>}
    {(C.showAspects || C.sceneBeat === "aspect" && (C.sceneAspectId || sceneAspectIds.length > 0) || target?.kind === "aspect" || hover?.kind === "aspect") && <AllAspects chart={chart} t={t} hover={hover?.kind === "aspect" ? hover.id : null} />}
    <Pillars chart={chart} target={target} beat={C.sceneBeat} time={t} family={mono.fontFamily} reduced={C.reduced} />
    <DignityLayer chart={chart} target={target} beat={C.sceneBeat} time={t} camPos={cam.pos} family={mono.fontFamily} reduced={C.reduced} />
    {target?.kind === "period" && <LifeLineLayer chart={chart} target={target} time={t} family={mono.fontFamily} reduced={C.reduced} />}
    {C.sceneAspectId && C.sceneBeat === "aspect" && <AspectDanceLayer chart={chart} aspectId={C.sceneAspectId} time={t} reduced={C.reduced} />}
  </>;
};

const CameraRig: React.FC<{ cam: FilmCam }> = ({ cam }) => {
  const camera = useThree((state) => state.camera) as import("three").PerspectiveCamera;
  useLayoutEffect(() => { setCamera(camera, cam); });
  return null;
};

/** Frame updates are shared with the UI/audio timeline; all visible chart data comes from its payload. */
const Driver: React.FC = () => {
  const gl = useThree((state) => state.gl);
  const setDpr = useThree((state) => state.setDpr);
  const state = useMemo(() => ({
    low: 0,
    dpr: C.exportCapture
      ? W / Math.max(1, gl.domElement.clientWidth)
      : Math.min(window.devicePixelRatio, 1.5),
  }), [gl]);
  useMemo(() => { gl.setPixelRatio(state.dpr); }, [gl, state]);
  useFrame((_, dt) => {
    step(dt);
    if (!C.exportCapture && C.fps > 0 && C.fps < 28 && state.dpr > 1) {
      state.low += dt;
      if (state.low > 2) { state.dpr = 1; setDpr(1); }
    } else state.low = 0;
  });
  return null;
};

export const Scene3D: React.FC<{ a: Assets; chart: FilmChartPayload | null }> = ({ a, chart }) => {
  useTick();
  const fallbackCam = useMemo(() => new Orbit().step(0, true), []);
  const cam = C.cam ?? fallbackCam;
  const opening = C.sceneBeat === "opening";
  const closing = C.sceneBeat === "closing";
  return <>
    <Driver />
    {chart && opening
      ? <FilmOpeningScene chart={chart} elapsed={C.sceneT} assets={{ tex: a.tex, sky: a.sky }} />
      : chart && closing
        ? <FilmClosingScene chart={chart} elapsed={C.sceneT} assets={{ tex: a.tex, sky: a.sky }} />
        : <><CameraRig cam={cam} />{chart && <LiveChart a={a} chart={chart} cam={cam} />}</>}
  </>;
};
