# Logixa Design System 0.17.0 — Release Status

**Status: feature-complete package release. The hosted CI matrix is the only gate that cannot be exercised locally.**

## Current snapshot

- Flutter package: `0.17.0`.
- Component catalog: 132 records, with source references resolved.
- Dedicated live previews: 26/132 catalog records (the catalog also includes foundation types and grouped modules, so not every record requires an individual widget preview).

## Delivered

- Closed the widget test gaps: every package widget now has direct test coverage (`test/components_gap_test.dart`, `test/components_behavior_test.dart`); no widget file is below 50% line coverage.
- Added accessibility semantics for `LxBadge`, `LxStatCard`, `LxPageHeader`, `LxDataTable` (loading live region), the date-picker clear actions, `LxPagination` and `LxListTile`, with `test/accessibility_semantics_test.dart`.
- Extended accessibility semantics to the remaining interactive surfaces: `LxBreadcrumbs`, `LxBottomNavBar`, `LxSearchBar`, `LxAvatar` / `LxAvatarGroup`, `LxCard` (optional `semanticLabel`), `LxErrorState`, `LxOfflineBanner`, `LxCategoryChipBar`, `LxExpansionCard`, `LxSpeedDial`, `LxConversationTile`, `LxQuantityStepper`, `LxRatingStars`, `LxProductCard` and `LxSignaturePad`. `test/accessibility_semantics_test.dart` now has 31 tests.
- Established golden image baselines: 12 approved PNG baselines covering the RTL/LTR × light/dark matrix for `LxCard`, `LxBadge`, `LxStatCard`, `LxPageHeader`, `LxInput`, `LxStatusChip`, `LxProgressBar` and `LxEmptyState` (`test/golden_baseline_test.dart`, `test/goldens/`).
- Made golden rendering deterministic by bundling the font faces used for rasterization (`test/fonts/`) and registering them before the first frame (`test/support/lx_golden_fonts.dart`). The faces are excluded from the published archive.
- Completed DartDoc on all public `Lx*` declarations.
- Added a static release-integrity audit: 29/29 checks passed locally, covering relative Dart URIs, main exports, catalog source files, version alignment, package exclusions, stray shell artifacts and shell metacharacters in package paths.
- Added the audit to a dedicated CI job independent of Flutter.
- Clarified offline typography setup and the scope of visual effects versus real-time 3D rendering.
- Shared catalog used by Explorer and Playground.
- Live previews for Button, Card, Input, Switch, Badge, Checkbox, Segmented Control, Progress Bar, Status Chip, Avatar, Stat Card, Empty State, Skeleton, Info Row, Date Picker, Dropdown, Radio Group, Tabs, Pagination, Breadcrumbs, Search Bar, Error State, Form Section, Page Header, Onboarding Carousel and Two-Factor Panel.
- Preview controls for RTL/LTR, Light/Dark, High Contrast, Reduced Motion and Mobile/Tablet/Desktop/Responsive viewports.
- Variant/state gallery coverage for Button, Card, Input, Avatar, Status Chip, Checkbox, Switch, Badge and Progress.
- High-resolution PNG capture/export implementation for the selected preview.
- Explorer actions to copy source paths and API usage snippets.
- 132 per-entry API reference pages. 127 pages contain extracted public constructors; 5 pages contain extracted top-level/static function APIs.
- Repeatable API reference generator: `scripts/generate_component_api.py`.

## Remaining release gates

- Run the hosted CI matrix (Flutter 3.47 / 3.50) to confirm the same result on both declared SDKs.
- Extend the golden matrix to the remaining widget families, the viewport/density axis and the high-contrast palette.
- Keyboard focus order/restoration and contrast/touch-target audits across all interactive components beyond the current semantics tests.
- Manually review the 132 API pages for inherited members, generic constraints and behavioral contracts.
- Freeze the public API and publish the migration/deprecation policy before tagging `1.0.0`.

## Validation performed locally

Verified on Flutter 3.50.2 / Dart 3.14.2:

- `dart format --set-exit-if-changed` — clean (151 files)
- `flutter analyze --fatal-infos` — no issues
- `flutter test --coverage` — **260/260** package tests passing; **82.4%** line coverage (81.6% widget coverage)
- Example app — `flutter analyze` clean, **13/13** tests passing, `flutter build web --release` succeeded
- Static audit — **29/29** checks passing
- `dart pub publish --dry-run` — 0 warnings (608 KB archive; golden-test fonts excluded)
- JavaScript core **18/18**, React adapter **6/6**
- Next.js showcase — `npm install` and `npm run build` succeeded (Next.js 15.5.31, 4 static routes prerendered)

Not claimed: hosted CI runs on the declared SDK matrix, real-device assistive-technology testing, and the full golden matrix across every widget family.

## 0.17.0-dev.10 update

Custom checkbox, switch, radio, segmented-control and tab semantics now expose state and screen-reader activation actions. Regression tests were added for checkbox checked/mixed states and tab labels/selection/actions. These tests were re-run in the 0.17.0 snapshot and pass (260/260 package tests).
