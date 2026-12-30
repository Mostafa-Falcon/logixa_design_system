# Logixa Design System — Roadmap

> Status reflects the source tree in this development archive. A check mark means
> the feature exists in code; it does not imply a successful release build.

## Current baseline: Flutter 1.4.1

`1.4.1` is a patch on the `1.4.0` line (see
`doc/RELEASE_STATUS_1.4.1.md`); it adds the enterprise-table performance
budget test and the unified brand README. `1.4.0` is the
quality-stabilization release on the 1.3 line. It closes the P0/P1 gaps from
the 1.3.8 review: theme persistence races/validation, form validator/dirty/async
contracts, overlay/focus policy, keyboard navigation matrix, live
reduced-motion toggling, shell route matching and enterprise table
server-side contracts. The 1.0 public API surface is unchanged and the
snapshot is additive only.

### 1.4.0 quality stabilization — closed

- [x] Theme persistence race conditions and profile validation (`LxThemeController`).
- [x] Form validators, deep dirty tracking and async validation contracts (`LxFormScope`).
- [x] Overlay focus restoration policy, popover re-anchor on rotation, dropdown/tabs/radio keyboard matrix.
- [x] Live reduced-motion toggling for pending entrance animations.
- [x] Route matching helpers for `LxShell`, `LxSidebar` and `LxBottomNavBar`.
- [x] Enterprise table server contracts (`LxTableDataMode.server`, `LxTableQuery`, error/retry, load-more, cross-page selection, controlled column visibility).
- [x] Quality gates: format, analyzer, 428 package tests, API snapshot and static release audit.
- [ ] Golden coverage for the density and high-contrast axes.
- [ ] Platform integration tests (TalkBack / VoiceOver / web screen readers).
- [ ] Performance profiles on low-end Android and web.

| Area | Status | Notes |
|---|---|---|
| Design tokens and palettes | Implemented | Brand palettes, semantic colors, density, typography and foundation scales |
| Responsive layouts and shells | Implemented | Adaptive layouts, navigation shells, split views and responsive helpers |
| Forms and validation | Implemented | Form scope, field state, validators and specialized inputs |
| Enterprise tables and charts | Implemented | Sorting, selection, pagination, charts and data display |
| Domain components | Implemented | Chat, delivery, maps, commerce and capture-oriented widgets |
| Motion primitives | Expanded | Shared presets, staggered entrance sequences, animated gradients, pulse, page transitions, scroll reveal and reduced-motion handling |
| Visual effects | Expanded | Material recipes, lighting, shadow presets, parallax and optional visual effects; still UI compositing rather than a 3D scene renderer |
| True 3D scene rendering | Not included | The package provides 2.5D UI transforms, not a scene graph, mesh renderer or physically based lighting engine |
| Cross-framework design tokens | Expanded | Versioned JSON contract, Dart LxTokens adapters, JavaScript core, React primitives, Next.js starter, and explicit migration engines |
| Theme Studio | Expanded | Custom HSV primary/accent picker, versioned JSON import/export, optional full-profile persistence adapter (0.16.0); named multi-profile manager/UI remains planned |
| Workflow components | Expanded | Kanban board and typed tree view (0.14.0); calendar, scheduler, audit timeline and activity feed added in 0.17.0-dev.15; rich-text/markdown editor, timeline editor and visual workflow builder added in 0.17.0 |
| Component playground | Partial | 26 dedicated live previews, variant galleries, PNG export, 132 API reference pages; remaining family previews and full QA matrix are open |

## 0.17.0 Module expansion delivery (development)

- [x] Add `LxMotionPreset.luxury` plus `LxShimmer`, `LxMorph` and `LxConfetti` (with `LxConfettiController`).
- [x] Add the depth preset system: `LxDepthTheme`, `LxDepthPreset`, `LxAmbientScene` and `LxDesignPresetMapping.depthFor`.
- [x] Add `LxCalendar`, `LxScheduler`, `LxAuditTimeline` and `LxActivityFeed`.
- [x] Add advanced chart families: `LxAreaChart`, `LxScatterChart`, `LxRadarChart`, `LxHeatmap`, `LxFunnelChart`, `LxGaugeChart`, `LxFinancialChart`.
- [x] Add auth and security surfaces: social login buttons, biometric prompt, passkey prompt, two-factor panel, session manager, security summary, biometric button and PIN pad screen.
- [x] Add application patterns: onboarding carousel, wizard with validation, settings layout, subscription cards, permission prompt and profile layout.
- [x] Expand the example catalog from 92 to 132 entries and regenerate `doc/COMPONENT_CATALOG.md` and `doc/component_api/`.
- [x] Add `test/extended_modules_test.dart` and `test/domain_modules_test.dart` covering the new modules (167/167 Flutter tests pass, analyzer clean).
- [x] Add `LxMarkdown` / `LxMarkdownEditor` and `LxAudioWaveform` / `LxVideoSurface` media components (0.17.0).
- [x] Add `LxColorPicker` / `LxGradientEditor`, `LxAdvancedFilterBuilder` / `LxFilterFacet`, `LxTimelineEditor`, `LxFileManager` and `LxLocationPicker` (0.17.0).
- [x] Add `LxWorkflowBuilder` visual node/step workflow canvas with draggable nodes, curved edges, pan/zoom and connect actions (0.17.0).

