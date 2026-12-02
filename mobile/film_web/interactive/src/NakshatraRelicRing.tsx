import { useEffect, useMemo, useRef, useState, type FC } from "react";
import { useFrame } from "@react-three/fiber";
import { AdditiveBlending, LoadingManager, Matrix4, MeshStandardMaterial, Sprite, Vector3, type Mesh, type Object3D, type SpriteMaterial } from "three";
import { GLTFLoader } from "three/examples/jsm/loaders/GLTFLoader.js";
import { NAK_SPAN, place } from "../../src/storyboard/placement";
import { bodyLongitude, R, lonToVec } from "../../src/lib/astro";
import { glowTexture } from "../../src/lib/textures";
import { disposeObject } from "./PlanetModel";
import type { FilmChartPayload } from "./chart";

const NAKSHATRA_BAND_INNER_RADIUS = R + 1.6;
const NAKSHATRA_BAND_OUTER_RADIUS = R + 9.2;
const NAKSHATRA_RING_RADIUS = (NAKSHATRA_BAND_INNER_RADIUS + NAKSHATRA_BAND_OUTER_RADIUS) / 2;
const SOURCE_NATAL_SCALE = 5.2 / 7.08;
const NAKSHATRA_SCALE = NAKSHATRA_RING_RADIUS / (7.55 * SOURCE_NATAL_SCALE);
const NAKSHATRA_RELIC_SCALE = 0.5 * NAKSHATRA_SCALE;
const NAKSHATRA_ARTWORK_HEIGHT = 0.28 * SOURCE_NATAL_SCALE * NAKSHATRA_SCALE;
const BLUE_GLOW_SIZE = 2.4;
const GOLD_GLOW_SIZE = 1.45;
const NAKSHATRA_NAMES = [
  "Ashwini", "Bharani", "Krittika", "Rohini", "Mrigashira", "Ardra", "Punarvasu", "Pushya", "Ashlesha",
  "Magha", "Purva_Phalguni", "Uttara_Phalguni", "Hasta", "Chitra", "Swati", "Vishakha", "Anuradha",
  "Jyeshtha", "Mula", "Purva_Ashadha", "Uttara_Ashadha", "Shravana", "Dhanishta", "Shatabhisha",
  "Purva_Bhadrapada", "Uttara_Bhadrapada", "Revati",
] as const;
const RELICS = NAKSHATRA_NAMES.map((name, index) => ({
  index,
  longitude: (index + 0.5) * NAK_SPAN,
  url: `/models/${String(index + 1).padStart(2, "0")}_${name.toLowerCase()}.glb`,
}));

type LoadedRelic = { index: number; longitude: number; object: Object3D };
type GlowStyle = { color: string; emissive: string; intensity: number };
const connectionPointCache = new WeakMap<Object3D, Vector3[]>();

const connectionPointsFor = (root: Object3D) => {
  const cached = connectionPointCache.get(root);
  if (cached) return cached;
  root.updateWorldMatrix(true, true);
  const toParentSpace = root.parent?.matrixWorld.clone().invert() ?? new Matrix4();
  const vertices: Vector3[] = [];
  root.traverse((node) => {
    if (!node.name.toLowerCase().includes("star")) return;
    const mesh = node as Mesh;
    const position = mesh.geometry?.getAttribute("position");
    if (!position) return;
    const seen = new Set<string>();
    for (let index = 0; index < position.count; index++) {
      const point = new Vector3(position.getX(index), position.getY(index), position.getZ(index))
        .applyMatrix4(node.matrixWorld)
        .applyMatrix4(toParentSpace);
      const key = `${point.x.toFixed(3)}:${point.y.toFixed(3)}:${point.z.toFixed(3)}`;
      if (!seen.has(key)) { seen.add(key); vertices.push(point); }
    }
  });

  const clusters: Vector3[][] = [];
  for (const point of vertices) {
    const cluster = clusters.find((candidate) => candidate.some((other) => other.distanceToSquared(point) < 0.0121));
    if (cluster) cluster.push(point);
    else clusters.push([point]);
  }
  const points = clusters.filter((cluster) => cluster.length >= 3).map((cluster) =>
    cluster.reduce((center, point) => center.add(point), new Vector3()).multiplyScalar(1 / cluster.length));
  if (points.length > 1) {
    const center = points.reduce((sum, point) => sum.add(point), new Vector3()).multiplyScalar(1 / points.length);
    points.sort((a, b) => Math.atan2(a.y - center.y, a.x - center.x) - Math.atan2(b.y - center.y, b.x - center.x));
  }
  connectionPointCache.set(root, points);
  return points;
};

