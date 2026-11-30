// Vành hoàng đạo dựng lại sát đoạn quay lá số tham khảo (inspo/Screen Recording 2026-11-23 at 16.05.18.mov), lần 3.
// Bố cục từ tâm ra ngoài, đúng như clip:
//   tâm: hai vòng mảnh + số La Mã trắng có chân (12 nhà)
//   dải ký hiệu: 12 ký hiệu cung neon tím hồng NẰM PHẲNG trên mặt đĩa, đầu chữ hướng vào tâm
//   vòng trong + vòng gạch đứt + vòng chính R (hành tinh nằm trên vòng này) + vạch chia 5°
//   dải chòm sao: nét xanh nhạt, sao là chấm sáng
//   ngoài cùng: một vòng bạc + một vòng "con quay" hơi nghiêng xoay chậm
//   nan hoa: 12 đường thẳng dài cắt qua cả đĩa
// Mọi nét là ống sáng có quầng (neon.tsx), dày cố định theo pixel nên cận hay xa đều giữ chất "nét sáng".
// Góp ý 23/11 (lần 3b): "giảm số đường nét, giảm opacity để tránh rối" → bỏ vòng đôi, vạch 1°, 2 vòng con quay; nét mờ hơn.
// intro (0..1, chỉ ở shot 4): các vòng quét vào, chòm sao hiện, ký hiệu neon chập chờn rồi bừng sáng như clip.
import { useMemo } from "react";
import { AdditiveBlending, BufferGeometry, DoubleSide, Vector3 } from "three";
import type { FilmChartPayload } from "../../interactive/src/chart";
import { HOUSE_MARKER_RADIUS, R, SIGN_GLYPHS, houseMid, lonToVec, signIndex } from "../lib/astro";
import { glowTexture } from "../lib/textures";
import { Flat, GlowMesh, dashGeo, neonCore, neonHalo, ringGeo, romanTex, segsGeo } from "./neon";

const INNER = R - 3.2;
const SILVER = "#dfe6f5";
const PALE = "#a9c2ff";
const NEON_CORE = "#ffc4f6";
const NEON_HALO = "#c33dff";
const ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"];

// Bán kính các lớp (đơn vị cảnh; R = 48).
const HUB_A = 25.5, ROMAN_R = 29.2, HUB_C = 32.2, GLYPH_R = 38.2;
const CONST_IN = R + 1.6, CONST_OUT = R + 9.2, OUT_A = R + 10.6, SPOKE_OUT = R + 22;

// Hình chòm sao đơn giản cho 12 cung (x ∈ [-1,1] dọc kinh độ, y ∈ [0,1] ra ngoài).
const CONST: [number, number][][] = [
  [[-0.8, 0.2], [-0.3, 0.45], [0.2, 0.5], [0.7, 0.75]],
  [[-0.8, 0.3], [-0.3, 0.45], [0.0, 0.4], [0.3, 0.7], [0.8, 0.85], [0.3, 0.2]],
  [[-0.6, 0.85], [-0.6, 0.2], [0.5, 0.2], [0.5, 0.85], [-0.6, 0.85]],
  [[-0.7, 0.3], [0.0, 0.5], [0.6, 0.25], [0.0, 0.5], [0.2, 0.9]],
  [[-0.8, 0.3], [-0.3, 0.35], [0.2, 0.3], [0.4, 0.6], [0.2, 0.85], [-0.1, 0.75]],
  [[-0.8, 0.6], [-0.4, 0.5], [0.0, 0.55], [0.3, 0.3], [0.7, 0.2], [0.3, 0.8]],
  [[-0.7, 0.3], [0.0, 0.75], [0.7, 0.3], [-0.7, 0.3]],
  [[-0.8, 0.75], [-0.4, 0.6], [0.0, 0.45], [0.3, 0.25], [0.6, 0.2], [0.8, 0.4]],
  [[-0.7, 0.2], [-0.2, 0.5], [0.3, 0.5], [0.0, 0.85], [0.6, 0.75]],
  [[-0.8, 0.7], [-0.2, 0.25], [0.5, 0.3], [0.8, 0.65], [-0.8, 0.7]],
  [[-0.8, 0.5], [-0.4, 0.7], [0.0, 0.45], [0.4, 0.65], [0.8, 0.4]],
  [[-0.8, 0.8], [-0.4, 0.5], [0.0, 0.3], [0.4, 0.5], [0.8, 0.8]],
];

