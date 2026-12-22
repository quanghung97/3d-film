// Bầu trời thật từ ảnh toàn thiên cầu NASA SVS Deep Star Maps 2020 (Gaia DR2 + Hipparcos/Tycho), thay cho Ngân Hà bằng hạt.
// Credit bắt buộc: "NASA/Goddard Space Flight Center Scientific Visualization Studio. Gaia DR2: ESA/Gaia/DPAC."
// Ảnh equirectangular theo xích kinh/xích vĩ: RA 0h ở giữa, RA tăng sang trái; Dec +90 ở trên.
import { useEffect, useMemo, useState } from "react";
import { BackSide, LinearFilter, Matrix3, SRGBColorSpace, ShaderMaterial, Texture, TextureLoader, Vector3 } from "three";
import { staticFile, useDelayRender } from "remotion";
import { altAz, skyDir } from "./astro";

const R = Math.PI / 180;
const EPS = 23.4392911 * R;

/** Vector xích đạo đơn vị (RA, Dec). */
const eqVec = (ra: number, dec: number) => new Vector3(Math.cos(dec * R) * Math.cos(ra * R), Math.cos(dec * R) * Math.sin(ra * R), Math.sin(dec * R));

/** Ma trận xoay: hướng trong cảnh → vector xích đạo. Dựng từ ảnh của 3 trục xích đạo rồi chuyển vị (ma trận trực giao). */
const fromBasis = (map: (e: Vector3) => Vector3) => {
  const cx = map(new Vector3(1, 0, 0)), cy = map(new Vector3(0, 1, 0)), cz = map(new Vector3(0, 0, 1));
  // M (eq → cảnh) có cột là cx, cy, cz; cần M^T.
  return new Matrix3().set(cx.x, cx.y, cx.z, cy.x, cy.y, cy.z, cz.x, cz.y, cz.z);
};

/** Cảnh hệ mặt trời: mặt phẳng hoàng đạo XZ, (X, Y, Z)_hoàng đạo → (X, Z, −Y). */
export const spaceSkyMatrix = () =>
  fromBasis((e) => {
    const ex = e.x, ey = e.y * Math.cos(EPS) + e.z * Math.sin(EPS), ez = -e.y * Math.sin(EPS) + e.z * Math.cos(EPS);
    return new Vector3(ex, ez, -ey);
  });

/** Cảnh tại chỗ (Tân An): +y thiên đỉnh, −z Bắc, +x Đông. */
export const localSkyMatrix = (jd: number, lat: number, lon: number) =>
  fromBasis((e) => {
    const ra = Math.atan2(e.y, e.x) / R, dec = Math.asin(Math.max(-1, Math.min(1, e.z))) / R;
    return new Vector3(...skyDir(...altAz(ra, dec, jd, lat, lon)));
  });

/** Hướng trong cảnh hệ mặt trời của một điểm trời (RA, Dec), để máy nhìn vào. */
export const spaceDirOf = (ra: number, dec: number) => {
  const e = eqVec(ra, dec);
  const ey = e.y * Math.cos(EPS) + e.z * Math.sin(EPS), ez = -e.y * Math.sin(EPS) + e.z * Math.cos(EPS);
  return new Vector3(e.x, ez, -ey).normalize();
};

