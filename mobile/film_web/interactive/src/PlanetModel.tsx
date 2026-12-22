import { useEffect, useState } from "react";
import { useFrame, useThree } from "@react-three/fiber";
import { RECOVERY_MODE } from "./layout";
import {
  Box3,
  AmbientLight,
  Color,
  Group,
  AnimationMixer,
  CanvasTexture,
  DirectionalLight,
  LinearSRGBColorSpace,
  LoadingManager,
  MeshPhysicalMaterial,
  NoColorSpace,
  PointLight,
  Scene,
  SRGBColorSpace,
  Vector3,
  type Object3D,
  type Texture,
} from "three";
import { GLTFLoader, type GLTFParser } from "three/examples/jsm/loaders/GLTFLoader.js";

const SPECULAR_GLOSSINESS = "KHR_materials_pbrSpecularGlossiness";
const MAX_TEXTURE_EDGE = 4096;
const MAX_ROUGHNESS_EDGE = 1024;

export type PlanetModelAsset = { object: Group; mixer: AnimationMixer | null };
type PlanetModelState = { url: string; asset: PlanetModelAsset };

const roughnessMapFromGloss = (source: Texture, glossinessFactor: number) => {
  const image = source.image as (CanvasImageSource & { width?: number; height?: number }) | undefined;
  const sourceWidth = image?.width ?? 0;
  const sourceHeight = image?.height ?? 0;
  if (!image || !sourceWidth || !sourceHeight) return null;

  const scale = Math.min(1, MAX_ROUGHNESS_EDGE / Math.max(sourceWidth, sourceHeight));
  const canvas = document.createElement("canvas");
  canvas.width = Math.max(1, Math.round(sourceWidth * scale));
  canvas.height = Math.max(1, Math.round(sourceHeight * scale));
  const context = canvas.getContext("2d");
  if (!context) return null;

  context.drawImage(image, 0, 0, canvas.width, canvas.height);
  const pixels = context.getImageData(0, 0, canvas.width, canvas.height);
  for (let index = 0; index < pixels.data.length; index += 4) {
    const roughness = Math.round((1 - glossinessFactor * pixels.data[index + 3] / 255) * 255);
    pixels.data[index] = roughness;
    pixels.data[index + 1] = roughness;
    pixels.data[index + 2] = roughness;
    pixels.data[index + 3] = 255;
  }
  context.putImageData(pixels, 0, 0);

  const map = new CanvasTexture(canvas);
  map.wrapS = source.wrapS;
  map.wrapT = source.wrapT;
  map.offset.copy(source.offset);
  map.repeat.copy(source.repeat);
  map.center.copy(source.center);
  map.rotation = source.rotation;
  map.matrix.copy(source.matrix);
  map.matrixAutoUpdate = source.matrixAutoUpdate;
  map.channel = source.channel;
  map.flipY = source.flipY;
  map.colorSpace = NoColorSpace;
  map.needsUpdate = true;
  return map;
};

const addSpecularGlossinessSupport = (loader: GLTFLoader) => loader.register((parser: GLTFParser) => ({
  name: SPECULAR_GLOSSINESS,
  getMaterialType: (materialIndex) => parser.json.materials?.[materialIndex]?.extensions?.[SPECULAR_GLOSSINESS]
    ? MeshPhysicalMaterial
    : null,
  extendMaterialParams: (materialIndex, materialParams) => {
    const extension = parser.json.materials?.[materialIndex]?.extensions?.[SPECULAR_GLOSSINESS];
    if (!extension) return null;

    const diffuse = extension.diffuseFactor ?? [1, 1, 1, 1];
    const specular = extension.specularFactor ?? [1, 1, 1];
    const glossiness = extension.glossinessFactor ?? 1;
    materialParams.color = new Color().setRGB(diffuse[0], diffuse[1], diffuse[2], LinearSRGBColorSpace);
    materialParams.opacity = diffuse[3];
    materialParams.roughness = 1 - glossiness;
    materialParams.metalness = 0;
    materialParams.specularColor = new Color().setRGB(specular[0], specular[1], specular[2], LinearSRGBColorSpace);

    const pending: Promise<unknown>[] = [];
    if (extension.diffuseTexture) {
      pending.push(parser.assignTexture(materialParams, "map", extension.diffuseTexture, SRGBColorSpace));
    }
    if (extension.specularGlossinessTexture) {
      pending.push(parser.assignTexture(materialParams, "specularColorMap", extension.specularGlossinessTexture, SRGBColorSpace).then((texture) => {
        if (!texture) return;
        const roughnessMap = roughnessMapFromGloss(texture, glossiness);
        if (roughnessMap) {
          materialParams.roughness = 1;
          materialParams.roughnessMap = roughnessMap;
        }
      }));
    }
    return Promise.all(pending);
  },
}));

