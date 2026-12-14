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
  - ../../lib/presentation/film/film_onnx_voice.dart
  - ../../lib/presentation/film/widgets/film_voice_sheet.dart
  - ../../lib/data/film/film_voice_pack_store.dart
  - ../../lib/data/film/film_voice_catalog.dart
  - ../../lib/core/storage/film_opening_state.dart
  - ../../lib/core/bloc/auth/auth_bloc.dart
  - ../../lib/presentation/film/model/film_chart_payload.dart
  - ../../film_web/interactive/src/main.tsx
  - ../../film_web/interactive/src/film-voice.ts
  - ../../film_web/interactive/src/voice/film_voice_worker.ts
  - ../../film_web/interactive/src/FilmOpening.tsx
  - ../../film_web/interactive/src/engine.ts
  - ../../film_web/interactive/src/UI.tsx
  - ../../film_web/interactive/src/ReadingPanel.tsx
  - ../../film_web/interactive/src/Scene.tsx
  - ../../film_web/interactive/src/content.ts
  - ../../film_web/interactive/src/project.ts
  - ../../film_web/interactive/src/NakshatraRelicRing.tsx
  - ../../film_web/src/fullfilm/ZodiacRing.tsx
  - ../../film_web/src/fullfilm/SelectionBoundaryVfx.tsx
  - ../../film_web/src/lib/astro.ts
  - ../../pubspec.yaml
last-updated: 2026-12-10
---

# Film narration

## Summary

Film renders a chart-driven React/Three.js scene in a local WebView. The WebView times the opening and its sound effects. From the first reading, Flutter's narration position synchronizes text, camera moves and scene animation. The system voice is the default. An installed ONNX voice pack takes precedence for its language. If synthesis fails, Film tries the system voice for that language.

## Entry points and key files

