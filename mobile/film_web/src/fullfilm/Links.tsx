// Đường liên kết cho góc chiếu / góc hợp / trục / chủ tinh: dày, phát sáng, có đầu sáng chạy và nhãn.
// Ống (TubeGeometry) thay cho line 1px để nhìn rõ ở 1080p; hạt sáng chạy dọc đường cho thấy hướng chiếu.
import { useEffect, useMemo } from "react";
import { AdditiveBlending, type BufferAttribute, type CatmullRomCurve3, Color, DoubleSide, DynamicDrawUsage, TubeGeometry, Vector3 } from "three";
import type { FilmChartPayload } from "../../interactive/src/chart";
import { glowTexture, labelTexture, ringTexture, streakTexture } from "../lib/textures";
import { bodyPos, englishSignName, houseMid } from "../lib/astro";
import { colorOf, type Link } from "./config";
import { aspectPoint, curveFor } from "./aspect-curve";
import { StellarParticles, createLineGlitter } from "./StellarParticles";

const KIND_LABEL = "ASPECT";
const ASPECT_GOLD = "#ffd366";
const V = (x: number, y: number, z: number) => new Vector3(x, y, z);

const toLabel = (l: Link, chart: FilmChartPayload) => {
  const sign = chart.houses?.find((house) => house.number === l.to)?.sign;
  return `HOUSE ${l.to}${sign ? ` · ${englishSignName(sign).toUpperCase()}` : ""}`;
};

/**
 * Độ dày theo khoảng cách máy (góp ý 23/11): máy ở gần (đang zoom, hai đầu gần nhau) thì đường mảnh,
 * máy ở xa (toàn cảnh) giữ độ dày hiện tại. k = 0 ở ≤ 14 đơn vị, k = 1 ở ≥ 46 đơn vị.
 */
const nearK = (camDist: number) => Math.min(1, Math.max(0, (camDist - 14) / 32));

/** Chớp + sóng xung kích + lóa ngang tại đích; hitLocal = số frame kể từ lúc tia chạm (âm = chưa chạm). */
const ImpactFx: React.FC<{ at: Vector3; hitLocal: number; color: string; scale: number; fade: number }> = ({ at, hitLocal, color, scale, fade }) => {
  if (hitLocal < 0 || hitLocal > 40) return null;
  const flash = Math.exp(-hitLocal / 3.5);
  const w1 = Math.min(1, hitLocal / 18), w2 = Math.min(1, Math.max(0, (hitLocal - 5) / 22));
  return (
    <group>
      <sprite position={at} scale={[9 * scale * (0.6 + flash), 9 * scale * (0.6 + flash), 1]}><spriteMaterial map={glowTexture()} color="#ffffff" transparent opacity={0.95 * flash * fade} blending={AdditiveBlending} depthWrite={false} /></sprite>
      <sprite position={at} scale={[(3 + 22 * w1) * scale, (3 + 22 * w1) * scale, 1]}><spriteMaterial map={ringTexture()} color={color} transparent opacity={0.9 * (1 - w1) * fade} blending={AdditiveBlending} depthWrite={false} /></sprite>
      <sprite position={at} scale={[(3 + 34 * w2) * scale, (3 + 34 * w2) * scale, 1]}><spriteMaterial map={ringTexture()} color="#ffffff" transparent opacity={0.5 * (1 - w2) * fade} blending={AdditiveBlending} depthWrite={false} /></sprite>
      <sprite position={at} scale={[40 * scale * (0.4 + flash), 1.1 * scale, 1]}><spriteMaterial map={streakTexture()} color={color} transparent opacity={0.85 * Math.exp(-hitLocal / 9) * fade} blending={AdditiveBlending} depthWrite={false} /></sprite>
    </group>
  );
};

