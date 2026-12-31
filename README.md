# Butterclock

Aesthetic clock faces for iPhone. A themeable desk / nightstand clock with a gallery of
hand-crafted retro faces — every numeral drawn from scratch, no fonts, no images.

<img src="store/screenshots/6.9/01_hero.png" width="220"> <img src="store/screenshots/6.9/03_stand.png" width="220"> <img src="store/screenshots/6.9/05_craft.png" width="220">

## Faces

Three bespoke rendering engines power nine faces:

| Engine | Faces |
|--------|-------|
| Pixel bitmap (`PixelFont`) | **Butter** (extruded), **Arcade** (voxel cubes), **Terminal** (dot-matrix CRT) |
| Seven-segment (`SevenSegment`) | **LCD**, **Bedside** (red LED), **Neon** (glowing tubes) |
| Bezier skeleton (`VectorNumerals`) | **Minimal** (hairline), **Flip** (split-flap), **Varsity** (stadium slab) |

Each face ships with several colour themes.

## Features

- **Gallery** — swipe through faces, tap a chip to switch theme.
- **Stand Mode** — rotate to landscape: full-screen face, display stays awake, auto-dims at
  night, tap for a brightness slider.
- 12/24-hour, optional seconds / date / label, gentle haptics.
- 100% on-device. No accounts, no tracking, no network.

## Architecture

- **SwiftUI**, Swift 6 (strict concurrency), iOS 18+. `@Observable` store, `TimelineView`
  ticking, `Canvas` for all face drawing.
- All face rendering lives in `Yoonclock/Shared/` as pure cross-platform SwiftUI, so the same
  source drives both the app and a headless macOS renderer.
- **`Tools/AssetGen`** — a SwiftPM tool that renders the app icon and the App Store
  screenshots to PNG with `ImageRenderer` (no simulator required). Run:
  ```bash
  cd Tools/AssetGen && ./link-shared.sh
  swift run AssetGen proof          # verification sheets
  swift run AssetGen icon <dir>     # AppIcon set
  swift run AssetGen screenshots <dir>
  ```

## Build

```bash
xcodegen generate
xcodebuild build -project Yoonclock.xcodeproj -scheme Yoonclock \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## Submit

Signed builds are exported locally to `dist/`, which is not tracked. See **[store/SUBMISSION.md](store/SUBMISSION.md)** — one manual
prerequisite (create the app record), then `./finish-submission.sh <APP_ID>`.

- Bundle ID: `com.mitre88.yoonclock`
- Support / Privacy: https://mitre88.github.io/yoonclock/
