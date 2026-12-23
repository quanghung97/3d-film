---
type: architecture-flow
name: film-tab-narration
feature: Film narration
status: implemented
subrepos: [mobile]
related:
  - ../../lib/presentation/film/film_screen.dart
  - ../../lib/presentation/film/film_asset_server.dart
  - ../../lib/presentation/film/film_narration_controller.dart
  - ../../lib/presentation/film/film_narration_stream.dart
  - ../../lib/presentation/film/film_onnx_voice.dart
  - ../../lib/presentation/film/film_voice_host.dart
  - ../../lib/presentation/film/film_native_inference.dart
  - ../../ios/Flutter/Release.xcconfig
  - ../../lib/presentation/film/widgets/film_voice_sheet.dart
  - ../../lib/data/film/film_voice_pack_store.dart
  - ../../lib/data/film/film_voice_catalog.dart
  - ../../lib/domain/film/film_preferences.dart
  - ../../lib/core/storage/film_opening_state.dart
  - ../../lib/core/bloc/auth/auth_bloc.dart
  - ../../lib/presentation/film/model/film_chart_payload.dart
  - ../../film_web/interactive/src/main.tsx
  - ../../film_web/interactive/src/film-voice.ts
  - ../../film_web/interactive/src/voice-host.ts
  - ../../film_web/interactive/src/voice/native-inference.ts
  - ../../film_web/interactive/src/voice/film_voice_worker.ts
  - ../../film_web/interactive/src/voice/kitten.ts
  - ../../film_web/interactive/src/voice/english_g2p.ts
  - ../../film_web/interactive/src/voice/paradee_g2p.ts
  - ../../film_web/scripts/pack-english-voice.py
  - ../../film_web/interactive/src/FilmOpening.tsx
  - ../../film_web/interactive/src/engine.ts
  - ../../film_web/interactive/src/narration-plan.ts
  - ../../film_web/interactive/src/narration-clock.ts
  - ../../film_web/interactive/src/upcoming-events.ts
  - ../../film_web/interactive/src/upcoming-direction.ts
  - ../../film_web/interactive/src/UI.tsx
  - ../../film_web/interactive/src/ReadingPanel.tsx
  - ../../film_web/interactive/src/Scene.tsx
  - ../../film_web/interactive/src/film-render-quality.ts
  - ../../film_web/interactive/src/PlanetModel.tsx
  - ../../film_web/interactive/src/content.ts
  - ../../film_web/interactive/src/project.ts
  - ../../film_web/interactive/src/NakshatraRelicRing.tsx
  - ../../film_web/src/fullfilm/ZodiacRing.tsx
  - ../../film_web/src/fullfilm/SelectionBoundaryVfx.tsx
  - ../../film_web/src/lib/astro.ts
  - ../../pubspec.yaml
last-updated: 2026-12-23
---

# Film narration

## Summary

Film renders a chart-driven React/Three.js scene in a local WebView. A separate voice-only document runs the locale phonemizers and delegates ONNX inference to native CPU sessions in a Dart isolate. Full Film playback becomes available after the first four readings have audio, and Flutter generates the remaining readings in the background, pausing ONNX generation during the cinematic opening. From the first reading, Flutter's narration position synchronizes text, camera moves and scene animation. English uses the bundled Kitten Nano INT4 voice by default. Other Film languages use their ONNX pack when installed. If a pack is unavailable or synthesis fails, Film tries the system voice for that language.

## Entry points and key files

