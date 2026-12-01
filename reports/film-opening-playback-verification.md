# Film opening playback verification

Date: 2026-12-01

Simulator: iPhone 18 Pro Max, iOS 27.0

Data: synthetic local Vedic fixture from `prepare_astara_3d_manual.cjs`

## Playback behavior

- After logout clears the preference, the next Film entry automatically played Chart Overview with its opening and closing. Playback reached the overview closing card without a user starting Play Film.
- After the first automatic overview, I terminated and relaunched the app without uninstalling or logging out. Film stayed on Chart Overview for more than 20 seconds and did not replay the opening.
- Explicit Play Film still started the opening. Switching to Home paused it; returning to Film showed **Resume Film**.
- The opening flag uses `SharedPreferencesAsync` and is written when the initial overview/full-film opening starts. Auth teardown clears it on logout, session expiry, and account deletion. App deletion removes the preference with the app container.

## Build and checks

- `node tool/prepare_astara_3d_manual.cjs 18453F04-0ECF-40AA-B6D4-CF720CA08C47 --mode=vedic` — simulator Xcode build and fixture HTTP smoke passed.
- `npm run build` — passed for the Film Web bundle.
- `fvm flutter analyze` on the changed Dart files — passed with no issues.
- Unit and integration tests were not run, as requested.

## Screenshots

- First-entry overview completed: [film-first-entry-overview-closing-iphone18.png](../.ui-workspace/film-opening-persistence/app_screenshots/film-first-entry-overview-closing-iphone18.png). Captured and inspected; shows the Chart Overview closing card after automatic playback.
- App relaunch: [film-after-relaunch-overview-no-opening-iphone18.png](../.ui-workspace/film-opening-persistence/app_screenshots/film-after-relaunch-overview-no-opening-iphone18.png). Captured and inspected after the opening had already been played; shows Chart Overview without automatic playback.
- Tab-change pause UI: [film-opening-paused-resume-iphone18.png](../.ui-workspace/film-opening-persistence/app_screenshots/film-opening-paused-resume-iphone18.png). Captured and inspected; shows the opening scene paused with **Resume Film**.
