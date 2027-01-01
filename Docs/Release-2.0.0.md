# DaVinci 2.0.0 release notes

> DaVinci 2.0.0 is prepared for stable release. Publication is pending the
> [release checklist](2.0-Release-Checklist.md).

DaVinci 2.0 is the planned stable line after the 1.4 pre-adoption exception. It
requires Xcode 27.0, Swift tools 6.4, Swift 6 language mode, and sets iOS 18.0
as the deployment target. CI uses the iOS 27 SDK for current visual validation.

## Highlights

- New title, label, body-adjacent, digit, surface, list-row, action-row, selection,
  activity-indicator, and button-size APIs.
- Attributed text preserves inline formatting and links.
- Component-owned accessibility text follows the SwiftUI locale, including
  segmented-control labels in English and Spanish. Small icon buttons have a
  44-point tappable area. Dark-mode and Dynamic Type coverage are included.
- SwiftLint, DocC diagnostics, product coverage, API baseline, performance,
  snapshots, and external-consumer checks are release gates.

## Migration

See [Migrating from 1.4 to 2.0](Migration-2.0.md). In particular, replace the
removed `title` typography role, update exhaustive role switches, and review
button and card snapshots for the intentional rendering changes. The guide also
covers the exact pin change from alpha.2 after stable publication.

## Compatibility and support

The 1.4.x branch remains the LTS line. DaVinci 2.0.x accepts compatible fixes only;
new compatible APIs belong in 2.1, and source-breaking changes wait for 3.0.