function useAspectTube(curve: CatmullRomCurve3 | null, steps: number, sides: number) {
  const tube = useMemo(() => {
    if (!curve) return null;
    const geometry = new TubeGeometry(curve, steps, 1, sides, false);
    const centers = curve.getSpacedPoints(steps);
    (geometry.attributes.position as BufferAttribute).setUsage(DynamicDrawUsage);
    return { geometry, centers };
  }, [curve, steps, sides]);
  useEffect(() => () => tube?.geometry.dispose(), [tube]);
  return tube;
}

const DanceStrand: React.FC<{ curve: CatmullRomCurve3; phase: number; color: string; opacity: number }> = ({ curve, phase, color, opacity }) => {
  const steps = 96, sides = 6;
  const tube = useAspectTube(curve, steps, sides)!;
  const { geometry, centers } = tube;
  const frames = useMemo(() => {
    const up = new Vector3(0, 1, 0);
    const maximum = Math.min(0.7, curve.getLength() * 0.045);
    return centers.map((_, index) => {
      const k = index / steps;
      const tangent = curve.getTangentAt(k).normalize();
      const side = new Vector3().crossVectors(tangent, up).normalize();
      if (side.lengthSq() < 0.001) side.set(1, 0, 0);
      const normal = new Vector3().crossVectors(tangent, side).normalize();
      return { side, normal, radius: Math.sin(k * Math.PI) * maximum, angle: k * Math.PI * 4 };
    });
  }, [curve, centers]);
  const advance = useMemo(() => new Vector3(), []);
  const { position, normal } = geometry.attributes;
  for (let index = 0; index <= steps; index++) {
    const frame = frames[index];
    advance.copy(centers[index])
      .addScaledVector(frame.side, Math.cos(frame.angle + phase) * frame.radius)
      .addScaledVector(frame.normal, Math.sin(frame.angle + phase) * frame.radius);
    for (let side = 0; side <= sides; side++) {
      const vertex = index * (sides + 1) + side;
      position.setXYZ(vertex, advance.x + normal.getX(vertex) * 0.024, advance.y + normal.getY(vertex) * 0.024, advance.z + normal.getZ(vertex) * 0.024);
    }
  }
  position.needsUpdate = true;
  return <mesh geometry={geometry}>
    <meshBasicMaterial color={color} transparent opacity={opacity} blending={AdditiveBlending} depthWrite={false} />
  </mesh>;
};

const DanceFx: React.FC<{ curve: CatmullRomCurve3; time: number; progress: number; color: string; fade: number }> = ({ curve, time, progress, color, fade }) => {
  const middle = curve.getPointAt(0.5);
  const length = curve.getLength();
  const opacity = Math.min(1, progress * 1.5) * fade;
  return <group>
    <DanceStrand curve={curve} phase={time * 2.2} color={color} opacity={0.58 * opacity} />
    <DanceStrand curve={curve} phase={-time * 2.2 + Math.PI} color="#ffffff" opacity={0.58 * opacity} />
    <sprite position={middle} scale={[length * 1.8 + 8, length * 0.8 + 6, 1]}>
      <spriteMaterial map={glowTexture()} color={color} transparent opacity={0.2 * opacity} blending={AdditiveBlending} depthWrite={false} />
    </sprite>
  </group>;
};

/** Focused aspect choreography: spiral two energy strands along the data-backed chart curve. */
export const AspectDanceLayer: React.FC<{
  chart: FilmChartPayload;
  aspectId: string | null;
  time: number;
  elapsed: number;
  reduced?: boolean;
}> = ({ chart, aspectId, time, elapsed, reduced = false }) => {
  const aspect = chart.aspects?.find((candidate) => candidate.id === aspectId);
  const link = aspect ? { id: aspect.id, from: aspect.sourcePlanet, to: aspect.targetHouseNumber, kind: "aspect" as const } : null;
  const curve = useMemo(() => link ? curveFor(link, chart) : null, [chart, link?.id]);
  if (!aspect || !link || !curve) return null;
  const local = reduced ? 3 : elapsed;
  const progress = Math.max(0, Math.min(1, local / 0.9));
  const fade = Math.min(1, Math.max(0, (local - 0.05) / 0.12));
  return local > 0.12 ? <DanceFx curve={curve} time={time} progress={progress} color={ASPECT_GOLD} fade={fade} /> : null;
};

