import { useFrame } from "@react-three/fiber";
import { useMemo, useRef, type FC } from "react";
import { AdditiveBlending, BufferGeometry, Float32BufferAttribute, ShaderMaterial, Vector3 } from "three";

export type StellarParticle = {
  position: [number, number, number];
  velocity: [number, number, number];
  color: [number, number, number];
  size: number;
  phase: number;
  progress: number;
  drift: number;
};

const vertexShader = /* glsl */ `
attribute vec3 aVelocity;
attribute vec3 aColor;
attribute float aSize;
attribute float aPhase;
attribute float aProgress;
attribute float aDrift;
uniform float uTime;
uniform float uOpacity;
uniform float uProgress;
uniform float uWrap;
uniform vec3 uBounds;
varying vec3 vColor;
varying float vAlpha;
varying float vPulse;
void main() {
  float phase = aPhase * 6.2831853;
  vec3 p = position + aVelocity * uTime;
  p += vec3(
    sin(uTime * 0.31 + phase),
    cos(uTime * 0.27 + phase * 1.37),
    sin(uTime * 0.35 + phase * 0.73)
  ) * aDrift;
  if (uWrap > 0.5) p = mod(p + uBounds, uBounds * 2.0) - uBounds;
  vec4 viewPosition = modelViewMatrix * vec4(p, 1.0);
  gl_Position = projectionMatrix * viewPosition;
  float isBlue = step(0.85, aColor.b) * (1.0 - step(0.5, aColor.r));
  float beat = 0.5 + 0.5 * sin(uTime * mix(2.3, 1.65, isBlue) + phase);
  float twinkle = pow(beat, 2.6);
  float sizePulse = 0.7 + beat * 0.8;
  gl_PointSize = aProgress > uProgress ? 0.0 : clamp(aSize * sizePulse * (1300.0 / max(-viewPosition.z, 10.0)), 1.0, 42.0);
  float revealed = uProgress >= 0.999 ? 1.0 : 1.0 - smoothstep(uProgress - 0.025, uProgress + 0.006, aProgress);
  vColor = aColor;
  vAlpha = uOpacity * (0.3 + twinkle * 0.7) * revealed;
  vPulse = beat;
}`;

const fragmentShader = /* glsl */ `
varying vec3 vColor;
varying float vAlpha;
varying float vPulse;
void main() {
  vec2 uv = gl_PointCoord - 0.5;
  float radius = length(uv);
  float halo = exp(-radius * (4.3 - vPulse * 1.35)) * (0.55 + vPulse * 0.5);
  float core = exp(-radius * 34.0) * (0.95 + vPulse * 0.45);
  float cross = (exp(-abs(uv.x) * 72.0) * exp(-abs(uv.y) * 8.0)
    + exp(-abs(uv.y) * 72.0) * exp(-abs(uv.x) * 8.0)) * (0.12 + vPulse * 0.24);
  float edgeFade = 1.0 - smoothstep(0.34, 0.5, radius);
  float alpha = (halo + core + cross) * vAlpha * edgeFade;
  gl_FragColor = vec4(vColor * (1.12 + vPulse * 0.55), alpha);
}`;

const boundsDefault: [number, number, number] = [100, 36, 100];