| Entry point | Symbol | Responsibility |
|---|---|---|
| [home_page_view.dart:705](../../lib/presentation/home_page_view.dart#L705) | Home `PageView` | Keeps Film as a retained Home destination and passes selected-tab activity to the screen. |
| [film_screen.dart](../../lib/presentation/film/film_screen.dart) | `_openFilm`, `_onBridgeMessage`, `_syncActivity` | Starts the loopback server, routes WebView messages and pauses playback when Film is inactive. |
| [film_screen.dart:250](../../lib/presentation/film/film_screen.dart#L250) | `_openVoiceSettings` | Opens the voice sheet for the current language and requests a fresh timeline after a change to installed state. |
| [film_voice_pack_store.dart:10](../../lib/data/film/film_voice_pack_store.dart#L10) | `FilmVoicePackStore` | Installs the files listed in [film_voice_catalog.dart](../../lib/data/film/film_voice_catalog.dart) after verifying size and SHA-256. |
| [film_asset_server.dart](../../lib/presentation/film/film_asset_server.dart) | `_serve` | Serves bundled Film assets and the allowlisted files for the current installed pack on loopback. |
| [film_onnx_voice.dart](../../lib/presentation/film/film_onnx_voice.dart), [film_voice_worker.ts:18](../../film_web/interactive/src/voice/film_voice_worker.ts#L18) | `FilmOnnxVoice`, `onmessage` | Loads the locale’s phonemizer and ONNX model in one worker and returns mono PCM with its sample rate. |
| [film_narration_controller.dart](../../lib/presentation/film/film_narration_controller.dart) | `_buildNarration`, `_playFilm`, `_sendClock` | Preloads the narration at the first reading and forwards player positions and completion during playback. |
| [engine.ts:565](../../film_web/interactive/src/engine.ts#L565) | `startAutoplay`, `step`, `setFilmActive`, `setNarrationClock` | Runs the opening in the WebView and hands scene timing to the narration player at the cut. |
| [FilmOpening.tsx:304](../../film_web/interactive/src/FilmOpening.tsx#L304) | `EarthDive` | Plays the Earth-dive video at the opening position and releases the source when the shot is removed. |
| [ReadingPanel.tsx:11](../../film_web/interactive/src/ReadingPanel.tsx#L11), [engine.ts:80](../../film_web/interactive/src/engine.ts#L80) | `ReadingPanel`, `isFilmPlaying` | Disable manual scene changes during playback of the full Film or Overview. |
| [content.ts:192](../../film_web/interactive/src/content.ts#L192) | `readingsForChart` | Builds overview, ASC, planet, major Life Chapter, house, aspect, and deeper readings. |
| [Scene.tsx](../../film_web/interactive/src/Scene.tsx) | `Scene3D` | Renders the chart, planets, aspects, and selectable targets in the WebGL scene. |
| [NakshatraRelicRing.tsx](../../film_web/interactive/src/NakshatraRelicRing.tsx) | `NakshatraRelicRing` | Renders the shared 27 Nakshatra relic GLBs and focus effects. |

## Narration flow

```mermaid
sequenceDiagram
    participant Screen as FilmScreen
    participant Server as FilmAssetServer
    participant Web as Local WebView
    participant Controller as FilmNarrationController
    participant Worker as ONNX voice worker
    participant TTS as System TTS
    participant Player as AudioPlayer
    participant Engine as Film reading and scene engine

    Screen->>Server: Start bundled asset server
    Server-->>Screen: Return ephemeral portrait URL
    Screen->>Web: Load page and install JavaScript bridge
    Web-->>Screen: Send ready and chartRendered
    Screen->>Web: Send chart payload
    Web->>Controller: narration.prepare with committed readings
    alt Matching pack installed
        Controller->>Worker: Synthesize each reading
        Worker->>Server: Read the installed files for the requested locale
        Worker-->>Controller: Mono PCM and source sample rate
        Controller->>Worker: Terminate the worker after the last reply if idle
    end
    opt Pack absent or ONNX synthesis failed
        Controller->>TTS: Synthesize readings for Film locale
        TTS-->>Controller: Audio files
    end
    Controller->>Controller: Normalize PCM and build timing plan
    Controller->>Player: Load the track at the first reading
    Controller->>Web: Install reading timings
    opt Full Film with standard motion
        Web->>Engine: Start the opening with the WebView clock
        Engine->>Controller: Send narration.playOpening
        Controller->>Player: Pause any previous narration
        Engine->>Engine: Schedule opening sound cues and advance the scene
        opt Film leaves view during the opening
            Screen->>Web: Mark Film inactive
            Web->>Engine: Suspend animation and sound cues
            Screen->>Web: Mark Film active on return
            Web->>Engine: Continue from the saved opening position
        end
    end
    Engine->>Controller: Send narration.playFilm at the first reading
    Controller->>Player: Play the narration
    Player-->>Controller: Audio position updates
    Controller->>Web: Update scene clock
    Web->>Engine: Advance text reveal and animation
    Player-->>Controller: Audio playback completed
    Controller->>Web: Update scene clock with completion flag
    Web->>Engine: Restore Your Sky or the active reading
```

## Downloadable voice packs

```mermaid
flowchart TD
    A[Open voice settings in Film] --> B{Pack installed?}
    B -->|No| C[Download the locale’s files to a staging folder]
    C --> D{All files match the recorded sizes and digests?}
    D -->|Yes| E[Rename staging folder into installed version]
    D -->|Failed or canceled| F[Remove staging folder and show download action]
    B -->|Yes| G[Offer voice sample and removal]
    E --> G
    G --> H[Close sheet and prepare next playback if pack changed]
```

**Video Voice** and **Video Style** share one bottom sheet. It fills the width, draws only a top border, and blurs the settings behind it. Tapping outside dismisses the sheet unless the user is confirming a change.

Film uses the current app language (English for locales without a Film translation). The voice picker shows only narrators for that language: English, Vietnamese and Japanese offer multiple speakers from their existing model. French, Spanish, Korean and Mandarin can supplement their pack with up to two distinct offline voices reported by the device. The selection is saved per account and language in `film.narrator.<account>.<locale>`; old locale-only selections no longer override the app language. Confirming a new narrator keeps the manifest and subtitles, and prepares a new local audio timeline if a manifest is already loaded. The legacy voice management sheet still shows the active pack's size, sample and removal controls.

One download covers all speakers in a Film pack. Pack files are stored in a versioned application-support directory. Vietnamese uses the existing `film_voices/tiny-voca-vi-0.2.2` installation. English, Spanish and French can be installed independently, with each install storing its own copy of the 8.5 MB Paradee speech model. The loopback server accepts `GET` and `HEAD` for the active pack’s listed files at `/voice/<locale>/<file>`.

| Film locale | Voice | Complete download | PCM |
|---|---|---:|---:|
| vi | Quỳnh Anh, Mai Anh, Trúc Ly, TinyVoca-Vi | 15.1 MB | 24 kHz |
| en | Heart, Isabella, Puck, Paradee-8M INT8 and CMUdict | 12.2 MB | 24 kHz |
| es | Alex, Paradee-8M INT8 and Paradee G2P | 10.6 MB | 24 kHz |
| fr | Siwis, Paradee-8M INT8 and Paradee G2P | 10.6 MB | 24 kHz |
| zh | Piper Chaowen INT8 | 20.7 MB | 22.05 kHz |
| ja | F2, M2, TinyVoca-JA v3 and Yomi NAIST-JDIC | 28.1 MB | 24 kHz |
| ko | Ppaso-TTS browser build | 42.7 MB | 22.05 kHz |

Film runs synthesis and preview locally after download. The worker loads only the active model family and returns PCM to Flutter, which prepares the synchronized 44.1 kHz track. Film uses the same pack for matching individual readings. English rule-based readings in a Film of another language use the system voice for English. [Voice pack sources and attribution](../../assets/film_web/voice-notices.txt)

For Vietnamese narration, Flutter expands angle notation such as `29°49′` to `29 độ 49 phút` before passing the text to the voice pack or system speech. The displayed reading and subtitles keep the original notation.

After the final ONNX synthesis reply for the full Film, the controller releases the worker if no synthesis requests are pending. It then assembles the WAV timeline and preloads it for playback. On tab change or backgrounding, Flutter pauses narration and the WebView pauses rendering. An in-flight preparation can finish while Film is inactive. A chart or language change cancels outstanding voice requests and replaces the timeline.

The opening uses elapsed WebView time and automatically continues from the last rendered position when Film returns to view. The Earth-dive overlay pauses its video, clears its source, and resets the media element when the shot ends or playback suspends. At the cut, the controller reuses the preloaded full track when available. While narration is playing, the controller coalesces position updates and resumes forwarding them when the audio player leaves buffering.

For an individual reading, the native Play button sends `narration.playReading` to Flutter when narration is prepared. The controller synthesizes a clip for the selected reading, sends its timing plan to the WebView, and starts the native player. Film never plays a reading or the full Film without its narration. While the manifest or narration is still being prepared, Play shows a toast and queues playback until the narration is ready. If narration generation fails, Play becomes Retry: it shows an error toast, regenerates the narration, and then starts playback. When Film is unavailable, Play shows the reason in a toast. Replay within a paused Film timeline still seeks the existing track.

The full Film advances scenes on the playback clock. Previous, Next, Replay, Sky, scene navigation shortcuts, and chart gestures are disabled while playing. Pause keeps the current position and restores scene controls; resuming locks them again. The native player sends completion separately from the final timestamp, so a short terminal position still returns Film to Your Sky without saving an end position. An individual narrated reading returns to its own idle panel with the Play control ready. The controls displayed during the closing shot size to their content.

The caption chevron hides the text while the playback row stays available. The Film focus control reduces the reading display to Play or Pause and the restore control. The narration clock continues while either display is hidden, and the two-line caption preview follows the current phrase when it returns.

The same runtime flow serves Vedic and Western charts. `readingsForChart` uses the supplied chart data, including English major-period meanings, and Streamdown renders the Markdown while the current TTS word group is highlighted. ASC is a separate reading target with planet-like camera and playback beats. Selecting a zodiac glyph or Roman house number resolves to the same house reading. Planet focus uses bundled GLBs and highlights the associated Nakshatra relic connection points.

The native `film.ui` reading uses a scene's resolved planet to display the planet heading, sign, degree and house. It uses the narration locale, including English fallback. Chapter names and narration text are unchanged. The Flutter sheet meets the phone's side and bottom edges; the top stroke and rounded upper corners stay visible.

The Flutter dock keeps the current caption when narration is paused or resumed. Tapping the copy still expands the transcript. When a new phrase or the transcript changes the content height, the dock animates that change, respecting the system's Reduce Motion setting.

Sky and Upcoming Events project sampled longitudes onto the same per-planet radii and heights. Birth Chart starts with those tracks and retains its existing radial adjustments for overlaps. The Upcoming camera and aspect cues use those projected positions; the aspect arc starts and ends at the height of its source and target bodies.

## Verification

The iPhone 18 Pro Max simulator Film journeys download each real pack, verify non-silent preview PCM and its source sample rate, then check the ONNX narration timeline. They also exercise removing the six new packs and returning to the device voice. The Vietnamese journey checks the spoken phrase highlight during playback. [Simulator screenshots](../../../.ui-workspace/film-voice-locales/app_screenshots/)

The Film journey injects a paused narration update during the opening and simulates leaving and returning to Film. It verifies that the Earth-dive video resumes and releases its source after the shot, and that the native audio clock advances from the first narration caption. The Vietnamese journey uses the installed Quỳnh Anh pack and checks that the worker is released before playback and that the first reading begins with a synchronized caption. [Film journeys](../../integration_test/film_manifest_journey_test.dart) · [Opening handoff screenshots](../../../.ui-workspace/film-opening-handoff/app_screenshots/)

The iPhone 18 Pro Max simulator journeys verify automatic scene progression, blocked navigation during playback, and restored controls after Pause for both the full Film and Western Overview. The Overview journey also covers resuming and reaching the chapter end. [Playback verification](../../../.ui-workspace/film-playback-controls/reports/film-playback-controls-verification-2026-12-05.md)
