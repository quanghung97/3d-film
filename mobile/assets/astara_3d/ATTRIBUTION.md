# Astara 3D asset credits

## Third-party visual assets

| File | Source and credit | License / notes |
| --- | --- | --- |
| `milky-way-dome.glb` | “Milky Way Skybox HDRI panorama” by Aliaksandr.melas — https://sketchfab.com/3d-models/milky-way-skybox-hdri-panorama-b57711d6a450410ca612c4a36f08ce21 | CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/. Used as an emissive GLB dome. |
| `alien-nebula-2.glb` | “Alien Space Nebula 2 (Skybox)” by Jungle Jim — https://sketchfab.com/3d-models/alien-space-nebula-2-skybox-a1c688c6e8164fd4ad5a7e56047e8b50 | CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/. Demo GLB repacked with a smaller JPEG panorama; not yet used by the mobile scene. |
| `inside-galaxy.glb` | “Inside Galaxy Skybox HDRI 360 panorama” by Aliaksandr.melas — https://sketchfab.com/3d-models/inside-galaxy-skybox-hdri-360-panorama-96183eed1ae2425baddb75ca92103f87 | CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/. Demo GLB repacked with a smaller JPEG panorama; not yet used by the mobile scene. |
| `sun-hero.glb` | “Sun” by SebastianSosnowski — https://sketchfab.com/3d-models/sun-9ef1c68fbb944147bcfcc891d3912645 | CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/. |
| `moon.glb` | “The Moon sharp” by kongle — https://sketchfab.com/3d-models/the-moon-sharp-1bc61d056d934523a3de63d713ce3377 | CC BY-SA 4.0 — https://creativecommons.org/licenses/by-sa/4.0/. Unchanged GLB copied from the demo; the scene centers, scales and rotates it at runtime. |
| `venus.glb` | “Venus” by kongle — https://sketchfab.com/3d-models/venus-b306aaadbf2b4fcea1afa2db5ed75b4f | CC BY-SA 4.0 — https://creativecommons.org/licenses/by-sa/4.0/. Unchanged GLB copied from the demo; the scene centers, scales and rotates it at runtime. |
| `mercury.glb` | “Mercury” by Mieke Roth — https://sketchfab.com/3d-models/mercury-0930a4f0405243f6a9f93a4da79c66b6 | CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/. |
| `mars.glb` | “Mars” by Akshat — https://sketchfab.com/3d-models/mars-9c7bbc64d8c74acfa9ec344c0fc10e1a | CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/. |
| `jupiter.glb` | “Jupiter” by Mieke Roth — https://sketchfab.com/3d-models/jupiter-c5275eb96af245e4a8453837ac728a62 | CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/. |
| `saturn.glb` | “Saturno V1.1” by uperesito — https://sketchfab.com/3d-models/saturno-v11-5d546029721640a9ac332fb68b959e49 | CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/. |
| `earth-blue-marble-4k.webp` | NASA Blue Marble: Next Generation — https://science.nasa.gov/earth/earth-observatory/blue-marble-next-generation/base-map/ | NASA image usage guidance: https://www.nasa.gov/nasa-brand-center/images-and-media/. Credit: “Earth imagery: NASA Blue Marble: Next Generation.” NASA does not endorse Astara; no NASA insignia is used. |
| `gaia-deep-star-map-2k.jpg` | Downsampled from the 4096×2048 `ban-giao` panorama; NASA/Goddard Space Flight Center Scientific Visualization Studio, Deep Star Maps 2020. Gaia DR2: ESA/Gaia/DPAC. Source: https://svs.gsfc.nasa.gov/4851/ | Credit: “NASA/Goddard Space Flight Center Scientific Visualization Studio. Gaia DR2: ESA/Gaia/DPAC.” The exact SVS EXR variant and conversion history for the supplied JPEG are not recorded. NASA does not endorse Astara; no NASA insignia is used. |
| `saturn-surface.jpg`, `saturn-rings.jpg` | “Solar System animation” by Samer_Arab_S5 — https://skfb.ly/oKOqS | CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/. The original model link was recovered from the work's public bibliography; credit the artist and source. |
| `moon-surface.jpg`, `venus-surface.jpg` | “Solar System animation” by Samer_Arab_S5 — https://sketchfab.com/3d-models/solar-system-animation-b7c69a6b655b47c99f871d5ec5aee854 | CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/. The bundled 2048×1024 JPEGs are unchanged copies from `ban-giao/Astara/remotion/astara-chartfilm/interactive/public/tex/`; they are downsampled to 1024×512 at runtime. |
| `node-black-hole-surface.png`, `node-rim-glow.png` | Generated locally from the procedural black-hole palette in `demo_3d/src/scene.js` and the radial-alpha glow approach in `ban-giao/Astara/remotion/astara-chartfilm/src/lib/textures.ts`. | Original generated gradients; no third-party raster image is used. |
| `nakshatra-point-glow.png` | Generated locally from a Gaussian point falloff inspired by the star-point shader on [Seiza Maker](https://keifurukawafunnych.com/games/seiza-maker/) by ふるかわけい. | New 64×64 radial-alpha texture; no site image or source code is bundled. The link and point animation are implemented in Astara's Filament scene. |
| `planet-soft-glow.png` | A copy of the locally generated `nakshatra-point-glow.png`. | Decoded with straight alpha for the soft Filament planet halo; no third-party image is used. |
| `nakshatra-focus-vignette.png` | Generated locally as a smooth radial alpha fade for the focused constellation backdrop. | New 128×128 RGBA gradient; no third-party image is used. |
| `astara_nakshatra_reference.json` | User-supplied `astara_nakshatra_complete.zip`; its JSON records the embedded ICRS/J2000 star catalog and membership sources. | Its 27 groups, 74 stars, 53 editorial edges and stylized 3D display coordinates are converted into the scene's generated Dart catalog; the GLB is not loaded at runtime. |

The four planet GLBs above are byte-for-byte copies from `demo_3d/public/models/planets/`; together they add about 25.4 MiB on disk. Mercury, Mars, Jupiter and Saturn each have a CC BY 4.0 source entry in the demo's planet attribution file. The Milky Way and Sun entries also have individual source records in the demo's attribution files. The Saturn, Moon and Venus texture work and CC BY 4.0 credit are recorded in the `ban-giao` source; its public bibliography supplies the original Sketchfab link.

## Reference selection

Both interactive sources were reviewed before porting. `ban-giao` was run with a generated chart fixture and `demo_3d` was inspected live in Safari. These are desktop reference checks, not evidence of mobile performance.

| Concern | `ban-giao` contribution | `demo_3d` contribution | Astara selection |
| --- | --- | --- | --- |
| Opening and film | `opening/timeline.ts` choreographs the Milky Way → solar system and birth clock → Earth → zodiac reveal. `fullfilm/Scene.tsx` defines the planetary close-ups, continuous camera moves, aspect links, chapter captions and lighting direction. | Offers the actual starfield and planetary scene assets, plus a chart-shaped overview. | Keep the opening order, chapter pacing, camera dolly/orbit, atmospheric rim light, Saturn rings and aspect lines as shot direction; implement in Dart/Filament against the current chart. No Remotion, Three.js, React Three Fiber or source shader is carried into the mobile renderer. |
| Explore and return | The handover interaction was exercised: intro → overview → all readings → House 1 → back to sky. The read marker remained visible and the return kept the current camera pose. | The live Vedic flow supports overview → sign → nakshatra → planet → interpretation, then back through the hierarchy while keeping the scene. | Preserve a single scene and camera focus state for film and exploration. The chart adapter supplies the displayed facts; the demo profile is fixture-only. |
| Shipped art and rights | Handover lists NASA/Goddard SVS and Gaia DR2/ESA/DPAC sky credits and team-supplied USDZ planet models. Those USDZ assets were not copied into the mobile bundle. Saturn, Moon and Venus textures came from the separately credited CC BY 4.0 set. | The planet GLBs, three galaxy panoramas and NASA Blue Marble Earth texture are supplied with source records. | The demo Moon and Venus GLBs are now bundled and used for natal and transit bodies, with their CC BY-SA 4.0 credits shown in the app. The two additional galaxy GLBs are bundled for subsequent scene integration. |
| Nakshatra catalog | No handover URL accompanies the NASA/Gaia sky credit or source USDZ model files. | `27_nakshatra_image_star/*.jpg` is described as a traced reference; the JPEGs are not bundled. | The current scene uses the later user-supplied JSON catalog. Membership conventions, source URLs, and the stylized placement are recorded in that file. |
| Loading and fallback | The story depends on continuous transitions between shot subjects. | Uses demand-loaded skyboxes, limits the active skybox, and falls back to procedural sky if a panorama fails. | Preserve the fallback and dispose of assets that are no longer needed; load only resources for the active scene. |

## Reference exercise

The handover browser fixture used generated chart/content data and excluded original chart JSON, voiceovers and videos. The checked path was intro → overview → all readings → House 1 → back to sky; the “You just read” state persisted and the camera returned to the current pose. The `demo_3d` live page showed the 12-sign/12-house wheel and its natal, transit and Dasha layers; selecting Aries zoomed in, Ashwini opened its nakshatra view, and selecting Ketu displayed its chart-specific interpretation. Safari's reported 44–60 FPS was on macOS and must not be used as an iPhone or GPU performance claim.

## Generated audio

`cosmic-ambience.m4a` is an original 20-second ambience synthesized locally from sine tones with a deterministic envelope and AAC encoding. It contains no sampled recording or third-party audio.

`opening-chime.wav` is an original 0.92-second chime synthesized locally from sine partials with deterministic attack and decay envelopes. It contains no sampled recording or third-party audio.

## Transit snapshot data

`demo-transits.json` contains the 730 daily UTC snapshots from `demo_3d/src/transit-data.js`, serialized as JSON without changing the positions. They cover 2026-01-01 through 2027-12-31 and were generated by the demo from the Core Vedic backend with Lahiri sidereal longitudes. Positions between snapshots are interpolated for visualization. The mobile timeline uses this asset for Vedic playback; live and Western transit requests continue to use the app's existing service.