const collectTextures = (object: Object3D) => {
  const textures = new Set<Texture>();
  object.traverse((node) => {
    const mesh = node as typeof node & { material?: Texture | Texture[] | Record<string, unknown> };
    const materials = Array.isArray(mesh.material) ? mesh.material : mesh.material ? [mesh.material] : [];
    materials.forEach((material) => {
      Object.values(material).forEach((value) => {
        if (value && typeof value === "object" && "isTexture" in value && value.isTexture) textures.add(value as Texture);
      });
    });
  });
  return textures;
};

const shrinkTextures = (object: Object3D, maxEdge: number) => {
  const textures = collectTextures(object);
  const resizedImages = new WeakMap<object, HTMLCanvasElement>();

  textures.forEach((texture) => {
    const image = texture.image as (CanvasImageSource & { width?: number; height?: number; close?: () => void }) | undefined;
    const width = image?.width ?? 0;
    const height = image?.height ?? 0;
    const longestEdge = Math.max(width, height);
    const edgeLimit = Math.min(MAX_TEXTURE_EDGE, maxEdge);
    if (!image || longestEdge <= edgeLimit) return;
    const existingCanvas = resizedImages.get(image as object);
    if (existingCanvas) {
      texture.image = existingCanvas;
      texture.needsUpdate = true;
      return;
    }

    const scale = edgeLimit / longestEdge;
    const canvas = document.createElement("canvas");
    canvas.width = Math.max(1, Math.round(width * scale));
    canvas.height = Math.max(1, Math.round(height * scale));
    const context = canvas.getContext("2d");
    if (!context) return;

    context.drawImage(image, 0, 0, canvas.width, canvas.height);
    resizedImages.set(image as object, canvas);
    texture.image = canvas;
    texture.needsUpdate = true;
    image.close?.();
  });
};

export const disposeObject = (object: Object3D) => {
  const geometries = new Set<{ dispose: () => void }>();
  const materials = new Set<{ dispose: () => void }>();
  const textures = new Set<Texture>();
  const images = new Set<{ close?: () => void }>();
  object.traverse((node) => {
    const mesh = node as typeof node & { geometry?: { dispose: () => void }; material?: unknown };
    if (mesh.geometry) geometries.add(mesh.geometry);
    const attached = Array.isArray(mesh.material) ? mesh.material : mesh.material ? [mesh.material] : [];
    attached.forEach((material) => {
      if (!material || typeof material !== "object") return;
      if ("dispose" in material && typeof material.dispose === "function") materials.add(material as { dispose: () => void });
      Object.values(material).forEach((value) => {
        if (value && typeof value === "object" && "isTexture" in value && value.isTexture) textures.add(value as Texture);
      });
    });
  });
  geometries.forEach((geometry) => geometry.dispose());
  materials.forEach((material) => material.dispose());
  textures.forEach((texture) => {
    const image = texture.image as { close?: () => void } | undefined;
    if (image && typeof image === "object") images.add(image);
    texture.dispose();
  });
  images.forEach((image) => image.close?.());
};