const hash = (n: number) => { const x = Math.sin(n * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); };
const ramp = (x: number, a: number, b: number) => Math.max(0, Math.min(1, (x - a) / (b - a)));

/** Neon bật: chập chờn vài khung rồi sáng hẳn (như ký hiệu trong clip). */
const ignite = (local: number, start: number, seed: number) => {
  if (local < start) return 0;
  if (local > start + 12) return 1;
  return hash(seed * 31 + Math.floor(local)) > 0.42 ? 0.9 : 0.12;
};

export const ZodiacRing: React.FC<{
  chart: FilmChartPayload; houseGlow: Record<number, number>; focusLon?: number; camPos: Vector3; t: number; strength: number;
  /** Shot 4: frame cục bộ để diễn lại nhịp của clip (vòng quét vào → chòm sao → neon bừng). */
  intro?: number;
}> = ({ chart, houseGlow, focusLon, camPos, t, strength, intro }) => {
  const g = useMemo(() => {
    const ticks: [Vector3, Vector3][] = [];
    for (let d = 0; d < 360; d += 5) ticks.push([lonToVec(d, R - (d % 30 === 0 ? 1.4 : 0.8)), lonToVec(d, R)]);
    const spokes: [Vector3, Vector3][] = Array.from({ length: 12 }, (_, i) => [lonToVec(i * 30, HUB_A), lonToVec(i * 30, SPOKE_OUT)]);
    const constLines: [Vector3, Vector3][] = [];
    const stars: Vector3[] = [];
    CONST.forEach((pts, i) => {
      const w = ([x, y]: [number, number]) => lonToVec(i * 30 + 15 + x * 10, CONST_IN + y * (CONST_OUT - CONST_IN), 0.03);
      for (let k = 0; k < pts.length - 1; k++) constLines.push([w(pts[k]), w(pts[k + 1])]);
      pts.forEach((p) => stars.push(w(p)));
    });
    return {
      hubA: ringGeo(HUB_A), hubC: ringGeo(HUB_C),
      inner: ringGeo(INNER), dash: dashGeo(INNER + 1.35, 200, 0.45), main: ringGeo(R),
      outA: ringGeo(OUT_A), gyro: [ringGeo(R + 17)],
      ticks: segsGeo(ticks), spokes: segsGeo(spokes), constLines: segsGeo(constLines), stars,
    };
  }, []);

  // Nhịp intro (frame cục bộ của shot 4). Ngoài shot 4: mọi thứ đã hiện đủ.
  const L = intro ?? 1e4;
  const sweep = (i: number) => ramp(L, 2 + i * 4, 20 + i * 4); // vòng quét vào lần lượt
  const discIn = ramp(L, 26, 58);
  const constIn = ramp(L, 40, 80);
  const s = strength;

  const ring = (geo: BufferGeometry, px: number, o: number, i: number, color = SILVER) => <GlowMesh geo={geo} color={color} px={px} o={o * s * sweep(i)} />;

  return (
    <group>
      {/* Nền đĩa xanh than rất nhẹ, như mặt đĩa trong clip. */}
      <mesh rotation={[-Math.PI / 2, 0, 0]} position={[0, -0.05, 0]}>
        <circleGeometry args={[OUT_A + 0.8, 128]} />
        <meshBasicMaterial color="#0d1a3a" transparent opacity={0.22 * s * discIn} blending={AdditiveBlending} depthWrite={false} side={DoubleSide} />
      </mesh>

      {/* Ngoài cùng: vòng con quay nghiêng, xoay lệch nhịp — tạo các cung bạc quét ngang khung. */}
      <group rotation={[0.06 + 0.01 * Math.sin(t * 0.3), t * 0.02, -0.05]}>
        <GlowMesh geo={g.gyro[0]} color={SILVER} px={1.6} o={0.28 * s * sweep(0)} />
      </group>
      {ring(g.outA, 1.4, 0.4, 1)}

      {/* Vòng chính (hành tinh nằm trên vòng này) + vạch chia 5°, vòng trong + vòng gạch đứt. */}
      {ring(g.main, 2.0, 0.6, 2)}
      <GlowMesh geo={g.ticks} color={SILVER} px={0.7} o={0.3 * s * sweep(3)} halo={0.3} />
      {ring(g.inner, 1.6, 0.45, 3)}
      <group rotation={[0, -t * 0.03, 0]}>{ring(g.dash, 1.0, 0.35, 4)}</group>

      {/* Tâm: hai vòng kẹp số La Mã. */}
      {ring(g.hubA, 1.2, 0.4, 5)}
      {ring(g.hubC, 1.3, 0.45, 5)}
      <GlowMesh geo={g.spokes} color={SILVER} px={0.8} o={0.22 * s * discIn} halo={0.4} />

      {/* Lát nhà đang được nói tới: phủ tím rất nhẹ (clip không có lát màu). */}
      {chart.houses?.map((house) => {
        const index = signIndex(house.sign);
        if (index === null) return null;
        const glow = houseGlow[house.number] ?? 0;
        const pos = houseMid(chart, house.number, HOUSE_MARKER_RADIUS, 0.04);
        if (!pos) return null;
        return <group key={house.id}>
          {glow > 0.01 && <sprite position={pos} scale={[6 + glow * 2, 6 + glow * 2, 1]}><spriteMaterial map={glowTexture()} color="#9f83ff" transparent opacity={0.7 * glow * s} blending={AdditiveBlending} depthWrite={false} /></sprite>}
          <Flat lon={index * 30 + 15} r={ROMAN_R} w={5.6} h={2.8} map={romanTex(ROMAN[house.number - 1])} color="#ffffff" o={(0.55 + 0.35 * glow) * s * discIn} />
        </group>;
      })}

      {/* Dải chòm sao. */}
      <GlowMesh geo={g.constLines} color={PALE} px={0.7} o={0.3 * s * constIn} halo={0.5} />
      {g.stars.map((p, j) => (
        <sprite key={j} position={p} scale={[1.1, 1.1, 1]}>
          <spriteMaterial map={glowTexture()} color="#ffffff" transparent opacity={0.6 * s * constIn * (0.75 + 0.25 * Math.sin(t * 2.1 + j * 1.7))} blending={AdditiveBlending} depthWrite={false} />
        </sprite>
      ))}

      {/* Ký hiệu cung neon nằm phẳng trên đĩa: quầng tím + lõi hồng trắng. */}
      {SIGN_GLYPHS.map((glyph, i) => {
        const mid = i * 30 + 15;
        const p = lonToVec(mid, GLYPH_R);
        const near = 1 - Math.min(1, Math.max(0, (p.distanceTo(camPos) - 25) / 90));
        const d = focusLon === undefined ? 180 : Math.abs(((focusLon - mid + 540) % 360) - 180);
        const focus = Math.max(0, 1 - d / 22);
        const breathe = 0.86 + 0.14 * Math.sin(t * 1.4 + i * 1.3);
        const on = intro === undefined ? 1 : ignite(L, 92 + ((i * 5) % 12) * 3, i);
        const k = Math.min(1.1, (0.55 + 0.15 * near + 0.45 * focus) * breathe) * s * on;
        const size = 7.6 + 1.2 * focus;
        return (
          <group key={glyph}>
            <Flat lon={mid} r={GLYPH_R} w={size * 1.7} h={size * 1.7} map={neonHalo(glyph)} color={NEON_HALO} o={0.85 * k} y={0.02} />
            <Flat lon={mid} r={GLYPH_R} w={size} h={size} map={neonCore(glyph)} color={NEON_CORE} o={k} y={0.05} />
          </group>
        );
      })}
    </group>
  );
};

/** Hạt bokeh mờ lơ lửng trên đĩa (độ sâu trường ảnh như clip). Dùng ở cảnh cận/vừa của vành. */
export const Bokeh: React.FC<{ t: number; o: number }> = ({ t, o }) => {
  const pts = useMemo(() => Array.from({ length: 90 }, (_, i) => {
    const a = hash(i) * Math.PI * 2, r = 22 + hash(i + 50) * 50;
    return { p: new Vector3(Math.cos(a) * r, 1 + hash(i + 100) * 14, Math.sin(a) * r), s: 0.35 + hash(i + 200) * 1.1, ph: hash(i + 300) * 6.28 };
  }), []);
  if (o <= 0.01) return null;
  return <>{pts.map((b, i) => (
    <sprite key={i} position={[b.p.x, b.p.y + 0.6 * Math.sin(t * 0.4 + b.ph), b.p.z]} scale={[b.s, b.s, 1]}>
      <spriteMaterial map={glowTexture()} color="#cfdcff" transparent opacity={o * (0.25 + 0.25 * Math.sin(t * 0.9 + b.ph))} blending={AdditiveBlending} depthWrite={false} />
    </sprite>
  ))}</>;
};
