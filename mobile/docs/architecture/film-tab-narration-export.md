---
type: architecture-flow
name: film-tab-narration-export
feature: Film narration and video export
status: implemented
subrepos: [mobile]
related:
  - ../../lib/presentation/film/film_screen.dart
  - ../../lib/presentation/film/film_asset_server.dart
  - ../../lib/presentation/film/film_narration_export.dart
  - ../../lib/core/storage/film_opening_state.dart
  - ../../lib/core/bloc/auth/auth_bloc.dart
  - ../../film_web/interactive/src/main.tsx
  - ../../film_web/interactive/src/engine.ts
  - ../../film_web/interactive/src/UI.tsx
  - ../../film_web/interactive/src/Scene.tsx
  - ../../film_web/interactive/src/content.ts
  - ../../film_web/interactive/src/project.ts
  - ../../film_web/interactive/src/NakshatraRelicRing.tsx
  - ../../film_web/src/fullfilm/Links.tsx
  - ../../film_web/src/fullfilm/StellarParticles.tsx
  - ../../film_web/src/fullfilm/ZodiacRing.tsx
  - ../../film_web/src/fullfilm/neon.tsx
  - ../../film_web/src/lib/astro.ts
  - ../../pubspec.yaml
  - ../../film_web/src/fullfilm/SelectionBoundaryVfx.tsx
last-updated: 2026-12-02
---

# Film narration and video export

## Summary

Film uses the operating system voice to read chart content while the WebView advances the matching text, camera cues, aspects, and 3D scene. The first Film entry auto-plays Chart Overview with its opening and closing. Film stores that it started in app preferences, so later entries and app relaunches do not replay it; logout clears the flag, and deleting the app removes it. **Play Film** and an explicitly played Chart Overview include opening and closing. Other **ALL READINGS** items play only their middle segment. From a selected **ALL READINGS** item, the viewer can export a portrait video. Flutter synthesizes its text, captures its deterministic scene, joins the speech with a short trailing pause, saves the MP4 to Photos/Gallery, and posts a completion notification when allowed.

## Entry points and key files

