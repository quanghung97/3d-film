// Vành hoàng đạo dựng lại sát đoạn quay lá số tham khảo (inspo/Screen Recording 2026-11-23 at 16.05.18.mov), lần 3.
// Bố cục từ tâm ra ngoài, đúng như clip:
//   tâm: hai vòng mảnh + số La Mã trắng có chân (12 nhà)
//   dải ký hiệu: 12 nét chữ ký cung từ feature/3d, glow theo màu hành cung và dịu ở góc nhìn toàn cảnh
//   vành hành tinh gồm vòng trong, vòng gạch đứt và vòng chính có vạch chia 5°
//   dải vừa chỗ của constellation art cũ: 27 Nakshatra GLB phát sáng xanh và vàng
//   ngoài cùng: một vòng cyan + một vòng "con quay" hơi nghiêng xoay chậm
//   nan hoa: 12 đường thẳng dài cắt qua cả đĩa
// Mọi nét là ống sáng có quầng (neon.tsx), dày cố định theo pixel nên cận hay xa đều giữ chất "nét sáng".
// Góp ý 23/11 (lần 3b): "giảm số đường nét, giảm opacity để tránh rối" → bỏ vòng đôi, vạch 1°, 2 vòng con quay; nét mờ hơn.
// intro (0..1, chỉ ở shot 4): các vòng quét vào, ký hiệu neon chập chờn rồi bừng sáng như clip.
import { useMemo } from "react";
import { useThree } from "@react-three/fiber";
import { AdditiveBlending, BufferGeometry, Color, CurvePath, DoubleSide, Float32BufferAttribute, LineCurve3, ShaderMaterial, TubeGeometry, Vector3 } from "three";
import { mergeGeometries } from "three/examples/jsm/utils/BufferGeometryUtils.js";
import type { FilmChartPayload, FilmSceneTarget } from "../../interactive/src/chart";
import { HOUSE_GLYPH_RADIUS, HOUSE_MARKER_RADIUS, SIGN_ART_SCALE, ZODIAC_DASH_RADIUS, ZODIAC_GYRO_RADIUS, ZODIAC_INNER_RADIUS, ZODIAC_MAIN_RADIUS, ZODIAC_OUTER_RADIUS, houseMid, lonToVec, signIndex } from "../lib/astro";
import { glowTexture } from "../lib/textures";
import { SelectionBoundaryVfx } from "./SelectionBoundaryVfx";
import { Flat, GlowMesh, dashGeo, ringGeo, romanTex, segsGeo } from "./neon";
import { StellarParticles, createAmbientStardust, type StellarParticle } from "./StellarParticles";
import { ZODIAC_SIGNATURES } from "./zodiacSignatures";

const RING_BLUE = "#49ccff";
const SIGN_HALO = "#D2BFA1";
const ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"];

// Bán kính các lớp (đơn vị cảnh).
const HUB_A = 25.5, ROMAN_R = HOUSE_MARKER_RADIUS, HUB_C = 32.2;
const GLYPH_R = HOUSE_GLYPH_RADIUS;
const SPOKE_OUT = ZODIAC_GYRO_RADIUS + 5;
const SIGN_ART_HEIGHT = 0.12;

const STAR_VERTEX_SHADER = /* glsl */ `
uniform float uTime;
uniform float uPixelScale;
uniform float uOpacity;
attribute float aSize;
attribute float aPhase;
varying float vTwinkle;
void main() {
  float wave = 0.5 + 0.5 * sin(uTime * 1.15 + aPhase);
  vTwinkle = 0.68 + 0.32 * wave;
  vec4 viewPosition = modelViewMatrix * vec4(position, 1.0);
  gl_PointSize = clamp(aSize * uPixelScale / max(1.0, -viewPosition.z) * (0.86 + wave * 0.14), 1.0, 32.0);
  gl_Position = projectionMatrix * viewPosition;
}`;

const STAR_FRAGMENT_SHADER = /* glsl */ `
uniform vec3 uColor;
uniform float uOpacity;
varying float vTwinkle;
void main() {
  float radius = length(gl_PointCoord - vec2(0.5));
  float halo = exp(-radius * radius * 24.0);
  float core = 1.0 - smoothstep(0.03, 0.17, radius);
  float alpha = (halo * 0.48 + core * 0.88) * vTwinkle * uOpacity;
  gl_FragColor = vec4(uColor * (0.82 + core * 0.7), alpha);
  #include <colorspace_fragment>
}`;