const AspectTube: React.FC<{ curve: CatmullRomCurve3; steps: number; progress: number; radius: number; color: Color | string; opacity: number; halo?: boolean }> = ({ curve, steps, progress, radius, color, opacity, halo }) => {
  const sides = 8;
  const { geometry, centers } = useAspectTube(curve, steps, sides)!;
  const shown = Math.ceil(progress * steps);
  useMemo(() => {
    const { position, normal } = geometry.attributes;
    const tip = aspectPoint(centers, progress);
    for (let index = 0; index <= steps; index++) {
      const center = index === shown ? tip : centers[index];
      for (let side = 0; side <= sides; side++) {
        const vertex = index * (sides + 1) + side;
        position.setXYZ(vertex, center.x + normal.getX(vertex) * radius, center.y + normal.getY(vertex) * radius, center.z + normal.getZ(vertex) * radius);
      }
    }
    position.needsUpdate = true;
  }, [geometry, centers, steps, radius, progress, shown]);
  geometry.setDrawRange(0, shown * sides * 6);
  return <mesh geometry={geometry}>
    <meshBasicMaterial color={color} transparent opacity={opacity} blending={AdditiveBlending} depthWrite={false} side={halo ? DoubleSide : undefined} />
  </mesh>;
};

const OneLink: React.FC<{ l: Link; chart: FilmChartPayload; p: number; fade: number; t: number; family: string; i: number; cam: Vector3; showDest: boolean; hitLocal: number }> = ({ l, chart, p, fade, t, family, i, cam, showDest, hitLocal }) => {
  const curve = useMemo(() => curveFor(l, chart), [l, chart]);
  const color = l.kind === "aspect" ? ASPECT_GOLD : colorOf(l.from);
  const n = 160;
  const pts = useMemo(() => curve?.getSpacedPoints(n) ?? [], [curve]);
  const glitter = useMemo(() => createLineGlitter(pts, 42, i + 1), [pts, i]);
  const end = houseMid(chart, l.to, 44, 0.1);
  const tip = pts.length ? aspectPoint(pts, p) : null;
  const source = chart.bodies.find((body) => body.planet === l.from);
  const sourcePos = source ? bodyPos(source, chart) : null;
  const span = sourcePos && end ? sourcePos.distanceTo(end) : 0;
  // Khoảng cách từ máy tới điểm gần nhất trên đường (không phải tới tâm): zoom sát một đầu cũng tính là gần.
  const camDist = pts.length ? Math.min(...[0, 0.25, 0.5, 0.75, 1].map((u) => pts[Math.floor(u * n)].distanceTo(cam))) : 46;
  const k = Math.min(nearK(camDist), span < 12 ? 0.35 + span / 20 : 1);
  const full = 0.12;
  const thick = full * (0.18 + 0.82 * k);
  const halo = 1.6 + 1.6 * k; // quầng ngoài cũng hẹp lại khi gần
  const ls = 0.35 + 0.65 * k; // nhãn và điểm sáng thu nhỏ theo
  const arrived = p >= 0.98;
  // Hạt sáng chạy theo hướng chiếu sau khi đường đã vẽ xong.
  const labelAt = end?.clone().add(V(0, 4.2, 0));
  const midLabel = pts[Math.floor(n * 0.5)]?.clone().add(V(0, 1.4, 0)) ?? null;
  if (!curve || !end || !sourcePos || pts.length < 2 || !tip || !labelAt || !midLabel) return null;
  const pulses = arrived ? [0, 0.33, 0.66].map((o) => aspectPoint(pts, (t * 0.45 + o + i * 0.17) % 1)) : [];
  return (
    <group>
      {/* Lõi sáng + quầng ngoài: hai ống đồng tâm. */}
      <AspectTube curve={curve} steps={n} progress={p} radius={thick} color={new Color(color).lerp(new Color("#ffffff"), 0.45)} opacity={0.95 * fade} />
      <AspectTube curve={curve} steps={n} progress={p} radius={thick * halo} color={color} opacity={0.22 * fade} halo />
      {l.kind === "aspect" && <StellarParticles particles={glitter} opacity={0.9 * fade} progress={p} />}
      {p < 1 && <sprite position={tip} scale={[2.6 * ls, 2.6 * ls, 1]}><spriteMaterial map={glowTexture()} color="#ffffff" transparent opacity={fade} blending={AdditiveBlending} depthWrite={false} /></sprite>}
      {arrived && pulses.map((q, j) => <sprite key={j} position={q} scale={[1.3 * ls, 1.3 * ls, 1]}><spriteMaterial map={glowTexture()} color={color} transparent opacity={0.9 * fade} blending={AdditiveBlending} depthWrite={false} /></sprite>)}
      {/* Điểm nhấn khi tia chạm đích (tham khảo vecteezy "cosmic dance" / "parallel universe"):
          chớp sáng trắng → sóng xung kích lan rộng 2 vòng → quầng lóa ngang (anamorphic) → nhịp sáng còn lại. */}
      <ImpactFx at={end} hitLocal={hitLocal} color={color} scale={Math.max(0.55, ls)} fade={fade} />
      {arrived && <sprite position={end} scale={[(5 + 2 * Math.sin(t * 3)) * ls, (5 + 2 * Math.sin(t * 3)) * ls, 1]}><spriteMaterial map={ringTexture()} color={color} transparent opacity={0.7 * fade} blending={AdditiveBlending} depthWrite={false} /></sprite>}
      {/* Nhãn đích + nhãn loại liên kết giữa cung. */}
      <sprite position={labelAt} scale={[30 * ls, 3.75 * ls, 1]}><spriteMaterial map={labelTexture(toLabel(l, chart), family)} transparent opacity={(arrived && showDest ? 0.95 : 0) * fade} depthWrite={false} /></sprite>
      <sprite position={midLabel} scale={[20 * ls, 2.5 * ls, 1]}><spriteMaterial map={labelTexture(KIND_LABEL, family)} color={color} transparent opacity={Math.min(1, p * 2) * 0.9 * fade} depthWrite={false} /></sprite>
    </group>
  );
};

