# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html),
except where a release documents an explicit pre-adoption exception.

## [Unreleased]

<!-- Reserved for compatible adjustments after 2.0.0. -->

## [2.0.0] - RELEASE DATE PENDING

### Added
- A three-step title scale, label roles, attributed text, surface styles, list
  rows, activity indicators, button sizes and icon button shapes.
- Public `DSPressableButtonStyle` for consistent press feedback in custom controls.
- Custom loading content for `DSRemoteImage`.

### Changed
- Xcode 27.0, Swift tools 6.4 and an iOS 18.0 deployment target are required.
- `DSButton` uses `labelLarge` instead of the semibold `headline` token.
  `DSCard` uses continuous corners.

### Fixed
- Component-owned accessibility text observes the SwiftUI locale, including
  the segmented-control label in English and Spanish.
- Small icon buttons have a 44-point tappable area around their 32-point artwork.
- The `DSTextField` clear button announces its own label to VoiceOver instead of
  repeating the field's label and value.

### Removed
- `DSTypography.title` and `DSText.Role.title`. See the
  [migration guide](Docs/Migration-2.0.md) for replacements and Dynamic Type details.
- Support for iOS 17. Consumers can stay on 1.4.x LTS.

## [2.0.0-rc.1] - 2026-09-23

> **Release candidate.** DaVinci 2.0 is the supported post-1.4 API line; 1.4.x
> remains available as the long-term-support branch. This candidate carries the
> API proposed for 2.0.0; the stable tag follows after approval.

### Added
- Three-step title typography, label roles, attributed text, surface styles,
  list/action/selectable rows, activity indicators, and expanded button APIs.
- Accessibility contracts, localized announcements, remote-image validation,
  cache isolation, and performance checks.

### Changed
- The 2.0 line requires Xcode 27.0 and Swift tools 6.4 and raises the
  deployment target from iOS 17 to iOS 18.

### Removed
- **Breaking:** `DSTypography.title` and `DSText.Role.title`; use the title
  scale documented in [Migration-2.0](Docs/Migration-2.0.md).
- **Breaking:** iOS 17 is no longer a supported deployment target; 2.0
  requires iOS 18.0 or later. The 1.4.x LTS line remains available for
  iOS 17 consumers.

## [2.0.0-alpha.2] - 2026-09-18

> **Pre-release.** Alpha.1 is closed; alpha.2 is the active line for remaining
> adjustments before the 2.0.0 stability freeze.

### Changed
- The 2.0 line requires Xcode 27.0 and Swift tools 6.4 while retaining Swift 6
  language mode and the iOS 17 deployment target.
- CI uses the dedicated Xcode 27 runner image and verifies the exact Xcode build,
  Swift version, package contract, and an external consumer of every public product.
- Gallery production coverage is now gated at 60%; Tokens remain at 100% and
  Components at 95% minimum.
- `DSRemoteImage` crossfades from loading to success using the theme's normal
  motion token and switches immediately when Reduce Motion is enabled.
- `DSButton` keeps its existing regular full-width default; no width API or
  button snapshot migration is introduced in this alpha.

### Added
- An optional `DSRemoteImage` `loading` view-builder for custom transient
  loading content. The default skeleton/shimmer and failure placeholder remain
  unchanged.

### Fixed
- Corrected Xcode 27 list-row layout, attributed-text, card, and snapshot
  baselines after visual review.
- Added repeated performance measurements, Gallery smoke coverage, DocC warning
  gating, and reproducible iOS 17.5 compatibility validation.

## [2.0.0-alpha.1] - 2026-09-09

> **Pre-release.** The 2.0 public API is stable enough to pin, but the release
> criteria for 2.0.0 are not yet met. See [Migration-2.0](Docs/Migration-2.0.md).

### Removed
- **Breaking:** `DSTypography.title` and `DSText.Role.title`. Replaced by the
  three-step title scale below. See [Migration-2.0](Docs/Migration-2.0.md) for the
  call-site mapping.

### Added
- Three-step title scale: `titleLarge` (28/34), `titleMedium` (24/30) and
  `titleSmall` (20/26), replacing the single `title` step
- `subheadline` (15/20) and `footnote` (13/18) body-adjacent roles
- Label family for control text: `labelLarge` (16/20), `labelMedium` (14/18) and
  `labelSmall` (12/16), all `medium` weight
- `AttributedString` rendering in `DSText`, preserving inline attributes such as
  bold runs and links instead of flattening them into the role's baseline style
