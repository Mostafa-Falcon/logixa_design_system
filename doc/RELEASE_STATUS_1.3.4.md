# Release Status — Logixa Design System 1.3.4

**Status: release.** `1.3.4` is the table-virtualization and reduced-motion
completion release of the `1.3.0` line. It ships no new components and no
breaking API changes; every change is additive or a bug fix.

## Current package versions

- Flutter package: `logixa_design_system` `1.3.4`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What ships in 1.3.4

- **Virtualized tables (`LxVirtualTable`).** `LxDataTable` and the desktop
  body of `LxEnterpriseTable` now render rows through a pinned-header
  `ListView.builder` with a fixed `itemExtent` and an overscan `cacheExtent`
  instead of building every `DataRow` up front. Large datasets stay responsive
  and memory-flat, horizontal scrolling still aligns the header with the body,
  sticky leading columns are preserved through two synchronized virtualized
  tables, and an unbounded-height parent falls back to a bounded 420 px
  viewport instead of throwing. `LxVirtualTable` is exported for custom
  tables; the `LxDataTable` and `LxEnterpriseTable` public APIs are unchanged.
- **Platform reduced motion everywhere.** Every animated widget now resolves
  its duration through `context.lxMotionDuration(...)` and checks
  `context.lxMotionEnabled`, so `MediaQuery.disableAnimations` (the iOS and
  Android accessibility setting) stops continuous animations as well as the
  token flag. Controllers whose durations were fixed at construction
  (`LxToast`, `LxSkeleton`, `LxLoader`, `LxTypingIndicator`, `LxBrandMark`,
  `LxBiometricPrompt`, `LxWizard`) now adopt the reduced-motion duration in
  `didChangeDependencies`.
- **Regression tests.** Five new motion-lifecycle tests cover the platform
  flag and six virtualization tests cover row windowing, scrolling, the
  unbounded-height fallback and both table widgets. The public API snapshot
  was refreshed (additive only).

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package) | clean |
| Package tests | **360/360** passing |
| Golden baselines | **12/12** unchanged |
| `scripts/validate_release.py` | **39/39** checks passed |
| `dart pub publish --dry-run` | 0 warnings |

The 1.0 API surface is unchanged; 1.3.4 is additive relative to the published
1.3.3.