/** Vẽ các liên kết lần lượt (so le 10 frame), mỗi đường mất 22 frame để vẽ xong. */
export const AspectLinks: React.FC<{ links: Link[]; chart: FilmChartPayload; local: number; len: number; hold?: boolean; t: number; family: string; cam: Vector3 }> = ({ links, chart, local, len, hold, t, family, cam }) => {
  const fade = (hold ? 1 : Math.min(1, Math.max(0, (len - local) / 14))) * Math.min(1, Math.max(0, local / 4));
  if (fade <= 0) return null;
  return (
    <group>
      {links.map((l, i) => {
        const p = Math.max(0, Math.min(1, (local - 4 - i * 10) / 22));
        if (p <= 0) return null;
        const hitLocal = local - (4 + i * 10 + 22);
        // Nhiều đường cùng tới một đích: chỉ đường đầu tiên ghi nhãn đích.
        const showDest = links.findIndex((x) => x.to === l.to) === i;
        return <OneLink key={l.id} l={l} chart={chart} p={p} fade={fade} t={t} family={family} i={i} cam={cam} showDest={showDest} hitLocal={hitLocal} />;
      })}
    </group>
  );
};

/** Ánh sáng nhấn lên lát nhà là đích của liên kết. */
export const linkHouses = (links: Link[]) => links.map((l) => l.to);
export { Vector3 };
