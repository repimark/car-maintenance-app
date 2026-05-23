# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project status

Fresh Xcode 26.2 SwiftUI scaffold for an iOS/iPadOS app (`mark.repits.car-maintenance-app`). The only product code is `ContentView` (placeholder "Hello, world!") wired up in `car_maintenance_appApp.swift`. No domain models, persistence, networking, or third-party dependencies exist yet — when adding features, assume you are designing them from scratch.

## Build & test

The project has no Swift Package Manager `Package.swift` and no Fastlane/Makefile — everything goes through `xcodebuild` against `car-maintenance-app.xcodeproj`. Run all commands from the repo root.

```sh
# Build for the iOS Simulator (adjust simulator name as needed)
xcodebuild -project car-maintenance-app.xcodeproj \
  -scheme car-maintenance-app \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  build

# Run unit tests (Swift Testing framework) + UI tests (XCTest)
xcodebuild -project car-maintenance-app.xcodeproj \
  -scheme car-maintenance-app \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  test

# Run a single test (Swift Testing uses /TypeName/methodName)
xcodebuild test \
  -project car-maintenance-app.xcodeproj \
  -scheme car-maintenance-app \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -only-testing:car-maintenance-appTests/car_maintenance_appTests/example
```

The deployment target is **iOS 26.2** and Swift language version is **5.0** — picking an older simulator runtime will fail to launch the app.

## Architecture notes that aren't obvious from the files

- **Targets:** three — the app (`car-maintenance-app`), unit tests (`car-maintenance-appTests`, Swift Testing — `import Testing`, `@Test`, `#expect`), and UI tests (`car-maintenance-appUITests`, classic XCTest). Don't mix the two test styles; new unit tests should use Swift Testing.
- **File System Synchronized Groups:** the `.xcodeproj` uses `PBXFileSystemSynchronizedRootGroup` (Xcode 16+). New source files dropped into `car-maintenance-app/`, `car-maintenance-appTests/`, or `car-maintenance-appUITests/` are picked up automatically — there is no need to edit `project.pbxproj` to register them.
- **Default actor isolation is `MainActor`:** the project sets `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` and `SWIFT_APPROACHABLE_CONCURRENCY = YES`. Every type/function is implicitly `@MainActor` unless explicitly annotated otherwise (`nonisolated`, `@concurrent`, custom actor). Background work must be opted into deliberately.
- **`SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY = YES`:** members from a module are only visible if that module is explicitly imported in the current file — re-export chains via transitive imports won't work. Add the `import` line you need.
- **Universal app:** `TARGETED_DEVICE_FAMILY = "1,2"` (iPhone + iPad). Test layout changes on both idioms.
- **Asset catalog symbols are generated:** `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES` means assets in `Assets.xcassets` are reachable as typed symbols (e.g. `Color.accent`, `Image(.foo)`) — prefer those over stringly-typed lookups.
