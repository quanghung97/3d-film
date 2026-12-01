// Nét sáng kiểu đoạn quay lá số (inspo/Screen Recording 2026-11-23 at 16.05.18.mov):
// vòng bạc dày có quầng, ký hiệu cung glow champagne-trắng nằm phẳng trên mặt đĩa, số La Mã trắng có quầng.
// Không dùng hậu kỳ bloom: mỗi nét là một ống (torus/cylinder) vẽ cộng sáng với shader "lõi + quầng",
// bề dày ống tính theo khoảng cách tới máy để nét giữ độ dày gần như cố định trên màn hình.
import { useMemo } from "react";
import { AdditiveBlending, BufferGeometry, CanvasTexture, Color, CylinderGeometry, DoubleSide, Quaternion, SRGBColorSpace, ShaderMaterial, Texture, TorusGeometry, Vector3 } from "three";
import { mergeGeometries } from "three/examples/jsm/utils/BufferGeometryUtils.js";
import { lonToVec } from "../lib/astro";

const VERT = /* glsl */ `uniform float uTube; uniform float uPx; varying vec3 vN; varying vec3 vW;
void main(){
  vec3 n=normalize(normal); vec3 c=position-n*uTube;
  vec4 cw=modelMatrix*vec4(c,1.0);
  float w=distance(cameraPosition,cw.xyz)*uPx;
  vec4 wp=modelMatrix*vec4(c+n*w,1.0);
  vW=wp.xyz; vN=normalize(mat3(modelMatrix)*n);
  gl_Position=projectionMatrix*viewMatrix*wp;
}`;
const FRAG = /* glsl */ `uniform vec3 uColor; uniform float uOpacity; uniform float uPow; varying vec3 vN; varying vec3 vW;
void main(){
  float f=abs(dot(normalize(vN),normalize(cameraPosition-vW)));
  gl_FragColor=vec4(uColor,pow(f,uPow)*uOpacity);
  #include <colorspace_fragment>
}`;

/** px ≈ bán kính nét tính bằng pixel ở khung 1080p, fov ~45°. */
const PX = 0.00078;
const TUBE = 0.02;
const mat = (pow: number) => new ShaderMaterial({
  vertexShader: VERT, fragmentShader: FRAG, transparent: true, depthWrite: false, blending: AdditiveBlending, side: DoubleSide,
  uniforms: { uTube: { value: TUBE }, uPx: { value: 0 }, uColor: { value: new Color() }, uOpacity: { value: 0 }, uPow: { value: pow } },
});

/** Một nét sáng: lõi mảnh + quầng rộng mờ (giả bloom). */
export const GlowMesh: React.FC<{ geo: BufferGeometry; color: string; px: number; o: number; halo?: number }> = ({ geo, color, px, o, halo = 1 }) => {
  const core = useMemo(() => mat(1.3), []);
  const glow = useMemo(() => mat(3.2), []);
  core.uniforms.uPx.value = px * PX; core.uniforms.uColor.value.set(color); core.uniforms.uOpacity.value = o;
  glow.uniforms.uPx.value = px * 5.5 * PX; glow.uniforms.uColor.value.set(color); glow.uniforms.uOpacity.value = o * 0.2 * halo;
  if (o <= 0.002) return null;
  return <><mesh geometry={geo} material={glow} /><mesh geometry={geo} material={core} /></>;
};

/** Vòng tròn trong mặt phẳng hoàng đạo (XZ). */
export const ringGeo = (r: number) => new TorusGeometry(r, TUBE, 8, 900).rotateX(Math.PI / 2);