- `DSDigitStyle` with `proportional` and `monospaced` cases, so numeric text can
  hold its column width without changing the resolved font family
- `DSSurfaceStyle` and the `dsSurface(_:)` modifier: shape, fill, stroke and
  elevation as one composable treatment, with `card`, `overlay`, `pill`,
  `floating`, `outline` and `plain` presets
- `DSListRow` with leading, trailing and content slots, plus `title`/`value` and
  `title`/`subtitle` presets
- `DSListRow(alignment:)` to line up the leading slot with the first line of the
  content rather than the middle of the row, for rows whose subtitle wraps. The
  trailing slot stays centred on the row regardless, so a switch or chevron still
  belongs to the row as a whole. Defaults to `.center`, so existing rows are
  unaffected
- `DSActionRow` and `DSSelectableRow` for tappable and selectable rows
- `DSRowAccessory` with `chevron`, `selection(isSelected:)` and `activity` kinds
- `DSActivityIndicator` with an ascending size scale and a localized default label
- `DSButton.Size` with `regular` and `compact`, where `compact` paints below the
  44pt hit target while keeping the target itself intact
- `DSIconButton.Shape` with `roundedRectangle` and `circle`
- Public `DSPressableButtonStyle` with a configurable press animation duration

### Changed
- **Breaking:** `DSButton` labels now use `typography.labelLarge` (16/20, medium)
  at both sizes, where 2.0 previously used `typography.headline` (20/26, semibold)
- `DSCard` corners use continuous curvature, changing the rendered corner shape
- `titleMedium` scales relative to `.title2`, whereas the removed `title` scaled
  relative to `.title`. Metrics are identical at the default Dynamic Type size;
  the two diverge at accessibility sizes

### Fixed
- `DSButton.paintedHeight` is now `internal` rather than `private`, so the default
  size can be asserted directly. Module-internal; no effect on consumers

## [1.4.0] - 2026-08-15

> **Codex Variatio**

### Added
- `DSBadge.Tone` and independent filled, subtle, and outlined badge appearances
- `OpacityTokens.subtleFill` and `subtleStroke` for consistent low-emphasis tinted surfaces
- Borderless ghost appearances for `DSButton` and `DSIconButton`
- Outlined `DSCardStyle` with standard density, no elevation, and a semantic border
- Underlined `DSTextField` appearance with a transparent background and state-aware bottom border
- Stepped, animated striped, and reflective shimmer `DSProgressBar` styles, including Reduce Motion support
- Typed `DSRemoteImage.Geometry` presets for rectangular, rounded, and guaranteed-square circular media
- Low-emphasis `DSSegmentedControl.Appearance.subtle` with a transparent container and tinted selection capsule
- English and Spanish localization for accessibility labels, values, hints, and state announcements owned by DaVinci
- `DSSymbol.firstAvailable(_:)` for choosing the first runtime-supported SF Symbol from an ordered fallback list
- `DSThemeValidator` diagnostics for theme identity, typography, motion, semantic contrast, and unresolved colors
- A versioned 1.4.0 public API baseline, documentation contract checks, and representative API compilation tests
- Performance smoke baselines for image decoding and the bounded image cache
- Long-term support, security-reporting, and performance policies for the 1.4.x line

### Changed
- Component previews now live in dedicated `Component+Previews.swift` files
- `Appearance` is the sole visual-style API for `DSButton` and `DSIconButton`
- `DSBadge` now separates semantic `Tone` from visual `Appearance` without a `Variant` alias
- SF Symbol component APIs now accept only runtime-validated `DSSymbol` values
- `DSTextField` uses one configuration-based initializer, with `.filled` as its default configuration
- Coverage continues to enforce 95% for `DaVinciComponents` while excluding dedicated
  `*+Previews.swift` sources from production-line totals
- CI and release builds explicitly compile with `ENABLE_PREVIEWS=YES`
- CI now detects public API drift, stale documentation examples, and simulator/runtime compatibility independently
- Release validation exercises the iOS 17 minimum runtime in addition to the latest available simulator runtime
- The 1.4.x line is designated as the stable long-term-support line, with source-compatible patch releases

### Removed
- `DSRemoteImage` initializers based on independent `width`/`height` or `size`; migrate to the required `geometry:` parameter
- Compatibility initializers and aliases based on `variant:`, raw SF Symbol strings, and the v1.2 text-field `showsLabel:` / `error:` parameters

