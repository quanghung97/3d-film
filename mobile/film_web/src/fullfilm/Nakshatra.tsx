// Chòm sao nakshatra minh họa dùng chung, dựng từ kinh độ thật trong chart Vệ Đà.
import { useMemo } from "react";
import { AdditiveBlending, CanvasTexture, SRGBColorSpace, Vector3 } from "three";
import { place } from "../storyboard/placement";
import { glowTexture, labelTexture } from "../lib/textures";

const XY = 8;
export const nakAnchor = (lon: number) => {
  const p = place(lon);
  return new Vector3(p.tx * XY, p.ty * XY + 2.2, 0.4);
};

export const Nakshatra: React.FC<{ lon: number; mode: "vedic" | "western"; progress: number; color: string; family: string }> = ({ lon, mode, progress, color, family }) => {
  const p = useMemo(() => place(lon), [lon]);
  const a = nakAnchor(lon);
  const label = useMemo(() => {
    const c = document.createElement("canvas"); c.width = 1536; c.height = 128;
    const g = c.getContext("2d")!; g.font = `500 64px ${family}`; g.fillStyle = "#dce6f4"; g.textAlign = "center"; g.textBaseline = "middle";
    g.fillText(`${p.name} · PADA ${p.pada}`, 768, 64, 1490);
    const t = new CanvasTexture(c); t.colorSpace = SRGBColorSpace; return t;
  }, [p.name, p.pada, family]);
  const lines = useMemo(() => p.pattern.e.map(([i, j]) => new Float32Array([...p.pattern.p[i].map(v => v * XY), -0.15, ...p.pattern.p[j].map(v => v * XY), -0.15])), [p]);
  if (mode !== "vedic") return null;
  return <group>
    {p.pattern.p.map(([x, y], i) => {
      const k = Math.max(0, Math.min(1, progress * 2 - i / p.pattern.p.length));
      return <group key={i} position={[x * XY, y * XY, 0]}>
        <sprite scale={[0.4, 0.4, 1]}><spriteMaterial map={glowTexture()} color={color} opacity={k} transparent blending={AdditiveBlending} depthWrite={false} /></sprite>
        <mesh scale={Math.max(0.001, k)}><sphereGeometry args={[0.035, 8, 6]} /><meshBasicMaterial color="#e6efff" /></mesh>
      </group>;
    })}
    {lines.map((v, i) => <line key={i}><bufferGeometry><bufferAttribute attach="attributes-position" args={[v, 3]} /></bufferGeometry><lineBasicMaterial color={color} opacity={0.42 * Math.max(0, Math.min(1, (progress - 0.45) / 0.55))} transparent blending={AdditiveBlending} depthWrite={false} /></line>)}
    <mesh position={[a.x, a.y - 1.1, 0.15]}><cylinderGeometry args={[0.012, 0.012, 2.2, 6]} /><meshBasicMaterial color={color} opacity={progress * 0.5} transparent /></mesh>
    {[0, 1, 2, 3, 4].map(i => <mesh key={i} position={[(p.minX + (p.maxX - p.minX) * i / 4) * XY, p.minY * XY - 1.3, 0]}><boxGeometry args={[0.016, 0.18, 0.02]} /><meshBasicMaterial color={color} transparent opacity={progress * 0.5} /></mesh>)}
    <sprite position={[a.x, p.minY * XY - 2.1, 0]} scale={[7.5, 0.625, 1]} center={[0.5, 0.5]}>
      <spriteMaterial map={label} transparent opacity={0.85 * progress} depthWrite={false} />
    </sprite>
  </group>;
};