## 0.13.0 Component Explorer delivery

- [x] Add searchable component-family catalog in the example app.
- [x] Add category filters and responsive catalog cards.
- [x] Show source file references and usage starting points.
- [ ] Add live previews and configurable properties for every supported widget family.
- [ ] Generate catalog metadata from a single maintained manifest to prevent drift.

## 0.16.0 Theme Studio Pro delivery

- [x] Add custom HSV color picker for primary and accent brand colors.
- [x] Add versioned JSON export/import for both palettes and runtime theme settings.
- [x] Add optional full-profile persistence adapter without a mandatory storage dependency.
- [x] Validate imported profiles before mutating controller state.
- [ ] Run formatter, analyzer, package/example tests and publish dry-run on the declared SDK.
- [ ] Add golden coverage for custom colors, import errors and light/dark profile restoration.

## Next priorities

1. Close the current Flutter quality gate: format, analyze, package/example tests and Flutter Web release build on the declared SDK.
2. Re-run analysis after the dev.13 fix to establish the current diagnostic count; the previous supplied report contained 162 informational diagnostics.
3. Add golden coverage for light/dark, RTL/LTR, high contrast, reduced motion and responsive viewports.
4. Complete the accessibility audit: keyboard/focus order, semantic labels/actions, contrast, target sizes, TalkBack and VoiceOver.
5. Profile blur, shadows, perspective and page/scroll choreography on low-end Android and web.
6. Add optional application patterns: calendar/scheduler, rich-text adapter and advanced chart families (area, scatter, radar, heatmap and funnel).
7. Expand live playground previews beyond the current twenty-six dedicated widget families and complete generated API documentation.
8. Complete cross-framework token parity, platform mapping conventions and historical schema migration fixtures.
9. Freeze the public API and publish only after compatibility, CI and package dry-run gates pass.

## Release gates

- `flutter analyze` has no errors or warnings requiring action.
- All package and example tests pass.
- Golden tests are reviewed for unintended visual changes.
- README, changelog, compatibility matrix and examples match the actual API.
- `dart pub publish --dry-run` succeeds.
- No generated build/cache files are included in the release archive.


## Visual Engine follow-up

- [x] Material recipes and configurable lighting overlays (0.9.1).
- [x] Reusable shadow presets and restrained parallax interaction (0.9.1).
- [ ] Golden coverage for each material in light and dark themes.
- [ ] Performance benchmarks for blur and pointer effects on low-end Android.
- [ ] Optional shader-backed effects only after device capability and fallback strategy are defined.
- [ ] Evaluate a separate 3D renderer integration only for projects that require actual 3D scenes, meshes, cameras, or physically based materials.


## 0.11.0 Theme Studio delivery

- [x] Runtime theme editor widget and brand presets.
- [x] Explicit motion enable/disable API.
- [x] Restore brand palettes after disabling high-contrast mode.
- [x] Example gallery navigation entry for Theme Studio.
- [ ] Execute analyzer and all tests on the declared Flutter/Dart SDK.
- [ ] Add custom color picker and import/export theme JSON.


## 0.12.0 Component Playground delivery

- [x] Add responsive example-only component playground.
- [x] Add live controls for eleven foundational widgets.
- [x] Generate and copy usage snippets for the selected widget state.
- [ ] Expand the live playground to cover all exported widgets by domain.
- [ ] Add complete property documentation, API links, and generated metadata from the catalog manifest.
- [ ] Add visual state capture and golden coverage for showcased variants.


## 0.14.0 Advanced Components delivery

- [x] Add a data-driven Kanban board with parent-managed drag-and-drop updates.
- [x] Add a typed, recursive tree view with expansion and selection.
- [x] Export both widgets from the main package entrypoint.
- [x] Add widget tests and Component Explorer catalog entries.
- [ ] Add calendar/scheduler and rich-text integration patterns.
- [ ] Run analyzer, package tests and example tests on the declared SDK.


## 0.15.0 Motion Choreography delivery

