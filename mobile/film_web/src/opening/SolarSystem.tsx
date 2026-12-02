// Hệ mặt trời (S01): texture từ Solar_System_animation (CC BY 4.0, Samer_Arab_S5), vị trí theo phần tử quỹ đạo thật.
// Khoảng cách nén căn bậc hai (√a) để 8 quỹ đạo vừa khung; kích thước hành tinh phóng đại để nhìn thấy.
import { useMemo } from "react";
import { AdditiveBlending, Color, DoubleSide, RingGeometry, SRGBColorSpace, ShaderMaterial, TextureLoader, Vector3 } from "three";
import { staticFile, useDelayRender } from "remotion";
import { useEffect, useState } from "react";
import { PLANETS, PlanetName, helio, semiMajor } from "./astro";
import { glowTexture } from "../lib/textures";

export const ORBIT_K = 9;
export const SIZE: Record<PlanetName | "moon", number> = { moon: 0.3, mercury: 0.32, venus: 0.55, earth: 0.6, mars: 0.42, jupiter: 1.35, saturn: 1.15, uranus: 0.8, neptune: 0.78 };

/** AU nhật tâm hoàng đạo → cảnh: mặt phẳng hoàng đạo là XZ, khoảng cách nén √r. */
export const toScene = (h: [number, number, number]): Vector3 => {
  const r = Math.hypot(h[0], h[1]);
  const k = (ORBIT_K * Math.sqrt(r)) / (r || 1);
  return new Vector3(h[0] * k, h[2] * k * 0.6, -h[1] * k);
};

const VERT = /* glsl */ `
varying vec3 vN; varying vec3 vW; varying vec2 vUv;
void main(){ vUv = uv; vN = normalize(mat3(modelMatrix) * normal); vec4 w = modelMatrix * vec4(position,1.0); vW = w.xyz; gl_Position = projectionMatrix * viewMatrix * w; }`;
const FRAG = /* glsl */ `
uniform sampler2D uMap; uniform vec3 uRim; uniform float uRimK; uniform float uNight;
varying vec3 vN; varying vec3 vW; varying vec2 vUv;
void main(){
  vec3 N = normalize(vN); vec3 L = normalize(-vW); vec3 V = normalize(cameraPosition - vW);
  float lam = smoothstep(-0.12, 0.65, dot(N, L));
  vec3 c = texture2D(uMap, vUv).rgb;
  float fr = pow(1.0 - max(dot(N, V), 0.0), 2.6);
  vec3 col = c * (uNight + lam * 1.15) + uRim * fr * uRimK * (0.3 + 0.7 * lam);
  gl_FragColor = vec4(col, 1.0);
  #include <tonemapping_fragment>
  #include <colorspace_fragment>
}`;

const RIM: Record<PlanetName | "moon", string> = { moon: "#cfd8e6", mercury: "#b8b0a8", venus: "#ffd9b0", earth: "#6fb4ff", mars: "#ff9a70", jupiter: "#ffd2a0", saturn: "#ffe7b8", uranus: "#a8f0ff", neptune: "#7fa8ff" };

export const Planet3D: React.FC<{ name: PlanetName | "moon"; pos: Vector3; spin: number; scale?: number; tex: Record<string, unknown> }> = ({ name, pos, spin, scale = 1, tex }) => {
  const mat = useMemo(() => new ShaderMaterial({
    vertexShader: VERT, fragmentShader: FRAG,
    uniforms: { uMap: { value: tex[name] }, uRim: { value: new Color(RIM[name]) }, uRimK: { value: 0.9 }, uNight: { value: 0.035 } },
  }), [name, tex]);
  const r = SIZE[name] * scale;
  return (
    <group position={pos}>
      <mesh material={mat} rotation={[0.25, spin, 0]}>
        <sphereGeometry args={[r, 64, 48]} />
      </mesh>
      {name === "saturn" && <SaturnRing r={r} tex={tex.saturn_ring} />}
    </group>
  );
};

const SaturnRing: React.FC<{ r: number; tex: unknown }> = ({ r, tex }) => {
  const geo = useMemo(() => {
    const g = new RingGeometry(r * 1.3, r * 2.3, 128, 1);
    // UV theo bán kính để texture dải vành (2048×64) chạy từ trong ra ngoài.
    const pos = g.attributes.position;
    const uv = g.attributes.uv;
    for (let i = 0; i < pos.count; i++) {
      const d = Math.hypot(pos.getX(i), pos.getY(i));
      uv.setXY(i, (d - r * 1.3) / (r * 1.0), 0.5);
    }
    return g;
  }, [r]);
  return (
    <mesh geometry={geo} rotation={[-Math.PI / 2 + 0.45, 0, 0.2]}>
      <meshBasicMaterial map={tex as never} transparent opacity={0.85} side={DoubleSide} depthWrite={false} />
    </mesh>
  );
};

export const Sun3D: React.FC<{ spin: number; tex: unknown; intensity?: number }> = ({ spin, tex, intensity = 1 }) => (
  <group>
    <mesh rotation={[0, spin, 0]}>
      <sphereGeometry args={[1.6, 64, 48]} />
      <meshBasicMaterial map={tex as never} color={new Color(1.6, 1.4, 1.1)} toneMapped={false} />
    </mesh>
    {[[5.5, 0.85, "#ffd9a0"], [12, 0.38, "#ffb060"], [26, 0.14, "#ff9040"]].map(([s, o, c], i) => (
      <sprite key={i} scale={[s as number, s as number, 1]}>
        <spriteMaterial map={glowTexture()} color={c as string} transparent opacity={(o as number) * intensity} blending={AdditiveBlending} depthWrite={false} />
      </sprite>
    ))}
  </group>
);

