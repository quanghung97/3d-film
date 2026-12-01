import { useEffect, useMemo, useRef, useState } from "react";
import { useFrame } from "@react-three/fiber";
import {
  AdditiveBlending,
  CatmullRomCurve3,
  DoubleSide,
  MeshBasicMaterial,
  Sprite,
  SpriteMaterial,
  TubeGeometry,
  Vector3,
} from "three";
import type { FilmChartPayload, FilmSceneTarget } from "../../interactive/src/chart";
import { NAK_SPAN } from "../../src/storyboard/placement";
import {
  bodyLongitude,
  HOUSE_GLYPH_RADIUS,
  HOUSE_MARKER_RADIUS,
  houseSignIndex,
  lonToVec,
  R,
  signIndex,
} from "../lib/astro";
import { glowTexture } from "../lib/textures";

const CHAMPAGNE = "#D2BFA1";
const WARM_WHITE = "#FFF8E8";
const HOUSE_INNER_RADIUS = HOUSE_MARKER_RADIUS - 3.7;
const HOUSE_OUTER_RADIUS = 32.2;
const SIGN_INNER_RADIUS = HOUSE_GLYPH_RADIUS - 4.2;
const SIGN_OUTER_RADIUS = HOUSE_GLYPH_RADIUS + 4.2;
const NAK_INNER_RADIUS = R + 1.6;
const NAK_OUTER_RADIUS = R + 9.2;
const SWEEP_SECONDS = 2.4;
const FADE_SECONDS = 0.42;

type BoundaryRegion = {
  key: string;
  start: number;
  span: number;
  innerRadius: number;
  outerRadius: number;
};
type BoundaryEntry = { id: number; region: BoundaryRegion };

const houseNumberFor = (target: FilmSceneTarget) => {
  if (target.houseNumber) return target.houseNumber;
  const match = target.id.match(/(\d+)$/);
  const number = match ? Number(match[1]) : null;
  return number !== null && number >= 1 && number <= 12 ? number : null;
};

const regionsForTarget = (chart: FilmChartPayload, target: FilmSceneTarget) => {
  const regions = new Map<string, BoundaryRegion>();
  const addSign = (index: number | null) => {
    if (index === null) return;
    const key = `sign:${index}`;
    regions.set(key, { key, start: index * 30, span: 30, innerRadius: SIGN_INNER_RADIUS, outerRadius: SIGN_OUTER_RADIUS });
  };
  const addHouse = (number: number | null) => {
    if (number === null) return;
    const index = houseSignIndex(chart, number);
    if (index === null) return;
    addSign(index);
    const key = `house:${number}`;
    regions.set(key, { key, start: index * 30, span: 30, innerRadius: HOUSE_INNER_RADIUS, outerRadius: HOUSE_OUTER_RADIUS });
  };
  const addBody = (body: FilmChartPayload["bodies"][number] | undefined) => {
    if (!body) return;
    addSign(signIndex(body.sign));
    const longitude = bodyLongitude(body);
    if (longitude === null) return;
    const index = Math.min(26, Math.floor((((longitude % 360) + 360) % 360) / NAK_SPAN));
    const key = `nakshatra:${index}`;
    regions.set(key, { key, start: index * NAK_SPAN, span: NAK_SPAN, innerRadius: NAK_INNER_RADIUS, outerRadius: NAK_OUTER_RADIUS });
  };
  const bodyForPlanet = (planet: string | undefined) => chart.bodies.find((body) => body.planet === planet);

  if (target.kind === "body") {
    addBody(chart.bodies.find((body) => body.id === (target.bodyId ?? target.id)));
  } else if (target.kind === "house") {
    addHouse(houseNumberFor(target));
  } else if (target.kind === "aspect") {
    const aspect = chart.aspects?.find((item) => item.id === target.id);
    addBody(bodyForPlanet(aspect?.sourcePlanet));
    addHouse(aspect?.targetHouseNumber ?? null);
  } else if (target.kind === "period") {
    const period = chart.lifePeriods?.find((item) => `${item.planet}:${item.start}` === target.id || item.planet === target.id);
    addBody(chart.bodies.find((body) => body.id === target.bodyId) ?? bodyForPlanet(period?.planet));
  }

  return [...regions.values()];
};

const boundaryCurve = ({ start, span, innerRadius, outerRadius }: BoundaryRegion) => {
  const steps = Math.max(16, Math.ceil(span / 1.5));
  const points: Vector3[] = [];
  for (let index = 0; index <= steps; index++) {
    points.push(lonToVec(start + span * index / steps, outerRadius, 0.13));
  }
  points.push(lonToVec(start + span, innerRadius, 0.13));
  for (let index = 1; index <= steps; index++) {
    points.push(lonToVec(start + span - span * index / steps, innerRadius, 0.13));
  }
  points.push(lonToVec(start, outerRadius, 0.13));
  return new CatmullRomCurve3(points, true, "centripetal", 0.12);
};