const fitToExtent = (scene: Object3D, extent: number) => {
  const bounds = new Box3().setFromObject(scene);
  if (bounds.isEmpty()) return;
  const center = bounds.getCenter(new Vector3());
  const size = bounds.getSize(new Vector3());
  const largestEdge = Math.max(size.x, size.y, size.z);
  if (largestEdge <= 0) return;
  const scale = extent / largestEdge;
  scene.position.copy(center).multiplyScalar(-scale);
  scene.scale.setScalar(scale);
};

const modelLighting = new Scene();
modelLighting.add(new AmbientLight());
modelLighting.add(new DirectionalLight());
// Match LiveChart even when the opening or closing owns the visible Canvas.
for (let index = 0; index < 4; index++) modelLighting.add(new PointLight());

/** Loads a lookahead model and releases its decoded GPU resources when it leaves that window. */
const usePlanetModel = (url: string, extent: number): PlanetModelAsset | null => {
  const gl = useThree((state) => state.gl);
  const camera = useThree((state) => state.camera);
  const maxTextureSize = Math.min(gl.capabilities.maxTextureSize, RECOVERY_MODE ? 1024 : 2048);
  const [state, setState] = useState<PlanetModelState | null>(null);

  useEffect(() => {
    let cancelled = false;
    let loaded: Group | null = null;
    let mixer: AnimationMixer | null = null;
    setState(null);
    const manager = new LoadingManager();
    const loader = addSpecularGlossinessSupport(new GLTFLoader(manager));
    loader.load(url, (gltf) => {
      const object = new Group();
      object.add(gltf.scene);
      if (cancelled) {
        disposeObject(object);
        return;
      }
      shrinkTextures(object, maxTextureSize);
      fitToExtent(object, extent);
      const loadedMixer = gltf.animations.length ? new AnimationMixer(object) : null;
      mixer = loadedMixer;
      if (loadedMixer) gltf.animations.forEach((clip) => loadedMixer.clipAction(clip).play());
      const asset = { object, mixer: loadedMixer };
      loaded = object;
      const release = () => {
        mixer?.stopAllAction();
        mixer?.uncacheRoot(object);
        disposeObject(object);
        loaded = null;
      };
      // Upload textures and compile shaders before the model appears, so its first frame does not stall a camera move.
      const anisotropy = Math.max(1, Math.min(8, gl.capabilities.getMaxAnisotropy()));
      collectTextures(object).forEach((texture) => {
        texture.anisotropy = anisotropy;
        gl.initTexture(texture);
      });
      gl.compileAsync(object, camera, modelLighting).catch(() => undefined).then(() => {
        if (cancelled) {
          if (loaded === object) release();
          return;
        }
        setState({ url, asset });
      });
    }, undefined, () => {
      if (!cancelled) setState(null);
    });

    return () => {
      cancelled = true;
      manager.abort();
      if (loaded) {
        mixer?.stopAllAction();
        mixer?.uncacheRoot(loaded);
        disposeObject(loaded);
      }
      loaded = null;
    };
  }, [url, extent, maxTextureSize, gl, camera]);

  return state?.url === url ? state.asset : null;
};

export const PlanetModelPreload: React.FC<{
  planet: string; url: string; extent: number;
  publish: (planet: string, asset: PlanetModelAsset | null) => void;
}> = ({ planet, url, extent, publish }) => {
  const asset = usePlanetModel(url, extent);
  useEffect(() => {
    if (!asset) return;
    publish(planet, asset);
    return () => publish(planet, null);
  }, [planet, asset, publish]);
  return null;
};

export const PlanetModelInstance: React.FC<{ asset: PlanetModelAsset; time: number; reduced: boolean }> = ({ asset, time, reduced }) => {
  useFrame(() => asset.mixer?.setTime(reduced ? 0 : time));
  return <primitive object={asset.object} />;
};
