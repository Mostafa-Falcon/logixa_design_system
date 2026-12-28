# Release Status — Logixa Design System 1.3.0

**Status: release candidate.** `1.3.0` builds on the published `1.0.1` and the `1.2.0` source line, adding three high-use widgets and repairing the API-doc generator.

## Current package versions

- Flutter package: `logixa_design_system` `1.3.0`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What ships in 1.3.0

- **LxStepper** — Multi-step progress indicator (horizontal/vertical) with clickable steps, animated connectors and active/completed/error/skipped states (`lib/src/widgets/lx_stepper.dart`).
- **LxMentionField** — Text field with `@mention` autocomplete overlay and keyboard navigation (`lib/src/widgets/lx_mention_field.dart`).
- **LxReorderableList** — Drag-and-drop reorderable list with grab handles, keyboard moves and undo (`lib/src/widgets/lx_reorderable_list.dart`).
- **Generator fix** — `scripts/generate_component_api.py` now regenerates all 142 reference pages (its `main()` loop body had been truncated in a line-ending conversion).
- **Coverage** — 12 new widget tests in `test/stepper_mention_reorder_test.dart`; component catalog grows from 139 to 142 entries.

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package) | clean |
| Package tests | **333/333** passing |
| `scripts/validate_release.py` | **39/39** checks passed |
| `dart pub publish --dry-run` | 0 warnings |

## Remaining before tagging 1.3.0

- Confirm the Flutter 3.47/3.50 matrix on hosted GitHub Actions once pushed.
- Publish `1.3.0` through `.github/workflows/publish.yml` or locally with `dart pub publish`.

The 1.0 API surface is unchanged; 1.3.0 is additive (new widgets, exports and docs).
