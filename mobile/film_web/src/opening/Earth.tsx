// Earth close-up for the shared opening: textured day/night surface, moving clouds, and blue atmospheric rim.
import { useEffect, useMemo } from "react";
import { AdditiveBlending, BackSide, ShaderMaterial, Vector3 } from "three";

const NOISE = /* glsl */ `
float h3(vec3 p){ p=fract(p*0.3183099+0.1); p*=17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float n3(vec3 x){ vec3 i=floor(x); vec3 f=fract(x); f=f*f*(3.0-2.0*f);
  return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),
             mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z); }
float fbm(vec3 p){ float a=0.5; float s=0.0; for(int k=0;k<5;k++){ s+=a*n3(p); p*=2.03; a*=0.5; } return s; }
`;

const VERT = /* glsl */ `
varying vec3 vN; varying vec3 vW; varying vec3 vO; varying vec2 vUv;
void main(){ vUv = uv; vO = position; vN = normalize(mat3(modelMatrix) * normal); vec4 w = modelMatrix * vec4(position,1.0); vW = w.xyz; gl_Position = projectionMatrix * viewMatrix * w; }`;

const SURF = /* glsl */ `
uniform sampler2D uMap; uniform vec3 uSun;
varying vec3 vN; varying vec3 vW; varying vec3 vO; varying vec2 vUv;
${NOISE}
void main(){
  vec3 N = normalize(vN); vec3 L = normalize(uSun - vW);
  float nl = dot(N, L);
  float lam = smoothstep(-0.08, 0.55, nl);
  float night = smoothstep(0.08, -0.22, nl);
  vec3 c = texture2D(uMap, vUv).rgb;
  float land = smoothstep(0.0, 0.07, max(c.r, c.g) - c.b);
  vec3 p = vO;
  float cluster = smoothstep(0.55, 0.72, fbm(p * 5.0 + 2.0));
  float dots = smoothstep(0.74, 0.86, fbm(p * 60.0)) + 0.35 * smoothstep(0.7, 0.85, fbm(p * 140.0 + 7.0));
  float lights = land * night * cluster * dots;
  vec3 col = c * (0.012 + lam * 1.05) + vec3(1.0, 0.7, 0.35) * lights * 0.9;
  gl_FragColor = vec4(col, 1.0);
  #include <tonemapping_fragment>
  #include <colorspace_fragment>
}`;

const CLOUD = /* glsl */ `
uniform vec3 uSun; uniform float uT;
varying vec3 vN; varying vec3 vW; varying vec3 vO; varying vec2 vUv;
${NOISE}
void main(){
  vec3 N = normalize(vN); vec3 L = normalize(uSun - vW);
  vec3 p = vO * 1.012;
  float n = fbm(p * 3.2 + vec3(uT * 0.004, 0.0, uT * 0.002)) * 0.65 + fbm(p * 9.0) * 0.35;
  float a = smoothstep(0.5, 0.72, n) * 0.75;
  float lam = smoothstep(-0.1, 0.6, dot(N, L));
  gl_FragColor = vec4(vec3(0.95) * (0.035 + lam), a * (0.25 + 0.75 * lam + 0.12));
  #include <colorspace_fragment>
}`;

const ATMO = /* glsl */ `
uniform vec3 uSun; uniform float uBoost;
varying vec3 vN; varying vec3 vW; varying vec3 vO; varying vec2 vUv;
void main(){
  vec3 N = normalize(vN); vec3 V = normalize(cameraPosition - vW); vec3 L = normalize(uSun - vW);
  float rim = pow(clamp(-dot(N, V) / 0.33, 0.0, 1.0), 2.2);
  float sunSide = smoothstep(-0.35, 0.5, dot(N, L));
  vec3 col = mix(vec3(0.12, 0.3, 0.75), vec3(0.45, 0.75, 1.0), sunSide) * rim * (0.35 + 1.4 * sunSide) * uBoost;
  gl_FragColor = vec4(col, rim);
}`;

export const Earth: React.FC<{ pos: Vector3; r: number; spinY: number; tex: unknown; t: number; atmoBoost?: number; sun?: Vector3 }> = ({ pos, r, spinY, tex, t, atmoBoost = 1, sun = new Vector3() }) => {
  const surf = useMemo(() => new ShaderMaterial({ vertexShader: VERT, fragmentShader: SURF, uniforms: { uMap: { value: tex }, uSun: { value: new Vector3() } } }), [tex]);
  const cloud = useMemo(() => new ShaderMaterial({ vertexShader: VERT, fragmentShader: CLOUD, transparent: true, depthWrite: false, uniforms: { uSun: { value: new Vector3() }, uT: { value: 0 } } }), []);
  const atmo = useMemo(() => new ShaderMaterial({ vertexShader: VERT, fragmentShader: ATMO, transparent: true, depthWrite: false, blending: AdditiveBlending, side: BackSide, uniforms: { uSun: { value: new Vector3() }, uBoost: { value: 1 } } }), []);
  useEffect(() => () => surf.dispose(), [surf]);
  useEffect(() => () => { cloud.dispose(); atmo.dispose(); }, [cloud, atmo]);
  surf.uniforms.uSun.value.copy(sun);
  cloud.uniforms.uSun.value.copy(sun);
  cloud.uniforms.uT.value = t;
  atmo.uniforms.uSun.value.copy(sun);
  atmo.uniforms.uBoost.value = atmoBoost;
  return (
    <group position={pos} scale={r}>
      <group rotation={[0, spinY, 0]}>
        <mesh material={surf}><sphereGeometry args={[1, 128, 96]} /></mesh>
        <mesh material={cloud} scale={1.012}><sphereGeometry args={[1, 96, 72]} /></mesh>
      </group>
      <mesh material={atmo} scale={1.06}><sphereGeometry args={[1, 96, 72]} /></mesh>
    </group>
  );
};

/** Latitude/longitude → local vector on Three's textured Earth sphere. */
export const localDir = (lat: number, lon: number) => {
  const phi = ((lon + 180) / 360) * Math.PI * 2;
  const th = ((90 - lat) / 180) * Math.PI;
  return new Vector3(-Math.cos(phi) * Math.sin(th), Math.cos(th), Math.sin(phi) * Math.sin(th));
};
