# Long-term support policy

DaVinci 2.0.0 is prepared for stable release and publication is pending.
The 1.4 line remains the long-term-support branch. Moving from 1.4 to 2.0
requires a [migration](Migration-2.0.md) because the API is source-breaking.

## Supported lines

| Version | Status | Scope |
|---|---|---|
| 2.0.x | Prepared; stable publication pending | Planned compatibility-preserving correctness, security, accessibility, and documentation fixes |
| 1.4.x | LTS | Compatibility-preserving correctness, security, accessibility, documentation, and supported-toolchain fixes |
| 1.3.x and earlier | Unsupported | Upgrade to the latest 1.4 patch release |

The 1.4 line remains supported until an end-of-support date is explicitly
announced in this document and the README. No end-of-support date is currently set.

## Stability contract

- Patch releases in 1.4.x do not remove public APIs or introduce source-breaking
  signature and behavior changes.
- Patch releases in 2.0.x accept compatible correctness, security, accessibility,
  and documentation fixes; new compatible APIs belong in 2.1 and source-breaking
  changes wait for 3.0.
- Security and correctness fixes are prioritized over expanding the component
  catalog.
- New opt-in APIs belong in a later minor version and must preserve the 1.4 public
  surface.
- Support for iOS 17, Xcode 26.6, Swift tools 6.3, and Swift 6 language mode is not
  dropped within 1.4.x.
- The published 1.4.x validation contract remains with its maintenance branch.

## iOS 18 verification for 2.0

CI and the release workflow compile for the iOS 18.0 deployment target with
the Xcode 27.0 SDK. They also build a local SwiftPM consumer that declares
iOS 18.0 and imports all three library products. The suite runs on the newest
iOS Simulator runtime installed on the runner. Pixel snapshots and performance
baselines use the current CI runtime.

For a minimum-runtime smoke check, use an installed iOS 18.0 simulator with
Xcode 27.0. List available runtimes and devices with
`xcrun simctl list runtimes` and `xcrun simctl list devices available`, then run:

```sh
xcodebuild test -project Tests/DaVinciHosted/DaVinciHosted.xcodeproj \
  -scheme DaVinciHosted -destination 'platform=iOS Simulator,id=<iOS-18.0-UDID>' \
  -derivedDataPath .build/hosted-ios18
```

This manually scheduled check launches an app using the package and exercises
localized accessibility, icon-button taps and live resizing. Record the exact
runtime and result, or record that the runtime is unavailable. CI has no
dedicated iOS 18 runtime lane.

Active development has moved beyond 1.4, so maintenance fixes for the LTS line are
based on a dedicated `release/1.4.x` branch and merged back into the development
line rather than being cut from it.

The 2.0 development line uses Xcode 27.0, Swift tools 6.4, and Swift 6 language
mode, and raises the deployment target to iOS 18.0. The published 1.4.x
compatibility contract above is unchanged.

## The 2.0 stable line

The `2.0.0` release is the intended stable API line. Publication is pending
the [release checklist](2.0-Release-Checklist.md). The 1.4.x LTS branch remains
available for consumers that cannot yet complete the migration.
