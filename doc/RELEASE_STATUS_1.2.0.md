# Release Status — Logixa Design System 1.2.0

**Status: release candidate.** `1.2.0` builds on the published `1.0.1` (160/160 on pub.dev) and the `1.1.0` source line, adding four high-use general-purpose widgets.

## Current package versions

- Flutter package: `logixa_design_system` `1.2.0`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What ships in 1.2.0

- **LxTooltip** — Token-aware tooltip with optional keyboard shortcut hint and high-contrast styling (`lib/src/widgets/lx_tooltip.dart`).
- **LxChip** — Standalone interactive, selectable, and removable chip/tag component outside `LxTagInput` (`lib/src/widgets/lx_chip.dart`).
- **LxSliverList** — Virtualized sliver list with built-in skeleton loading, empty/error states and infinite scroll for large datasets (`lib/src/widgets/lx_sliver_list.dart`).
- **LxImageGallery** — Responsive image grid with a built-in zoomable, keyboard-navigable fullscreen lightbox (`lib/src/widgets/lx_image_gallery.dart`).
- **Coverage** — `test/general_widgets_test.dart` adds 4 widget tests covering all four components; the component catalog grows to 139 entries (135 → 139).

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package) | clean |
| Package tests | **321/321** passing |
| `scripts/validate_release.py` | **39/39** checks passed |
| `dart pub publish --dry-run` | 0 warnings |

## Remaining before tagging 1.2.0

- Confirm the Flutter 3.47/3.50 matrix on hosted GitHub Actions once pushed.
- Publish `1.2.0` through `.github/workflows/publish.yml` or locally with `dart pub publish`.

The 1.0 API surface is unchanged; 1.2.0 is additive (new widgets, exports and docs).
