import { useEffect, useMemo, useRef, useState } from "react";
import { useFrame } from "@react-three/fiber";
import {
  AdditiveBlending,
  BufferGeometry,
  Color,
  DoubleSide,
  Float32BufferAttribute,
  LoadingManager,
  MeshStandardMaterial,
  type MeshBasicMaterial,
  type Object3D,
  type PointsMaterial,
  Vector3,
} from "three";
import { GLTFLoader } from "three/examples/jsm/loaders/GLTFLoader.js";
import { NAK_SPAN, place } from "../../src/storyboard/placement";
import { NAKSHATRA_SPATIAL_PATTERNS } from "../../src/storyboard/nakshatra-spatial-patterns";
import { bodyLongitude, R, lonToVec } from "../../src/lib/astro";
import { glowTexture } from "../../src/lib/textures";
import { disposeObject } from "./PlanetModel";
import type { FilmChartPayload } from "./chart";

const ZODIAC_OUTER_RADIUS = R + 10.6;
const OUTER_SCALE = ZODIAC_OUTER_RADIUS / 5.2;
const SOURCE_NATAL_SCALE = 5.2 / 7.08;
const NAKSHATRA_RING_RADIUS = ZODIAC_OUTER_RADIUS * (7.55 / 7.08);
const NAKSHATRA_RELIC_SCALE = 0.5 * OUTER_SCALE;
const NAKSHATRA_ARTWORK_HEIGHT = 0.28 * SOURCE_NATAL_SCALE * OUTER_SCALE;
const CORE_LINE_WIDTH = 0.006 * OUTER_SCALE;
const HALO_LINE_WIDTH = 0.012 * OUTER_SCALE;
const NODE_GLOW_SIZE = 0.07 * OUTER_SCALE;
const NODE_CORE_SIZE = 0.048 * OUTER_SCALE;
const PULSE_SIZE = 0.06 * OUTER_SCALE;
const RELICS = NAKSHATRA_SPATIAL_PATTERNS.map((pattern) => {
  const { index } = pattern;
  const number = String(index + 1).padStart(2, "0");
  const name = pattern.name.toLowerCase().replaceAll(" ", "_");
  return {
    index,
    longitude: (index + 0.5) * NAK_SPAN,
    url: `/models/nakshatra_relic_v2/${number}_${name}.glb`,
  };
});

type LoadedRelic = { index: number; longitude: number; object: Object3D };
type PulseEdge = { start: Vector3; end: Vector3; phase: number; speed: number };
type ConstellationGeometry = {
  core: BufferGeometry;
  halo: BufferGeometry;
  nodes: BufferGeometry;
  pulses: BufferGeometry;
  nodeBaseColors: Float32Array;
  nodePhases: number[];
  nodeSpeeds: number[];
  pulseEdges: PulseEdge[];
};

const tintRelic = (object: Object3D, natal: boolean) => object.traverse((node) => {
  if (!("isMesh" in node && node.isMesh)) return;
  const mesh = node as typeof node & { material: MeshStandardMaterial | MeshStandardMaterial[] };
  const materials = Array.isArray(mesh.material) ? mesh.material : [mesh.material];
  for (const material of materials) {
    if (!(material instanceof MeshStandardMaterial)) continue;
    const role = `${node.name} ${material.name}`.toLowerCase();
    if (!/contour|filament|satellite|star/.test(role)) continue;
    const point = /satellite|star/.test(role);
    material.color.set(natal ? (point ? "#fff8e8" : "#ffe1a0") : "#f1f6ff");
    material.emissive.set(natal ? (point ? "#fff1d0" : "#ffd37c") : "#e6efff");
    material.emissiveIntensity = point ? 2.6 : 1.8;
    material.toneMapped = false;
    material.needsUpdate = true;
  }
});

const constellationPoint = ([x, y, z]: [number, number, number]) => {
  const angle = Math.atan2(-z, x);
  const sourceRadius = Math.hypot(x, z);
  const radius = (7.55 * SOURCE_NATAL_SCALE + (sourceRadius - 10) * 0.3) * OUTER_SCALE;
  return new Vector3(
    Math.sin(angle) * radius,
    (0.02 + y * 0.24) * OUTER_SCALE,
    -Math.cos(angle) * radius,
  );
};

const pushRibbon = (vertices: number[], colors: number[], from: Vector3, to: Vector3, width: number, color: Color) => {
  const dx = to.x - from.x;
  const dz = to.z - from.z;
  const length = Math.hypot(dx, dz) || 1;
  const ox = -dz / length * width / 2;
  const oz = dx / length * width / 2;
  const corners = [
    [from.x + ox, from.y, from.z + oz], [to.x + ox, to.y, to.z + oz], [to.x - ox, to.y, to.z - oz],
    [from.x + ox, from.y, from.z + oz], [to.x - ox, to.y, to.z - oz], [from.x - ox, from.y, from.z - oz],
  ];
  for (const point of corners) {
    vertices.push(...point);
    colors.push(color.r, color.g, color.b);
  }
};