const pointForSign = (index: number, tangent: number, radial: number, height: number) => {
  const longitude = index * 30 + 15;
  const angle = longitude * Math.PI / 180;
  const point = lonToVec(longitude, GLYPH_R + radial * SIGN_ART_SCALE, height);
  point.x -= Math.sin(angle) * tangent * SIGN_ART_SCALE;
  point.z -= Math.cos(angle) * tangent * SIGN_ART_SCALE;
  return point;
};

const zodiacArt = () => ZODIAC_SIGNATURES.map((sign) => {
  const strokes = sign.strokes.map((stroke) => {
    const controls = stroke.map(([tangent, radial]) => pointForSign(sign.index, tangent, radial, SIGN_ART_HEIGHT));
    const curve = new CurvePath<Vector3>();
    controls.slice(1).forEach((point, index) => curve.add(new LineCurve3(controls[index], point)));
    const segments = Math.max(18, (controls.length - 1) * 6);
    return new TubeGeometry(curve, segments, 0.035, 6, false);
  });
  const lines = mergeGeometries(strokes, false)!;
  strokes.forEach((stroke) => stroke.dispose());

  const nodes = new Map<string, readonly [number, number]>();
  for (const point of sign.nodes) nodes.set(`${point[0].toFixed(4)}:${point[1].toFixed(4)}`, point);
  const positions: number[] = [], sizes: number[] = [], phases: number[] = [];
  [...nodes.values()].forEach(([tangent, radial], nodeIndex) => {
    const point = pointForSign(sign.index, tangent, radial, SIGN_ART_HEIGHT + 0.035);
    positions.push(point.x, point.y, point.z);
    sizes.push(nodeIndex % 4 === 0 ? 0.58 : 0.36);
    phases.push(sign.index * 0.71 + nodeIndex * 0.93);
  });
  const stars = new BufferGeometry();
  stars.setAttribute("position", new Float32BufferAttribute(positions, 3));
  stars.setAttribute("aSize", new Float32BufferAttribute(sizes, 1));
  stars.setAttribute("aPhase", new Float32BufferAttribute(phases, 1));
  return { sign, lines, stars };
});

