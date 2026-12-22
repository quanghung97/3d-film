// Procedural stars and chart markers drawn over the Gaia sky in the shared opening.
import { useEffect, useMemo } from "react";
import { AdditiveBlending, BackSide, Color, ShaderMaterial, Vector3 } from "three";
import { altAz, eclToEq, skyDir } from "./astro";
import { glowTexture } from "../lib/textures";

export const DOME = 600;
const v3 = (a: [number, number, number], k = DOME) => new Vector3(a[0] * k, a[1] * k, a[2] * k);
const rng = (seed: number) => {
  let value = seed >>> 0;
  return () => {
    value = (value + 0x6d2b79f5) >>> 0;
    let t = value;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
};

// Galactic → J2000 equatorial matrix, transposed from the standard equatorial → galactic matrix.
const T = [[-0.0548755604, -0.873437090, -0.4838350155], [0.4941094279, -0.44482963, 0.7469822445], [-0.867666149, -0.1980763734, 0.4559837762]];
const galToEq = (l: number, b: number): [number, number] => {
  const L = (l * Math.PI) / 180, B = (b * Math.PI) / 180;
  const g = [Math.cos(B) * Math.cos(L), Math.cos(B) * Math.sin(L), Math.sin(B)];
  const e = [0, 1, 2].map((i) => T[0][i] * g[0] + T[1][i] * g[1] + T[2][i] * g[2]);
  return [((Math.atan2(e[1], e[0]) * 180) / Math.PI + 360) % 360, (Math.asin(e[2]) * 180) / Math.PI];
};

const PT_VERT = /* glsl */ `
attribute float aSize; attribute vec3 aColor; attribute float aPhase;
uniform float uT; uniform float uTw; uniform float uOp;
varying vec3 vC;
void main(){
  float tw = 1.0 - uTw + uTw * (0.5 + 0.5 * sin(uT * (0.9 + aPhase * 1.7) + aPhase * 6.283));
  vC = aColor * tw * uOp;
  vec4 mv = modelViewMatrix * vec4(position, 1.0);
  gl_Position = projectionMatrix * mv;
  gl_PointSize = aSize;
}`;
const PT_FRAG = /* glsl */ `
varying vec3 vC;
void main(){ float d = length(gl_PointCoord - 0.5); float a = smoothstep(0.5, 0.0, d); a *= a; gl_FragColor = vec4(vC * a, a); }`;

const Points: React.FC<{ pos: Float32Array; size: Float32Array; col: Float32Array; phase: Float32Array; t: number; tw: number; op: number }> = ({ pos, size, col, phase, t, tw, op }) => {
  const mat = useMemo(() => new ShaderMaterial({ vertexShader: PT_VERT, fragmentShader: PT_FRAG, transparent: true, depthWrite: false, blending: AdditiveBlending, uniforms: { uT: { value: 0 }, uTw: { value: tw }, uOp: { value: 1 } } }), [tw]);
  useEffect(() => () => mat.dispose(), [mat]);
  mat.uniforms.uT.value = t;
  mat.uniforms.uOp.value = op;
  return (
    <points material={mat} frustumCulled={false}>
      <bufferGeometry>
        <bufferAttribute attach="attributes-position" args={[pos, 3]} />
        <bufferAttribute attach="attributes-aSize" args={[size, 1]} />
        <bufferAttribute attach="attributes-aColor" args={[col, 3]} />
        <bufferAttribute attach="attributes-aPhase" args={[phase, 1]} />
      </bufferGeometry>
    </points>
  );
};

const DOME_FRAG = /* glsl */ `
varying vec3 vW;
void main(){
  vec3 d = normalize(vW);
  float h = clamp(d.y, -0.2, 1.0);
  vec3 zen = vec3(0.0015, 0.0022, 0.007);
  vec3 hor = vec3(0.012, 0.017, 0.036);
  vec3 glow = vec3(0.05, 0.035, 0.03);
  vec3 col = mix(hor, zen, smoothstep(0.0, 0.55, h)) + glow * exp(-max(h, 0.0) * 18.0) * 0.45;
  gl_FragColor = vec4(col, 1.0);
  #include <colorspace_fragment>
}`;
const DOME_VERT = /* glsl */ `varying vec3 vW; void main(){ vW = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }`;

export type SkyMarks = { mars: Vector3; ketu: Vector3; asc: Vector3; eclipticLon: number[]; ecliptic: Vector3[] };

/** Birth-chart points for the local sky and the animated ecliptic. */
export const skyMarks = (jd: number, lat: number, lon: number, ay: number, chartLon: (k: string) => number, marsTrop: [number, number], node = "South Node"): SkyMarks => {
  const at = (trop: number, b = 0) => v3(skyDir(...altAz(...eclToEq(trop, b), jd, lat, lon)));
  const eclipticLon: number[] = [];
  const ecliptic: Vector3[] = [];
  for (let i = 0; i <= 720; i++) {
    const L = (chartLon("ASC") + ay + 180 + i * 0.5) % 360;
    eclipticLon.push(L);
    ecliptic.push(at(L));
  }
  return { mars: at(marsTrop[0], marsTrop[1]), ketu: at(chartLon(node) + ay), asc: at(chartLon("ASC") + ay, 0).setY(4), eclipticLon, ecliptic };
};

const BEAD_VERT = /* glsl */ `
attribute float aI; uniform float uN; uniform float uOp; varying float vA;
void main(){
  vec4 mv = modelViewMatrix * vec4(position, 1.0);
  gl_Position = projectionMatrix * mv;
  float on = step(aI, uN);
  float head = exp(-pow((uN - aI) / 14.0, 2.0));
  vA = on * (0.9 + head * 2.0) * uOp * (0.5 + 0.5 * step(0.5, fract(aI / 4.0)));
  gl_PointSize = 4.0 + head * 9.0;
}`;
const BEAD_FRAG = /* glsl */ `
varying float vA;
void main(){ float d = length(gl_PointCoord - 0.5); float a = smoothstep(0.5, 0.0, d) * vA; gl_FragColor = vec4(vec3(0.62, 0.76, 1.0) * a, a); }`;

const EclipticBeads: React.FC<{ pts: Vector3[]; n: number; op: number }> = ({ pts, n, op }) => {
  const { pos, idx } = useMemo(() => ({ pos: new Float32Array(pts.flatMap((p) => p.toArray())), idx: new Float32Array(pts.map((_, i) => i)) }), [pts]);
  const mat = useMemo(() => new ShaderMaterial({ vertexShader: BEAD_VERT, fragmentShader: BEAD_FRAG, transparent: true, depthWrite: false, blending: AdditiveBlending, uniforms: { uN: { value: 0 }, uOp: { value: 1 } } }), []);
  useEffect(() => () => mat.dispose(), [mat]);
  mat.uniforms.uN.value = n;
  mat.uniforms.uOp.value = op;
  return (
    <points material={mat} frustumCulled={false}>
      <bufferGeometry>
        <bufferAttribute attach="attributes-position" args={[pos, 3]} />
        <bufferAttribute attach="attributes-aI" args={[idx, 1]} />
      </bufferGeometry>
    </points>
  );
};

export const NightSky: React.FC<{ jd: number; lat: number; lon: number; t: number; marks: SkyMarks; draw: number; marsGlow: number; ketuGlow: number; op: number; marksOnly?: boolean }> = ({ jd, lat, lon, t, marks, draw, marsGlow, ketuGlow, op, marksOnly }) => {
  const stars = useMemo(() => {
    if (marksOnly) return null;
    const r = rng(404);
    const n = 5200;
    const pos = new Float32Array(n * 3), size = new Float32Array(n), col = new Float32Array(n * 3), phase = new Float32Array(n);
    const pal = ["#ffffff", "#dfe8ff", "#bcd0ff", "#fff1d8", "#ffd2a8"].map((c) => new Color(c));
    for (let i = 0; i < n; i++) {
      const ra = r() * 360, dec = (Math.asin(r() * 2 - 1) * 180) / Math.PI;
      const [al, az] = altAz(ra, dec, jd, lat, lon);
      pos.set(v3(skyDir(al, az)).toArray(), i * 3);
      const m = Math.pow(r(), 3.2);
      size[i] = 1.1 + m * 4.2;
      const c = pal[Math.floor(r() * pal.length)];
      const k = (0.35 + 0.65 * m) * (al < 8 ? 0.35 + al / 12 : 1);
      col.set([c.r * k, c.g * k, c.b * k], i * 3);
      phase[i] = r();
    }
    return { pos, size, col, phase };
  }, [jd, lat, lon, marksOnly]);
  const milky = useMemo(() => {
    if (marksOnly) return null;
    const r = rng(77);
    const n = 30000;
    const pos = new Float32Array(n * 3), size = new Float32Array(n), col = new Float32Array(n * 3), phase = new Float32Array(n);
    const tint = [new Color("#5a6fb8"), new Color("#8a74c0"), new Color("#c9a98a"), new Color("#3f6fa8")];
    const gauss = () => Math.sqrt(-2 * Math.log(r() + 1e-9)) * Math.cos(2 * Math.PI * r());
    for (let i = 0; i < n; i++) {
      let l = gauss() * 55;
      if (r() < 0.45) l = r() * 360 - 180;
      const near = Math.exp(-(l * l) / (2 * 30 * 30));
      const b = gauss() * (3.5 + near * 7) + (r() < 0.12 ? gauss() * 2 : 0);
      const [ra, dec] = galToEq((l + 360) % 360, b);
      const [al, az] = altAz(ra, dec, jd, lat, lon);
      pos.set(v3(skyDir(al, az), DOME * 0.98).toArray(), i * 3);
      size[i] = 10 + r() * 26 + near * 18;
      const c = near > 0.5 && r() < 0.5 ? tint[2] : tint[Math.floor(r() * 4)];
      const k = (0.022 + near * 0.034) * (0.6 + 0.4 * r()) * (al < 5 ? 0.3 : 1);
      col.set([c.r * k, c.g * k, c.b * k], i * 3);
      phase[i] = r();
    }
    return { pos, size, col, phase };
  }, [jd, lat, lon, marksOnly]);
  const dome = useMemo(() => marksOnly ? null : new ShaderMaterial({ vertexShader: DOME_VERT, fragmentShader: DOME_FRAG, side: BackSide, depthWrite: false }), [marksOnly]);
  useEffect(() => () => dome?.dispose(), [dome]);
  const ecl = useMemo(() => new Float32Array(marks.ecliptic.flatMap((p) => p.toArray())), [marks]);
  const n = Math.max(0, Math.floor(marks.ecliptic.length * draw));
  const tip = marks.ecliptic[Math.min(marks.ecliptic.length - 1, Math.max(0, n - 1))];
  return (
    <group>
      {dome && <mesh material={dome} renderOrder={-10}><sphereGeometry args={[DOME * 1.2, 48, 24]} /></mesh>}
      {milky && <Points {...milky} t={t} tw={0} op={op} />}
      {stars && <Points {...stars} t={t} tw={0.35} op={op} />}
      {n > 1 && <EclipticBeads pts={marks.ecliptic} n={n} op={op} />}
      {n > 1 && (
        <line>
          <bufferGeometry drawRange={{ start: 0, count: n }}>
            <bufferAttribute attach="attributes-position" args={[ecl, 3]} />
          </bufferGeometry>
          <lineBasicMaterial color="#7f9fe0" transparent opacity={0.35 * op} blending={AdditiveBlending} depthWrite={false} />
        </line>
      )}
      {draw > 0 && draw < 1 && <sprite position={tip} scale={[30, 30, 1]}><spriteMaterial map={glowTexture()} color="#cfe0ff" transparent opacity={0.9} blending={AdditiveBlending} depthWrite={false} /></sprite>}
      <sprite position={marks.mars} scale={[7 + marsGlow * 9, 7 + marsGlow * 9, 1]}><spriteMaterial map={glowTexture()} color="#ff8a5a" transparent opacity={(0.55 + 0.45 * marsGlow) * op} blending={AdditiveBlending} depthWrite={false} /></sprite>
      <sprite position={marks.mars} scale={[34 * marsGlow + 0.01, 34 * marsGlow + 0.01, 1]}><spriteMaterial map={glowTexture()} color="#ff6a3a" transparent opacity={0.35 * marsGlow * op} blending={AdditiveBlending} depthWrite={false} /></sprite>
      <sprite position={marks.ketu} scale={[22 * ketuGlow + 0.01, 22 * ketuGlow + 0.01, 1]}><spriteMaterial map={glowTexture()} color="#ff9a6a" transparent opacity={0.5 * ketuGlow * op} blending={AdditiveBlending} depthWrite={false} /></sprite>
    </group>
  );
};