const coloredGeometry = (vertices: number[], colors: number[]) => {
  const geometry = new BufferGeometry();
  geometry.setAttribute("position", new Float32BufferAttribute(vertices, 3));
  geometry.setAttribute("color", new Float32BufferAttribute(colors, 3));
  return geometry;
};

const phaseFor = (patternIndex: number, itemIndex: number) => {
  const value = patternIndex * 0.61803398875 + itemIndex * 0.75487766625;
  return value - Math.floor(value);
};

const starBrightness = (patternIndex: number, pointIndex: number) => {
  const seed = (patternIndex * 31 + pointIndex * 17 + 13) % 101;
  return 0.2 + seed / 125;
};

const buildConstellationGeometry = (natalIndices: Set<number>): ConstellationGeometry => {
  const coreVertices: number[] = [], coreColors: number[] = [];
  const haloVertices: number[] = [], haloColors: number[] = [];
  const nodePositions: number[] = [], nodeColors: number[] = [], nodePhases: number[] = [], nodeSpeeds: number[] = [];
  const pulseEdges: PulseEdge[] = [];

  for (const pattern of NAKSHATRA_SPATIAL_PATTERNS) {
    const natal = natalIndices.has(pattern.index);
    const lineColor = new Color(natal ? "#ffd36a" : "#f2f6ff");
    const haloColor = new Color(natal ? "#ffbf4d" : "#d9e6ff");
    const nodeColor = new Color(natal ? "#fff0be" : "#f2f6ff");
    const points = pattern.points.map(constellationPoint);

    for (const [edgeIndex, [start, end]] of pattern.edges.entries()) {
      pushRibbon(coreVertices, coreColors, points[start], points[end], CORE_LINE_WIDTH, lineColor);
      pushRibbon(haloVertices, haloColors, points[start], points[end], HALO_LINE_WIDTH, haloColor);
      const brightness = starBrightness(pattern.index, edgeIndex);
      pulseEdges.push({
        start: points[start],
        end: points[end],
        phase: phaseFor(pattern.index, edgeIndex),
        speed: 0.38 + brightness * 0.1,
      });
    }

    for (const [pointIndex, point] of points.entries()) {
      nodePositions.push(point.x, point.y - 0.001 * OUTER_SCALE, point.z);
      nodeColors.push(nodeColor.r, nodeColor.g, nodeColor.b);
      nodePhases.push(phaseFor(pattern.index, pointIndex + pattern.edges.length) * Math.PI * 2);
      nodeSpeeds.push(1.55 + starBrightness(pattern.index, pointIndex) * 0.42);
    }
  }

  const nodes = new BufferGeometry();
  nodes.setAttribute("position", new Float32BufferAttribute(nodePositions, 3));
  nodes.setAttribute("color", new Float32BufferAttribute(nodeColors, 3));
  const pulses = new BufferGeometry();
  pulses.setAttribute("position", new Float32BufferAttribute(new Float32Array(pulseEdges.length * 3), 3));
  const pulseColors = pulseEdges.flatMap(() => [1, 1, 1]);
  pulses.setAttribute("color", new Float32BufferAttribute(pulseColors, 3));

  return {
    core: coloredGeometry(coreVertices, coreColors),
    halo: coloredGeometry(haloVertices, haloColors),
    nodes,
    pulses,
    nodeBaseColors: new Float32Array(nodeColors),
    nodePhases,
    nodeSpeeds,
    pulseEdges,
  };
};

