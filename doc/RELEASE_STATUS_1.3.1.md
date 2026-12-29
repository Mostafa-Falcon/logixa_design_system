# Release Status — Logixa Design System 1.3.1

**Status: release.** `1.3.1` is the Flutter 3.47/3.50-clean release of the `1.3.0` line (three new widgets plus the repaired API-doc generator) and the first version published from `1.0.1`.

## Current package versions

- Flutter package: `logixa_design_system` `1.3.1`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What ships in 1.3.1

- **LxStepper** — Multi-step progress indicator (horizontal/vertical) with clickable steps, animated connectors and active/completed/error/skipped states (`lib/src/widgets/lx_stepper.dart`).
- **LxMentionField** — Text field with `@mention` autocomplete overlay and keyboard navigation (`lib/src/widgets/lx_mention_field.dart`).
- **LxReorderableList** — Drag-and-drop reorderable list with grab handles, keyboard moves and undo (`lib/src/widgets/lx_reorderable_list.dart`).
- **Generator fix** — `scripts/generate_component_api.py` regenerates all 142 reference pages.
- **Minimum-SDK analyzer gate** — required named parameters precede optional ones in `LxErrorState` / `LxOfflineBanner` and the barrel exports are alphabetically ordered, so `flutter analyze --fatal-infos` is clean on Flutter 3.47 and 3.50.
- **Portable Next.js showcase** — `packages/logixa-token-showcase/next.config.js` aliases the local `@logixa/*` packages to their source entry points and disables symlink resolution, so the showcase production build succeeds on CI runners and any checkout path.
- **Coverage** — 12 new widget tests in `test/stepper_mention_reorder_test.dart`; component catalog has 142 entries.

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package) | clean |
| `flutter analyze --fatal-infos` (example) | clean |
| Package tests | **333/333** passing |
| `scripts/validate_release.py` | **39/39** checks passed |
| `dart pub publish --dry-run` | 0 warnings |
| `npm run build` (showcase) | success |

The 1.0 API surface is unchanged; 1.3.1 is additive relative to the published 1.0.1.
