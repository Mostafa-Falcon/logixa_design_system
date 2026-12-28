# Quality Gate Matrix

| Gate | Existing coverage | Required closure |
|---|---|---|
| Catalog integrity | `scripts/validate_release.py` verifies all 92 catalog source files, 95 public entrypoint export targets, and required CI job declarations | Keep the static audit green in CI and add runtime catalog navigation smoke tests |
| Playground variants | Button variants/sizes, Card styles, Input variants/statuses, Avatar sizes, Status tones, Checkbox/Switch/Badge/Progress states, Segmented selections, Tabs selections, Pagination first/middle/last pages, Radio Group selections | Extend dedicated live previews and control coverage to remaining families |
| Component API | 92 source-indexed reference pages; matching constructor extracts where safely found | Review every page, document inherited/generic APIs, generate DartDoc |
| Screenshot export | RepaintBoundary capture and web PNG download implementation | Run browser build and verify download in supported browsers |
| Golden tests | Existing widget regression smoke tests | Add and approve deterministic golden image baselines for light/dark, RTL/LTR, density and responsive sizes |
| Accessibility | Checkbox checked/mixed + tab selected/button/label/tap semantics tests; switch, radio and segmented controls now expose state/activation semantics; focus restoration, keyboard dropdown activation and pagination tests | Execute new tests; audit every family for labels, keyboard/focus order, contrast, target size and platform screen-reader behavior |
| Flutter package | `.github/workflows/quality-gates.yml` now defines format, analysis, tests, coverage, example checks, Web release build and publish dry-run on Flutter 3.47.0 / 3.50.0 | Obtain a green workflow run; re-run analysis after dev.13 nullable-adapter fix and clean all remaining infos (previous supplied report: 162 infos) |
| Flutter example | CI workflow defines analyze, tests and Web release build | Obtain passing results on both Flutter matrix versions and validate browser output |
| Tokens parity | Same alias fixture asserted in Dart, core JS and React | Expand to every LxTokens field, types, failures and serialization parity |
| React package | Provider, hooks and semantic primitives; 6/6 Node tests pass locally with the workspace core package linked | Add real React DOM and browser-level tests |
| Next.js showcase | Starter app and CI build job definition | Run production build, hydration and browser accessibility checks |
| Schema migration | Explicit migration engines in Dart and JS | Add real historical-version fixtures and migration review for each supported schema |

A gate is complete only after its required execution/review evidence exists. Authored tests or a configured CI job are not equivalent to a passing CI run.


The repository-only release audit is executed separately from Flutter jobs, so missing Flutter SDK access cannot hide metadata, export, catalog, or package-boundary regressions.
