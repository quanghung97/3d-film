// Vành hoàng đạo dựng lại sát đoạn quay lá số tham khảo (inspo/Screen Recording 2026-11-23 at 16.05.18.mov), lần 3.
// Bố cục từ tâm ra ngoài, đúng như clip:
//   tâm: hai vòng mảnh + số La Mã trắng có chân (12 nhà)
//   dải ký hiệu: 12 ký hiệu cung glow vàng-trắng nằm phẳng trên mặt đĩa, đầu chữ hướng vào tâm
//   vòng trong + vòng gạch đứt + vòng chính R (hành tinh nằm trên vòng này) + vạch chia 5°
//   dải vừa chỗ của constellation art cũ: 27 Nakshatra GLB phát sáng xanh và vàng
//   ngoài cùng: một vòng cyan + một vòng "con quay" hơi nghiêng xoay chậm
//   nan hoa: 12 đường thẳng dài cắt qua cả đĩa
// Mọi nét là ống sáng có quầng (neon.tsx), dày cố định theo pixel nên cận hay xa đều giữ chất "nét sáng".
// Góp ý 23/11 (lần 3b): "giảm số đường nét, giảm opacity để tránh rối" → bỏ vòng đôi, vạch 1°, 2 vòng con quay; nét mờ hơn.
// intro (0..1, chỉ ở shot 4): các vòng quét vào, ký hiệu neon chập chờn rồi bừng sáng như clip.
import { useMemo } from "react";
import { AdditiveBlending, BufferGeometry, DoubleSide, Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "../../interactive/src/chart";
import { HOUSE_GLYPH_RADIUS, HOUSE_MARKER_RADIUS, R, SIGN_GLYPHS, houseMid, lonToVec, signIndex } from "../lib/astro";
import { glowTexture } from "../lib/textures";
import { SelectionBoundaryVfx } from "./SelectionBoundaryVfx";
import { Flat, GlowMesh, dashGeo, neonCore, neonHalo, ringGeo, romanTex, segsGeo } from "./neon";
import { StellarParticles, createAmbientStardust, type StellarParticle } from "./StellarParticles";

const INNER = R - 3.2;
const RING_BLUE = "#49ccff";
const SIGN_CORE = "#FFF8E8";
const SIGN_HALO = "#D2BFA1";
const ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"];

// Bán kính các lớp (đơn vị cảnh; R = 48).
const HUB_A = 25.5, ROMAN_R = HOUSE_MARKER_RADIUS, HUB_C = 32.2;
const GLYPH_R = HOUSE_GLYPH_RADIUS;
const OUT_A = R + 10.6, SPOKE_OUT = R + 22;

const hash = (n: number) => { const x = Math.sin(n * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); };
const ramp = (x: number, a: number, b: number) => Math.max(0, Math.min(1, (x - a) / (b - a)));

/** Neon bật: chập chờn vài khung rồi sáng hẳn (như ký hiệu trong clip). */
const ignite = (local: number, start: number, seed: number) => {
  if (local < start) return 0;
  if (local > start + 12) return 1;
  return hash(seed * 31 + Math.floor(local)) > 0.42 ? 0.9 : 0.12;
};

export const ZodiacRing: React.FC<{
  chart: FilmChartPayload; houseGlow: Record<number, number>; focusLon?: number; selectedTarget: FilmSceneTarget | null;
  reduced: boolean; camPos: Vector3; t: number; strength: number;
  /** Shot 4: frame cục bộ để diễn lại nhịp của clip (vòng quét vào → chòm sao → neon bừng). */
  intro?: number;
}> = ({ chart, houseGlow, focusLon, selectedTarget, reduced, camPos, t, strength, intro }) => {
  const g = useMemo(() => {
    const ticks: [Vector3, Vector3][] = [];
    for (let d = 0; d < 360; d += 5) ticks.push([lonToVec(d, R - (d % 30 === 0 ? 1.4 : 0.8)), lonToVec(d, R)]);
    const spokes: [Vector3, Vector3][] = Array.from({ length: 12 }, (_, i) => [lonToVec(i * 30, HUB_A), lonToVec(i * 30, SPOKE_OUT)]);
    return {
      hubA: ringGeo(HUB_A), hubC: ringGeo(HUB_C),
      inner: ringGeo(INNER), dash: dashGeo(INNER + 1.35, 200, 0.45), main: ringGeo(R),
      outA: ringGeo(OUT_A), gyro: [ringGeo(R + 17)],
      ticks: segsGeo(ticks), spokes: segsGeo(spokes),
    };
  }, []);

  // Nhịp intro (frame cục bộ của shot 4). Ngoài shot 4: mọi thứ đã hiện đủ.
  const L = intro ?? 1e4;
  const sweep = (i: number) => ramp(L, 2 + i * 4, 20 + i * 4); // vòng quét vào lần lượt
  const discIn = ramp(L, 26, 58);
  const s = strength;

  const ring = (geo: BufferGeometry, px: number, o: number, i: number) => {
    const shimmer = reduced ? 1 : 0.88 + 0.12 * Math.sin(t * 1.15 + i * 0.83);
    return <GlowMesh geo={geo} color={RING_BLUE} px={px} o={o * s * sweep(i) * shimmer} halo={1.65} />;
  };

  const ringSparkles = useMemo<StellarParticle[]>(() => [HUB_A, HUB_C, INNER, R, OUT_A].flatMap((radius, ringIndex) =>
    Array.from({ length: 14 }, (_, index) => {
      const angle = hash(ringIndex * 100 + index * 17 + 5) * Math.PI * 2;
      const p = lonToVec(angle * 180 / Math.PI, radius, 0.1);
      return {
        position: [p.x, p.y, p.z],
        velocity: [0, 0, 0],
        color: [0.2, 0.68 + hash(index + 7) * 0.28, 1],
        size: 0.34 + Math.pow(hash(index + ringIndex * 43 + 13), 1.5) * 1.15,
        phase: hash(index + ringIndex * 59 + 23),
        progress: 1,
        drift: 0,
      };
    })), []);

  return (
    <group>
      {/* Nền đĩa xanh than rất nhẹ, như mặt đĩa trong clip. */}
      <mesh rotation={[-Math.PI / 2, 0, 0]} position={[0, -0.05, 0]}>
        <circleGeometry args={[OUT_A + 0.8, 128]} />
        <meshBasicMaterial color="#0d1a3a" transparent opacity={0.22 * s * discIn} blending={AdditiveBlending} depthWrite={false} side={DoubleSide} />
      </mesh>

      {/* Ngoài cùng: vòng con quay nghiêng, xoay lệch nhịp — tạo các cung cyan quét ngang khung. */}
      <group rotation={[0.06 + 0.01 * Math.sin(t * 0.3), t * 0.02, -0.05]}>
        <GlowMesh geo={g.gyro[0]} color={RING_BLUE} px={1.8} o={0.48 * s * sweep(0)} halo={1.8} />
      </group>
      {ring(g.outA, 1.6, 0.5, 1)}

      {/* Vòng chính (hành tinh nằm trên vòng này) + vạch chia 5°, vòng trong + vòng gạch đứt. */}
      {ring(g.main, 2.0, 0.68, 2)}
      <GlowMesh geo={g.ticks} color={RING_BLUE} px={0.9} o={0.42 * s * sweep(3)} halo={1.25} />
      {ring(g.inner, 1.7, 0.58, 3)}
      <group rotation={[0, -t * 0.03, 0]}>{ring(g.dash, 1.1, 0.48, 4)}</group>

      {/* Tâm: hai vòng kẹp số La Mã. */}
      {ring(g.hubA, 1.3, 0.5, 5)}
      {ring(g.hubC, 1.4, 0.54, 5)}
      <GlowMesh geo={g.spokes} color={RING_BLUE} px={0.85} o={0.34 * s * discIn} halo={0.9} />
      <StellarParticles particles={ringSparkles} opacity={0.9 * s * discIn} reduced={reduced} />

      {/* House được nói tới: quầng champagne nhẹ quanh số La Mã. */}
      {chart.houses?.map((house) => {
        const index = signIndex(house.sign);
        if (index === null) return null;
        const glow = houseGlow[house.number] ?? 0;
        const pos = houseMid(chart, house.number, HOUSE_MARKER_RADIUS, 0.04);
        if (!pos) return null;
        return <group key={house.id}>
          {glow > 0.01 && <sprite position={pos} scale={[6 + glow * 2, 6 + glow * 2, 1]}><spriteMaterial map={glowTexture()} color={SIGN_HALO} transparent opacity={0.7 * glow * s} blending={AdditiveBlending} depthWrite={false} /></sprite>}
          <Flat lon={index * 30 + 15} r={ROMAN_R} w={5.6} h={2.8} map={romanTex(ROMAN[house.number - 1])} color="#ffffff" o={(0.55 + 0.35 * glow) * s * discIn} />
        </group>;
      })}

      {/* Ký hiệu cung nằm phẳng trên đĩa: quầng champagne + lõi trắng ấm. */}
      {SIGN_GLYPHS.map((glyph, i) => {
        const mid = i * 30 + 15;
        const p = lonToVec(mid, GLYPH_R);
        const near = 1 - Math.min(1, Math.max(0, (p.distanceTo(camPos) - 25) / 90));
        const d = focusLon === undefined ? 180 : Math.abs(((focusLon - mid + 540) % 360) - 180);
        const focus = Math.max(0, 1 - d / 22);
        const breathe = 0.86 + 0.14 * Math.sin(t * 1.4 + i * 1.3);
        const on = intro === undefined ? 1 : ignite(L, 92 + ((i * 5) % 12) * 3, i);
        const k = Math.min(1.18, (0.78 + 0.18 * near + 0.4 * focus) * breathe) * s * on;
        const size = 7.6 + 1.2 * focus;
        return (
          <group key={glyph}>
            <Flat lon={mid} r={GLYPH_R} w={size * 1.7} h={size * 1.7} map={neonHalo(glyph)} color={SIGN_HALO} o={Math.min(1.35, 1.2 * k)} y={0.02} toneMapped={false} />
            <Flat lon={mid} r={GLYPH_R} w={size} h={size} map={neonCore(glyph)} color={SIGN_CORE} o={Math.min(1.2, 1.1 * k)} y={0.05} toneMapped={false} />
          </group>
        );
      })}

      <SelectionBoundaryVfx chart={chart} target={selectedTarget} reduced={reduced} time={t} />
    </group>
  );
};

/** Bụi sao vàng/xanh trôi qua không gian 3D quanh lá số. */
export const Bokeh: React.FC<{ t: number; o: number; reduced?: boolean }> = ({ o, reduced = false }) => {
  const particles = useMemo(createAmbientStardust, []);
  if (o <= 0.01) return null;
  return <StellarParticles particles={particles} opacity={Math.min(1, o * 1.8)} reduced={reduced} wrap bounds={[78, 36, 78]} />;
};