const AnimatedBoundary: React.FC<{ region: BoundaryRegion; active: boolean; reduced: boolean; time: number }> = ({ region, active, reduced, time }) => {
  const curve = useMemo(() => boundaryCurve(region), [region]);
  const coreGeometry = useMemo(() => new TubeGeometry(curve, 128, 0.085, 6, true), [curve]);
  const haloGeometry = useMemo(() => new TubeGeometry(curve, 128, 0.34, 6, true), [curve]);
  const coreMaterial = useRef<MeshBasicMaterial>(null);
  const haloMaterial = useRef<MeshBasicMaterial>(null);
  const sparkMaterial = useRef<SpriteMaterial>(null);
  const trailMaterial = useRef<SpriteMaterial>(null);
  const spark = useRef<Sprite>(null);
  const trail = useRef<Sprite>(null);
  const fadeElapsed = useRef(0);

  useFrame((_, delta) => {
    if (!active) fadeElapsed.current += delta;
    const fade = active ? 1 : Math.max(0, 1 - fadeElapsed.current / FADE_SECONDS);
    const pulse = active && !reduced ? 0.92 + Math.sin(time * 2.2) * 0.08 : active ? 1 : fade;
    if (coreMaterial.current) coreMaterial.current.opacity = 0.44 * pulse * fade;
    if (haloMaterial.current) haloMaterial.current.opacity = 0.22 * pulse * fade;

    const cometVisible = !reduced && (active || fade > 0);
    if (!cometVisible) {
      if (spark.current) spark.current.visible = false;
      if (trail.current) trail.current.visible = false;
      return;
    }
    const progress = ((time % SWEEP_SECONDS) + SWEEP_SECONDS) % SWEEP_SECONDS / SWEEP_SECONDS;
    if (spark.current) {
      spark.current.visible = true;
      spark.current.position.copy(curve.getPointAt(progress));
    }
    if (trail.current) {
      trail.current.visible = true;
      trail.current.position.copy(curve.getPointAt((progress + 0.965) % 1));
    }
    if (sparkMaterial.current) sparkMaterial.current.opacity = 0.94 * fade;
    if (trailMaterial.current) trailMaterial.current.opacity = 0.58 * fade;
  });

  return <>
    <mesh geometry={haloGeometry} renderOrder={20}>
      <meshBasicMaterial ref={haloMaterial} color={CHAMPAGNE} transparent opacity={0} blending={AdditiveBlending} side={DoubleSide} depthTest={false} depthWrite={false} toneMapped={false} />
    </mesh>
    <mesh geometry={coreGeometry} renderOrder={21}>
      <meshBasicMaterial ref={coreMaterial} color={WARM_WHITE} transparent opacity={0} blending={AdditiveBlending} side={DoubleSide} depthTest={false} depthWrite={false} toneMapped={false} />
    </mesh>
    <sprite ref={trail} renderOrder={22} scale={[4.8, 4.8, 1]}>
      <spriteMaterial ref={trailMaterial} map={glowTexture()} color={CHAMPAGNE} transparent opacity={0} blending={AdditiveBlending} depthTest={false} depthWrite={false} toneMapped={false} />
    </sprite>
    <sprite ref={spark} renderOrder={23} scale={[2.6, 2.6, 1]}>
      <spriteMaterial ref={sparkMaterial} map={glowTexture()} color={WARM_WHITE} transparent opacity={0} blending={AdditiveBlending} depthTest={false} depthWrite={false} toneMapped={false} />
    </sprite>
  </>;
};

export const SelectionBoundaryVfx: React.FC<{
  chart: FilmChartPayload;
  target: FilmSceneTarget | null;
  reduced: boolean;
  time: number;
}> = ({ chart, target, reduced, time }) => {
  const identity = target ? `${target.kind}:${target.id}:${target.bodyId ?? ""}:${target.houseNumber ?? ""}` : "";
  const regions = useMemo(() => target ? regionsForTarget(chart, target) : [], [chart, identity]);
  const activeEntries = useRef<BoundaryEntry[]>([]);
  const nextId = useRef(0);
  const timers = useRef<number[]>([]);
  const [active, setActive] = useState<BoundaryEntry[]>([]);
  const [fading, setFading] = useState<BoundaryEntry[]>([]);

  useEffect(() => {
    const previous = activeEntries.current;
    const next = regions.map((region) => ({ id: ++nextId.current, region }));
    activeEntries.current = next;
    setActive(next);
    if (!previous.length) return;

    setFading((current) => [...current, ...previous]);
    const previousIds = new Set(previous.map((entry) => entry.id));
    const timer = window.setTimeout(() => {
      setFading((current) => current.filter((entry) => !previousIds.has(entry.id)));
      timers.current = timers.current.filter((item) => item !== timer);
    }, FADE_SECONDS * 1000);
    timers.current.push(timer);
  }, [chart, identity, regions]);

  useEffect(() => () => timers.current.forEach((timer) => window.clearTimeout(timer)), []);

  return <>
    {fading.map((entry) => <AnimatedBoundary key={entry.id} region={entry.region} active={false} reduced={reduced} time={time} />)}
    {active.map((entry) => <AnimatedBoundary key={entry.id} region={entry.region} active reduced={reduced} time={time} />)}
  </>;
};