- [x] Add reusable page route transitions (fade, slide, scale and fade-through).
- [x] Add scroll-aware reveal with once-by-default behavior and reduced-motion fallback.
- [x] Add capped staggered sequence composition.
- [x] Export APIs and add focused widget tests.
- [ ] Execute formatter, analyzer, package tests and example tests on the declared SDK.
- [ ] Add golden/performance coverage for route and scroll choreography.


## 0.17.0 Component Playground Pro

- [x] Move the 92 curated component-family records into a shared example-app catalog manifest (now 132 entries).
- [x] Correct source-directory routing for token, responsive and widget records.
- [x] Add catalog integrity and Explorer search smoke tests.
- [x] Expand dedicated live previews to twenty-four existing public widgets: Button, Card, Input, Switch, Badge, Checkbox, Segmented Control, Progress, Status, Avatar, Stat Card, Empty State, Skeleton, Info Row, Date Picker, Dropdown, Radio Group, Tabs, Pagination, Breadcrumbs, Search Bar, Error State, Form Section and Page Header.
- [x] Add RTL/LTR, Light/Dark, high-contrast, reduced-motion and responsive viewport preview controls.
- [x] Add Button/Status variants and Checkbox/Switch/Badge/Progress state galleries.
- [x] Add Card surface-style, Input variant and Avatar size galleries.
- [x] Add generated usage snippets with imports for the supported preview families.
- [ ] Expand live preview/property coverage beyond the current twenty-six dedicated previews.
- [x] Verify all catalog source-file references resolve to existing files (104 unique source paths).
- [x] Generate 132 per-entry API reference pages and extract directly identifiable constructor declarations (manual/inherited API review remains open).
- [x] Add screenshot export for the live preview using `LxCaptureArea` and a web PNG download action.
- [x] Add in-app copy actions for each catalog item's source path and usage/API starting point.
- [x] Generate a 132-entry component source/API starting-point index.
- [x] Establish golden image baselines for the foundational widget families across the RTL/LTR × Light/Dark matrix (12 baselines, `test/golden_baseline_test.dart`).
- [ ] Extend the golden matrix to the remaining widget families, the viewport/density axis and the high-contrast palette.
- [ ] Complete comprehensive accessibility semantics and keyboard/focus coverage (semantics added for badge, stat card, page header, data table, date pickers, pagination and list tile).
- [x] Run formatter, analyzer, package/example tests and the Flutter Web release build on the supported SDK.

## 0.18.0 Universal Tokens & React foundation

- [x] Define a framework-neutral token document contract with independent schema version `1.0.0`.
- [x] Add JSON encoding/decoding and recursive validation for nested token objects.
- [x] Add JSON Schema 2020-12 and canonical starter fixture.
- [x] Add lossless `LxPalette` import/export adapter for required and optional color roles.
- [x] Export `LxTokenDocument` from main and tokens package entrypoints.
- [x] Add a dependency-free JavaScript token package with CSS custom-property generation and shared-fixture tests.
- [x] Add lossless import/export adapters for every `LxTokens` and theme-level runtime field.
- [ ] Define platform mapping conventions for CSS variables, React Native and Flutter.
- [x] Add the initial `@logixa/design-tokens-react` provider and token hooks.
- [x] Build React semantic primitives and a Next.js starter showcase package; the production build now succeeds locally (`next build`, 4 static routes).
- [x] Add shared canonical-fixture alias assertions in Dart, JavaScript and React (full LxTokens field-by-field parity remains open).
- [x] Add explicit schema migration engines and safety tests in Dart and JavaScript (historical production migration fixtures remain open).
- [x] Execute Flutter/Dart quality gates and the Next.js production build locally (240/240 tests, analyzer clean, Web release build, `next build`).
- [ ] Execute the same quality gates on real CI; workflow jobs are configured but have not been observed passing.

## 0.19.0 Quality & compatibility hardening

- [x] Add the foundational golden matrix and the first accessibility semantics tests (badge, stat card, page header, data table, date pickers, pagination, list tile).
- [ ] Extend the golden matrix and semantics coverage to the remaining widget families, and add keyboard/focus coverage.
- [ ] Add calendar/scheduler, rich-text adapter and missing advanced chart families as optional modules.
- [ ] Benchmark blur, shadows, scrolling and motion on low-end Android and web.
- [ ] Verify every advertised Flutter/Dart/platform combination on real CI toolchains.

## 1.0.0 Release candidate gates

- [ ] Freeze public API and publish migration/deprecation policy.
- [x] Achieve clean analyzer and full package/example test runs (240/240 package, 13/13 example).
- [x] Establish golden baselines and the first accessibility audit results.
- [x] Verify package contents, license, README links and pub publish dry-run.
- [ ] Publish a pre-release candidate, validate downstream integration, then tag 1.0.0.