/** Quỹ đạo: elip thật (nén √r) vẽ bằng điểm mảnh. */
export const Orbit: React.FC<{ name: PlanetName; jd: number; opacity: number; color?: string }> = ({ name, jd, opacity, color = "#9fb4ff" }) => {
  const pts = useMemo(() => {
    const per = 365.25 * Math.pow(semiMajor(name), 1.5);
    const arr: number[] = [];
    for (let i = 0; i <= 256; i++) {
      const v = toScene(helio(name, jd + (per * i) / 256));
      arr.push(v.x, v.y, v.z);
    }
    return new Float32Array(arr);
  }, [name, jd]);
  if (opacity <= 0.001) return null;
  return (
    <line>
      <bufferGeometry>
        <bufferAttribute attach="attributes-position" args={[pts, 3]} />
      </bufferGeometry>
      <lineBasicMaterial color={color} transparent opacity={opacity} blending={AdditiveBlending} depthWrite={false} />
    </line>
  );
};

/** Nạp toàn bộ texture TRƯỚC khi tạo canvas (ThreeCanvas chỉ vẽ lại khi đổi frame, không chờ Suspense bên trong). */
export const useSolarTextures = () => {
  const [tex, setTex] = useState<Record<string, unknown> | null>(null);
  const { delayRender, continueRender, cancelRender } = useDelayRender();
  const [h] = useState(() => delayRender("Nạp texture hệ mặt trời"));
  useEffect(() => {
    const names = [...PLANETS, "moon", "sun", "saturn_ring"];
    const loader = new TextureLoader();
    Promise.all([
      ...names.map((n) => loader.loadAsync(staticFile(`tex/${n}.jpg`))),
      loader.loadAsync(staticFile("planet-soft-glow.png")),
    ])
      .then((maps) => {
        const o: Record<string, unknown> = {};
        maps.forEach((m, i) => {
          m.colorSpace = SRGBColorSpace;
          m.anisotropy = 8;
          if (i < names.length) m.flipY = false; // texture lấy từ glTF: gốc UV ở góc trên trái
          m.needsUpdate = true;
          o[names[i] ?? "planetHalo"] = m;
        });
        setTex(o);
        continueRender(h);
      })
      .catch((e) => cancelRender(e));
  }, [h, continueRender, cancelRender]);
  return tex;
};

/** Vệt chuyển động khi tua thời gian: cung quỹ đạo từ vị trí hiện tại tới vị trí `span` ngày sau, mờ dần. */
const Trail: React.FC<{ name: PlanetName; jd: number; span: number; color: string; opacity: number }> = ({ name, jd, span, color, opacity }) => {
  const N = 48;
  const { pos, col } = useMemo(() => {
    const pos = new Float32Array(N * 3);
    const col = new Float32Array(N * 3);
    const c = new Color(color);
    for (let i = 0; i < N; i++) {
      const k = i / (N - 1);
      const v = toScene(helio(name, jd + span * k));
      pos.set([v.x, v.y, v.z], i * 3);
      const a = (1 - k) * opacity;
      col.set([c.r * a, c.g * a, c.b * a], i * 3);
    }
    return { pos, col };
  }, [name, jd, span, color, opacity]);
  if (opacity <= 0.01 || Math.abs(span) < 1e-6) return null;
  return (
    <line key={`${jd}`}>
      <bufferGeometry>
        <bufferAttribute attach="attributes-position" args={[pos, 3]} />
        <bufferAttribute attach="attributes-color" args={[col, 3]} />
      </bufferGeometry>
      <lineBasicMaterial vertexColors transparent blending={AdditiveBlending} depthWrite={false} />
    </line>
  );
};

export const SolarSystem: React.FC<{ jd: number; djd: number; orbitOpacity: number; spinT: number; tex: Record<string, unknown>; appear: number; skipEarth?: boolean; others?: number }> = ({ jd, djd, orbitOpacity, spinT, tex, appear, skipEarth, others = 1 }) => (
  <group>
    {others > 0.01 && <group scale={Math.max(0.001, appear * others)}><Sun3D spin={spinT * 0.05} tex={tex.sun} intensity={appear} /></group>}
    {PLANETS.map((p) => {
      // Độ quay mỗi frame: quá nhanh thì vẽ vệt thay vì để hành tinh nhảy cóc.
      const per = 365.25 * Math.pow(semiMajor(p), 1.5);
      const dpf = (360 * Math.abs(djd)) / per;
      const trailSpan = Math.sign(-djd) * Math.min(per * 0.85, Math.abs(djd) * 4);
      const pos = toScene(helio(p, jd));
      return (
        <group key={p}>
          <Orbit name={p} jd={jd} opacity={orbitOpacity * (p === "earth" ? 1.7 : 1)} color={p === "earth" ? "#9cc8ff" : "#8fa3e6"} />
          <Trail name={p} jd={jd} span={trailSpan} color={RIM[p]} opacity={Math.min(1, dpf / 25) * 0.9} />
          {!(skipEarth && p === "earth") && others > 0.01 && <Planet3D name={p} pos={pos} spin={spinT * 0.6} tex={tex} scale={appear * others} />}
        </group>
      );
    })}
  </group>
);