### Fixed
- Standalone `DSRemoteImage` and `DSSegmentedControl` previews now compile and render
  reliably with the `DaVinciComponents` scheme
- Clear-action visibility tests now exercise empty, populated, and unconfigured states
  without producing compiler warnings

### Versioning Exception

This release intentionally contains source-breaking API cleanup under version 1.4.0.
The project has no known external consumers at the time of release, so the maintainers
approved one pre-adoption exception to the normal major-version rule. This exception
does not establish a precedent: after 1.4.0, source-breaking public API changes require
a major version according to `Docs/Versioning.md`.

### Migration

#### Badge tone and appearance

```swift
// Before
DSBadge("Active", variant: .success)

// After
DSBadge("Active", tone: .success, appearance: .filled)
```

#### Button appearances and validated symbols

```swift
// Before
DSButton("Add", variant: .primary, icon: .leading(systemName: "plus")) { }

// After
if let plus = DSSymbol(systemName: "plus") {
    DSButton("Add", appearance: .primary, icon: .leading(plus)) { }
}
```

`DSIconButton` follows the same migration: replace `variant:` with `appearance:` and
construct the required icon with `DSSymbol(systemName:)` before creating the control.

#### Text-field configuration

```swift
// Before
DSTextField(
    "Email",
    text: $email,
    showsLabel: false,
    error: "Invalid email"
)

// After
DSTextField(
    "Email",
    text: $email,
    configuration: .filled
        .labelVisibility(.hidden)
        .message(.error("Invalid email"))
)
```

#### Remote-image geometry and placeholder

```swift
// Before
DSRemoteImage(
    url: avatarURL,
    width: 80,
    height: 80,
    cornerRadius: 40,
    placeholderSystemImage: "person.crop.circle"
)

// After
DSRemoteImage(
    url: avatarURL,
    geometry: .circle(diameter: 80),
    placeholder: DSSymbol(systemName: "person.crop.circle")
)
```

Use `.rectangle(size:)` or `.rounded(size:cornerRadius:)` when the image is not circular.

#### Segmented-control symbols

```swift
// Before
DSSegmentedControl(
    options: ["List", "Grid"],
    selectedIndex: $selection,
    icons: ["list.bullet", "square.grid.2x2"]
)

// After
guard let list = DSSymbol(systemName: "list.bullet"),
      let grid = DSSymbol(systemName: "square.grid.2x2") else {
    return
}
DSSegmentedControl(
    options: ["List", "Grid"],
    selectedIndex: $selection,
    symbols: [list, grid],
    appearance: .filled
)
```

## [1.3.0] - 2026-08-09

> **Codex Forma**

### Added
- `DSSymbol`, a failable runtime-validated SF Symbol reference without a closed catalog
- Typed symbol overloads for buttons, segmented controls, remote-image placeholders, and text fields
- Reusable `DSTextField.Configuration` presets for filled and outlined appearances
- Leading symbols, trailing clear action, supporting/error messages, and grapheme-safe character limits
- RTL and accessibility-size Gallery scenarios and snapshot coverage for the new text-field layouts

### Changed
- Text-field state styling now resolves disabled, error, focused, and normal states consistently
- Focused errors retain the semantic error color while reinforcing the border
- Supporting text is exposed as an accessibility hint; errors and character progress are exposed in the value
- Disabled messages and counters use an attenuated semantic treatment
- Existing String-based symbol APIs and the v1.2 text-field initializer remain available

### Fixed
- Negative character limits are normalized safely instead of reaching `String.prefix(_:)`
- Initial and subsequent over-limit text is constrained without splitting extended grapheme clusters
- `DSTextField` snapshots once again compare committed references instead of recording unconditionally

### Migration
- Prefer `DSSymbol(systemName:)` and handle its optional result when adopting typed symbol overloads
- Existing v1.2 call sites require no source changes

## [1.2.0] - 2026-08-05

> **Codex Tutela**

### Added
- Reproducible per-product coverage reporting and CI thresholds for the core libraries
- Explicit semantic-versioning and compatibility-change policy
- Deduplicated `DSRemoteImage` pipeline with HTTP/MIME validation, off-main decoding, and payload limits
- Cost-limited 50 MB LRU cache for validated decoded images
- `DSImageLoading.cacheIdentity` scopes cached and in-flight image results per loader,
  so unrelated loaders requesting the same URL no longer share a payload
