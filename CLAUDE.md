# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project status

iOS/iPadOS app (`mark.repits.car-maintenance-app`) implementing the **Carbon** direction of a digital-maintenance-book design (hypercar instrument cluster: pure black + electric amber). All UI is SwiftUI; data is in-memory fixtures (no SwiftData/CoreData/network).

## Carbon design system

Encoded in `Theme/CarbonTheme.swift` — palette, fonts, formatters. Two non-obvious choices:

- **Fonts substitute the design's Barlow Condensed → SF Pro Condensed** (`Font.system().width(.condensed)`) and **JetBrains Mono → SF Mono** (`design: .monospaced`). This avoids bundling font files and Info.plist `UIAppFonts` plumbing while preserving the visual weight. Use `CarbonTheme.display(...)`, `.mono(...)`, `.sans(...)` — don't reach for `Font.system` directly in screen code.
- **Money/mileage/MPG/date strings go through `Fmt.*`**, not `String(format:)` or `NumberFormatter` ad-hoc. `Fmt.mileage` forces en_US grouping (commas) regardless of device locale because the design depends on it.

## App architecture

- **State:** single `@Observable` `Router` in `Router/Router.swift` owns `screen` + `carId`. Held by `ContentView` as `@State`, passed to screens as a plain `let` (call methods on it; `@Observable` auto-tracks reads). Don't introduce per-screen `@StateObject`/`@EnvironmentObject` — keep navigation linear.
- **Routing:** flat enum (`garage / car / log / add / analytics / reminders / parts / fuel / addFuel`). `Router.back()` is context-aware: from a sub-screen with a `carId`, it returns to `car`; otherwise `garage`. The `+` button on the tab bar is wired as its own screen (`add`), matching the prototype.
- **Layout shell:** `ContentView` is a `ScrollView` with a fixed `CarbonTabBar` via `.safeAreaInset(edge: .bottom)`. Each screen's `CarbonTopBar` is part of the scrolling content (matches the design prototype) — do **not** wrap screens in `NavigationStack`; the visual language is its own navigation chrome.
- **Dev preview hook:** `Router.init` reads `--screen <name>` and `--car <id>` from `ProcessInfo.arguments`. Launch a specific screen with `xcrun simctl launch booted mark.repits.car-maintenance-app --screen fuel --car m3`. Useful since `simctl` can't inject taps.

## Layout pitfalls that already bit us once

- **`Rectangle()` is greedy.** A `Rectangle().frame(width: 1)` in an `HStack` will expand vertically to whatever the parent allows — which can push the whole row to fill the screen. Always pin both axes on decorative rectangles (`.frame(width: 1, height: rowH)`).
- **ViewBuilder + tuple destructuring fails silently.** `ForEach(Array(xs.enumerated()), id: \.offset) { _, p in ... }` makes the compiler give up with "generic parameter 'Content' could not be inferred". Use a named single param and destructure inside, or take an `id:` keypath into a struct. Charts in `FuelLogView` use `Canvas` for this reason — keep complex drawing there, not nested `Path`/`ForEach` inside `ZStack`.
- **`.ignoresSafeArea()` cancels `.safeAreaInset()`.** Plain `.ignoresSafeArea()` makes the view extend past *all* safe areas, including the inset added by a sibling `.safeAreaInset(edge: .bottom)` — so the scroll content ends up under the tab bar. Use `.ignoresSafeArea(edges: .top)` to only ignore the status bar, keeping the bottom inset intact. The background can extend fully via `.background(Color.bg.ignoresSafeArea())` as a separate modifier.

## Build & run

The project has no Swift Package Manager `Package.swift` and no Fastlane/Makefile — everything goes through `xcodebuild` against `car-maintenance-app.xcodeproj`. Run all commands from the repo root.

```sh
# Build for the iOS Simulator
xcodebuild -project car-maintenance-app.xcodeproj \
  -scheme car-maintenance-app \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  build

# Install + launch (preview a specific screen via Router's --screen / --car args)
APP=$(find ~/Library/Developer/Xcode/DerivedData/car-maintenance-app-* \
  -name "car-maintenance-app.app" -path "*Debug-iphonesimulator*" | head -1)
xcrun simctl install booted "$APP"
xcrun simctl launch booted mark.repits.car-maintenance-app --screen fuel --car m3

# Screenshot the running sim
xcrun simctl io booted screenshot /tmp/out.png

# Run unit tests (Swift Testing) + UI tests (XCTest)
xcodebuild -project car-maintenance-app.xcodeproj \
  -scheme car-maintenance-app \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  test

# Run a single test (Swift Testing uses /TypeName/methodName)
xcodebuild test \
  -project car-maintenance-app.xcodeproj \
  -scheme car-maintenance-app \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:car-maintenance-appTests/car_maintenance_appTests/example
```

The deployment target is **iOS 26.2** and Swift language version is **5.0** — picking an older simulator runtime will fail to launch the app.

**Important — SourceKit reports false "Cannot find … in scope" errors** for files in subdirectories whenever you add new ones, because its live index lags behind `PBXFileSystemSynchronizedRootGroup`'s actual file pickup. Trust `xcodebuild`, not the editor diagnostics. The synchronized group does pick up subdirectories correctly at build time.

## Architecture notes that aren't obvious from the files

- **Targets:** three — the app (`car-maintenance-app`), unit tests (`car-maintenance-appTests`, Swift Testing — `import Testing`, `@Test`, `#expect`), and UI tests (`car-maintenance-appUITests`, classic XCTest). Don't mix the two test styles; new unit tests should use Swift Testing.
- **File System Synchronized Groups:** the `.xcodeproj` uses `PBXFileSystemSynchronizedRootGroup` (Xcode 16+). New source files dropped into `car-maintenance-app/` (including subdirectories) are picked up automatically — there is no need to edit `project.pbxproj` to register them.
- **Default actor isolation is `MainActor`:** the project sets `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` and `SWIFT_APPROACHABLE_CONCURRENCY = YES`. Every type/function is implicitly `@MainActor` unless explicitly annotated otherwise (`nonisolated`, `@concurrent`, custom actor). Background work must be opted into deliberately — this is why `Router` doesn't need an explicit `@MainActor` annotation.
- **`SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY = YES`:** members from a module are only visible if that module is explicitly imported in the current file — re-export chains via transitive imports won't work. Add the `import` line you need.
- **Universal app:** `TARGETED_DEVICE_FAMILY = "1,2"` (iPhone + iPad). Test layout changes on both idioms.
- **Asset catalog symbols are generated:** `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES` means assets in `Assets.xcassets` are reachable as typed symbols (e.g. `Color.accent`, `Image(.foo)`) — prefer those over stringly-typed lookups.

## Where the original design lives

The source design bundle is **not** in this repo — it was fetched from `claude.ai/design` as a tarball and extracted to `/tmp/design-fetch/digital-maintenance-book/`. The Carbon prototype is `project/direction-carbon.jsx`; shared data and helpers are in `project/shared-data.jsx`. Re-fetch the bundle from the design URL if you need to consult the original visual reference — don't try to reverse-engineer from screenshots.