export const NakshatraRelicRing: React.FC<{ chart: FilmChartPayload; time: number; reduced: boolean }> = ({ chart, time, reduced }) => {
  const [relics, setRelics] = useState<LoadedRelic[]>([]);
  const haloMaterial = useRef<MeshBasicMaterial>(null);
  const nodeMaterial = useRef<PointsMaterial>(null);
  const pulseMaterial = useRef<PointsMaterial>(null);
  const natalIndices = useMemo(() => new Set(chart.bodies.flatMap((body) => {
    const longitude = bodyLongitude(body);
    return longitude === null ? [] : [place(longitude).idx];
  })), [chart]);
  const geometry = useMemo(() => buildConstellationGeometry(natalIndices), [natalIndices]);
  const currentTime = useRef(time);
  currentTime.current = time;

  useEffect(() => {
    let cancelled = false;
    const manager = new LoadingManager();
    const loader = new GLTFLoader(manager);
    const loaded = new Set<Object3D>();
    const requests = RELICS.map((entry) => new Promise<LoadedRelic | null>((resolve) => {
      loader.load(entry.url, (gltf) => {
        const object = gltf.scene;
        if (cancelled) {
          disposeObject(object);
          resolve(null);
          return;
        }
        loaded.add(object);
        resolve({ ...entry, object });
      }, undefined, () => resolve(null));
    }));

    void Promise.all(requests).then((items) => {
      if (!cancelled) setRelics(items.filter((item): item is LoadedRelic => item !== null));
    });

    return () => {
      cancelled = true;
      manager.abort();
      loaded.forEach(disposeObject);
      loaded.clear();
    };
  }, []);

  useEffect(() => {
    for (const relic of relics) tintRelic(relic.object, natalIndices.has(relic.index));
  }, [relics, natalIndices]);

  useFrame(() => {
    const elapsed = reduced ? 0 : currentTime.current;
    const nodeColors = geometry.nodes.getAttribute("color") as Float32BufferAttribute;
    const colors = nodeColors.array as Float32Array;
    for (let index = 0; index < geometry.nodePhases.length; index++) {
      const intensity = 0.58 + ((Math.sin(elapsed * geometry.nodeSpeeds[index] + geometry.nodePhases[index]) + 1) / 2) * 0.42;
      const offset = index * 3;
      colors[offset] = geometry.nodeBaseColors[offset] * intensity;
      colors[offset + 1] = geometry.nodeBaseColors[offset + 1] * intensity;
      colors[offset + 2] = geometry.nodeBaseColors[offset + 2] * intensity;
    }
    nodeColors.needsUpdate = true;

    const pulsePositions = geometry.pulses.getAttribute("position") as Float32BufferAttribute;
    geometry.pulseEdges.forEach((edge, index) => {
      const cycle = (elapsed * edge.speed + edge.phase * 2) % 2;
      const progress = cycle <= 1 ? cycle : 2 - cycle;
      pulsePositions.setXYZ(
        index,
        edge.start.x + (edge.end.x - edge.start.x) * progress,
        edge.start.y + (edge.end.y - edge.start.y) * progress + 0.002 * OUTER_SCALE,
        edge.start.z + (edge.end.z - edge.start.z) * progress,
      );
    });
    pulsePositions.needsUpdate = true;
    if (haloMaterial.current) haloMaterial.current.opacity = 0.3 + (Math.sin(elapsed * 0.9) + 1) * 0.04;
    if (pulseMaterial.current) pulseMaterial.current.opacity = 0.65 + (Math.sin(elapsed * 1.4) + 1) * 0.2;
    if (nodeMaterial.current) nodeMaterial.current.opacity = 0.84 + (Math.sin(elapsed * 1.1) + 1) * 0.08;
  });

  return <>
    <mesh geometry={geometry.halo} renderOrder={5}>
      <meshBasicMaterial ref={haloMaterial} vertexColors side={DoubleSide} transparent opacity={0.34} blending={AdditiveBlending} depthTest={false} depthWrite={false} toneMapped={false} />
    </mesh>
    <mesh geometry={geometry.core} renderOrder={6}>
      <meshBasicMaterial vertexColors side={DoubleSide} transparent opacity={0.95} blending={AdditiveBlending} depthTest={false} depthWrite={false} toneMapped={false} />
    </mesh>
    <points geometry={geometry.nodes} renderOrder={7}>
      <pointsMaterial ref={nodeMaterial} map={glowTexture()} vertexColors size={NODE_GLOW_SIZE} sizeAttenuation transparent opacity={0.92} blending={AdditiveBlending} depthTest={false} depthWrite={false} toneMapped={false} />
    </points>
    <points geometry={geometry.nodes} renderOrder={8}>
      <pointsMaterial color="#fffdf5" map={glowTexture()} size={NODE_CORE_SIZE} sizeAttenuation transparent opacity={0.95} blending={AdditiveBlending} depthTest={false} depthWrite={false} toneMapped={false} />
    </points>
    <points geometry={geometry.pulses} renderOrder={9}>
      <pointsMaterial ref={pulseMaterial} map={glowTexture()} vertexColors size={PULSE_SIZE} sizeAttenuation transparent opacity={0.85} blending={AdditiveBlending} depthTest={false} depthWrite={false} toneMapped={false} />
    </points>
    {relics.map(({ index, longitude, object }) => {
      const center = lonToVec(longitude, NAKSHATRA_RING_RADIUS, NAKSHATRA_ARTWORK_HEIGHT);
      return <group key={index} position={center} rotation={[0, -longitude * Math.PI / 180, 0]} scale={NAKSHATRA_RELIC_SCALE}>
        <primitive object={object} />
      </group>;
    })}
  </>;
};