- `DSDefaultImageLoader(session:maximumPayloadBytes:cacheNamespace:)` exposes the
  transfer ceiling and explicit cache scoping, with a documented 20 MB default
- Tests covering loader isolation, custom cache identities, declared-length rejection,
  and mid-transfer abort for undeclared payloads
- Shared, testable accessibility contracts for labels, values, hints, traits, enabled state, and grouping
- Automated contrast coverage for default and alternate themes in light and dark modes
- Rendered 44pt minimum-target checks for primary interactive controls
- Decorative-image support through `DSRemoteImage(isDecorative:)`
- Semantic Dynamic Type mapping for every typography role
- Scaled line-height support through the `dsTextStyle(_:family:)` modifier
- AX3 typography and control examples in DaVinciGallery
- Rendering tests for Dynamic Type, line height, and custom font weights
- Pixel-level RGBA snapshot comparison with explicit, documented tolerances
- Expected, received, and visual diff artifacts for snapshot failures
- CI upload of snapshot failure artifacts
- Unit tests covering the snapshot comparator and missing-reference contract

### Changed
- README component and gallery inventories now match the current source tree
- Coverage claims now exclude test bundles and disclose the ungated gallery target
- Public DocC symbol links now match the current accessibility-aware initializers
- CI now verifies that API documentation builds without DocC diagnostics
- Reduced the supported deployment target from iOS 26 to the API-driven minimum, iOS 17
- Set the supported toolchain to Xcode 26.6 and Swift tools 6.3 with explicit Swift 6 language mode
- Swift 6 complete strict-concurrency checking is enforced without unsafe package flags
- Immutable skeleton multiplier tables are explicitly nonisolated under Swift 6.3
- Pure text-style mapping is explicitly nonisolated under Swift 6.3
- CI now pins macOS 26 and Xcode 26.6, builds for iOS 17, and tests on the latest available iOS runtime
- CI and release workflows dynamically create a compatible simulator instead of requiring a preinstalled device name
- Documented the iOS-only SwiftPM workflow and compatibility matrix
- `DSRemoteImage` reaches success and cache only after image decoding succeeds
- Failed and cancelled image consumers no longer publish stale success states
- Loading buttons and images now expose explicit accessibility values and traits
- Text fields preserve entered content when announcing validation errors
- Badges and brand-filled controls choose the highest-contrast semantic foreground
- Tertiary text and interactive outlines use stronger contrast
- Text-bearing components now preserve custom font weights and wrap at accessibility sizes
- Custom typography examples now declare their semantic `relativeTo` text style
- Missing snapshot references now fail unless `RECORD_SNAPSHOTS=1` is explicitly set
- Snapshot rendering now fixes locale, time zone, layout direction, Dynamic Type size, and scale
- `DSDefaultImageLoader` enforces its payload ceiling *during* the transfer: a declared
  `Content-Length` above the limit is rejected from response metadata, and a response
  without a declared length is aborted as soon as the limit is exceeded
- Image caching and deduplication are keyed by URL, loader identity, and payload policy;
  distinct default-loader sessions are isolated automatically

### Fixed
- `DSRemoteImage` with a `nil` URL now renders its placeholder synchronously instead of
  briefly showing a shimmering skeleton, making the rendered output deterministic
- `DSRemoteImage` no longer announces "Image failed to load" when no URL was provided;
  it reports the documented "Placeholder image" label with no failure value

### Migration
- This release intentionally adopts Xcode 26.6 and Swift tools 6.3. Update
  development and CI environments before adopting it; the Swift language mode
  remains Swift 6.
- The minimum deployment target moves from iOS 26 down to iOS 17, expanding the
  supported device range.
- Existing `DSImageLoading` conformers remain source-compatible through default
  implementations. Override `cacheIdentity` and `maximumPayloadBytes` when a custom
  loader has user-, tenant-, session-, or policy-specific behavior.
- Existing `DSTextStyle` initializer calls remain source-compatible; pass `relativeTo`
  explicitly for custom styles that should follow a semantic Dynamic Type curve.

### Removed
- Unrelated template MCP notes server from the `github/` directory
- Per-release `RELEASE_1.1.0.md` report, superseded by `CHANGELOG.md`,
  `README.md`, and `Docs/Compatibility.md`

---

## [1.1.0] - 2026-03-20