const Y = new Vector3(0, 1, 0);
/** Nhiều đoạn thẳng gộp thành một geometry (nan hoa, vạch chia, nét chòm sao, vòng gạch). */
export const segsGeo = (pairs: [Vector3, Vector3][]) => mergeGeometries(pairs.map(([a, b]) => {
  const d = b.clone().sub(a);
  const g = new CylinderGeometry(TUBE, TUBE, Math.max(1e-4, d.length()), 6, 1, true);
  g.applyQuaternion(new Quaternion().setFromUnitVectors(Y, d.normalize()));
  return g.translate((a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2);
}));
/** Vòng gạch đứt: `n` gạch, mỗi gạch chiếm `fill` phần của bước. */
export const dashGeo = (r: number, n: number, fill: number) => segsGeo(Array.from({ length: n }, (_, i) => {
  const a = (i * 360) / n;
  return [lonToVec(a, r), lonToVec(a + (360 / n) * fill, r)] as [Vector3, Vector3];
}));

const cache = new Map<string, Texture>();
const tex = (key: string, w: number, h: number, draw: (c: CanvasRenderingContext2D) => void) => {
  const hit = cache.get(key);
  if (hit) return hit;
  const c = document.createElement("canvas");
  c.width = w; c.height = h;
  draw(c.getContext("2d")!);
  const t = new CanvasTexture(c); t.colorSpace = SRGBColorSpace; t.anisotropy = 8; cache.set(key, t); return t;
};
const SYM = '"Apple Symbols", "Segoe UI Symbol", "Noto Sans Symbols 2", sans-serif';
/** Lõi ống neon của ký hiệu cung: nét sắc, hơi nhòe mép. */
export const neonCore = (g: string) => tex(`nc:${g}`, 256, 256, (x) => {
  x.font = `170px ${SYM}`; x.textAlign = "center"; x.textBaseline = "middle";
  x.shadowColor = "white"; x.shadowBlur = 5; x.fillStyle = "white";
  x.fillText(`${g}︎`, 128, 140); x.fillText(`${g}︎`, 128, 140);
});
/** Quầng neon: cùng ký hiệu, tô dày rồi làm nhòe rộng. */
export const neonHalo = (g: string) => tex(`nh:${g}`, 256, 256, (x) => {
  x.font = `120px ${SYM}`; x.textAlign = "center"; x.textBaseline = "middle";
  x.lineJoin = "round"; x.strokeStyle = "white"; x.fillStyle = "white";
  for (const [blur, lw, a] of [[26, 14, 0.9], [11, 8, 1]] as const) {
    x.filter = `blur(${blur}px)`; x.globalAlpha = a; x.lineWidth = lw;
    x.strokeText(`${g}︎`, 128, 134); x.fillText(`${g}︎`, 128, 134);
  }
});
/** Số La Mã trắng có viền sáng (chữ có chân như clip). */
export const romanTex = (s: string) => tex(`rm:${s}`, 256, 128, (x) => {
  x.font = '400 96px "Times New Roman", Georgia, serif'; x.textAlign = "center"; x.textBaseline = "middle";
  x.shadowColor = "rgba(255,255,255,0.9)"; x.shadowBlur = 10; x.fillStyle = "white";
  x.fillText(s, 128, 70);
});

/**
 * Mảng phẳng nằm trên mặt đĩa ở kinh độ `lon`, đầu chữ hướng vào tâm vành
 * (máy đứng ngoài vành nhìn vào thì đọc xuôi, như clip).
 */
export const Flat: React.FC<{ lon: number; r: number; w: number; h: number; map: Texture; color: string | Color; o: number; y?: number; toneMapped?: boolean }> = ({ lon, r, w, h, map, color, o, y = 0.04, toneMapped = true }) => {
  if (o <= 0.002) return null;
  return (
    <group position={lonToVec(lon, r, y)} rotation={[0, (lon * Math.PI) / 180 + Math.PI / 2, 0]}>
      <mesh rotation={[-Math.PI / 2, 0, 0]}>
        <planeGeometry args={[w, h]} />
        <meshBasicMaterial map={map} color={color} transparent opacity={o} blending={AdditiveBlending} depthWrite={false} side={DoubleSide} toneMapped={toneMapped} />
      </mesh>
    </group>
  );
};
