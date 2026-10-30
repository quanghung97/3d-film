#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uProgress;
uniform sampler2D uTexture;
out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  // Measured 660px source: alpha bounds (11,17)..(639,643), opaque
  // interior radius 140px at (326,330). Keep the body mask independent
  // of the source's soft alpha, especially where the two faces meet.
  vec2 center = vec2(326.0, 330.0) / 660.0;
  vec2 radius = vec2(311.0) / 660.0;
  vec2 p = (uv - center) / radius;
  float r2 = dot(p, p);
  float coverage = 1.0 - smoothstep(0.985, 1.0, r2);
  float z = sqrt(max(0.0, 1.0 - r2));
  float angle = 3.14159265359 * uProgress;
  vec3 local = vec3(
    cos(angle) * p.x - sin(angle) * z,
    p.y,
    sin(angle) * p.x + cos(angle) * z
  );
  // Both hemispheres use the original artwork, meeting through an inset
  // of its textured interior, never a transparent edge or a solid fill.
  vec4 face = texture(uTexture, center + radius * local.xy);
  float longitude = atan(p.x, max(z, 0.0001)) - angle;
  vec2 bridgeUv = vec2((longitude + 1.57079632679) / 1.57079632679, local.y);
  // Retain clouds and dragon scales by continuing a wider artwork region
  // around the sphere, rather than stretching only its small central patch.
  vec4 bridge = texture(uTexture, center + (210.0 / 660.0) * bridgeUv);
  vec3 faceRgb = face.rgb / max(face.a, 0.001);
  vec3 bridgeRgb = bridge.rgb / max(bridge.a, 0.001);
  float faceWeight = smoothstep(0.0, 0.4, abs(local.z)) *
      smoothstep(0.8, 0.99, face.a) * abs(cos(angle));
  vec3 rgb = mix(bridgeRgb, faceRgb, faceWeight);
  // The texture is already lit; only a gentle limb shade is added.
  rgb *= 0.92 + 0.08 * z;
  vec4 sphere = vec4(rgb * coverage, coverage);
  vec2 endpointUv = vec2(uProgress < 0.5 ? uv.x : 1.0 - uv.x, uv.y);
  vec4 endpoint = texture(uTexture, endpointUv);
  float bodyWeight = smoothstep(0.0, 0.08, min(uProgress, 1.0 - uProgress));
  fragColor = mix(endpoint, sphere, bodyWeight);
}