const TravelingConnectionGlow: FC<{ object: Object3D; time: number; reduced: boolean }> = ({ object, time, reduced }) => {
  const points = useMemo(() => connectionPointsFor(object), [object]);
  const sprites = useRef<(Sprite | null)[]>([]);
  const nodeSprites = useRef<(Sprite | null)[]>([]);
  useFrame(() => {
    if (points.length < 2) return;
    const phase = reduced ? 0 : ((time * 0.42) % 1 + 1) % 1;
    nodeSprites.current.forEach((sprite, index) => {
      if (!sprite) return;
      const distance = Math.abs(index - phase * points.length);
      const wrappedDistance = Math.min(distance, points.length - distance);
      const travelingPulse = Math.max(0, 1 - wrappedDistance / 2.5);
      const twinkle = reduced ? 0.72 : 0.5 + 0.5 * Math.sin(time * 3.2 + index * 1.73);
      const pulse = Math.max(travelingPulse, twinkle * 0.62);
      (sprite.material as SpriteMaterial).opacity = 0.38 + pulse * 0.62;
      const diameter = (0.24 + pulse * 0.3) * (index % 4 === 0 ? 1.2 : 1);
      sprite.scale.set(diameter, diameter, 1);
    });
    const trail = [0, 0.11, 0.22];
    const opacity = [1, 0.82, 0.66];
    const size = [0.48, 0.36, 0.28];
    sprites.current.forEach((sprite, index) => {
      if (!sprite) return;
      const position = ((phase - trail[index] + 1) % 1) * points.length;
      const pointIndex = Math.floor(position) % points.length;
      sprite.position.copy(points[pointIndex]).lerp(points[(pointIndex + 1) % points.length], position - Math.floor(position));
      const pulse = reduced ? 0.5 : 0.5 + 0.5 * Math.sin(time * 4.2 + index * 1.7);
      (sprite.material as SpriteMaterial).opacity = opacity[index] * (0.62 + pulse * 0.38);
      const diameter = size[index] * (1.15 + pulse * 0.4);
      sprite.scale.set(diameter, diameter, 1);
    });
  });

  if (points.length < 2) return null;
  return <>
    {points.map((point, index) => <sprite
      key={`node-${index}`}
      ref={(sprite) => { nodeSprites.current[index] = sprite; }}
      position={point}
      scale={[0.5, 0.5, 1]}
      renderOrder={11}
    >
      <spriteMaterial map={glowTexture()} color={index % 4 === 0 ? "#ffd45b" : index % 2 === 0 ? "#74d9ff" : "#fff5cf"} transparent opacity={0.5} blending={AdditiveBlending} depthTest={false} depthWrite={false} toneMapped={false} />
    </sprite>)}
    {["#74d9ff", "#ffd45b", "#fff5cf"].map((color, index) => <sprite
      key={color}
      ref={(sprite) => { sprites.current[index] = sprite; }}
      position={points[0]}
      scale={[0.82, 0.82, 1]}
      renderOrder={12}
    >
      <spriteMaterial map={glowTexture()} color={color} transparent opacity={0.7} blending={AdditiveBlending} depthTest={false} depthWrite={false} toneMapped={false} />
    </sprite>)}
  </>;
};

const tintRelic = (object: Object3D, natal: boolean) => object.traverse((node) => {
  if (!("isMesh" in node && node.isMesh)) return;
  const mesh = node as typeof node & { material: MeshStandardMaterial | MeshStandardMaterial[] };
  const materials = Array.isArray(mesh.material) ? mesh.material : [mesh.material];
  for (const material of materials) {
    if (!(material instanceof MeshStandardMaterial)) continue;
    const role = `${node.name} ${material.name}`.toLowerCase();
    let style: GlowStyle | null = null;
    if (/contour/.test(role)) {
      style = { color: "#fff0bf", emissive: "#ffd34f", intensity: natal ? 5.5 : 4.8 };
    } else if (/filament/.test(role)) {
      style = { color: "#c1e9ff", emissive: "#48a9ff", intensity: natal ? 5.0 : 4.4 };
    } else if (/satellite/.test(role)) {
      style = { color: "#fff0bb", emissive: "#ffca43", intensity: natal ? 6.2 : 5.4 };
    } else if (/star/.test(role)) {
      style = { color: "#fff9de", emissive: "#ffe7a3", intensity: natal ? 7.2 : 6.4 };
    }
    if (!style) continue;
    material.color.set(style.color);
    material.emissive.set(style.emissive);
    material.emissiveIntensity = style.intensity;
    material.toneMapped = false;
    material.needsUpdate = true;
  }
});

export const NakshatraRelicRing: React.FC<{ chart: FilmChartPayload; focusLongitude?: number; time: number; reduced: boolean }> = ({ chart, focusLongitude, time, reduced }) => {
  const [relics, setRelics] = useState<LoadedRelic[]>([]);
  const focusedIndex = focusLongitude === undefined ? null : place(focusLongitude).idx;
  const natalIndices = useMemo(() => new Set(chart.bodies.flatMap((body) => {
    const longitude = bodyLongitude(body);
    return longitude === null ? [] : [place(longitude).idx];
  })), [chart]);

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
        resolve({ index: entry.index, longitude: entry.longitude, object });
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

  return <>
    {relics.map(({ index, longitude, object }) => {
      const center = lonToVec(longitude, NAKSHATRA_RING_RADIUS, NAKSHATRA_ARTWORK_HEIGHT);
      const facing = longitude * Math.PI / 180 - Math.PI / 2;
      const focused = index === focusedIndex;
      return <group key={index} position={center} rotation={[0, facing, 0]} scale={NAKSHATRA_RELIC_SCALE}>
        {!focused && <>
          <sprite renderOrder={4} scale={[BLUE_GLOW_SIZE, BLUE_GLOW_SIZE, 1]}>
            <spriteMaterial map={glowTexture()} color="#238cff" transparent opacity={natalIndices.has(index) ? 0.34 : 0.25} blending={AdditiveBlending} depthWrite={false} toneMapped={false} />
          </sprite>
          <sprite renderOrder={5} scale={[GOLD_GLOW_SIZE, GOLD_GLOW_SIZE, 1]}>
            <spriteMaterial map={glowTexture()} color="#ffd45b" transparent opacity={natalIndices.has(index) ? 0.36 : 0.27} blending={AdditiveBlending} depthWrite={false} toneMapped={false} />
          </sprite>
        </>}
        <primitive object={object} />
        {focused && <TravelingConnectionGlow object={object} time={time} reduced={reduced} />}
      </group>;
    })}
  </>;
};