const VERT = /* glsl */ `varying vec3 vD; void main(){ vD = (modelMatrix * vec4(position, 1.0)).xyz - cameraPosition; vec4 p = projectionMatrix * modelViewMatrix * vec4(position, 1.0); gl_Position = p.xyww; }`;
const FRAG = /* glsl */ `
uniform sampler2D uMap; uniform mat3 uM; uniform float uExp; uniform float uHorizon; uniform float uOp; uniform vec3 uTint;
varying vec3 vD;
const float PI = 3.141592653589793;
void main(){
  vec3 d = normalize(vD);
  vec3 e = uM * d;
  float ra = atan(e.y, e.x);
  float dec = asin(clamp(e.z, -1.0, 1.0));
  vec2 uv = vec2(fract(0.5 - ra / (2.0 * PI)), 0.5 + dec / PI);
  vec3 c = texture2D(uMap, uv).rgb;
  // Chỉnh màu: kéo bớt xám nền, giữ lõi Ngân Hà ấm, tăng tương phản nhẹ.
  c = max(c - 0.018, 0.0) * 1.08;
  c = mix(vec3(dot(c, vec3(0.299, 0.587, 0.114))), c, 1.15) * uTint;
  c *= uExp;
  if (uHorizon > 0.5) {
    // Không có mặt đất: dưới chân trời tối dần, dải sáng khí quyển mảnh ở sát chân trời.
    float h = d.y;
    float below = smoothstep(0.03, -0.22, h);
    c *= 1.0 - 0.96 * below;
    float ext = mix(1.0, 0.5, smoothstep(0.3, 0.0, h)); // sao gần chân trời mờ đi do khí quyển dày
    c *= ext;
    // Quầng khí quyển mảnh, chỉ ở phía trên chân trời, tắt dần mềm (không thành vạch).
    float up = smoothstep(-0.06, 0.02, h);
    vec3 air = (vec3(0.025, 0.04, 0.075) * exp(-max(h, 0.0) * 9.0) + vec3(0.02, 0.014, 0.008) * exp(-max(h, 0.0) * 28.0)) * up;
    c += air;
    c += vec3(0.002, 0.003, 0.008) * (1.0 - below);
  }
  gl_FragColor = vec4(c * uOp, 1.0);
  #include <colorspace_fragment>
}`;

/** Nạp ảnh bầu trời TRƯỚC khi dựng canvas (giống useSolarTextures). */
export const useSkyTexture = () => {
  const [tex, setTex] = useState<Texture | null>(null);
  const { delayRender, continueRender, cancelRender } = useDelayRender();
  const [h] = useState(() => delayRender("Nạp ảnh bầu trời Gaia 8k", { timeoutInMilliseconds: 120000 }));
  useEffect(() => {
    let cancelled = false;
    let loaded: Texture | undefined;
    new TextureLoader()
      .loadAsync(staticFile("tex/milkyway_gaia_8k.jpg"))
      .then((t) => {
        if (cancelled) { t.dispose(); return; }
        loaded = t;
        t.colorSpace = SRGBColorSpace;
        // Ảnh 8k phóng to hơn mật độ màn hình: không cần mipmap, và tránh đường nối ở RA 12h.
        t.generateMipmaps = false;
        t.minFilter = LinearFilter;
        t.magFilter = LinearFilter;
        t.needsUpdate = true;
        setTex(t);
        continueRender(h);
      })
      .catch((e) => { if (!cancelled) cancelRender(e); });
    return () => { cancelled = true; loaded?.dispose(); };
  }, [h, continueRender, cancelRender]);
  return tex;
};

export const SkySphere: React.FC<{ tex: Texture; matrix: Matrix3; exposure?: number; horizon?: boolean; opacity?: number; tint?: [number, number, number] }> = ({ tex, matrix, exposure = 1, horizon = false, opacity = 1, tint = [1, 1, 1] }) => {
  const mat = useMemo(
    () => new ShaderMaterial({
      vertexShader: VERT, fragmentShader: FRAG, side: BackSide, depthWrite: false, depthTest: false,
      uniforms: { uMap: { value: tex }, uM: { value: new Matrix3() }, uExp: { value: 1 }, uHorizon: { value: 0 }, uOp: { value: 1 }, uTint: { value: new Vector3(1, 1, 1) } },
    }),
    [tex],
  );
  useEffect(() => () => mat.dispose(), [mat]);
  mat.uniforms.uM.value.copy(matrix);
  mat.uniforms.uExp.value = exposure;
  mat.uniforms.uHorizon.value = horizon ? 1 : 0;
  mat.uniforms.uOp.value = opacity;
  mat.uniforms.uTint.value.set(...tint);
  return (
    <mesh material={mat} renderOrder={-100} frustumCulled={false}>
      <sphereGeometry args={[1000, 96, 48]} />
    </mesh>
  );
};