| Entry point | Symbol | Responsibility |
|---|---|---|
| [home_page_view.dart:705](../../lib/presentation/home_page_view.dart#L705) | Home `PageView` | Keeps Film as a retained Home destination and passes selected-tab activity to the screen. |
| [film_screen.dart](../../lib/presentation/film/film_screen.dart) | `_openFilm`, `_onBridgeMessage`, `_recoverRenderer` | Starts the loopback server, routes messages, and replaces a terminated renderer using retained playback state. |
| [film_screen.dart:250](../../lib/presentation/film/film_screen.dart#L250) | `_openVoiceSettings` | Opens the voice sheet for the current language and requests a fresh timeline after a change to installed state. |
| [film_voice_pack_store.dart:10](../../lib/data/film/film_voice_pack_store.dart#L10) | `FilmVoicePackStore` | Reports the bundled English voice as available and verifies the size and SHA-256 of downloadable packs in [film_voice_catalog.dart](../../lib/data/film/film_voice_catalog.dart). |
| [film_asset_server.dart](../../lib/presentation/film/film_asset_server.dart) | `_serve`, `_serveNativeVoice` | Serves bundled assets and installed voice files, and authorizes native inference requests with the voice host's loopback capability. |
| [film_voice_host.dart](../../lib/presentation/film/film_voice_host.dart), [voice-host.ts](../../film_web/interactive/src/voice-host.ts) | `FilmVoiceHost` | Owns a voice-only WebView and its worker. Releases the worker and its document when the voice is released. |
| [film_native_inference.dart](../../lib/presentation/film/film_native_inference.dart), [native-inference.ts](../../film_web/interactive/src/voice/native-inference.ts) | `FilmNativeInference`, `openNativeSession` | Runs native ONNX on a single-thread CPU isolate, exchanges typed tensors, cancels pending runs, and releases sessions. |
| [film_onnx_voice.dart](../../lib/presentation/film/film_onnx_voice.dart), [film_voice_worker.ts](../../film_web/interactive/src/voice/film_voice_worker.ts) | `FilmOnnxVoice`, `onmessage` | Exchanges synthesized mono PCM and sample rate with Flutter. |
| [kitten.ts](../../film_web/interactive/src/voice/kitten.ts), [english_g2p.ts](../../film_web/interactive/src/voice/english_g2p.ts) | `openKittenVoice`, `openEnglishG2P` | Loads the English Nano INT4 graph and selected voice style, maps words to phonemes, and trims the generated speech using the model's duration output. |
| [film_narration_controller.dart](../../lib/presentation/film/film_narration_controller.dart) | `_prepareFilmStream`, `_generateRemainingFilm`, `_playFilm`, `_appendFilmParts`, `_sendClock` | Publishes the initial buffer, generates the rest of the Film, appends available audio to the player and forwards positions and completion. |
| [film_narration_stream.dart](../../lib/presentation/film/film_narration_stream.dart) | `_FilmNarrationStream`, `_FilmStreamPlayback` | Records the exact timing of each prepared reading and maps playlist positions to Film time. |
| [engine.ts](../../film_web/interactive/src/engine.ts), [narration-plan.ts](../../film_web/interactive/src/narration-plan.ts) | `installNarrationPlan`, `startAutoplay`, `setNarrationClock`, `extendsFilmNarration` | Accept growing narration plans with stable prior timings, run the opening, and freeze the scene when playback needs more audio. |
| [narration-clock.ts](../../film_web/interactive/src/narration-clock.ts), [upcoming-events.ts](../../film_web/interactive/src/upcoming-events.ts) | `NarrationClock`, `UpcomingEvents.voiceClock` | Advance the visual clock continuously across streamed sentence handoffs, gradually correcting native timing drift and bounding the lead during sustained audio gaps. |
| [FilmOpening.tsx:304](../../film_web/interactive/src/FilmOpening.tsx#L304) | `EarthDive` | Plays the Earth-dive video at the opening position and releases the source when the shot is removed. |
| [ReadingPanel.tsx:11](../../film_web/interactive/src/ReadingPanel.tsx#L11), [engine.ts:80](../../film_web/interactive/src/engine.ts#L80) | `ReadingPanel`, `isFilmPlaying` | Disable manual scene changes during playback of the full Film or Overview. |
| [content.ts:192](../../film_web/interactive/src/content.ts#L192) | `readingsForChart` | Builds overview, ASC, planet, major Life Chapter, house, aspect, and deeper readings. |
| [Scene.tsx](../../film_web/interactive/src/Scene.tsx), [film-render-quality.ts](../../film_web/interactive/src/film-render-quality.ts) | `Scene3D`, `Driver`, `adaptFilmPixelRatio` | Renders the chart and adjusts the framebuffer resolution through the opening and renderer recovery. |
| [NakshatraRelicRing.tsx](../../film_web/interactive/src/NakshatraRelicRing.tsx) | `NakshatraRelicRing` | Renders the shared 27 Nakshatra relic GLBs and focus effects. |

## Narration flow

```mermaid
sequenceDiagram
    participant Screen as FilmScreen
    participant Server as FilmAssetServer
    participant Web as Local WebView
    participant Controller as FilmNarrationController
    participant Worker as Voice-only WebView worker
    participant Runtime as Native ONNX isolate
    participant TTS as System TTS
    participant Player as AudioPlayer
    participant Engine as Film reading and scene engine

    Screen->>Server: Start bundled asset server
    Server-->>Screen: Return ephemeral portrait URL
    Screen->>Web: Load page and install JavaScript bridge
    Web-->>Screen: Send ready and chartRendered
    Screen->>Web: Send chart payload
    Web->>Controller: narration.prepare with committed readings
    alt Compatible cached narration
        Controller->>Player: Load cached full WAV at the first reading
    else New narration
        alt Matching voice pack available
            Controller->>Worker: Synthesize up to four readings
            Worker->>Server: Request model session and phonemizer files
            Server->>Runtime: Load local ONNX graph and run typed tensors
            Runtime-->>Worker: Return model outputs through loopback
            Worker-->>Controller: Mono PCM and source sample rate
        else Pack unavailable or initial ONNX synthesis failed
            Controller->>TTS: Synthesize up to four readings in the Film locale
            TTS-->>Controller: Audio files
        end
        Controller->>Controller: Normalize PCM and measure initial reading timings
        opt Film has up to four readings
            Controller->>Player: Load the complete WAV at the first reading
        end
    end
    Controller->>Web: Install initial or complete narration plan
    par Background generation for a longer Film
        loop Remaining readings
            alt ONNX produces audio
                Controller->>Worker: Synthesize next reading
                Worker-->>Controller: PCM and sample rate
            else System voice
                Controller->>TTS: Synthesize next reading
                TTS-->>Controller: Audio file
            end
            Controller->>Controller: Write reading WAV and extend timing plan
            Controller->>Web: Publish additional reading timings
            opt Film playlist loaded
                Controller->>Player: Append the reading WAV
            end
        end
        Controller->>Worker: Terminate idle worker after final ONNX reply
        Controller->>Runtime: Release model sessions
        Controller->>Controller: Join complete audio and cache eligible narration
    and Film playback
        opt Full Film with standard motion
            Web->>Engine: Request the opening
            Engine->>Controller: Send narration.playOpening with request ID
            Controller->>Player: Pause any previous narration
            Controller->>Worker: Cancel unfinished reading and release worker
            Controller->>Runtime: Terminate pending inference and close sessions
            Controller->>Engine: Acknowledge beginOpening
            Engine->>Engine: Schedule opening sound cues and advance the scene
            opt Film leaves view during the opening
                Screen->>Web: Mark Film inactive
                Web->>Engine: Suspend animation and sound cues
                Screen->>Web: Mark Film active on return
                Web->>Engine: Continue from the saved opening position
            end
        end
        Engine->>Controller: Send narration.playFilm at the first reading
        Controller->>Player: Play buffered WAVs or the complete track
        Controller->>Worker: Resume generation of remaining readings
        Player-->>Controller: Audio position updates
        Controller->>Web: Update scene clock
        opt Buffered parts run out
            Controller->>Web: Freeze camera and captions with buffering clock
            Controller->>Player: Resume at the next reading when available
        end
        Web->>Engine: Advance text reveal and animation
    end
    Player-->>Controller: Audio playback completed
    Controller->>Web: Update scene clock with completion flag
    Web->>Engine: Restore Your Sky or the active reading
```

## Bundled and downloadable voice packs

```mermaid
flowchart TD
    A[Open voice settings in Film] --> B{Pack availability}
    B -->|Bundled| I[Offer voice sample]
    B -->|Missing| C[Download the locale’s files to a staging folder]
    C --> D{All files match the recorded sizes and digests?}
    D -->|Yes| E[Rename staging folder into installed version]
    D -->|Failed or canceled| F[Remove staging folder and show download action]
    B -->|Installed download| G[Offer voice sample and removal]
    E --> G
    I --> H
    G --> H[Close sheet and prepare next playback if pack changed]
```

**Video Voice** and **Video Style** share one bottom sheet. It fills the width, draws only a top border, and blurs the settings behind it. Tapping outside dismisses the sheet unless the user is confirming a change.

Film uses the current app language (English for locales without a Film translation). The voice picker shows only narrators for that language: English, Vietnamese and Japanese offer multiple speakers from their existing model. French, Spanish, Korean and Mandarin can supplement their pack with up to two distinct offline voices reported by the device. The selection is saved per account and language in `film.narrator.<account>.<locale>`; old locale-only selections no longer override the app language. Confirming a new narrator keeps the manifest and subtitles, and prepares a new local audio timeline if a manifest is already loaded. English narrator selection and preview are available immediately. Downloadable packs offer size, preview and removal controls.

The app bundles the pinned English Kitten TTS 2 Nano INT4 speech graph and pronunciation data in `assets/film_web/voice_en/`. Gzip compresses the 8,832,023-byte ONNX graph to 7,909,380 bytes. Together with vocabulary, CMUdict, English Paradee G2P, and the Float32 style rows for Eleanor, Iris and Vincent, the complete voice occupies 10,935,045 bundled bytes. [The repacking script](../../film_web/scripts/pack-english-voice.py) verifies the hashes of the upstream inputs. `FilmVoicePackStore.isInstalled` reports English as available at first launch. During English startup preparation, `install` removes the obsolete `film_voices/kitten-tts-2-nano-int4-en-1` and `paradee-1.3-en` downloaded directories. A compatible cached Nano narration is reused. When the selected ONNX pack is installed, a cached timeline whose `voiceEngine` differs from the pack is regenerated. Cached fallback audio remains eligible for offline replay while the pack is unavailable.

One download covers all speakers for each downloadable pack. Files are stored in versioned application-support directories. Vietnamese uses `film_voices/tiny-voca-vi-0.2.2`. Spanish and French each install their own copy of the 8.5 MB Paradee speech model. The loopback server accepts `GET` and `HEAD` at `/voice/<locale>/<file>` and serves the bundled English graph and support data with gzip content encoding where appropriate.

| Film locale | Voice | Complete download | PCM |
|---|---|---:|---:|
| vi | Quỳnh Anh, Mai Anh, Trúc Ly, TinyVoca-Vi | 15.1 MB | 24 kHz |
| en | Eleanor, Iris, Vincent, Kitten TTS 2 Nano INT4 and English G2P | 0 MB (bundled) | 24 kHz |
| es | Alex, Paradee-8M INT8 and Paradee G2P | 10.6 MB | 24 kHz |
| fr | Siwis, Paradee-8M INT8 and Paradee G2P | 10.6 MB | 24 kHz |
| zh | Piper Chaowen INT8 | 20.7 MB | 22.05 kHz |
| ja | F2, M2, TinyVoca-JA v3 and Yomi NAIST-JDIC | 28.1 MB | 24 kHz |
| ko | Ppaso-TTS browser build | 42.7 MB | 22.05 kHz |

Film runs synthesis and preview locally once the voice pack is available. `voice.html` loads the existing language-dependent phonemizers and sends binary tensor requests to the loopback server using a capability issued for that document. `FilmNativeInference` opens only the requested local ONNX graphs and releases their CPU sessions when the voice is released. Model execution uses native ONNX Runtime on Android and iOS 15.1 or later. The [iOS Release configuration](../../ios/Flutter/Release.xcconfig) uses non-global symbol stripping to retain the native C entry points `OrtGetApiBase` and `OrtSessionOptionsAppendExecutionProvider_CPU` for Dart FFI in the archive. The worker returns PCM to Flutter, which prepares the synchronized 44.1 kHz track. Film uses the same pack for matching individual readings. English rule-based readings in a Film of another language use the system voice for English. [Voice pack sources and attribution](../../assets/film_web/voice-notices.txt)

For Vietnamese and English narration, `FilmNarrationController._spokenAngles` expands angle notation before passing the text to the voice pack or system speech. For example, `29°49′` is spoken as `29 độ 49 phút` in Vietnamese and `29 degrees 49 minutes` in English. English uses singular units for a degree or minute of one. The displayed reading and subtitles keep the original notation.

The English worker uses CMUdict with Film's Nakshatra and astrology pronunciation entries. It loads the existing Paradee English neural G2P assets on demand for unfamiliar words. Kitten consumes the resulting phoneme tokens and the selected voice's style vector and returns 24 kHz PCM. The same engine handles voice previews, the full Film, and individual readings.

For a Film with more than four readings, `_prepareFilmStream` writes the first four reading WAVs and publishes a timing plan with `streaming: true`. Preparation progress reaches 100% when those four readings are available, and Play is enabled at that point. `_generateRemainingFilm` then synthesizes readings in order, publishing each measured duration and appending its WAV to the active `just_audio` playlist. `installNarrationPlan` accepts an ordered prefix of the manifest and preserves the previous reading timings as the plan grows. A complete cached narration or a Film with up to four readings uses the joined WAV path immediately.

If the player reaches the end of the buffered readings, `_drainClockQueue` sends a buffering clock and keeps the last reading visible. Once the next WAV is available, an active playback automatically resumes at its start. Explicit Pause holds the playback position while generation continues. The controller releases an idle ONNX worker after the last synthesis reply, joins the completed WAVs on disk, and persists the complete timing plan and audio for replay when eligible for caching. A different narrator or chart invalidates the incomplete timeline. Explore preparation and Upcoming Story synthesis get priority on the shared speech engine. Upcoming uses the selected narrator for the Story language, including each sentence generated during playback.

During the first playback of a multi-sentence Explore reading or Upcoming Story, the native player advances through the individual sentence WAVs. `_drainClockQueue` reads the current playback event's index and the live position together and bounds each intermediate WAV to its measured speech interval. `NarrationClock` advances the scene continuously during ordinary sentence handoffs and absorbs clock corrections gradually. Its streaming mode eases to a maximum lead of 0.65 seconds when audio ticks stop. Upcoming also uses this clock and retains its selected camera cues when the final measured voice plan arrives. `UpcomingTimelineClock` preserves the current camera time and adjusts the remaining cadence to the measured speech duration.

The opening waits for Flutter to acknowledge `narration.playOpening` after cancelling the unfinished ONNX reading and releasing its worker and native sessions. The first four buffered WAVs remain available, and the cancelled reading starts again after the cut. The opening then uses elapsed WebView time and continues from the last rendered position when Film returns to view. The Earth-dive overlay pauses and clears the video source when the shot ends. The renderer releases the Earth texture upload when leaving the space shot, limits planet model lookahead to two during normal playback and one during the opening, and caps the opening framebuffer at a device-pixel ratio of 1.5. At the cut, the controller starts the prepared playlist or reuses the complete track. The renderer holds the smaller framebuffer for two seconds of active frame time after the opening, then restores its preferred device-pixel ratio up to 2. The normal adaptive quality policy uses a high-DPI floor of 1.5 on higher-density displays during sustained slow frames. The Canvas's declared pixel ratio follows the applied ratio through React updates. On tab change or backgrounding, Flutter pauses narration and the WebView pauses rendering.

### Renderer termination and playback recovery

The engine publishes the most recent full-Film playback position to Flutter every 500 ms. When WebKit reports a terminated or invalidated WebView on iOS, or WebGL posts a context-loss event, `FilmScreen._recoverRenderer` pauses native playback, invalidates the previous renderer's JavaScript operations, and creates a replacement document using the existing asset server. The validated manifest, generated WAV files, and measured narration timings are retained while the chart identity and cache session remain current.

```mermaid
sequenceDiagram
    participant Web as Film renderer
    participant Screen as FilmScreen
    participant Narration as FilmNarrationController
    participant New as Replacement renderer
    Web->>Screen: film.playback checkpoint
    Web-->>Screen: Main-frame termination or WebGL context loss
    Screen->>Narration: Suspend renderer and pause audio
    Screen->>New: Load reduced-memory document
    Screen->>New: Reinstall chart and validated manifest
    New->>Narration: narration.prepare for the same film ID
    Narration->>New: Reinstall the measured narration plan
    Screen->>New: Restore saved playback position
    New->>Narration: Resume opening or narration
```

Recovery uses a single automatic attempt per chart. The replacement starts with framebuffer pixel ratio 1 and a single preloaded planet model. Hardware antialiasing stays enabled, and model textures use the same 2048-pixel limit as normal rendering. After two seconds of active frame time outside the opening, the framebuffer returns to its normal adaptive quality, including on displays running at 30 fps. A repeated failure exposes the existing Retry action, which also restores the retained manifest and narration when they are available for the current chart. Stale bridge messages are ignored by load generation, and a replacement uses a new JavaScript command queue so a terminated platform call cannot block it.

For an individual reading, the native Play button sends `narration.playReading` to Flutter when narration is prepared. The controller synthesizes a clip for the selected reading, sends its timing plan to the WebView, and starts the native player. Film never plays a reading or the full Film without its narration. While the manifest or narration is still being prepared, Play shows a toast and queues playback until the narration is ready. If narration generation fails, Play becomes Retry: it shows an error toast, regenerates the narration, and then starts playback. When Film is unavailable, Play shows the reason in a toast. Replay within a paused Film timeline still seeks the existing track.

The full Film advances scenes on the playback clock. Previous, Next, Replay, Sky, scene navigation shortcuts, and chart gestures are disabled while playing. Pause keeps the current position and restores scene controls; resuming locks them again. The native player sends completion separately from the final timestamp, so a short terminal position still returns Film to Your Sky without saving an end position. An individual narrated reading returns to its own idle panel with the Play control ready. The controls displayed during the closing shot size to their content.

The caption chevron hides the text while the playback row stays available. The Film focus control reduces the reading display to Play or Pause and the restore control. The narration clock continues while either display is hidden, and the two-line caption preview follows the current phrase when it returns.

The same runtime flow serves Vedic and Western charts. `readingsForChart` uses the supplied chart data, including English major-period meanings, and Streamdown renders the Markdown while the current TTS word group is highlighted. ASC is a separate reading target with planet-like camera and playback beats. Selecting a zodiac glyph or Roman house number resolves to the same house reading. Planet focus uses bundled GLBs and highlights the associated Nakshatra relic connection points.

The native `film.ui` reading uses a scene's resolved planet to display the planet heading, sign, degree and house. It uses the narration locale, including English fallback. Chapter names and narration text are unchanged. The Flutter sheet meets the phone's side and bottom edges; the top stroke and rounded upper corners stay visible.

The Flutter dock keeps the current caption when narration is paused or resumed. Tapping the copy still expands the transcript. When a new phrase or the transcript changes the content height, the dock animates that change, respecting the system's Reduce Motion setting.

Sky and Upcoming Events project sampled longitudes onto the same per-planet radii and heights. Birth Chart starts with those tracks and retains its existing radial adjustments for overlaps. The Upcoming camera and aspect cues use those projected positions; the aspect arc starts and ends at the height of its source and target bodies.

## Verification

The iPhone 18 Pro Max simulator Film journeys for downloadable packs verify non-silent preview PCM and its source sample rate, then check the ONNX narration timeline. The non-Vietnamese downloadable pack cases exercise removal and returning to the device voice. The Vietnamese journey checks the spoken phrase highlight during playback. [Simulator screenshots](../../../.ui-workspace/film-voice-locales/app_screenshots/)

The English Nano INT4 simulator journey rejects every voice download request, prepares narration from the app bundle, verifies the 24 kHz preview and plays the first Film reading with a synchronized caption. No model downloads are requested. The native settings journey selects Iris through the saved English narrator ID and prepares the matching speaker without download progress. Unit tests verify lossless model and support hashes, legacy download cleanup, and regeneration of a cached device-voice timeline when the bundled pack is selected. The single-threaded WASM benchmark renders all three English voices with normalized coordinates and Nakshatra names. The compact assets produce identical speech-model inputs and durations for all 11 benchmark clips. [Bundled voice verification](../../../.ui-workspace/film-english-bundled/) · [English audio samples](../../../.ui-workspace/film-english-tts-int4/)

The progressive narration simulator journey delays the fifth reading, starts Film with four buffered readings, verifies that the fourth scene holds while audio is pending, and checks that playback continues into reading five automatically. The controller tests cover explicit Pause during buffering, exact WAV and timing offsets, narrator changes, and Explore synthesis yielding back to Film. The offline replay journey reopens the complete cached Film without its API or voice pack. [Progressive narration evidence](../../../.ui-workspace/film-progressive-narration/)

The Film journey injects a paused narration update during the opening and simulates leaving and returning to Film. It verifies that the Earth-dive video resumes and releases its source after the shot, and that the native audio clock advances from the first narration caption. The Vietnamese journey uses the installed Quỳnh Anh pack, checks that the renderer receives no voice synthesis requests, and verifies a synchronized first reading. [Film journeys](../../integration_test/film_manifest_journey_test.dart) · [Opening handoff screenshots](../../../.ui-workspace/film-opening-handoff/app_screenshots/)

The renderer recovery journey passes on the iOS simulator and Android emulator using the native English ONNX model. It injects a WebGL context-loss event near the opening cut and checks that the replacement reaches the first reading with the original manifest request count. The seven locale voice journeys pass on the iOS simulator using native model execution. Widget tests exercise WebKit termination, repeated termination with manual retry, and a terminated renderer's outstanding JavaScript command. The narration controller test checks release before opening acknowledgement and resynthesis of the interrupted reading after the cut. [Renderer recovery verification](../../../.ui-workspace/film-renderer-recovery/reports/film-renderer-recovery-verification-2026-12-22.md)

The recovery journey also verifies that the replacement preserves the original WebGL antialiasing and returns to its preferred rendering resolution on Your Sky. The renderer quality tests check the opening budget, recovery warmup, and restoration on a 30 fps display. [Visual verification before and after the quality repair](../../../.ui-workspace/film-render-quality/reports/film-render-quality-verification-2026-12-22.md)

The iPhone 18 Pro Max simulator journeys verify automatic scene progression, blocked navigation during playback, and restored controls after Pause for both the full Film and Western Overview. The Overview journey also covers resuming and reaching the chapter end. [Playback verification](../../../.ui-workspace/film-playback-controls/reports/film-playback-controls-verification-2026-12-05.md)