| Entry point | Symbol | Responsibility |
|---|---|---|
| [home_page_view.dart:705](../../lib/presentation/home_page_view.dart#L705) | `PageView` | Keeps Home destinations in one page view; an active export survives navigation to another destination. |
| [film_screen.dart:95](../../lib/presentation/film/film_screen.dart#L95) | `_openFilm` | Starts the bundled Film server and creates the narration/export coordinator. |
| [film_screen.dart:178](../../lib/presentation/film/film_screen.dart#L178) | `_onBridgeMessage` | Routes WebView channel messages to the native coordinator. |
| [film_narration_export.dart:71](../../lib/presentation/film/film_narration_export.dart#L71) | `handleWebMessage` | Dispatches playback, lifecycle, persistent opening-state, and export messages. |
| [film_narration_export.dart:154](../../lib/presentation/film/film_narration_export.dart#L154) | `_prepare` | Builds the playback plan and only auto-starts overview when the opening has not been played. |
| [film_opening_state.dart](../../lib/core/storage/film_opening_state.dart) | `FilmOpeningState` | Persists the one-time opening flag; auth teardown clears it on logout. |
| [film_narration_export.dart:293](../../lib/presentation/film/film_narration_export.dart#L293) | `_startExport` | Synthesizes the selected reading and starts the native MP4 writer. |
| [film_asset_server.dart:127](../../lib/presentation/film/film_asset_server.dart#L127) | `beginExport` | Opens the token-scoped loopback route for frame uploads. |
| [main.tsx:120](../../film_web/interactive/src/main.tsx#L120) | `capture` | Renders each reading timestamp, captures the WebView viewport, and uploads JPEG frames. |
| [engine.ts:789](../../film_web/interactive/src/engine.ts#L789) | `setFilmReadingTimeForExport` | Sets the selected reading and deterministic scene state for each frame. |
| [UI.tsx:171](../../film_web/interactive/src/UI.tsx#L171) | `ExportButton` | Starts export from the currently selected reading panel. |
| [UI.tsx:177](../../film_web/interactive/src/UI.tsx#L177) | `ExportStatus` | Shows render progress and the cancel action. |
| [Scene.tsx](../../film_web/interactive/src/Scene.tsx) | `Scene3D` | Renders the chart and planet models, ambient star dust, and glittering gold aspect paths used by reading scenes. |
| [Scene.tsx:220](../../film_web/interactive/src/Scene.tsx#L220) | `LiveChart` | Passes the current `C.activeTarget` to the chart and boundary effects. |
| [astro.ts](../../film_web/src/lib/astro.ts) | `bodyPos` | Shares Vedic collision-avoiding planet positions across chart meshes, labels, links, and reading targets. |
| [project.ts:90](../../film_web/interactive/src/project.ts#L90) | `hitTargetAt` | Sends taps on a gold-white sign glyph or Roman house marker to the same House N reading; symbol hits take priority where aspect lines overlap. |
| [content.ts](../../film_web/interactive/src/content.ts) | `periodReadings` | Exposes supplied Vedic and Western major periods as Film Life Chapters when birth time is verified; omits sub-periods. |
| [ZodiacRing.tsx:46](../../film_web/src/fullfilm/ZodiacRing.tsx#L46) | `ZodiacRing` | Renders cyan-glowing concentric rings, twinkling ring points, Roman house markers, and warm gold-white zodiac glyphs without the former simple 12-constellation art band. |
| [neon.tsx:72](../../film_web/src/fullfilm/neon.tsx#L72), [97](../../film_web/src/fullfilm/neon.tsx#L97) | `Flat`, `neonCore`, `neonHalo` | Renders zodiac glyph texture layers with full additive brightness while keeping the Roman marker material path intact. |
| [Links.tsx](../../film_web/src/fullfilm/Links.tsx) | `AspectLinks` | Draws focused aspect readings as warm-gold tubes with traveling glints and twinkling glitter points. |
| [StellarParticles.tsx](../../film_web/src/fullfilm/StellarParticles.tsx) | `StellarParticles` | Draws shader-backed gold/blue 3D dust and glitter as larger point clouds with rhythmic size and glow pulses rather than individual sprite objects. |
| [SelectionBoundaryVfx.tsx:168](../../film_web/src/fullfilm/SelectionBoundaryVfx.tsx#L168) | `SelectionBoundaryVfx` | Keeps selected/narrated sign, house, and Nakshatra boundaries glowing; a previous target fades when narration or selection moves on. |
| [NakshatraRelicRing.tsx](../../film_web/interactive/src/NakshatraRelicRing.tsx) | `NakshatraRelicRing` | Compacts the 27 relic GLBs into the former constellation band with gold/blue emissive materials and radial aura sprites. |
| [pubspec.yaml](../../pubspec.yaml) | Film asset declarations | Bundles planet and Nakshatra GLBs directly from the `models/` root so they use the same flat loopback URL structure. |

## Runtime flow

```mermaid
sequenceDiagram
    actor Viewer
    participant UI as Film Web UI
    participant Native as Flutter coordinator
    participant TTS as System speech engine
    participant Player as Native audio player
    participant Server as Loopback frame server
    participant Writer as Native MP4 writer
    participant Gallery as Photos/Gallery
    participant Notice as Local notification

    Native->>UI: Send chart and locale
    UI-->>Native: narration.prepare with playback readings and export catalog
    Native->>Native: Read persistent initial-opening flag
    loop Each playback reading
        Native->>TTS: Synthesize text for Film playback
        TTS-->>Native: Speech audio
    end
    Native->>Native: Build playback audio and reading timing plan
    Native->>Player: Load narration audio
    Native->>UI: Install timings and auto-start overview only if opening is unseen
    alt First Film entry
        UI->>UI: Play Chart Overview with opening and closing
        UI-->>Native: narration.initialOverviewPlayed when opening starts
        Native->>Native: Persist opening as played
    else Previously played
        UI->>UI: Show Chart Overview without auto-play
    end
    Player-->>Native: Audio position updates
    Native->>UI: Update reading, Streamdown text, camera, and scene

    Viewer->>UI: Tap a gold-white sign glyph or Roman house marker
    UI->>UI: Resolve the displayed marker to House N
    UI->>UI: Select the shared House N reading

    Viewer->>UI: Switch away from Film
    UI->>Native: narration.active=false
    Native->>Player: Pause playback
    Viewer->>UI: Return to Film
    UI->>Viewer: Show Resume Film when playback was paused

    Viewer->>UI: Choose Export Video in a selected ALL READINGS item
    UI->>Native: export.request with readingId
    Native->>Player: Pause and remember current position
    Native->>Gallery: Request save permission
    Native->>Notice: Request notification permission
    Native->>TTS: Synthesize selected reading text
    TTS-->>Native: Selected reading audio
    Native->>Writer: Create 1080x1920, 24 fps MP4 writer with speech audio
    Native->>Server: Enable token-scoped frame upload
    UI->>UI: Lock WebView and show progress plus Cancel
    loop Each reading timestamp
        UI->>UI: Seek the reading scene and render WebGL plus Streamdown DOM
        UI->>UI: Capture at viewport size and scale the complete frame to 1080x1920
        UI->>Server: POST ordered JPEG frame
        Server->>Writer: Decode and append frame at its timestamp
        Server-->>UI: Frame accepted
    end
    UI-->>Native: export.complete
    Native->>Writer: Finish H.264/AAC MP4
    Native->>Gallery: Save video
    opt Notification permission granted
        Native->>Notice: Post reading title and Photos/Gallery destination
    end
    Native->>UI: Clear export state
    Native->>Native: Restore playback state

    opt Cancel or capture/encoding error
        Viewer->>UI: Cancel export
        UI->>Native: export.cancel or export.failed
        Native->>Server: Close frame upload route
        Native->>Writer: Cancel and delete partial video
        Native->>Native: Restore playback state
    end
```

## Decisions and state

The native audio player is the clock for on-screen narration. Its segment timings reveal the corresponding text and drive camera, aspect, and scene cues. The first Film entry plays Chart Overview with opening and closing, then persists the opening flag. Later app launches show the overview without auto-play. Logout, session expiry, and account deletion use the auth teardown path that clears the flag; uninstalling the app removes its preferences. Explicit **Play Film** and Chart Overview playback have bookends. Other selected **ALL READINGS** items play and export only their middle segment. Flutter synthesizes the selected item's text at export time and appends a 1.25 second pause.

During export, the WebView seeks the selected reading at `frameIndex / fps`. The WebGL canvas renders at output pixel density. `html2canvas` captures the stage at its actual WebView CSS size and scales that whole viewport into the 1080×1920 frame; resizing only the cloned stage would leave the WebGL canvas at its original CSS width. The loopback endpoint accepts frames only for the active random token and in order. The native writer encodes H.264 video and AAC audio.

The WebView status overlay covers the stage and blocks its controls, pointer, keyboard, and gestures while export runs; Cancel remains interactive. Home navigation is outside the WebView. The Home `PageView` retains Film while another tab is active, so an export continues in Astara. Tab changes pause normal narration; returning to Film requires an explicit resume. When Film is inactive outside export, its WebGL canvas is unmounted to release resources; during export it stays mounted for frame rendering.

## Chart modes and Nakshatra orbit

Vedic Film charts use the same per-planet radial offsets, collision checks, and planet order as the `feature/3d` layout. The shared `bodyPos` result also positions labels, model meshes, aspects, links, and reading targets so they stay attached to the displayed planet. Western charts retain the common chart radius and share the Nakshatra orbit. Film keeps Western lunar nodes named North Node and South Node; Vedic charts use Rahu and Ketu.

`Scene3D` renders the same 27 Nakshatra GLBs used by `feature/3d` for both chart modes, stored directly in `mobile/assets/film_web/models/` beside the planet GLBs. These relics provide the Nakshatra art without generated constellation linework. Each GLB uses gold emissive contours and star points, electric-blue filaments, and layered gold/blue radial aura sprites; the natal relic uses stronger emission. Film's loopback server exposes each model at `/models/<filename>.glb`; `pubspec.yaml` declares the flat `models/` directory so the paths match the planet assets in Flutter's asset manifest. Each GLB's `+Z` front is rotated inward using Film's longitude convention, where 0° points along +X.

In the overview, each warm gold-white zodiac glyph maps to its house from the chart, while each Roman numeral uses the rendered house marker position. Both hit areas select the shared `house-N` reading. The selected or narrated target keeps its sign, house, and/or Nakshatra outline glowing for as long as it remains active; when the target changes, its former outline fades back to the normal ring. House hits take priority over an intersecting aspect so tapping a symbol opens the house content. The Film **LIFE CHAPTERS** list includes major Vimshottari periods only. Film shows the chapter reading with its planetary scene and does not add a timeline rail; chart sub-period data remains available to the source chart but is not exposed as Film readings.

### Selected and narrated target boundaries

Chart taps resolve through `hitTargetAt` and `selectTarget`; narration also sets the current reading as `C.activeTarget`. `LiveChart` passes that target to `ZodiacRing`, which renders the associated regions. Bodies and periods outline their sign and Nakshatra, houses outline their Roman-house sector and sign, and aspects outline their source body plus destination house. The active boundary stays visible while its target remains current; a moving highlight circles it unless reduced motion is enabled. On a target change, the previous boundary fades for 0.42 seconds while the new target stays lit.

### Aspect sparkle and orbit dust

Overview aspect paths and focused aspect readings use warm-gold sparkle points along their chart curves. A shared shader draws the seeded points, expanding their pixels and halos on each light pulse without per-frame React state updates. Gold particles pulse faster than blue particles. The 480 ambient gold/blue particles drift in four slow 3D flow directions and wrap through the chart volume; blue sparkle points follow the cyan concentric rings. Ambient dust, ring glints, and overview aspect glitter hold still when reduced motion is enabled.

```mermaid
flowchart TD
    Tap["Chart tap"] --> Resolve["Resolve a Film reading"]
    Playback["Playback advances to a reading"] --> Resolve
    Resolve --> Current["Scene uses C.activeTarget"]
    Current --> Kind{"Target type"}
    Kind -->|Body or period| Body["Outline the body's sign and Nakshatra"]
    Kind -->|House| House["Outline the house and its sign"]
    Kind -->|Aspect| Aspect["Outline the source body and target house"]
    Body --> Active["Keep the active outline; sweep unless reduced motion"]
    House --> Active
    Aspect --> Active
    Active --> Changed{"Target changed?"}
    Changed -->|No| Active
    Changed -->|Yes| Fade["Fade the previous target for 0.42 seconds"]
```

Film serializes JavaScript evaluations and rejects stale load generations during WebView teardown. The native narration coordinator coalesces clock messages and ignores callbacks after disposal. These app-side guards reduce teardown races around the WebView bridge; they do not change the WebKit plugin's native proxy lifetime.

```mermaid
stateDiagram-v2
    [*] --> PreparingNarration
    PreparingNarration --> FirstOverview: voice ready and opening unseen
    PreparingNarration --> Ready: voice ready and opening already played
    PreparingNarration --> VoiceError: synthesis failed
    FirstOverview --> Playing: opening starts and state is persisted
    FirstOverview --> Paused: Film becomes inactive
    Ready --> Playing: Play Film or Chart Overview
    Ready --> Reading: select another ALL READINGS item
    Playing --> Closing: full film or overview reaches its end
    Closing --> Ready
    Playing --> Paused: user pause or Film inactive
    Reading --> Paused: user pause or Film inactive
    Paused --> Playing: explicit resume
    Paused --> Reading: explicit resume
    Playing --> ExportPreparing: export selected reading
    Paused --> ExportPreparing: export selected reading
    ExportPreparing --> Capturing: permissions, TTS, writer, and route ready
    Capturing --> Saving: every ordered frame received
    Saving --> Restoring: video saved and notification attempted
    ExportPreparing --> Restoring: cancel or error
    Capturing --> Restoring: cancel or error
    Restoring --> Playing: playback was active
    Restoring --> Paused: playback was paused
```

The narration WAV and in-progress MP4 live in app temporary storage. After save, the MP4 is copied to Photos/Gallery and the temporary file is deleted. A chart or locale change cancels an active export and replaces the narration plan. Leaving Film pauses live narration and returning shows a resume control without restarting it automatically.
