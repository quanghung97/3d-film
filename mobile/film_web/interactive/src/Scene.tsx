import { useFrame, useThree } from "@react-three/fiber";
import { memo, useCallback, useEffect, useLayoutEffect, useMemo, useRef, useState } from "react";
import { AdditiveBlending, Color, DoubleSide, type BufferGeometry, type Object3D, type PointLight, type Texture, Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "./chart";
import { C, useTick } from "./store";
import { sky, skyChart, transitView } from "./film-sky";
import { upcoming } from "./film-upcoming";
import { EclipseMaximum, PhaseMoon, UpcomingSceneEffects } from "./UpcomingSceneEffects";
import { adaptFilmPixelRatio, FILM_RENDER_SETTLE_SECONDS } from "./film-render-quality";
import { RECOVERY_MODE, W, type FilmCameraFrame, type FilmViewport } from "./layout";
import { step, upcomingFilmReadings } from "./engine";
import { Orbit, setCamera, type FilmCam } from "./cam";
import { FilmClosingScene, FilmOpeningScene } from "./FilmOpening";
import { BODY_RADII, R, SATURN_RING_SCALE, SATURN_RING_TILT, bodyLongitude, bodyPos, ascendantLongitude, houseMid, lonToVec, saturnRingYaw, signIndex, skyBodyPositions } from "../../src/lib/astro";
import { ZodiacRing, Bokeh } from "../../src/fullfilm/ZodiacRing";
import { colorOf, planetKey, type Link } from "../../src/fullfilm/config";
import { AspectDanceLayer, AspectLinks } from "../../src/fullfilm/Links";
import { aspectPoint, curveFor } from "../../src/fullfilm/aspect-curve";
import { DignityLayer } from "../../src/fullfilm/Dignity";
import { chartPillars, pillarLabelTexture, Pillars } from "../../src/fullfilm/Pillars";
import { WheelStyleLayer } from "../../src/fullfilm/WheelStyles";
import { SkySphere, spaceSkyMatrix } from "../../src/opening/SkySphere";
import { SaturnRing } from "../../src/opening/SolarSystem";
import { glowTexture, glyphStrokeTexture, planetHaloMaterial, planetHaloView } from "../../src/lib/textures";
import { ZODIAC_SIGNATURES } from "../../src/fullfilm/zodiacSignatures";
import { normal } from "../../src/lib/fonts";
import { romanTex } from "../../src/fullfilm/neon";
import { focusPointForTarget } from "./project";
import { nakshatraCenterLongitude } from "./nakshatra-relic-geometry";
import { PlanetModelInstance, PlanetModelPreload, type PlanetModelAsset } from "./PlanetModel";
import { NakshatraRelicRing, useNakshatraRelics } from "./NakshatraRelicRing";
import { StellarParticles, createLineGlitter } from "../../src/fullfilm/StellarParticles";

const SKY = spaceSkyMatrix();
const SKY_TINT: [number, number, number] = [0.74, 0.91, 1.16];
const TEXTURES: Record<string, string> = {
  Sun: "sun", Moon: "moon", Mercury: "mercury", Venus: "venus", Mars: "mars", Jupiter: "jupiter",
  Saturn: "saturn", Uranus: "uranus", Neptune: "neptune",
};
const PLANET_MODELS: Record<string, string> = {
  Sun: "sun-hero.glb", Moon: "moon.glb", Mercury: "mercury.glb", Venus: "venus.glb", Mars: "mars.glb",
  Jupiter: "jupiter.glb", Saturn: "saturn.glb",
};

export type Assets = { tex: Record<string, unknown>; sky: Texture; usd?: unknown; sat?: unknown };

const Glow: React.FC<{ pos: Vector3; color: string; size: number; opacity: number; behindBodies?: boolean }> = ({ pos, color, size, opacity, behindBodies = false }) =>
  <sprite position={pos} scale={[size, size, 1]} renderOrder={behindBodies ? -1 : 0}>
    <spriteMaterial map={glowTexture()} color={color} transparent={!behindBodies} opacity={opacity} blending={AdditiveBlending} depthWrite={false} />
  </sprite>;

const PLANET_GLOW_COLORS: Record<string, string> = {
  Sun: "#ffda91", Moon: "#e4f1ff", Mercury: "#c8eaff", Venus: "#ffd2a0", Mars: "#ff806c",
  Jupiter: "#ffd091", Saturn: "#ffe4ad", Uranus: "#8ffff0", Neptune: "#86bdff", Pluto: "#ffc1bb",
  "North Node": "#f5f7ff", "South Node": "#f5f7ff", Rahu: "#f5f7ff", Ketu: "#f5f7ff",
};

const glowPhaseFor = (planet: string) => {
  const seed = [...planet].reduce((value, char) => (value * 31 + char.charCodeAt(0)) >>> 0, 1);
  return (seed % 1000 / 1000) * Math.PI * 2;
};

const FocusVfx: React.FC<{ id: string; pos: Vector3; color: string; time: number; rings?: boolean }> = ({ id, pos, color, time, rings = true }) => {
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
    {rings && <group rotation={[-Math.PI / 2, 0, 0]}>
      {[first, second].map((ring, index) => <mesh key={index} scale={ring.scale} position={[0, 0, index * 0.025]}>
        <ringGeometry args={[1, 1.035, 56]} />
        <meshBasicMaterial color={color} transparent opacity={ring.opacity} blending={AdditiveBlending} depthWrite={false} side={DoubleSide} />
      </mesh>)}
    </group>}
    <group rotation-y={C.reduced ? 0 : time * 0.42}>
      {sparks.map((spark, index) => <Glow key={index} pos={spark} color={color} size={index % 2 ? 0.42 : 0.64} opacity={C.reduced ? 0.45 : 0.38 + Math.sin(time * 2.6 + index) * 0.16} behindBodies={!rings} />)}
    </group>
  </group>;
};

const ChartPlanet: React.FC<{ body: FilmChartPayload["bodies"][number]; pos: Vector3; camPos: Vector3; tex: Record<string, unknown>; time: number; active: boolean; model: PlanetModelAsset | null; storyShot: boolean; inSky: boolean; keyLight: React.RefObject<PointLight | null> }> = ({ body, pos, camPos, tex, time, active, model, storyShot, inSky, keyLight }) => {
  const planet = planetKey(body.planet);
  const radius = BODY_RADII[planet] ?? 0.72;
  const texture = tex[TEXTURES[planet] ?? ""] as Texture | undefined;
  const node = planet === "North Node" || planet === "South Node";
  const sun = planet === "Sun";
  const saturn = planet === "Saturn";
  const ringYaw = saturn ? saturnRingYaw(pos) : 0;
  const skyMoon = inSky && planet === "Moon";
  const color = colorOf(body.planet);
  const glowColor = PLANET_GLOW_COLORS[planet] ?? color;
  const glowPhase = useMemo(() => glowPhaseFor(planet), [planet]);
  const glowWave = (Math.sin(time * (active ? 1.4 : 0.65) + glowPhase) + 1) / 2;
  const glowBaseOpacity = node ? 0.98 : sun ? 0.9 : 0.78;
  const haloView = planetHaloView(pos.distanceTo(camPos));
  const glowOpacity = glowBaseOpacity * (active ? 1.15 + glowWave * 0.2 : 0.88 + glowWave * 0.16) * haloView.brightness *
    (storyShot ? active ? 0.79 : 0.28 : 1);
  const viewDirection = camPos.clone().sub(pos).normalize();
  const haloDiameter = 2 * radius * haloView.radiusScale;
  const haloUniforms = useMemo(() => ({
    glowColor: { value: new Color(glowColor) },
    glowOpacity: { value: 0 },
    haloRadiusScale: { value: 0 },
    coronaOpacity: { value: 0 },
  }), [glowColor]);
  haloUniforms.glowOpacity.value = glowOpacity;
  haloUniforms.haloRadiusScale.value = haloView.radiusScale;
  haloUniforms.coronaOpacity.value = sun ? active ? 0.24 : 0.14 : 0;
  useLayoutEffect(() => {
    const light = keyLight.current;
    if (!light || !model || sun) return;
    light.position.copy(pos).addScaledVector(viewDirection, radius * 3);
    light.distance = radius * 12;
    light.intensity = 3.5;
    return () => { light.intensity = 0; };
  });
  return <group>
    {model
      ? <group position={pos}>
        <group rotation={[0, ringYaw, 0]}>
          <group rotation={[saturn ? SATURN_RING_TILT : 0.2, time * 0.06, 0]}>
            <PlanetModelInstance asset={model} time={time} reduced={C.reduced} />
          </group>
        </group>
      </group>
      : node
        ? <mesh position={pos}><sphereGeometry args={[radius, 64, 48]} /><meshBasicMaterial color={planet === "North Node" ? "#090713" : "#292338"} /></mesh>
        : <mesh position={pos} rotation={[0.2, time * 0.06, 0]}>
          <sphereGeometry args={[radius, 64, 48]} />
          {sun || skyMoon
            ? <meshBasicMaterial map={texture} color={sun ? "#fff0cf" : "#ffffff"} toneMapped={false} />
            : <meshStandardMaterial map={texture} color={texture ? "#ffffff" : color} roughness={0.8} metalness={0.02}
              emissiveMap={texture} emissive={texture ? "#ffffff" : color} emissiveIntensity={0.18 + (active ? 0.12 : 0)} />}
        </mesh>}
    {saturn && !model && <group position={pos} rotation={[0, ringYaw, 0]}><SaturnRing r={radius} tex={tex.saturn_ring} /></group>}
    <mesh position={[pos.x, pos.y / 2, pos.z]} scale-y={pos.y}>
      <cylinderGeometry args={[0.008, 0.008, 1, 6]} />
      <meshBasicMaterial color={color} transparent opacity={0.2 + (active ? 0.38 : 0.14)} />
    </mesh>
    {/* Opaque planet silhouettes overwrite the additive halo in every chart view. */}
    <mesh position={pos} scale={[haloDiameter, haloDiameter, 1]} renderOrder={-1}>
      <planeGeometry />
      <shaderMaterial {...planetHaloMaterial} uniforms={haloUniforms} />
    </mesh>
  </group>;
};

const aspectLinks = (chart: FilmChartPayload): Link[] => (chart.aspects ?? []).map((aspect) => ({
  id: aspect.id,
  from: aspect.sourcePlanet,
  to: aspect.targetHouseNumber,
  kind: "aspect",
}));
const sceneAspectIdsFromState = () => C.sceneAspectIds;
const ASPECT_GOLD = "#edc68e";

const AspectPath: React.FC<{ positions: Float32Array; points: Vector3[]; progress: number; color: string; opacity: number }> = ({ positions, points, progress, color, opacity }) => {
  const geometry = useRef<BufferGeometry>(null);
  useLayoutEffect(() => {
    const path = geometry.current!;
    const last = Math.ceil(progress * (points.length - 1));
    path.setDrawRange(0, last + 1);
    if (progress === 1) return;
    const position = path.attributes.position;
    const tip = aspectPoint(points, progress);
    position.setXYZ(last, tip.x, tip.y, tip.z);
    position.needsUpdate = true;
    return () => {
      const original = points[last];
      position.setXYZ(last, original.x, original.y, original.z);
      position.needsUpdate = true;
    };
  }, [points, progress]);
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
  const detailedBeat = activeLinks.length > 0 && (C.sceneBeat === "aspect" || C.activeTarget?.kind === "aspect" && C.sceneBeat === "manual");
  const local = Math.max(0, t - C.sceneBeatAt);
  const linkLength = Math.max(72, activeLinks.length * 10 + 36);
  return <>
    {curves.map(({ id, pts, positions, color, glitter }, i) => {
    const readingAspect = activeAspectIds.length > 0;
    const on = hover === id || activeAspectSet.has(id);
    const beatProgress = C.reduced ? 1 : Math.min(1, local / (22 / 24));
    const reveal = readingAspect && on ? beatProgress : 1;
    const k = readingAspect && on ? reveal : C.reduced ? 1 : (C.visualTime * 0.18 + i * 0.137) % 1;
      const glitterOpacity = on ? 0.95 : readingAspect || hover ? 0.16 : 0.5;
    if (detailedBeat && activeAspectSet.has(id)) return null;
    return <group key={id}>
      <AspectPath positions={positions} points={pts} progress={reveal} color={color} opacity={on ? 0.95 : readingAspect || hover ? 0.12 : 0.34} />
      <StellarParticles particles={glitter} opacity={glitterOpacity} progress={on && readingAspect ? reveal : 1} reduced={C.reduced} />
      {[0, 0.13, 0.26].map((trail, index) => {
        const progress = readingAspect && on ? Math.max(0, k - trail) : (k - trail + 1) % 1;
        return <Glow key={index} pos={aspectPoint(pts, progress)} color={color} size={on ? 2.8 - index * 0.45 : 1.4} opacity={on ? 1 - index * 0.22 : 0.55 - index * 0.12} />;
      })}
      {on && <AspectShockwave ends={[pts[0], pts[pts.length - 1]]} color={color} time={C.sceneT} revealComplete={C.reduced || C.sceneT >= 22 / 24} />}
    </group>;
    })}
    {detailedBeat && <AspectLinks
      links={activeLinks}
      chart={chart}
      local={C.reduced ? 80 : local * 24}
      len={linkLength}
      hold={C.sceneBeat === "aspect" && (C.ruleScene || !C.narrationMode && !C.playing)}
      t={t}
      family={normal.fontFamily}
      cam={C.cam?.pos ?? new Vector3(0, 0, 100)}
    />}
  </>;
};

const targetBody = (target: FilmSceneTarget | null, chart: FilmChartPayload) => {
  if (!target) return null;
  if (target.kind === "body") return chart.bodies.find((body) => body.id === (target.bodyId ?? target.id)) ?? null;
  if (target.kind === "aspect") {
    const aspect = chart.aspects?.find((candidate) => candidate.id === target.id);
    return chart.bodies.find((body) => body.id === target.bodyId || planetKey(body.planet) === planetKey(aspect?.sourcePlanet ?? "")) ?? null;
  }
  if (target.kind === "period") {
    const period = chart.lifePeriods?.find((candidate) => `${candidate.planet}:${candidate.start}` === target.id || candidate.planet === target.id);
    return chart.bodies.find((body) => body.id === target.bodyId) ?? chart.bodies.find((body) => body.planet === period?.planet) ?? null;
  }
  return null;
};

const LiveChart: React.FC<{ a: Assets; chart: FilmChartPayload; cam: FilmCam; relics: ReadonlyMap<number, Object3D>; model: PlanetModelAsset | null }> = ({ a, chart, cam, relics, model }) => {
  const keyLight = useRef<PointLight>(null);
  const t = C.sceneT;
  const hover = C.hover;
  const transits = transitView();
  const display = transits ? skyChart(chart) : chart;
  const bodies = display.bodies;
  const inSky = sky.active && !upcoming.active;
  const skyPositions = inSky ? skyBodyPositions(display) : null;
  const target = transits ? null : C.activeTarget;
  const eventScene = upcoming.active ? C.upcomingScene : null;
  const direction = eventScene?.direction;
  const eventBodies = direction?.focus;
  const sunLongitude = eventScene?.stage.sun?.longitude;
  const moonLight = useMemo(() => sunLongitude === undefined ? undefined : lonToVec(sunLongitude, 1), [sunLongitude]);
  const phaseMoon = direction?.shot === "moon-dark" || direction?.shot === "moon-lit";
  const sceneAspectIds = sceneAspectIdsFromState();
  const focusedBody = targetBody(target, chart);
  const hoveredBody = hover?.kind === "body" ? bodies.find((body) => body.id === hover.id) ?? null : null;
  const focusedSign = target?.kind === "sign" ? Number(target.id) - 1 : null;
  const bodyOn = (body: FilmChartPayload["bodies"][number]) =>
    body.id === focusedBody?.id || body.id === hoveredBody?.id || (focusedSign !== null && signIndex(body.sign) === focusedSign)
    || (sky.active && !upcoming.active && body.id === sky.selectedPlanet) || Boolean(eventBodies?.includes(body.id));
  const houseGlow: Record<number, number> = {};
  if (target?.houseNumber && (target.kind === "house" || target.emphasizeHouse)) houseGlow[target.houseNumber] = 0.9;
  if (hover?.kind === "house") houseGlow[Number(hover.id)] = 0.85;
  if (target?.kind === "aspect") {
    const house = chart.aspects?.find((aspect) => aspect.id === target.id)?.targetHouseNumber;
    if (house) houseGlow[house] = 0.85;
  }
  if (hover?.kind === "aspect") {
    const house = chart.aspects?.find((aspect) => aspect.id === hover.id)?.targetHouseNumber;
    if (house) houseGlow[house] = 0.85;
  }
  if (direction?.showHouse && upcoming.card?.house) houseGlow[upcoming.card.house] = 1;

  const ascLon = ascendantLongitude(chart);
  const focusedAscendant = target?.kind === "ascendant";
  const focusedNakshatra = target?.kind === "nakshatra";
  const ascendantHovered = hover?.kind === "ascendant";
  const focusLongitude = direction?.focusLongitude ??
    (focusedSign !== null ? focusedSign * 30 + 15 : focusedNakshatra ? nakshatraCenterLongitude(Number(target.id) - 1)
      : focusedBody ? bodyLongitude(focusedBody) : focusedAscendant ? ascLon : null);
  const relicLongitude = focusedSign !== null || target && C.ruleScene && !target.focusNakshatra && !focusedAscendant ? null : focusLongitude;
  const effectPos = target && !focusedNakshatra ? focusPointForTarget(target, chart) : null;
  const effectColor = focusedBody ? colorOf(focusedBody.planet) : focusedAscendant ? "#ffd45b" : "#b39aff";
  const ascPos = ascLon === null ? null : lonToVec(ascLon, R, 1.6);
  const storyShot = Boolean(eventScene) || focusedNakshatra;
  const positionOf = (body: FilmChartPayload["bodies"][number]) => skyPositions ? skyPositions.get(body.id) : bodyPos(body, chart);
  const storyLit = storyShot ? bodies.flatMap((body) => {
    const planet = planetKey(body.planet);
    const pos = planet !== "Sun" && planet !== "North Node" && planet !== "South Node" && bodyOn(body) ? positionOf(body) : null;
    return pos ? [{ body, pos }] : [];
  }).slice(0, 2) : [];
  const sunBody = bodies.find((body) => planetKey(body.planet) === "Sun");
  const sunPos = sunBody ? positionOf(sunBody) ?? undefined : undefined;
  const fillDirection = cam.pos.clone().sub(cam.look).normalize().add(new Vector3(0.35, 0.45, 0));

  if (eventScene && direction?.eclipseMaximum) return <>
    <SkySphere tex={a.sky} matrix={SKY} exposure={0.1} />
    <EclipseMaximum stage={eventScene.stage} tex={a.tex} />
  </>;

  return <>
    <SkySphere tex={a.sky} matrix={SKY} exposure={0.19} tint={SKY_TINT} />
    <ambientLight intensity={0.28} />
    {/* A fixed light set: adding or removing a light recompiles every lit shader and stalls the frame mid-shot. */}
    <directionalLight position={fillDirection} color="#f5f7ff" intensity={0.85} />
    {[0, 1].map((slot) => {
      const lit = storyLit[slot];
      const radius = lit ? BODY_RADII[planetKey(lit.body.planet)] ?? 0.72 : 1;
      const position = lit ? lit.pos.clone().addScaledVector(cam.pos.clone().sub(lit.pos).normalize(), radius * 2.8).add(new Vector3(0, radius * 1.4, 0)) : undefined;
      return <pointLight key={slot} position={position} color="#dde5ff" intensity={lit ? 9 * radius * radius : 0} distance={radius * 11} decay={2} />;
    })}
    <pointLight ref={keyLight} color="#fff1de" intensity={0} decay={2} />
    <pointLight position={sunPos} color="#ffe2be" intensity={sunPos && !inSky ? 4 : 0} distance={150} decay={2} />
    <ZodiacRing chart={chart} houseGlow={houseGlow} focusLon={focusLongitude ?? undefined} selectedTarget={target} reduced={C.reduced} camPos={cam.pos} t={transits ? t : C.visualTime} lineColor={C.lineColor}
      strength={focusedNakshatra ? 0.36 : eventScene || C.sceneBeat === "aspect" && !C.playing && !C.narrationMode ? 0.62 : 0.9} />
    <NakshatraRelicRing chart={chart} models={relics} focusLongitude={eventScene ? undefined : relicLongitude ?? undefined}
      isolateFocus={focusedNakshatra} time={t} reduced={C.reduced} />
    <WheelStyleLayer chart={chart} target={target} beat={C.sceneBeat} time={t} reduced={C.reduced} />
    <Bokeh t={t} o={0.29} reduced={C.reduced} />
    {bodies.map((body) => {
      const pos = skyPositions ? skyPositions.get(body.id) : bodyPos(body, chart);
      if (phaseMoon && body.id === "Moon" && pos && moonLight && a.tex.moon) {
        return <PhaseMoon key={body.id} at={pos} radius={BODY_RADII.Moon} texture={a.tex.moon as Texture} sunDirection={moonLight} />;
      }
      return pos ? <ChartPlanet key={body.id} body={body} pos={pos} camPos={cam.pos} tex={a.tex} time={transits ? t : C.visualTime} active={bodyOn(body)} model={body.id === focusedBody?.id ? model : null} storyShot={storyShot} inSky={inSky} keyLight={keyLight} /> : null;
    })}
    {target && effectPos && <FocusVfx id={target.id} pos={effectPos} color={effectColor} time={t} rings={!(target.kind === "body" || target.kind === "period" || target.kind === "aspect")} />}
    {ascPos && <Glow pos={ascPos} color="#ffd45b" size={5.6 + Math.sin(t * 3.1) * (focusedAscendant ? 0.7 : 0.32)} opacity={focusedAscendant ? 0.78 : ascendantHovered ? 0.48 : 0.2} />}
    {ascPos && (!C.ruleScene || focusedAscendant || target?.kind === "overview") && <sprite position={ascPos} scale={[3.4, 1.7, 1]} renderOrder={12}>
      <spriteMaterial map={romanTex("ASC")} color={focusedAscendant ? "#fff0bd" : "#d6e7ff"} transparent opacity={focusedAscendant ? 1 : 0.94} blending={AdditiveBlending} depthTest={false} depthWrite={false} toneMapped={false} />
    </sprite>}
    {eventScene && <UpcomingSceneEffects scene={eventScene} tex={a.tex} />}
    {!transits && (C.showAspects || C.sceneBeat === "aspect" && (C.sceneAspectId || sceneAspectIds.length > 0) || target?.kind === "aspect" || hover?.kind === "aspect") && <AllAspects chart={chart} t={t} hover={hover?.kind === "aspect" ? hover.id : null} />}
    <Pillars chart={chart} target={target} beat={C.sceneBeat} time={t} family={normal.fontFamily} reduced={C.reduced} />
    <DignityLayer chart={chart} target={target} beat={C.sceneBeat} time={t} camPos={cam.pos} family={normal.fontFamily} reduced={C.reduced} />
    {!transits && C.sceneAspectId && C.sceneBeat === "aspect" && <AspectDanceLayer chart={chart} aspectId={C.sceneAspectId} time={t} elapsed={t - C.sceneBeatAt} reduced={C.reduced} />}
  </>;
};

const CameraRig: React.FC<{ cam: FilmCam; frame: FilmCameraFrame }> = ({ cam, frame }) => {
  const camera = useThree((state) => state.camera) as import("three").PerspectiveCamera;
  useLayoutEffect(() => { setCamera(camera, cam, frame); });
  return null;
};

const RetainedChart = memo(function RetainedChart({ visible, a, chart, cam, relics, model }: {
  visible: boolean; a: Assets; chart: FilmChartPayload; cam: FilmCam; relics: ReadonlyMap<number, Object3D>; model: PlanetModelAsset | null;
}) {
  return <group visible={visible}><LiveChart a={a} chart={chart} cam={cam} relics={relics} model={model} /></group>;
}, (previous, next) => !next.visible && !previous.visible && next.chart === previous.chart && next.a === previous.a);

/** Frame updates are shared with the UI/audio timeline; all visible chart data comes from its payload. */
const Driver: React.FC<{ chart: FilmChartPayload | null; onPixelRatioChange: (ratio: number) => void }> = ({ chart, onPixelRatioChange }) => {
  const timing = useRef({ low: 0, high: 0, restoreAfter: RECOVERY_MODE ? FILM_RENDER_SETTLE_SECONDS : 0 });
  useFrame(({ viewport, setDpr }, dt) => {
    step(dt, chart);
    const next = adaptFilmPixelRatio(viewport.dpr, window.devicePixelRatio, C.fps, dt, timing.current, C.sceneBeat === "opening");
    if (next !== viewport.dpr) {
      setDpr(next);
      // Canvas reconfigures its renderer when its parent renders. Keep the
      // declared DPR in sync so those updates cannot restore a stale budget.
      onPixelRatioChange(next);
    }
  });
  return null;
};

export const Scene3D: React.FC<{ a: Assets; chart: FilmChartPayload | null; viewport: FilmViewport; onPixelRatioChange: (ratio: number) => void }> = ({ a, chart, viewport, onPixelRatioChange }) => {
  useTick();
  const gl = useThree((state) => state.gl);
  useEffect(() => {
    if (!chart?.film) return;
    // First wide shot uses twelve glyphs and up to three placement labels.
    // Rasterize and upload one per frame, ahead of the cut.
    const glyphs = ZODIAC_SIGNATURES.map(({ strokes }, index) => () => glyphStrokeTexture(index, strokes));
    const labels = chartPillars(chart).map((pillar) => () => pillarLabelTexture(pillar, normal.fontFamily));
    const textures = [...glyphs, ...labels];
    let next = 0;
    let request = requestAnimationFrame(prepare);
    function prepare() {
      if (C.appActive) gl.initTexture(textures[next++]());
      if (next < textures.length) request = requestAnimationFrame(prepare);
    }
    return () => cancelAnimationFrame(request);
  }, [chart, gl]);
  const relics = useNakshatraRelics();
  const [models, setModels] = useState<ReadonlyMap<string, PlanetModelAsset>>(() => new Map());
  const publishModel = useCallback((planet: string, asset: PlanetModelAsset | null) => {
    setModels((previous) => {
      const next = new Map(previous);
      if (asset) next.set(planet, asset);
      else next.delete(planet);
      return next;
    });
  }, []);
  const fallbackCam = useMemo(() => new Orbit().step(0, true), []);
  const cam = C.cam ?? fallbackCam;
  const transits = transitView();
  const opening = !transits && C.sceneBeat === "opening";
  const closing = !transits && C.sceneBeat === "closing";
  const showChart = !opening && !closing;
  const prepareOpening = chart?.film && !chart.film.localOverview && !C.reduced &&
    showChart && !transits && C.mode === "explore" && C.appActive;
  const planetFor = (target: FilmSceneTarget | null) => {
    const body = chart && targetBody(target, chart);
    const planet = body ? planetKey(body.planet) : null;
    return planet && Object.hasOwn(PLANET_MODELS, planet) ? planet : null;
  };
  const activePlanet = transits ? null : planetFor(C.activeTarget);
  const wanted = new Set<string>();
  const modelLimit = RECOVERY_MODE || opening ? 1 : 2;
  if (activePlanet) wanted.add(activePlanet);
  if (chart && !transits && !closing) {
    for (const reading of upcomingFilmReadings(chart)) {
      if (wanted.size >= modelLimit) break;
      const planet = planetFor(reading.target);
      if (planet) wanted.add(planet);
    }
    if (!chart.film) for (const planet of ["Sun", "Moon"]) {
      if (wanted.size >= modelLimit) break;
      if (chart.bodies.some((body) => planetKey(body.planet) === planet)) wanted.add(planet);
    }
  }
  // Keep one representation through a reading. A late model must not pop into a
  // camera move; use the already decoded surface map until the next reading.
  const selected = useRef<{ key: string; asset: PlanetModelAsset | null } | null>(null);
  const key = `${chart?.film?.id}:${C.readingId}:${activePlanet}`;
  if (!activePlanet) selected.current = null;
  else if (selected.current?.key !== key || (!C.playing && !C.playbackPaused && !selected.current.asset)) {
    selected.current = { key, asset: models.get(activePlanet) ?? null };
  }
  const model = activePlanet && ["entry", "macro", "macro-sun", "aspect", "manual"].includes(C.sceneBeat)
    ? selected.current?.asset ?? null
    : null;
  return <>
    <Driver chart={chart} onPixelRatioChange={onPixelRatioChange} />
    {[...wanted].map((planet) => <PlanetModelPreload key={planet} planet={planet} publish={publishModel}
      url={`/models/${PLANET_MODELS[planet]}`} extent={2 * (BODY_RADII[planet] ?? 0.72) * (planet === "Saturn" ? SATURN_RING_SCALE : 1)} />)}
    {chart && <RetainedChart visible={showChart} a={a} chart={chart} cam={cam} relics={relics} model={model} />}
    {chart && (opening || prepareOpening) &&
      <FilmOpeningScene chart={chart} elapsed={opening ? C.sceneT : 0} assets={a} active={opening} />}
    {chart && closing && <FilmClosingScene chart={chart} elapsed={C.sceneT} assets={a} />}
    {showChart && <CameraRig cam={cam} frame={viewport.cameraFrame} />}
  </>;
};