export const StellarParticles: FC<{
  particles: readonly StellarParticle[];
  opacity: number;
  progress?: number;
  reduced?: boolean;
  wrap?: boolean;
  bounds?: [number, number, number];
}> = ({ particles, opacity, progress = 1, reduced = false, wrap = false, bounds = boundsDefault }) => {
  const material = useRef<ShaderMaterial>(null);
  const uniforms = useMemo(() => ({
    uTime: { value: 0 },
    uOpacity: { value: opacity },
    uProgress: { value: progress },
    uWrap: { value: wrap ? 1 : 0 },
    uBounds: { value: new Vector3(...bounds) },
  }), []);
  const geometry = useMemo(() => {
    const geometry = new BufferGeometry();
    geometry.setAttribute("position", new Float32BufferAttribute(particles.flatMap((particle) => particle.position), 3));
    geometry.setAttribute("aVelocity", new Float32BufferAttribute(particles.flatMap((particle) => particle.velocity), 3));
    geometry.setAttribute("aColor", new Float32BufferAttribute(particles.flatMap((particle) => particle.color), 3));
    geometry.setAttribute("aSize", new Float32BufferAttribute(particles.map((particle) => particle.size), 1));
    geometry.setAttribute("aPhase", new Float32BufferAttribute(particles.map((particle) => particle.phase), 1));
    geometry.setAttribute("aProgress", new Float32BufferAttribute(particles.map((particle) => particle.progress), 1));
    geometry.setAttribute("aDrift", new Float32BufferAttribute(particles.map((particle) => particle.drift), 1));
    return geometry;
  }, [particles]);

  useFrame(({ clock }) => {
    if (!material.current) return;
    material.current.uniforms.uTime.value = reduced ? 0 : clock.elapsedTime;
    material.current.uniforms.uOpacity.value = opacity;
    material.current.uniforms.uProgress.value = progress;
  });

  return <points geometry={geometry} frustumCulled={false}>
    <shaderMaterial
      ref={material}
      vertexShader={vertexShader}
      fragmentShader={fragmentShader}
      uniforms={uniforms}
      transparent
      depthWrite={false}
      blending={AdditiveBlending}
      toneMapped={false}
    />
  </points>;
};

const hash = (value: number) => {
  const x = Math.sin(value * 127.1 + 311.7) * 43758.5453;
  return x - Math.floor(x);
};

export const createAmbientStardust = (count = 480): StellarParticle[] => Array.from({ length: count }, (_, index) => {
  const stream = index % 4;
  const lane = Math.floor(index / 4);
  const a = hash(index + 11), b = hash(index + 37), c = hash(index + 73), speed = 0.45 + hash(index + 109) * 1.35;
  const position: [number, number, number] = [
    stream === 0 ? -90 + a * 58 : stream === 1 ? -88 + a * 176 : stream === 2 ? 28 + a * 62 : -90 + a * 55,
    -24 + b * 56,
    stream === 0 ? -88 + a * 176 : stream === 1 ? 90 - a * 58 : 28 + b * 62,
  ];
  position[0] *= 0.78;
  position[2] *= 0.78;
  const velocity: [number, number, number] = stream === 0
    ? [speed, (c - 0.5) * 0.08, (b - 0.5) * 0.22]
    : stream === 1
      ? [(c - 0.5) * 0.24, (b - 0.5) * 0.08, -speed]
      : stream === 2
        ? [-speed * 0.72, (c - 0.5) * 0.08, -speed]
        : [-(0.08 + c * 0.18) * speed, (b - 0.5) * 0.08, -speed];
  const tint = hash(index + 151);
  const color: [number, number, number] = tint < 0.58 ? [1, 0.68 + hash(index + 181) * 0.22, 0.2 + hash(index + 211) * 0.25] : [0.08, 0.45 + hash(index + 241) * 0.28, 1];
  const sizeRoll = hash(index + 271);
  return {
    position,
    velocity,
    color,
    size: 0.3 + Math.pow(sizeRoll, 1.7) * (lane % 29 === 0 ? 2.8 : 1.65),
    phase: hash(index + 307),
    progress: 1,
    drift: 0.12 + hash(index + 337) * 0.18,
  };
});

export const createLineGlitter = (points: readonly Vector3[], count: number, seed: number): StellarParticle[] => {
  if (points.length < 2) return [];
  return Array.from({ length: count }, (_, index) => {
    const roll = hash(seed * 101 + index * 13 + 19);
    const along = roll * (points.length - 1);
    const start = Math.floor(along), end = Math.min(points.length - 1, start + 1);
    const p = points[start].clone().lerp(points[end], along - start);
    p.x += (hash(seed * 71 + index * 17 + 31) - 0.5) * 0.16;
    p.y += (hash(seed * 83 + index * 19 + 43) - 0.5) * 0.16;
    p.z += (hash(seed * 97 + index * 23 + 59) - 0.5) * 0.16;
    const white = hash(seed * 107 + index * 29 + 67) > 0.72;
    return {
      position: [p.x, p.y, p.z],
      velocity: [0, 0, 0],
      color: white ? [1, 0.94, 0.72] : [1, 0.72, 0.24],
      size: 0.42 + Math.pow(hash(seed * 127 + index * 31 + 79), 1.5) * 1.5,
      phase: hash(seed * 137 + index * 37 + 89),
      progress: roll,
      drift: 0.018,
    };
  });
};