const ZodiacStars: React.FC<{ geometry: BufferGeometry; color: string; opacity: number; time: number; reduced: boolean }> = ({ geometry, color, opacity, time, reduced }) => {
  const { camera, gl, size } = useThree();
  const fov = "fov" in camera ? camera.fov : 45;
  const material = useMemo(() => new ShaderMaterial({
    vertexShader: STAR_VERTEX_SHADER,
    fragmentShader: STAR_FRAGMENT_SHADER,
    uniforms: {
      uTime: { value: 0 },
      uPixelScale: { value: 0 },
      uOpacity: { value: 0 },
      uColor: { value: new Color(color) },
    },
    transparent: true,
    depthWrite: false,
    blending: AdditiveBlending,
    toneMapped: false,
  }), [color]);
  material.uniforms.uTime.value = reduced ? 0 : time;
  material.uniforms.uOpacity.value = opacity;
  material.uniforms.uPixelScale.value = size.height * gl.getPixelRatio() / (2 * Math.tan(fov * Math.PI / 360));
  return <points geometry={geometry} material={material} frustumCulled={false} renderOrder={2} />;
};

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
  lineColor?: string;
}> = ({ chart, houseGlow, focusLon, selectedTarget, reduced, camPos, t, strength, intro, lineColor = RING_BLUE }) => {
  const g = useMemo(() => {
    const ticks: [Vector3, Vector3][] = [];
    for (let d = 0; d < 360; d += 5) ticks.push([lonToVec(d, ZODIAC_MAIN_RADIUS - (d % 30 === 0 ? 1.4 : 0.8)), lonToVec(d, ZODIAC_MAIN_RADIUS)]);
    const spokes: [Vector3, Vector3][] = Array.from({ length: 12 }, (_, i) => [lonToVec(i * 30, HUB_A), lonToVec(i * 30, SPOKE_OUT)]);
    return {
      hubA: ringGeo(HUB_A), hubC: ringGeo(HUB_C),
      inner: ringGeo(ZODIAC_INNER_RADIUS), dash: dashGeo(ZODIAC_DASH_RADIUS, 200, 0.45), main: ringGeo(ZODIAC_MAIN_RADIUS),
      outA: ringGeo(ZODIAC_OUTER_RADIUS), gyro: [ringGeo(ZODIAC_GYRO_RADIUS)],
      ticks: segsGeo(ticks), spokes: segsGeo(spokes),
    };
  }, []);
  const art = useMemo(zodiacArt, []);
  const planetaryFocus = selectedTarget?.kind === "body" || selectedTarget?.kind === "period" || selectedTarget?.kind === "aspect";

  // Nhịp intro (frame cục bộ của shot 4). Ngoài shot 4: mọi thứ đã hiện đủ.
  const L = intro ?? 1e4;
  const sweep = (i: number) => ramp(L, 2 + i * 4, 20 + i * 4); // vòng quét vào lần lượt
  const discIn = ramp(L, 26, 58);
  const s = strength;

  const ring = (geo: BufferGeometry, px: number, o: number, i: number) => {
    const shimmer = reduced ? 1 : 0.88 + 0.12 * Math.sin(t * 1.15 + i * 0.83);
    return <GlowMesh geo={geo} color={lineColor} px={px} o={o * s * sweep(i) * shimmer} halo={1.65} />;
  };

  const ringSparkles = useMemo<StellarParticle[]>(() => [HUB_A, HUB_C, ZODIAC_INNER_RADIUS, ZODIAC_MAIN_RADIUS, ZODIAC_OUTER_RADIUS].flatMap((radius, ringIndex) =>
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
        <circleGeometry args={[ZODIAC_OUTER_RADIUS + 0.8, 128]} />
        <meshBasicMaterial color="#0d1a3a" transparent opacity={0.22 * s * discIn} blending={AdditiveBlending} depthWrite={false} side={DoubleSide} />
      </mesh>

      {/* Ngoài cùng: vòng con quay nghiêng, xoay lệch nhịp — tạo các cung cyan quét ngang khung. */}
      <group rotation={[0.06 + 0.01 * Math.sin(t * 0.3), t * 0.02, -0.05]}>
        <GlowMesh geo={g.gyro[0]} color={lineColor} px={1.8} o={0.48 * s * sweep(0)} halo={1.8} />
      </group>
      {ring(g.outA, 1.6, 0.5, 1)}

      {/* Vòng chính có vạch chia 5°, vòng trong và vòng gạch đứt. */}
      {ring(g.main, 2.0, 0.68, 2)}
      <GlowMesh geo={g.ticks} color={lineColor} px={0.9} o={0.42 * s * sweep(3)} halo={1.25} />
      {ring(g.inner, 1.7, 0.58, 3)}
      <group rotation={[0, -t * 0.03, 0]}>{ring(g.dash, 1.1, 0.48, 4)}</group>

      {/* Tâm: hai vòng kẹp số La Mã. */}
      {ring(g.hubA, 1.3, 0.5, 5)}
      {ring(g.hubC, 1.4, 0.54, 5)}
      <GlowMesh geo={g.spokes} color={lineColor} px={0.85} o={0.34 * s * discIn} halo={0.9} />
      {!planetaryFocus && <StellarParticles particles={ringSparkles} opacity={s * discIn} reduced={reduced} />}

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

      {/* Nét vẽ cung từ feature/3d, có quầng neon theo màu hành của cung và các điểm sáng nhấp nháy. */}
      {art.map(({ sign, lines, stars }) => {
        const mid = sign.index * 30 + 15;
        const p = lonToVec(mid, GLYPH_R);
        const near = 1 - Math.min(1, Math.max(0, (p.distanceTo(camPos) - 25) / 90));
        const d = focusLon === undefined ? 180 : Math.abs(((focusLon - mid + 540) % 360) - 180);
        const focus = Math.max(0, 1 - d / 22);
        // Giảm cả quầng và độ sáng khi nhìn toàn cảnh; giữ nguyên nét neon khi camera tới gần.
        const viewScale = 0.34 + 0.66 * Math.max(near, focus);
        const breathe = 0.86 + 0.14 * Math.sin(t * 1.4 + sign.index * 1.3);
        const on = intro === undefined ? 1 : ignite(L, 92 + ((sign.index * 5) % 12) * 3, sign.index);
        const k = Math.min(1.18, (0.78 + 0.18 * near + 0.4 * focus) * breathe) * s * on * viewScale;
        return (
          <group key={sign.name}>
            <GlowMesh geo={lines} color={sign.accent} px={4.2 * viewScale} o={0.88 * k} halo={2.6} />
            <GlowMesh geo={lines} color={sign.accent} px={2.1 * viewScale} o={1.08 * k} halo={1.35} />
            <GlowMesh geo={lines} color="#fff8ec" px={0.65 * viewScale} o={0.78 * k} halo={0.7} />
            {!planetaryFocus && <ZodiacStars geometry={stars} color={sign.accent} opacity={0.95 * k} time={t} reduced={reduced} />}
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
  return <StellarParticles particles={particles} opacity={Math.min(1, o * 2.1)} reduced={reduced} wrap bounds={[78, 36, 78]} />;
};