### Added
- **DSSwitch**: Themed toggle switch component with label support, disabled state, and accessibility
- **DSProgressBar**: Linear progress bar with determinate and indeterminate states, size variants, and reduce motion support
- **DSDivider**: Horizontal and vertical divider with regular and hairline styles
- **DSBadge**: Badge component with multiple variants (brand, success, warning, error, neutral) and sizes (small, medium, large)
- **DSSegmentedControl**: Segmented picker with support for text labels and SF Symbol icons
- **DSRemoteImage**: Async image loader with skeleton loading, placeholder support, and automatic caching
- **DSSkeleton**: Skeleton loading components (DSSkeletonBlock, DSSkeletonRow, DSSkeletonCard, DSSkeletonList) with shimmer animation
- **DSShimmering**: View modifier for shimmer loading effects with reduce motion support
- All new components added to DaVinciGallery for visual verification
- **Core-library coverage measurements** (test targets excluded from the claim)
  - DaVinciTokens: 100% coverage
  - DaVinciComponents: >92% coverage
- **Behavioral tests**: 180+ tests covering component logic, state management, accessibility, and theme integration
- **Snapshot tests**: 80+ visual regression tests covering all component variants in light and dark modes
- Internal static helper methods for testable pure functions (DSBadge color mapping, DSText style mapping)

### Changed
- **Test infrastructure improvements**: Eliminated Environment access warnings by extracting pure mapping logic to internal static helpers
- Auto-record missing snapshots on first run (no manual RECORD_SNAPSHOTS flag needed for initial recording)
- Improved snapshot test reliability with deterministic rendering

### Removed
- **Breaking**: Removed deprecated `DSBadge.Variant.default` (use `.brand` instead)

---

## [1.0.1] - 2025-03-19

### Added
- Merge conflict validation job in CI workflow
- Git pre-commit hook instructions for automatic SwiftLint enforcement
- Comprehensive SwiftLint setup documentation for Swift Packages in CONTRIBUTING.md

### Fixed
- Corrected iOS version inconsistency between README (iOS 18+) and Package.swift (iOS 26+)
- Updated repository URLs from placeholder to actual GitHub repository
- Fixed SwiftLint configuration (removed invalid rules, resolved conflicts)
- Fixed all SwiftLint violations (11 violations → 0)

### Changed
- CI now installs and runs SwiftLint as mandatory step
- SwiftLint file_length limits adjusted to 650/800 for comprehensive test files

### Documentation
- Added explanation for iOS 26+ requirement in README
- Improved snapshot testing troubleshooting documentation
- Added SwiftLint Xcode integration guide

---

## [1.0.0] - 2025-03-19

### Added
- Initial design system implementation
- DaVinciTokens: Complete token system with colors, typography, spacing, radius, elevation, motion, opacity, control heights, and stroke tokens
- DaVinciComponents: Core components (DSButton, DSIconButton, DSText, DSCard, DSTextField, DSRemoteImage, DSSkeleton with variants)
- DaVinciGallery: Interactive visual gallery for tokens and components
- DaVinciDemo: Executable demo application
- Swift 6 strict concurrency support
- Dark mode support with optimized palettes
- Comprehensive token tests (432 test cases)
- **Snapshot testing system** (34 visual regression tests) for components in light/dark modes
- **Accessibility tests** for all interactive components
- SwiftUI environment-based theming system
- In-memory image caching for DSRemoteImage
- Shimmer loading animations for skeleton states
- CI/CD workflow with automated testing on iOS Simulator
- MIT License

### Changed
- **Platform support limited to iOS 26+ only** (removed macOS support for focused development)
- Test execution now uses `xcodebuild test` on iOS Simulator instead of `swift test`
- CI workflow updated to Node.js 24 for future compatibility
- Codecov integration updated to v4
- All test `@State` bindings replaced with `Binding.constant()` to eliminate warnings

### Fixed
- CI warnings about unhandled snapshot PNG files (declared as test resources)
- Node.js 20 deprecation warnings in GitHub Actions
- State access warnings in test files
- CI builds now correctly target iOS Simulator

### Removed
- macOS platform support (Package.swift now iOS-only)
- Documentation generation job from CI (command not available)

---

## Release Notes Template

For future releases, use this structure:

## [X.Y.Z] - YYYY-MM-DD

### Added
- New features

### Changed
- Changes in existing functionality

### Deprecated
- Soon-to-be removed features

### Removed
- Removed features

### Fixed
- Bug fixes

### Security
- Vulnerability fixes
