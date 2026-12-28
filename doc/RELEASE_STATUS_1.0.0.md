# Release Status — Logixa Design System 1.0.0

**Status: released.** `logixa_design_system` 1.0.0 was uploaded to pub.dev; 1.0.1 is the current patch on top of it (pub.dev metadata fixes, no API change).

## Current package versions

- Flutter package: `logixa_design_system` `1.0.0`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What ships in 1.0.0

- **Universal design tokens** — framework-neutral JSON schema (`urn:logixa:design-tokens:1.0.0`), JSON Schema document, and a shared canonical fixture (`doc/tokens/logixa-full.tokens.json`).
- **Dart token engine** — `LxTokenDocument`, `LxPaletteTokenExport`/`Import`, `LxTokensTokenExport`/`Import`, whole-value alias resolution, immutable values, schema-keyed migration, and lossless `#AARRGGBB` / `#RRGGBB` round-trips.
- **JavaScript core** — `@logixa/design-tokens` with validation, alias resolution, CSS custom properties, `:root` generation, migration engine, prototype-key rejection and CSS unit validation.
- **React adapter** — `TokenProvider`, `useTokens`, `useToken`, plus semantic primitives `TokenText`, `TokenSurface`, `TokenButton` and `TokenStack`.
- **Adaptive engine** — `LxAdaptiveScope`, `LxAdaptivePolicy`, `LxPerformanceMode`, `LxDeviceTier`, `LxAdaptiveSettings`; mirrors reduced motion into `MediaQuery`, respects platform accessibility flags, and exposes `context.lxAdaptive` / `context.lxReduceMotion` / `context.lxPerformanceMode`.
- **Motion lifecycle guarantees** — every motion primitive (`LxEntrance`, `LxStaggeredEntrance`, `LxStaggeredSequence`, `LxPulse`, `LxShimmer`, `LxAnimatedGradient`, `LxScrollReveal`, `LxMorph`, `LxConfetti`, `LxPageRoute`) cancels timers/tickers on dispose and settles when motion is disabled through tokens, platform flags or the adaptive engine.
- **WCAG AA contrast** — `LxPalette.standard()` and `LxPalette.dark()` muted/on-primary roles meet 4.5:1; `darkFrom` computes readable on-primary automatically.
- **Golden baselines** — 12 approved PNG baselines covering RTL/LTR × light/dark for `LxCard`, `LxBadge`, `LxStatCard`, `LxPageHeader`, `LxInput`/`LxStatusChip`, and `LxProgressBar`/`LxEmptyState`; bundled test fonts keep output deterministic.
- **Example app** — Token Explorer, Adaptive Engine panel, command-palette navigation, and live component playground.

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package + example) | clean |
| Package tests | **305/305** passing |
| Example tests | **16/16** passing |
| JavaScript core tests | **19/19** passing |
| React adapter tests | **7/7** passing |
| `scripts/validate_release.py` | **29/29** checks passed |
| `flutter build web --release` | verified |
| `dart pub publish --dry-run` | **0 warnings**, 715 KB archive (1.0.0) |

## Remaining before tagging stable

- Obtain a green hosted GitHub Actions run for the declared Flutter/Dart SDK matrix, including formatter, analyzer, package/example tests, Web build, and publish dry-run.
- Run the Next.js production build and browser-level hydration, responsive, and accessibility checks.
- Validate npm publishing and integration inside a real React application.
- 1.0.1 patch: pub.dev 1.0.0 scored 130/160 — description exceeded 180 characters, `issue_tracker` URL was a 404, and `flutter: assets:` declared the eight `test/fonts/*` fixtures that `.pubignore` excludes (8 analyzer warnings). Fixed in `pubspec.yaml`; no library code changed.

The stable API surface is now frozen for `1.0.0`. 1.0.1 is a metadata-only patch. Breaking changes after this tag will follow semantic versioning and a migration guide.
