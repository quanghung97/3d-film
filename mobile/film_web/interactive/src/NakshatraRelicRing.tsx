import { useEffect, useMemo, useState } from "react";
import { AdditiveBlending, LoadingManager, MeshStandardMaterial, type Object3D } from "three";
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
  url: `/models/nakshatra_relic_v2/${String(index + 1).padStart(2, "0")}_${name.toLowerCase()}.glb`,
}));

type LoadedRelic = { index: number; longitude: number; object: Object3D };
type GlowStyle = { color: string; emissive: string; intensity: number };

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

export const NakshatraRelicRing: React.FC<{ chart: FilmChartPayload }> = ({ chart }) => {
  const [relics, setRelics] = useState<LoadedRelic[]>([]);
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
      return <group key={index} position={center} rotation={[0, facing, 0]} scale={NAKSHATRA_RELIC_SCALE}>
        <sprite renderOrder={4} scale={[BLUE_GLOW_SIZE, BLUE_GLOW_SIZE, 1]}>
          <spriteMaterial map={glowTexture()} color="#238cff" transparent opacity={natalIndices.has(index) ? 0.34 : 0.25} blending={AdditiveBlending} depthWrite={false} toneMapped={false} />
        </sprite>
        <sprite renderOrder={5} scale={[GOLD_GLOW_SIZE, GOLD_GLOW_SIZE, 1]}>
          <spriteMaterial map={glowTexture()} color="#ffd45b" transparent opacity={natalIndices.has(index) ? 0.36 : 0.27} blending={AdditiveBlending} depthWrite={false} toneMapped={false} />
        </sprite>
        <primitive object={object} />
      </group>;
    })}
  </>;
};
