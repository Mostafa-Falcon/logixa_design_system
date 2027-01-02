# Changelog

## 1.4.2 — Theme persistence race, sidebar refinements, OIDC release fix

Patch on the 1.4 line. No breaking API changes.

- **Theme preference persistence is serialized per slot.** `LxThemeController`
  now queues writes per storage slot, so two concurrent `save`/`load` calls can
  no longer interleave and leave a stale theme behind. The queue is finished
  cleanly on `dispose()`.
- **Sidebar, shell and button alignment refinements.** `LxSidebar` was
  restructured for the compact/expanded layouts, `LxShell` route matching was
  tightened, and `LxButton` label alignment is consistent across sizes.
- **Goldens regenerated** after the widget refinements; navigation-shell and
  general-widget tests were added to cover the new behaviour.
- **Release workflow authenticates through OIDC again.** `subosito/flutter-action`
  installs the Flutter SDK but does not exchange the GitHub OIDC token for a
  pub.dev credential, so `dart pub publish` fell back to the interactive
  browser login and waited for hours. The publish job now runs
  `dart-lang/setup-dart@v1` first, which requests the ID token with the
  `https://pub.dev` audience, exports `PUB_TOKEN`, and registers it with the
  pub client. The job also has a 20-minute timeout so a credential problem
  fails fast instead of hanging.

## 1.4.1 — Performance budget and brand alignment

Patch on the 1.4.0 line. No API changes, no new components.

- **Enterprise table performance budget.** `test/performance_budget_test.dart`
  builds a 250-row virtualized `LxEnterpriseTable` inside the widget test
  harness and asserts it renders within the frame budget, so a regression in
  row virtualization fails CI.
- **Unified brand header.** README now carries the shared Logixa company
  block and the identical eight-row ecosystem table used by every Logixa
  package.

## 1.4.0 — Quality stabilization

Additive release on the 1.3 line: no new components, no breaking API changes.
It closes the P0/P1 gaps listed in the 1.3.8 review (theme persistence races,
form contracts, overlay/focus policy, keyboard matrix, reduced-motion
toggling, shell route matching, enterprise table server contracts).

- **Theme persistence is race-free and validated.**
  `LxThemeController.loadFromStorage()` and `loadProfile()` now capture a
  load generation, await all storage reads, and discard stale results (and
  never notify after `dispose()`). Any state mutation or `_persist()` bumps
  the generation so an older in-flight read can never overwrite newer state.
  `importThemeJson()` rejects unknown profile keys, validates `fontFamily`
  against a strict pattern, and falls back to the pre-high-contrast palette
  when the high-contrast palette is missing. `dispose()` is now safe and
  idempotent.
- **Form validation contracts.** `LxFormValidators` gains `integer`,
  `decimal`, `positive`, `negative`, `range` and `currency`, and fixes
  `email` (trim, 254-char cap, no consecutive dots, alphabetic TLD) and
  `numeric` (rejects `NaN`/infinity). `LxFormController` now deep-compares
  values for `isDirty`, tracks per-field async validators with monotonic
  tokens (stale results are dropped, errors surface as a friendly message),
  exposes `isValidating` / `isFieldValidating()` / `validateAsync()`, keeps
  the current value on re-registration, and cancels in-flight validation on
  `reset()`. New `lxDeepEquals` helper.
- **Overlay, focus and keyboard policy.** `LxOverlayEntryController` owns the
  focus-restoration policy: it records the previously focused node, only
  restores focus when focus is still inside the overlay (or nowhere), and
  never steals focus from a control the user moved to. `LxPopover`
  re-anchors on orientation changes without re-firing `onOpenChanged`, and
  `LxDropdown` gains `disabledItems` with a full keyboard matrix (arrow,
  Home/End, Enter/Space skip disabled options; Escape restores trigger
  focus). `LxTabs` (roving focus, RTL-mirrored arrows, Home/End) and
  `LxRadioGroup` (arrows, Home/End, Space/Enter, wrap-around) are now fully
  keyboard operable.
- **Reduced motion toggles live.** `LxEntrance` reacts to
  `MediaQuery.disableAnimations` changes while a delay or animation is
  pending: it cancels the delay and snaps to the end state when reduced
  motion turns on, and re-schedules the entrance when it turns off.
- **Shell route matching.** `LxShell` normalizes the active location and
  resolves the page title through `matchLxRouteEntry` (deepest match wins).
  `LxSidebar`, `LxBottomNavBar` and the navigation helpers share
  `normalizeLxRoute` / `lxRouteMatches`, so `/orders/42` highlights
  `/orders` without prefix collisions, and nested entries resolve
  recursively. `LxShell` also syncs `initialSidebarCollapsed` /
  `initialSidebarPinned` when they change.
- **Enterprise table server contracts.** `LxEnterpriseTable<T>` gains
  `dataMode: LxTableDataMode.server`, `totalCount`, `onQueryChanged`
  (`LxTableQuery`: search, sort key/direction, page, page size),
  `onPageChanged`, `onPageSizeChanged`, `onSortChanged`, `onSearchChanged`,
  `initialSortKey` / `initialSortAscending`, `error` + `onRetry`,
  `hasMore` + `onLoadMore` + `loadingMore` (incremental loading footer),
  `emptyTitleForSearch`, and controlled `selectedItems` /
  `onSelectionChanged` / `selectionKey` (selection survives paging and
  refresh with fresh row instances) and `controlledVisibleColumns` /
  `onVisibleColumnsChanged`. Client mode stays the default and is
  unchanged.
- **Tests.** 49 new tests across `test/theme_persistence_race_test.dart`
  (11), `test/form_validation_contract_test.dart` (13),
  `test/interaction_keyboard_matrix_test.dart` (8),
  `test/overlay_focus_resize_test.dart` (3),
  `test/motion_reduced_toggle_test.dart` (7) and
  `test/enterprise_table_contract_test.dart` (7).
- **Quality gates.** `dart format --set-exit-if-changed` clean,
  `flutter analyze --fatal-infos` clean, full package suite green (427
  tests), public API snapshot regenerated (additive only), static release
  audit 39/39.

## 1.3.8

- **Release tooling: public API snapshot is self-consistent again.** The
  snapshot generator only matched non-generic function declarations, so the
  generic declarations `lxTraceAsync<T>`, `showLxAdaptiveSheet<T>` and
  `showLxPickerSheet<T>` were written into the baseline without ever being
  detected on the next run, which made CI report a breaking drift. The
  function regex now accepts an optional `<...>` type-parameter clause and the
  snapshot was regenerated (16 additive entries, no removals).
- **Release status docs restored.** Added `doc/RELEASE_STATUS_1.3.8.md` and
  refreshed the README version references so the static release audit is back
  to 39/39 checks.

## 1.3.7

- **Controlled `LxDropdown` can be cleared again.** The field previously
  resolved its value as `widget.value ?? field.value`, so when a controlled
  parent set its state back to `null` the widget fell through to the internal
  `FormFieldState` value and kept showing the old selection. The state now
  tracks the last externally supplied value and treats `widget.value` as
  authoritative whenever the parent passes a non-null value or changes it;
  clearing the selection to `null` now shows the hint again. Uncontrolled
  usage (constant `value`, internal selection) is unchanged.
- **Validation state survives external updates.** Clearing the stale error in
  `didUpdateWidget` no longer goes through `didChange` (which could re-seed
  the field value); the error is dropped and the field rebuilds.
- Added 4 widget tests in `test/accessibility_interaction_test.dart`: the
  controlled clear-to-null path, the uncontrolled rebuild path, the clearable
  inline button emitting `null`, and an external value swap.

## 1.3.6

- **Row taps restored on the desktop grid.** `LxEnterpriseTable.onRowTap` was
  wired only on the mobile card path after the 1.3.4 virtualization rewrite;
  desktop rows had lost the `DataTable.onSelectChanged` behavior that used to
  fire it. `LxVirtualTable` now accepts an `onRowTap` callback and
  `LxEnterpriseTable` passes it to every desktop segment — plain grid, sticky
  leading columns and the scrollable sticky segment — so a tap on any cell
  reports the row. Tappable rows get a pointer cursor, a subtle hover tint and
  a pressed tint; nested controls (checkboxes, action menus) keep their own
  tap first and do not trigger the row handler.
- **Tests.** 5 new widget tests in `test/virtual_table_advanced_test.dart`
  cover a row tap reporting its index, no handler when `onRowTap` is null,
  nested controls winning the tap, and the desktop and sticky-column grids of
  `LxEnterpriseTable`. Total suite: 374/374 passing,
  `flutter analyze --fatal-infos` clean.

## 1.3.5

- **Advanced table behavior, enforced and tested.** Virtualized tables now
  enforce their single-line cell contract: a cell that asks for more lines
  (`Text(..., maxLines: 3)`) is rewritten to `maxLines: 1` with
  `TextOverflow.ellipsis`, so multi-line content can never grow past the fixed
  52 px row height or overlap the next row. The header row and body rows share
  the same clamp. Rows still keep their fixed `itemExtent`, so variable-height
  rows remain unsupported by design.
- **Small screens covered.** Tests assert the table keeps its `minTableWidth`
  and scrolls horizontally on a 360 px viewport with no layout overflow, and
  that `LxDataTable` / `LxEnterpriseTable` fall back to mobile cards below the
  mobile breakpoint.
- **Documentation.** `LxVirtualTable`, `kLxTableRowHeight` and the README now
  document the virtualization limits (fixed row height, single-line cells,
  small-screen scrolling) and point to non-virtualized layouts for multi-line
  or variable-height content.
- **Tests.** 9 new widget tests in `test/virtual_table_advanced_test.dart`
  cover multi-line clamping, variable-height cells, the `rowHeight` override,
  small screens, sticky leading columns and long-text truncation in both table
  widgets. Total suite: 369/369 passing, `flutter analyze --fatal-infos` clean.

## 1.3.4

- **Virtualized tables (`LxVirtualTable`).** `LxDataTable` and the desktop
  body of `LxEnterpriseTable` now render rows through a pinned-header
  `ListView.builder` with a fixed `itemExtent` and an overscan `cacheExtent`
  instead of building every `DataRow` up front. Large datasets stay responsive
  and memory-flat, horizontal scrolling still aligns the header with the
  body, sticky leading columns are preserved through two synchronized
  virtualized tables, and an unbounded-height parent falls back to a bounded
  420 px viewport instead of throwing. New `LxVirtualTable` is exported for
  custom tables; `LxDataTable` and `LxEnterpriseTable` public APIs are
  unchanged.
- **Platform reduced motion everywhere.** Every animated widget now resolves
  its duration through `context.lxMotionDuration(...)` / checks
  `context.lxMotionEnabled`, so `MediaQuery.disableAnimations` (iOS/Android
  accessibility setting) stops continuous animations as well as the token
  flag. Controllers whose durations were fixed at construction
  (`LxToast`, `LxSkeleton`, `LxLoader`, `LxTypingIndicator`, `LxBrandMark`,
  `LxBiometricPrompt`, `LxWizard`) now adopt the reduced-motion duration in
  `didChangeDependencies`, and 5 new lifecycle tests cover the platform
  flag.
- Total suite: 360/360 passing, `flutter analyze --fatal-infos` clean,
  12/12 golden baselines unchanged.

## 1.3.3

- **Added the standard Logixa badge header, ecosystem table, License and
  Credits footer**, matching the other packages in the ecosystem.
- **Version references refreshed** to `1.3.3` in the installation snippet and
  the snapshot line.
- **Unified the author credit** to `Eng. Mostafa Mousa (Abu Raheem)` so the
  spelling matches the other Logixa packages.
- `dart pub publish --dry-run` reports 0 warnings.

## 1.3.2 — Flutter 3.47 analyzer gate and portable showcase build

- **Flutter 3.47 CI gate** — constructor parameter ordering normalized in `LxErrorState`, `LxOfflineBanner` and the exported barrel is now sorted alphabetically, so `flutter analyze --fatal-infos` passes on the minimum supported SDK as well as 3.50.
- **Portable Next.js showcase** — `packages/logixa-token-showcase/next.config.js` aliases `@logixa/design-tokens` and `@logixa/design-tokens-react` to their source entry points and disables symlink resolution, so `npm run build` succeeds from any checkout path (CI runners included).
- **Package-scoped analysis** — `analysis_options.yaml` excludes `example/**` from the package analyzer run; the example keeps its own `analysis_options.yaml` and is still analyzed in its own CI steps.

## 1.3.0 — Stepper, mention field, reorderable list and a working API-doc generator

- **LxStepper** — Token-aware multi-step progress indicator (horizontal/vertical) with clickable steps, animated connectors, active/completed/error/skipped states, compact mode and full semantics (`lib/src/widgets/lx_stepper.dart`, exported).
- **LxMentionField** — Text field with `@mention` autocomplete overlay: filters as you type, supports custom trigger characters, keyboard navigation (arrow keys, Enter/Tab, Escape) and OS-safe anchor placement (`lib/src/widgets/lx_mention_field.dart`, exported).
- **LxReorderableList<T>** — Drag-and-drop reorderable list with grab handles, lifted drag proxy shadows, Ctrl+ArrowUp/Down keyboard moves, optional undo snackbar and empty placeholder (`lib/src/widgets/lx_reorderable_list.dart`, exported).
- **Component catalog** — 3 new entries (139 → 142) with generated API pages; `scripts/generate_component_api.py` was repaired (its `main()` loop body had been truncated, so the script silently produced stale output) and now regenerates all 142 reference pages.
- **Coverage** — `test/stepper_mention_reorder_test.dart` adds 12 widget tests; package suite **333/333** passing, `dart analyze` clean, release audit 39/39.

## 1.2.0 — Virtualized lists, gallery lightbox, chips, tooltips and 4 new widgets

- **LxTooltip** — Token-aware tooltip with optional keyboard shortcut hint and high-contrast styling (`lib/src/widgets/lx_tooltip.dart`, exported).
- **LxChip** — Standalone interactive, selectable, and removable chip/tag component outside `LxTagInput` (`lib/src/widgets/lx_chip.dart`, exported).
- **LxSliverList** — Virtualized sliver list with built-in skeleton loading, empty/error states and infinite scroll for large datasets (`lib/src/widgets/lx_sliver_list.dart`, exported).
- **LxImageGallery** — Responsive image grid with a built-in zoomable, keyboard-navigable fullscreen lightbox (`lib/src/widgets/lx_image_gallery.dart`, exported).
- **Coverage** — `test/general_widgets_test.dart` adds 4 widget tests covering all four components; the component catalog grows to 139 entries (135 → 139).
- **Verification** — `dart format --set-exit-if-changed` clean, `flutter analyze --fatal-infos` clean, **321/321** package tests passing, `dart pub publish --dry-run` 0 warnings.

## 1.1.0 — Composable page templates, mock API server and consolidated CI

- **Composable page templates** — `LxDashboardPage` (header, KPI row, revenue chart, activity feed), `LxAuthPage` (login / register / reset modes with inline validation) and `LxEnterpriseTablePage<T>` (page header, optional filter bar, full `LxEnterpriseTable`). Every template is a thin composition over existing primitives, and the reusable parts are exposed on their own: `LxDashboardParts.kpiRow`, `LxAuthPage.emailField`, `LxAuthPage.passwordField`, `LxDashboardKpi`, `LxAuthFormMode`.
- **Mock API server** — `example/mock/mock_server.dart`, a dependency-free `dart:io` server with dashboard KPIs, revenue series, activity feed, paginated customer search (Arabic-aware), demo login, per-request latency simulation (`X-Mock-Latency`), CORS and seeded data. Covered by 6 tests plus a live `MockApiPage` in the example app (`/mock-api`).
- **Consolidated CI** — the three overlapping workflows are replaced by one `ci.yml` (repository integrity, JS/React suites, Flutter 3.47/3.50 matrix with format, `--fatal-infos` analyze, tests with coverage, goldens, example tests, Web release build and publish dry-run, Next.js production build) and a manual, approval-gated `publish.yml` using pub.dev OIDC trusted publishing.
- **Release audit** — `scripts/validate_release.py` now performs 39 checks, including publish-workflow safety, mock-server routes and test count, and component API reference freshness.
- **Example app** — new "View templates" showcase (`/templates`) with tabs for the dashboard, auth and enterprise table templates; the showcase page uses a blueprint grid background so full-height pages have a background when scrolling.
- **Fixes** — `LxLineChart` label strip now wraps instead of overflowing on narrow panels and wide fonts; `LxEnterpriseTablePage` falls back to a fixed table viewport when used inside a vertical scrollable.
- **Docs** — component catalog grows to 135 entries (135 pages regenerated, 130 constructors and 5 functions), README highlights the templates and mock server, and stale test/audit counts are corrected.

## 1.0.1 — Pub.dev score fixes: valid pubspec metadata and no phantom font assets

- **Description trimmed** to 108 characters (pub.dev accepts 60–180), covering the brand-aware responsive design system, RTL, adaptive shells, ERP tables, motion and 130+ widgets.
- **Issue tracker fixed** — `issue_tracker` pointed at `pub.dev/packages/logixa_design_system/issues`, which is a 404 and failed pub.dev's "Provide a valid pubspec.yaml" check; it now points at the working company contact page.
- **Removed invalid asset declarations** — the `flutter: assets:` block listed the eight golden-test font fixtures under `test/fonts/`. They are excluded from the published archive by `.pubignore`, which produced 8 analyzer warnings (`The asset file ... doesn't exist`) and 0/10 pub points. Golden baselines still render identically because `test/support/lx_golden_fonts.dart` registers the faces from disk at test time; the package now ships zero font assets, as it did before.
- **pub.dev score** — these three findings were the entire analysis report (130/160); nothing in the library API changed.

## 1.0.0 — Stable release: universal tokens, adaptive engine, motion lifecycle and 1.0 API freeze

- **Universal tokens (1.0.0)** — framework-neutral JSON token schema `urn:logixa:design-tokens:1.0.0`, canonical fixture `doc/tokens/logixa-full.tokens.json`, Dart `LxTokenDocument` import/export, JavaScript `@logixa/design-tokens` core, and React `@logixa/design-tokens-react` adapter. All three runtimes pass parity tests against the same fixture (Dart 20/20, JS 19/19, React 7/7).
- **Adaptive engine** — `LxAdaptiveScope`, `LxAdaptivePolicy`, `LxPerformanceMode`, `LxDeviceTier`, `LxAdaptiveSettings`; mirrors reduced motion into `MediaQuery.disableAnimations`, respects platform accessibility flags, and exposes `context.lxAdaptive` / `context.lxReduceMotion` / `context.lxPerformanceMode`.
- **Motion lifecycle guarantees** — every motion primitive cancels pending timers/tickers on disposal and settles deterministically when motion is disabled through tokens, platform `disableAnimations`, or the adaptive engine. Added `test/motion_lifecycle_test.dart` with 16 lifecycle and reduced-motion tests.
- **WCAG AA contrast** — `LxPalette.standard()` muted text now 4.76:1; `LxPalette.dark()` on-primary is computed for 4.5:1 minimum; `darkFrom` derives readable on-primary automatically.
- **Golden baselines** — regenerated all 12 approved PNG baselines after contrast fixes; removed the stray `lx_card_rtl_light.miora` artifact and old failure images.
- **Example app** — added `TokenExplorerPage` (live token JSON export, CSS preview, color/foundation/theme sections), `AdaptivePanel` (device tier, performance mode, reduced motion, compact density, high contrast), and command-palette navigation routes. Example tests expanded to 16/16.
- **Dart code quality** — `flutter analyze --fatal-infos` clean across package and example; `dart format --set-exit-if-changed` clean; 305 package tests passing.
- **Cross-framework versions** — bumped `@logixa/design-tokens`, `@logixa/design-tokens-react` and `@logixa/token-showcase` to `1.0.0`.
- **Release documentation** — rewrote `doc/RELEASE_STATUS_1.0.0.md`, updated `README.md` and `CHANGELOG.md` for `1.0.0`, and adjusted `scripts/validate_release.py` to read the new release status file.

## 0.17.0 — Stable release: gap closure, accessibility and documentation

- **Golden image baselines**: added `test/golden_baseline_test.dart` with 12 approved PNG baselines covering the RTL/LTR × light/dark matrix for `LxCard`, `LxBadge`, `LxStatCard`, `LxPageHeader`, `LxInput`, `LxStatusChip`, `LxProgressBar` and `LxEmptyState`. Baselines are deterministic because the rasterizing font faces are bundled under `test/fonts` and registered before the first frame (`test/support/lx_golden_fonts.dart`); the faces are excluded from the published archive via `.pubignore`.
- **Release integrity**: removed a stray percent-encoded artifact that was shipping inside the published archive, and extended `scripts/validate_release.py` to reject percent-encoded root files and shell metacharacters in package paths (29/29 checks).
- **Accessibility semantics (continued)**: `LxBreadcrumbs` labels each crumb, marks the current page as selected and excludes the decorative chevron; `LxBottomNavBar` marks the active destination as selected and folds the badge into the label; `LxSearchBar` exposes its hint as the field label and a labelled clear action; `LxAvatar` / `LxAvatarGroup` announce the name, presence and overflow count as buttons; `LxCard` gains an optional `semanticLabel` and is flagged as a button only when tappable; `LxErrorState` marks its title as a heading and `LxOfflineBanner` is a live region; `LxCategoryChipBar` marks the active filter as selected; `LxExpansionCard` / `LxSpeedDial` expose expanded state; `LxConversationTile` merges the row into one announcement; `LxQuantityStepper`, `LxRatingStars`, `LxProductCard` (favourite toggle) and `LxSignaturePad` carry labelled controls. `test/accessibility_semantics_test.dart` now has 31 tests.
- **Accessibility semantics**: `LxPagination` labels its previous/next controls and marks the active page as selected; `LxListTile` merges title, subtitle and badge into a single actionable label and is flagged as a button when tappable. Added 5 new regression tests (11 total in `test/accessibility_semantics_test.dart`).
- **New test coverage for every previously untested widget**: added `test/components_gap_test.dart` (24 tests) covering `LxBadge`, `LxStatCard`, `LxPageHeader`, `LxFilterBar`, `LxSegmentedControl`, `LxEntrance` / `LxAnimatedCounter`, `LxDatePickerField` / `LxDateRangeField`, `LxDataTable` (rows, empty, loading) and `LxNotificationMenu` (popover, mark-all-read, empty state). No widget file is below 50% line coverage any more.
- **Behavior coverage for complex widgets**: added `test/components_behavior_test.dart` (26 tests) covering all seven `LxPageRoute` transitions (including RTL slide and reduced motion), `LxScrollReveal`, `LxStaggeredSequence`, desktop/mobile `LxAuthLayout`, `LxSwitch` / `LxSwitchTile` / `LxCheckboxTile`, `LxImage.memory` / asset fallback, and `LxAdvancedFilterBuilder` add/edit/between/remove flows.
- **Accessibility semantics**: `LxBadge` now exposes its unread count as a semantic value; `LxStatCard` announces a combined KPI label with trend direction; `LxPageHeader` is flagged as a heading; `LxDataTable` loading state is a live region; `LxDatePickerField` / `LxDateRangeField` clear buttons have labelled actions.
- **DartDoc completion**: documented the six public token classes that lacked doc comments (`LxTokens`, `LxBorderTokens`, `LxElevationTokens`, `LxFocusTokens`, `LxMotionTokens`, `LxLayerTokens`); every public `Lx*` declaration now carries a doc block.
- **Test suite**: 260/260 package tests (up from 167) and 13/13 example tests; `flutter analyze --fatal-infos` clean; `dart format --set-exit-if-changed` clean.
- **Coverage**: 82.4% overall line coverage (11,879/14,413), 81.6% widget coverage — up from 76.9% / 75.6%.
- **Verified builds**: the Flutter Web release build and the Next.js showcase production build (`next build`, 4 static routes) both succeed locally, alongside the JavaScript core (18/18) and React adapter (6/6) test suites.
- **Release profile**: `pubspec.yaml` now declares `documentation`, `issue_tracker` and the `flutter` topic alongside the refined description, and the version is promoted from `0.17.0-dev.15` to `0.17.0`.
- **README**: rewritten around a highlights list, installation for `^0.17.0`, quick start, forms, tokens/accessibility, Theme Studio, offline typography, motion/visual/tokens guides, the 132-entry component matrix, the example app, development checks, documentation links and credits.
- **Docs**: regenerated catalog/API references remain at 132 entries, 132 pages, 127 constructors and 5 functions; the static release audit reports 29/29 checks.

## 0.17.0-dev.15 — Release integrity audit

- Added the LX motion/visual expansion: `LxMotionPreset.luxury`, `LxShimmer`, `LxMorph`, `LxConfetti`, `LxDepthTheme` / `LxDepthPreset`, `LxAmbientScene` and `LxDesignPresetMapping.depthFor`; `LxTokens.designPreset` round-trips through universal tokens.
- Added enterprise widget modules: `LxCalendar`, `LxScheduler`, `LxAuditTimeline`, `LxActivityFeed`, advanced charts (`LxAreaChart`, `LxScatterChart`, `LxRadarChart`, `LxHeatmap`, `LxFunnelChart`, `LxGaugeChart`, `LxFinancialChart`), auth/security widgets (`LxSocialLoginButtons`, `LxBiometricPrompt`, `LxPasskeyPrompt`, `LxTwoFactorPanel`, `LxSessionManager`, `LxSecuritySummary`, `LxBiometricButton`, `LxPinPadScreen`) and application templates (`LxOnboardingCarousel`, `LxWizard`, `LxStepIndicator`, `LxSettingsLayout`, `LxSubscriptionCards`, `LxPermissionPrompt`, `LxProfileLayout`).
- Exported the new modules from the main entrypoint; advanced charts are also exported from `logixa_design_system_charts.dart`.
- Expanded the example component catalog from 92 to 132 entries, added playground previews (Onboarding, Two Factor), regenerated `doc/COMPONENT_CATALOG.md` / `doc/COMPONENT_API_REFERENCE.md` / `doc/component_api/` (132 pages), and made `scripts/generate_component_api.py` handle multi-line catalog entries.
- Added the remaining 0.17.0 domain modules: `LxColorPicker` / `showLxColorPickerDialog` / `LxGradientEditor` (`lxColorToHex`, `lxColorFromHex`), `LxMarkdown` / `LxMarkdownEditor`, `LxAudioWaveform` / `LxVideoSurface` (`LxMediaState`), `LxAdvancedFilterBuilder` / `LxFilterFacet`, `LxTimelineEditor`, `LxFileManager` (`lxFormatBytes`) `LxLocationPicker` (`LxGeoPoint`, `LxGeofence`, `lxDistanceMeters`) and `LxWorkflowBuilder` (`LxWorkflowNode`, `LxWorkflowEdge`, `LxWorkflowNodeKind`, `LxWorkflowTone`).
- `LxThemeStudio` now reuses the public color picker dialog instead of a private duplicate; the hex field applies live while typing and the dialog scrolls on short viewports; `LxFilterFacet` keeps its search query across parent rebuilds.
- Added `test/extended_modules_test.dart` (31 tests) and `test/domain_modules_test.dart` (35 tests) covering the motion/visual additions, scheduling, timelines, advanced charts, auth/security, application templates and the 0.17.0 domain modules; full Flutter suite passes 167/167, example suite passes 13/13, and `flutter analyze --fatal-infos` is clean.
- Fixed `LxThemeStudio` and the example playground to wrap `SwitchListTile` rows in a transparent `Material`, keeping ink splashes and state layers visible above the decorated card surface (resolved the `ListTile background color or ink splashes may be invisible` assertion and the playground layout regressions).
- Added a dependency-free static release audit covering package/version identity, all relative Dart imports/exports/parts, public entrypoint exports, the 132-entry component catalog, cross-framework package version alignment, package exclusions, and unresolved production markers.
- Added the static audit to the GitHub Actions workflow so repository-integrity checks run independently of Flutter SDK availability.
- Corrected typography documentation: Google Fonts runtime fetching is optional but may require network access; offline applications must register bundled fonts and disable runtime fetching.
- Clarified that the Visual Engine provides composited depth and lighting effects, not a general-purpose real-time 3D renderer.
- Verified locally: static audit 26/26 checks passed (146 Dart files, 108 exports, 105 catalog source paths); `dart format --set-exit-if-changed` clean (146 files); `flutter analyze --fatal-infos` clean; package tests 167/167; example tests 13/13; JavaScript core 18/18; React adapter 6/6; `dart pub publish --dry-run` reports 0 warnings and a 391 KB archive.

## 0.17.0-dev.14 — CI quality-gate foundation

- Added a GitHub Actions quality workflow for Flutter 3.47.0 and 3.50.0, including format, fatal-info analysis, package/example tests, coverage, Flutter Web release build, and pub dry-run.
- Added JavaScript token-core and React adapter tests/package checks plus a Next.js showcase production-build job.
- Revalidated JavaScript token core (15/15) and React adapter (6/6) tests locally; hosted CI and Flutter SDK gates remain unverified.
- Updated current development version references and QA documentation.

## 0.17.0-dev.13 — Optional theme profile adapter null-safety fix

- Guarded optional profile persistence capability before invoking save/load methods.
- Kept profile storage optional; basic theme storage adapters remain supported without implementing profile persistence.
- Updated package version metadata.

## 0.17.0-dev.12 — Accessibility semantics and analyzer cleanup

- Fixed semantic action assertions to query `SemanticsData` rather than calling a nonexistent `SemanticsNode.hasAction` method.
- Replaced redundant theme-profile adapter casts with Dart type promotion.
- Converted internal token-adapter imports to package imports and qualified the token factory documentation reference.
- Remaining analyzer output from the supplied report consists of informational lints; Flutter analyzer and test execution still require the supported SDK.

## 0.17.0-dev.11 — Flutter QA compile fixes

- Fixed nullable theme-profile parsing by retaining the validated JSON map in local parser closures.
- Corrected optional theme-profile storage adapter dispatch and token-document migration factory invocation.
- Fixed missing motion, surface-style and pointer-device imports, plus the scroll-reveal visibility threshold calculation.
- Removed non-constant collection/Duration assertions from const animation widget constructors and moved runtime validation into state initialization.
- Reworked accessibility widget tests to use WidgetTester semantics APIs and imported semantic enums explicitly.
- Fixed example test imports, generic tree fixtures and current TestFlutterView property configuration.
- Removed local Flutter build/cache and IDE artifacts from the source distribution archive.
- Flutter formatter, analyzer, tests and web build remain pending execution on a supported Flutter SDK; this snapshot is not declared Stable.

## 0.17.0-dev.10 — Accessibility semantics hardening

- Added checked, mixed, enabled, and screen-reader activation semantics to the custom checkbox.
- Added mutually-exclusive checked semantics and accessible activation to radio cards.
- Added selected/button roles, labels, and activation actions to segmented controls and tabs.
- Added a screen-reader activation action to the custom switch.
- Added widget regression tests for checkbox checked/mixed states and tab labels, selection, and activation.
- Flutter/Dart tests remain pending execution on an installed supported SDK.

## 0.17.0-dev.9 — Expanded Playground state galleries

- Added variant/state gallery coverage for Segmented Control, Tabs, Pagination, and Radio Group.
- Added widget regression assertions for the new gallery families.
- Aligned example app version labels with the Flutter package version.
- Flutter/Dart test execution remains pending because the current build environment does not include the Flutter SDK.

## 0.18.0-dev.8 — Token migration hardening

- Hardened JavaScript token migration option validation: `maxSteps` must be a positive safe integer and migration registries must be plain objects.
- Restricted migration lookup to own registry keys, preventing inherited property names from being treated as registered migrations.
- Cloned each migration result before the next step and added regression tests for invalid limits, registry types, reserved property names, blank versions, and source immutability.
- JavaScript core tests: 15/15 passing. Flutter/Dart and Next.js builds remain unverified in this environment.

## 0.18.0-dev.7 — React primitives, Next.js showcase and schema migration

- Added React `TokenText`, `TokenSurface`, `TokenButton`, and `TokenStack` primitives backed by resolved token references and CSS variables.
- Added a Next.js starter showcase using the local token packages and shared schema 1.0.0 fixture.
- Added explicit schema migration utilities in JavaScript and Dart with version-step validation, cycle protection, and final schema validation.
- Added shared fixture alias parity assertions for Dart, JavaScript, and React consumers.
- Added 92 individual component API reference pages and a source-extraction audit.
- Expanded Playground variant comparisons with input validation states and button sizes.
- Added CI job definition for a Next.js production build; remote CI execution is still required.
- JavaScript core tests: 13/13 passing; React adapter tests: 6/6 passing. Flutter/Dart tests and Next.js production build have not been run in this environment.

## 0.17.0-dev.8 — Token schema migration and Playground coverage

- Added Dart `LxTokenDocument.migrateJson` with explicit migration chains and defensive validation.
- Expanded Input validation-state and Button size variants in the Playground.
- Added regression tests for the new variants and schema migration behavior (not executed locally due to missing Flutter SDK).

## 0.17.0-dev.7 — Playground export and catalog actions

- Added high-resolution PNG capture for the selected live component preview using the existing `LxCaptureArea` capture controller.
- Added a web download implementation with a conditional native-platform fallback message.
- Expanded variant galleries to Card surface styles, Input variants and Avatar sizes.
- Added Explorer actions to copy the exact source path and API usage starting point.
- Generated a 92-entry component catalog/API index and verified every catalog source file exists.
- Added example widget assertions for the screenshot export affordance and catalog copy actions.
- Added a dedicated React token-consumer CI job with syntax, test and package-content checks.
- Flutter formatter, analyzer, widget tests and web build still need execution on the supported Flutter SDK.

## 0.18.0-dev.6 — React token consumer foundation

- Added `@logixa/design-tokens-react` with a React-runtime-injected provider, `useTokens()` and `useToken()` bindings.
- Added resolved CSS custom-property style generation and dotted-path token lookup.
- Kept React as a peer runtime and avoided bundling a second React copy.
- Added Node tests for provider composition, style generation, alias lookup and invalid paths.
- Updated the core JavaScript token package to `0.18.0-dev.6`.
- React adapter unit tests pass against a React-compatible test runtime; a real React/Next.js application build remains outstanding.

## 0.18.0-dev.4

- Added a Dart-side shared-fixture compatibility test for the canonical Universal Tokens document.
- Added Dart coverage for multi-hop token alias resolution.
- Added JavaScript coverage for CSS variable-name collisions after path normalization.
- Updated the companion package documentation and development version.
- Flutter/Dart tests remain unverified until a supported SDK is available.

## 0.18.0-dev.3 — Dart token-reference parity

- Added `LxTokenDocument.resolveReferences()` with whole-value aliases, chained reference resolution, and missing-target, object-target and cycle detection.
- Added Dart regression tests for type preservation, source immutability, missing paths, object targets, and direct/indirect cycles.
- Dart/Flutter test execution remains unverified because the SDK is unavailable in this environment.

## 0.18.0-dev.2 — Universal Tokens alias resolution

- Added whole-value token alias resolution using semantic paths such as `{color.brand.primary}`.
- Added missing-reference, object-target and circular-reference detection.
- CSS custom-property generation now resolves aliases before emitting declarations.
- Added TypeScript declarations and regression tests; all ten Node.js tests pass, syntax check and npm pack dry-run pass.
- Dart/Flutter parity for alias resolution, React primitives and Next.js showcase remain outstanding.

## 0.18.0-dev.1 — Universal Tokens foundation (companion workspace development)

- Added framework-neutral `LxTokenDocument` with a versioned `1.0.0` token schema.
- Added JSON decoding, encoding, schema identifier/version checks, recursive token validation and immutable token maps.
- Added lossless `LxPalette` import/export preserving ARGB alpha and optional palette roles.
- Added a JSON Schema 2020-12 definition and canonical starter token fixture.
- Added a dependency-free `@logixa/design-tokens` JavaScript package with schema validation, serialization and CSS custom-property generation.
- Added Dart unit tests and seven passing Node.js tests against the shared fixture.
- React UI primitives, Next.js showcase and cross-framework visual parity are not included yet.

## 0.17.0-dev.6 — Playground coverage expansion (Flutter package development)

- Expanded the live preview set from nineteen to twenty-four existing public widgets by adding Breadcrumbs, Search Bar, Error State, Form Section and Page Header.
- Added state galleries for Checkbox, Switch, Badge and Progress, plus loading/disabled Button examples.
- Improved fixed-width viewport previews with horizontal scrolling to prevent narrow-layout overflow.
- Added example widget tests for the new preview families.
- Flutter/Dart formatter, analyzer, package/example tests, web build and publish dry-run remain required before declaring 0.17.0 complete.

## 0.17.0-dev.5 — Playground coverage expansion (development)

- Expanded the live preview set from fourteen to nineteen existing public widgets by adding Date Picker, Dropdown, Radio Group, Tabs and Pagination.
- Added example widget tests for the new preview families.
- Flutter/Dart execution remains required before declaring 0.17.0 complete.

## 0.17.0-dev.4 - Playground appearance and variant controls (development)

- Added isolated light/dark appearance preview for the selected component.
- Added responsive preview viewport presets: Responsive, Mobile, Tablet and Desktop.
- Added a high-contrast color scheme preview and Reduced Motion support through MediaQuery accessibility settings.
- Added Button and Status variant galleries driven by the public enum values.
- Added example widget coverage for appearance, viewport and variant controls.
- Flutter/Dart analyzer, formatter, tests and web build still require execution on a real SDK.

## 0.17.0-dev.3 - Component Playground Pro (development)

- Expanded live previews from eleven to fourteen widgets by adding `LxEmptyState`, `LxSkeletonCard`, and `LxInfoRow`.
- Added an RTL/LTR direction toggle scoped to the live preview so component directionality can be inspected without changing the host example app.
- Added example widget tests for the new previews and the RTL preview control.
- Flutter/Dart execution remains unavailable; formatting, analyzer, package/example tests and web build are not yet verified.

## 0.17.0-dev.2 - Component Playground Pro (development)

- Expanded interactive live previews from five to eleven widgets: Button, Card, Input, Switch, Badge, Checkbox, Segmented Control, Progress Bar, Status Chip, Avatar and Stat Card.
- Added property controls for checkbox state, segmented selection, progress value and status tone, with generated usage snippets for all eleven previews.
- Added example widget coverage for the new Progress and Status preview paths.
- Verified statically that all 92 catalog entries reference an existing source filename and a direct main-barrel export.
- Flutter/Dart execution remains unavailable; format, analyzer, package/example tests and web build are still unverified.

## 0.17.0-dev.1 - Component Playground Pro (development)

- Added a shared 92-entry component-family catalog manifest for the example app.
- Updated Component Explorer and Component Playground to consume the shared catalog.
- Corrected source file routing for responsive, token and widget catalog entries.
- Added catalog integrity and example-app smoke/search tests.
- Added the example test step to the Flutter CI workflow.
- This is an incomplete development snapshot: live previews initially covered five foundational widgets; do not treat this as a stable release.
- Validation limitation: Flutter/Dart SDK is unavailable in this environment; formatter, analyzer, package/example tests and web build remain unverified.

## 0.16.0 - Theme Studio Pro

- Added a custom HSV color picker for editing brand primary and accent colors.
- Added versioned JSON theme profile import/export, including both palettes and runtime theme settings.
- Added an optional `LxThemeProfileStorageAdapter` contract for saving and restoring complete profiles without introducing a storage dependency.
- Theme JSON import validates the complete profile before applying changes, so invalid input does not partially mutate the active theme.
- Added round-trip and invalid-profile atomicity tests.
- Validation limitation: Flutter/Dart SDK is unavailable in this environment; formatter, analyzer, package/example tests and publish dry-run remain required.

## 0.15.0 - Motion Choreography

- Added `LxPageRoute` with fade, vertical/horizontal slide, scale and fade-through transitions.
- Added `LxScrollReveal` for viewport-aware, once-by-default scroll entrance effects without third-party visibility dependencies.
- Added `LxStaggeredSequence` for capped, reusable entrance choreography across a group of widgets.
- All new motion APIs respect the shared motion setting and platform reduced-animation preference.
- Added widget tests for sequence rendering, reduced-motion scroll reveal and route navigation.
- Validation limitation: Flutter/Dart SDK is unavailable in this environment; run formatter, analyzer and test suites locally before publishing.

## 0.14.0 - Advanced Workflow Components

- Added `LxKanbanBoard` with typed lane/card models, drag-and-drop between lanes, optional card tap handling, custom card rendering, tags, assignees and due labels.
- Added `LxTreeView<T>` with recursive expandable nodes, typed values, optional selection callbacks and configurable indentation.
- Exported both components from the main package barrel and added widget tests for rendering, expansion and selection.
- Added both component families to the example Component Explorer.
- Validation limitation: Flutter/Dart SDK is not available in the build environment; run formatting, analyzer and test suites with the declared SDK before publishing.

## 0.13.0 - Universal Component Explorer

- Added a searchable, category-filtered component-family explorer to the example application.
- Added responsive catalog cards, descriptions, source-file references, and usage starting points.
- Added an explorer navigation destination while keeping catalog code outside the production package API.
- Added a widget test covering initial catalog rendering and search filtering.
- Updated package version, example window label, README, and roadmap.
- Validation limitation: Flutter/Dart SDK is unavailable in this environment; run formatter, analyzer, and all package/example tests locally.

## 0.12.0 - LX Component Playground (example gallery)

- Added an interactive component playground to the example application for `LxButton`, `LxCard`, `LxInput`, `LxSwitch`, and `LxBadge`.
- Added live property controls for button variants/loading, card surface styles, input variants/enabled state, switch value, and badge count.
- Added generated usage snippets with selectable text and one-tap clipboard copy.
- Added responsive side-by-side and stacked layouts for desktop and narrow viewports.
- Added a gallery navigation entry and updated package/example documentation and roadmap.
- The playground remains example-only so production applications do not gain extra runtime dependencies or package weight.
- Validation limitation: Flutter/Dart SDK was unavailable in the build environment; analyzer and test suites must be run locally before publishing.

## 0.11.0 - LX Theme Studio & Runtime Theme Controls

- Added `LxThemeStudio`, an optional interactive theme editor for light/dark mode, brand presets, 3D depth, surface styles, motion, haptics, contrast, density, radius, font family, Google Fonts, highlight, and RTL/LTR direction.
- Added `logixa_design_system_studio.dart` as a focused import entrypoint and exported the studio from the main package barrel.
- Added `LxThemeController.setMotion(bool)` for explicit runtime motion control.
- Fixed high-contrast mode so the user's previous brand palettes are restored when the mode is disabled.
- Added controller and widget tests for motion toggling, high-contrast restoration, and applying a brand preset.
- Updated package version and installation documentation to `0.11.0`.

## 0.10.0 - LX Motion & Interaction Engine

- Added `LxMotionEngine` helpers to resolve shared motion presets, scale timings, and respect application/platform reduced-motion settings.
- Added `LxStaggeredEntrance` for capped, index-based list and grid entrance choreography with fade, slide, and scale.
- Added `LxAnimatedGradient` for opt-in animated gradient surfaces.
- Added `LxPulse` for restrained breathing animations on status indicators and accents.
- Exported the motion engine from the main and visual package entrypoints.
- Added widget tests for preset timing, entrance rendering, animated gradients, and reduced-motion behavior.
- Kept all continuous/attention effects opt-in and documented performance guidance.

## 0.9.1 - LX Visual Engine

- Added `LxMaterialSurface` with flat, elevated, neumorphic, glass, frosted, metallic, holographic, and neon material recipes.
- Added `LxLighting` for configurable ambient and pointer-following radial highlights.
- Added `LxShadowPresets` for subtle, floating, dramatic, and neumorphic elevation recipes.
- Added `LxParallax` for restrained pointer/touch-driven depth transforms.
- Added a dedicated `logixa_design_system_visual.dart` entrypoint and widget tests for material presets, blur surfaces, shadows, and reduced-motion behavior.
- Kept effects opt-in and documented performance guidance for large lists and lower-end devices.
- Clarification: these are Flutter UI compositing effects, not a real-time 3D renderer.

All notable changes to this package are documented here.



## 0.9.0

- **LX Visual Effects**: Added `LxTiltSurface` with pointer/touch-reactive perspective and directional highlight, `LxGlassSurface` for frosted-glass panels, and `LxGlow` for opt-in luminous emphasis.
- **Motion Presets**: Added `LxMotionPreset`, `LxMotionSpec`, and `LxMotionSwitcher` to standardize fast/normal/slow durations, easing curves, and keyed child transitions across application experiences.
- **Public API**: Exported visual effects from the main package barrel.
- **Tests**: Added widget smoke tests for visual surfaces and timing-scale tests for every motion preset.
- **Packaging**: Removed generated build/cache artifacts from the development archive and aligned package version metadata to `0.9.0`.
- **Compatibility note**: Runtime analysis and tests still need to be executed with the target Flutter/Dart SDK before publishing.

## 0.8.1

- **LxAdaptiveGrid Layout Optimization**: Added `equalHeightRows` parameter defaulting to `false` (using `CrossAxisAlignment.start`) to eliminate unconstrained `IntrinsicHeight` layout assertion errors when children contain shrinkwrapped scrollables or dynamic flex views.
- **Map Overlay & Trip Timeline Widgets**: Added `LxMapOverlayCard` for floating 3D contextual map panels and `LxTripTimeline` / `LxTripTimelineNode` for tracking ride and delivery milestones.
- **Highlight & Glow Control System (`enableHighlight`, `setHighlight`)**: Added global toggle for luminous accent glows, top-rim light gradients, and nav shadows across `LxTokens`, `LxThemeController`, `LxCard`, `LxPageHeader`, and controls.
- **Enterprise Table Layout & Width Auto-Scaling**: Fixed RTL table column stretching and `stickyLeadingColumns` horizontal scroll bounds, ensuring full-width coverage without empty side margins.
- **Enhanced Receipt Card (`LxReceiptCard`)**: Added support for logo widgets/assets, car type, phone number, loyalty reward points indicators, and styled thermal line-item headers.
- **Responsive Pagination Bounds**: Fixed `LxPagination` summary/button wrapping layout to prevent tight container overflow assertions.
- **Bar Chart Custom Painting (`LxBarChart`)**: Refactored bar chart animation to use `CustomPainter` (`_BarPainter`) to eliminate layout boundary rebuild conflicts inside nested flex constraints.


## 0.7.1

- **Publisher & Author Attribution**: Updated package metadata, description, and README documentation to credit the author **Logixa Digital Systems** and lead architect **Eng. Mostafa Mousa (أبو رحيم / Abu Raheem)**.
- **Documentation & Links Verification**: Verified pub.dev compatibility, score guidelines, and package publishing checklist.


## 0.7.0

- **Form Scope & Validation System (`LxFormScope`, `LxFormController`, `LxFormValidators`)**: Added a reactive form management suite with `LxFormController` for values, field errors, touched states, dirty tracking, and batch validation, along with prebuilt `LxFormValidators` (`required`, `email`, `minLength`, `maxLength`, `numeric`, `phone`, `compose`).
- **High-Contrast Accessibility Presets (`LxPalette.highContrastLight()`, `LxPalette.highContrastDark()`)**: Added WCAG AAA high-contrast light and dark palette presets to enhance visual accessibility for low-vision users.
- **Theme Controller Accessibility Toggles**: Added `highContrast` state, `setHighContrast(bool)`, and `toggleHighContrast()` to `LxThemeController` and `LxTokens`.
- **Expanded Test Suite**: Added `test/form_and_high_contrast_test.dart` increasing test coverage to 57/57 passing unit and widget tests.


## 0.6.0

- **Dart Format Compliance**: Formatted codebase via `dart format .` to satisfy official pub.dev / pana analyzer checks and restore maximum pub points (160/160 points).
- **TextStyle Caching & Memoization**: Optimized `LxFonts.resolve(...)` with static result caching to eliminate redundant `GoogleFonts.getFont(...)` calls during fast scrolling and component re-renders.
- **Haptic Feedback Integration**: Added `enableHaptics` token to `LxTokens` and `LxThemeController` (`toggleHaptics()`, `setHaptics()`). Integrated `HapticFeedback` light impact / selection clicks into 3D interactive controls (`LxButton`, `LxIconButton`, `LxCard`, `LxSwitch`, `LxCheckboxTile`).
- **Sticky Columns Support (`stickyLeadingColumns`)**: Added support in `LxEnterpriseTable` for pinning leading column(s) during horizontal scrolling with elevated directional borders.
- **New Unit & Widget Tests**: Added `test/haptics_and_sticky_table_test.dart` for verifying font caching, haptics control, and sticky table rendering.


## 0.5.1

- **Modular Sub-Package Exports**: Added modular barrel files (`logixa_design_system_tokens.dart`, `logixa_design_system_chat.dart`, `logixa_design_system_tables.dart`, `logixa_design_system_charts.dart`) for fine-grained imports.
- **Theme Storage Adapter (`LxThemeStorageAdapter`)**: Added interface and automatic storage persistence/restoration in `LxThemeController`.
- **Data Table Export Adapter (`LxTableExportAdapter`)**: Added interface for CSV/PDF export actions in `LxEnterpriseTable`.
- **Visual & Layout Regression Tests**: Added `test/golden_snapshots_test.dart` for testing 3D visual depth, light/dark palettes, and storage adapter persistence.
- **Web Demo Deployment Guide**: Added `doc/WEB_DEMO.md` for building and deploying the interactive showcase to Vercel and GitHub Pages.


## 0.5.0

- **100% Green Test Suite**: Resolved toast overlay state update during loading-to-success transitions with key stability and reactive overlay host notifications.
- **Brand-Aware Dark Palette Generator (`LxPalette.darkFrom(base)`)**: Added factory constructor to derive custom dark themes while preserving brand primary and accent colors.
- **Complete Documentation Suite**: Added `doc/DESIGN_SYSTEM_GAPS.md`, `doc/PUBLISHING.md`, `doc/COMPATIBILITY.md`, and `doc/ACCESSIBILITY.md`.
- **Popover & Dropdown Hardening**: Safe focus restoration on dismiss, keyboard activation (Enter, Space, Arrow keys), direction-aware alignment, and exact trigger-width matching.
- **Centralized Foundation Tokens**: Added `LxFoundationTokens` for radius, elevation, borders, focus, density, and motion tokens integrated with `LxTokens`.
- **SDK Upgrade**: Updated Dart SDK constraint to `^3.13.0` and Flutter to `>=3.24.0` to support `google_fonts: ^9.0.0`.


- Fixed the popover available-height type so `BoxConstraints.maxHeight` always
  receives a `double`, addressing the compilation error reported by the local
  Flutter analyzer and test runner.
- Added safe focus restoration when a popover is dismissed, provided the
  previously focused node is still mounted and focusable.
- Added keyboard activation (Enter, Space, Arrow Down) and explicit expanded
  button semantics to single- and multi-select dropdown triggers.
- Exposed selected/checked state for dropdown and multi-select options to the
  semantics tree.
- Deduplicated multi-select values and added an explicit no-results state.
- Added widget tests for focus restoration and keyboard activation.
- Fixed the pagination conditional block lint, clamped invalid page indices,
  and made previous/next chevrons RTL/LTR-aware.
- Added an implementation-status matrix documenting remaining release work.


## 0.4.2-dev.3 (unpublished)

- Removed redundant numeric conversions reported by `noop_primitive_operations`
  in the popover positioning calculations.
- Corrected the compact popover width test to measure the decorated surface,
  including its border, rather than the inset content child.
- Added a frame pump to the toast update test before asserting overlay content.
- Disabled runtime Google Fonts fetching in widget-test themes so isolated CI runs
  do not emit missing Cairo asset errors; font-family selection remains covered.
- Renamed `docs/` to `doc/` and updated documentation links to satisfy the
  pub package layout convention.

## 0.4.2-dev.2 (unpublished)

- Aligned the example application's Dart SDK constraint with the package minimum.
- Added automated Flutter analysis, test, example, and publish dry-run workflow.
- Added release, compatibility, and accessibility documentation.
- Corrected README release status and documented centralized foundation tokens.
- Continued hardening the popover/dropdown release checks without changing the
  stable `0.4.1` API baseline.

## 0.5.0-dev.1

- Bumped minimum SDK to `^3.13.0` and Flutter to `>=3.47.0` to support `google_fonts: ^9.0.0` and new widget features.
- Fixed toast update mechanism: replaced in-place mutation with new instance creation + UniqueKey for reliable rebuilds.
- Fixed analyzer: resolved `cascade_invocations` info in `test/overlay_entry_controller_test.dart`.
- Fixed test timing: increased pump duration in `test/capture_loading_and_layouts_test.dart` from 50ms to 260ms.
- Added implementation roadmap: `doc/ROADMAP.md` with component status matrix and release gates.
- Added brand-aware dark palette planning: `LxPalette.darkFrom()` for client-specific dark themes (pending 0.5.1).
- Improved popover RTL alignment: `LxPopoverAlignment` now handles `matchTriggerWidth` and centered alignment.
- Enhanced `LxPillSelect` alignment in RTL tables via `LxActionMenu` popover width adjustments.
- Added `LxFoundationTokens` for centralized foundation scales (radius, borders, elevation, focus, motion, layers).
- Added accessibility improvements: focus restoration on dismiss, keyboard activation semantics.
- Added domain suites: Chat, Delivery/Maps, Store/Markets, Charts with optional imports.
- Theme persistence and window controls remain host-app owned (intentionally zero external deps).

## 0.4.1

- Published the popover alignment and compact trigger-width behavior documented
  in the 0.4.1 release notes on pub.dev.
- Added logical `start`, `center`, and `end` alignment for anchored popovers,
  including RTL/LTR-aware placement.
- Added optional exact trigger-width matching for compact selectors and action
  menus while preserving the default sizing behavior for existing menus.

## 0.4.0

- **Stacked Animated 3D Toast System (`LxToast` & `showLxToast`)**: Rebuilt `showLxToast` with an adaptive overlay stack (`LxToastPosition.auto`, `topStart`, `topCenter`, `topEnd`, `bottomStart`, `bottomCenter`, `bottomEnd`), entrance/exit slide+fade+scale motion, countdown progress bar, hover-to-pause on desktop, swipe-to-dismiss, `LxToastTone.loading`, and `LxToastHandle` (`update` / `dismiss`).
- **Desktop Context Menu, Searchable Picker, Cashier PIN & Receipt Card**: Added `LxContextMenuRegion<T>` (right-click & long-press), `showLxPickerSheet<T>`, `LxPinPad`, and `LxReceiptCard` (with built-in PNG screenshot share for WhatsApp).
- **Complete Loading & Async States**: Added `LxLoader` (`spinner`, `pulseDots`, `ring3D`, `linear`), `LxPageLoader`, `LxSkeletonList`, `LxSkeletonTable`, `LxSkeletonGrid`, `LxAsyncStateBuilder<T>`, `LxErrorState`, and `LxOfflineBanner`.
- **Screenshot Capture & WhatsApp Share + Signature Pad**: Added pure-Flutter `LxCaptureController`, `LxCaptureArea`, `showLxScreenshotShareSheet` (high-DPI PNG capture with WhatsApp, system share, save, and print callbacks), `LxSignaturePad`, and `LxSignatureController`.
- **Page Templates, Mobile & Universal Controls**: Added `LxAuthLayout` (`LxAuthHighlight`), `LxFormSection`, `LxListTile`, `LxDividerLabel`, `LxStickyFooterBar`, `LxImage` (network/asset/memory with skeleton & error fallback), `LxAvatarGroup`, `LxSpeedDial`, `showLxPromptDialog`, and `LxToastPosition` (`bottomCenter`, `topCenter`, `topEnd`).
- **3D Popover Engine (`LxPopover`)**: Replaced overlapping native `PopupMenuButton` placements across `LxActionMenu<T>`, `LxPillSelect<T>`, `LxColumnPicker`, and `LxNotificationMenu` so every dropdown/menu opens cleanly **below** its trigger with viewport clamping, active pill highlights, and Escape/outside-tap dismissal.
- **Professional `LxDropdown<T>` & `LxMultiSelectDropdown<T>`**: Rebuilt `LxDropdown<T>` as a custom 3D floating popover inside `FormField<T>` with smooth animation, soft active pill highlight, optional search bar (`searchable: true`), `itemSubtitle`, `itemIcon`, `clearable`, and `requiredField`, plus added `LxMultiSelectDropdown<T>` with checkboxes and select-all/clear-all.
- **Multi-Toggle `LxColumnPicker`**: Column visibility popover now stays open while toggling multiple columns at once.
- **Optional Navbar Avatar Dropdown**: Added `userMenuItems`, `onUserMenuSelected`, `userMenuHeader`, and `userImageProvider` to `LxNavbar` and `LxShell` so the avatar can either open a 3D account dropdown or act as a simple button/display.
- **Additional Universal Controls**: Added `LxNumberStepperField`, `LxSliderField`, and standalone `LxBreadcrumbs`.
- **Unified Typography Widget (`LxText`)**: Added `LxText` with `LxTextVariant` (`display`, `heading`, `subheading`, `body`, `caption`, `label`, `button`, `number`, `onDark`), `LxTextTone` semantic colors, named convenience constructors, `LxText.rich(...)`, `selectable`, `tabularFigures`, `ltr`, and `gradient` text support.
- **Google Fonts Integration (`LxFonts` & `LxFontPreset`)**: Added `google_fonts` support integrated directly into `LxTokens`, `LxTheme.build`, `LxThemeController`, and `LxText` with curated Arabic/English presets (`Cairo`, `Tajawal`, `Almarai`, `IBM Plex Sans Arabic`, `Changa`, `Noto Sans Arabic`, `Alexandria`, `Inter`, `Poppins`, `Plus Jakarta Sans`, `Roboto`), safe fallback to local/system fonts, and `LxFonts.configure(allowRuntimeFetching: ...)` for offline terminals.

## 0.3.0

- **Unified Spacing & Density Tokens**: Added `LxDensity` (`compact`, `comfortable`, `spacious`), `LxSpacing`, and `LxGap` (`xs`, `sm`, `md`, `lg`, `xl`, `xxl`) integrated into `LxTokens` and `LxThemeController`.
- **Accessibility & Edge-Case Hardening**: Added `Semantics` metadata on `LxButton`, `LxIconButton`, and `LxSwitch`, responsive `Wrap` in `LxEnterpriseTable` bulk actions, reactive `LxDropdown` key updates, async `LxAutocompleteField` overlay refreshes, and `showWindowBarOnMobile` on `LxShell`.
- **Theme Controller Encapsulation & API Polish**: Encapsulated `lightPalette` and `darkPalette` in `LxThemeController` behind getters/setters that automatically invoke `notifyListeners()`, and removed unused `dynamic palette` helper fields across internal widgets.
- **Feedback, Accordion & Clipboard Utilities**: Added `LxAlertBanner` (`info`, `success`, `warning`, `danger`), `LxLoadingOverlay`, `LxCopyBadge`, and `LxExpansionCard`.
- **Charts, Store & Chat Enhancements**: Added `LxDonutChart` (`LxDonutSegment`), `LxSparkline`, `LxCategoryChipBar<T>`, `LxQuickReplies`, and `LxCountdownBadge`.

## 0.2.0

- **Dynamic 3D Light & Shadow Engine**: Upgraded `LxPalette` (`LxPalette.dark()`, `surfaceElevated`, `surfaceSubtle`, `surface3DGradient`, `glassColor`, `rimLightColor`), `LxTokens` (`depth3D`, `enableMotion`, `motionCurve`, `surfaceStyle`, `textDirection`, `pressedShadows`, `floatingShadows`, `windowShadows`, `navGlowShadows`), `LxTheme.build(tokens)`, and `LxThemeController` / `LxThemeScope`.
- **Dynamic Sidebar, Command Palette & Navigation**: Added `LxSidebarStyle.accordionCards` (card-grouped collapsible sections, vertical guide lines, expand-all/collapse-all, bottom user card), pinned/unpinned + hover-peek mode on `LxSidebar` & `LxShell`, `LxWindowBar`, `LxNavbar`, `LxBottomNavBar`, `LxTabs`, `LxSegmentedControl<T>`, `showLxCommandPalette` (`LxCommandTrigger`), and `LxNotificationMenu`.
- **Full Input States & Enterprise Grid**: Upgraded `LxInput` (variants, sizes, states, shortcut badge, clear button, counter, password toggle), plus `LxEnterpriseTable<T>` (sorting, row selection, bulk actions, column picker, density toggle, pagination, auto mobile cards), `LxAutocompleteField<T>`, `LxCurrencyInput`, `LxPhoneInput`, `LxTimePickerField`, `LxRangeSliderField`, `LxFileUploadZone`, `LxAttachmentCard`, `LxOtpInput`, `LxTagInput`, `LxRadioGroup<T>`, `LxActionMenu<T>`, `LxPillSelect<T>`, `LxColumnPicker`, and `LxBarcodePill`.
- **Chat & Messaging Suite**: `LxChatBubble`, `LxChatComposer`, `LxConversationTile`, `LxTypingIndicator`, `LxChatDateDivider`, `LxVoiceMessageBubble`, and `LxChatFileAttachment`.
- **Delivery & Maps Suite**: `LxMapOverlayScaffold`, `LxMapControlsDock`, `LxMapLegendPill`, `LxMapStatusBanner`, `LxDeliveryTimeline`, `LxDriverCard`.
- **Store, Marketing & Charts Suite**: `LxProductCard`, `LxQuantityStepper`, `LxRatingStars`, `LxPromoBanner`, `LxCouponCard`, `LxCartSummaryCard`, `LxCheckoutStepper`, `LxLineChart`, `LxBarChart`, and `LxStatCard(accentEdge: true)`.

## 0.1.0

- Initial release: `LxTokens` ThemeExtension and `LxPalette` brand tokens.
- Reusable RTL widgets: card, button, input, dropdown, search bar, stat card,
  page/section headers, status chip, data table, empty state, confirm dialog,
  entrance animation, brand mark and desktop shell.
- Compatible with Dart `^3.12.2` and Flutter `>=3.24.0`; `very_good_analysis` clean.

## 0.4.1-dev.1 (unpublished)

- **Popover alignment controls**: Added `LxPopoverAlignment.start`, `center`, and `end` with direction-aware RTL/LTR behavior.
- **Exact trigger-width matching**: `LxPopover(matchTriggerWidth: true)` no longer applies the unrelated 120px minimum width, allowing compact controls to keep their actual width.
- **Pill selector positioning**: `LxPillSelect` now defaults to a centered popover that matches the trigger width; both behaviors remain configurable.
- **Action menu positioning**: Added opt-in trigger-width matching and alignment configuration to `LxActionMenu`.
- **Engineering documentation**: Added a design-system gap audit and a phased completion roadmap.

## 0.4.1-dev.3

- Added centralized semantic feedback and interaction color roles.
- Exposed semantic colors through `LxTokens.semanticColors` without changing
  existing palette constructors or legacy color fields.
- Mapped semantic info, error, outline, surface tint, and scrim roles into the
  Material `ColorScheme` built by `LxTheme`.
- Updated input status colors and focus/error border widths to consume tokens.
- Added semantic token tests and documentation.

## 0.4.1-dev.4 - Foundation and dropdown hardening

- Root-overlay placement prevents dropdowns and column menus from being clipped
  by nested page/table overlays.
- Popovers now calculate available space above and below the trigger and flip
  upward when needed, without forcing an unsafe 120px minimum height.
- Added semantic high-contrast state variants and WCAG contrast helpers.
- Applied density-based control heights and semantic focus/selection/hover colors
  to single- and multi-select dropdowns.
- Reduced-motion settings now suppress popover and option animations.
- Fixed import/export ordering and the reported package-import/comment-reference
  lint issues.

## 0.4.2-dev.1

- Fixed missing `LxDensity` import in dropdown widgets.
- Replaced brittle `AnimatedContainer.height` widget-property assertions with rendered-size assertions.
- Cleaned `prefer_int_literals` and no-op conversion lint findings in popover viewport calculations.
- Preserved floating overlay width matching, RTL-aware alignment, viewport clamping, and keyboard-safe placement.
- Updated installation guidance to the published stable baseline `^0.4.1`.

## Unreleased — Toast lifecycle hardening

- Keep each toast widget state stable while updating its title, message, tone,
  and dismissibility. This avoids tearing down the entry animation state during
  a loading-to-success transition.
- Reconfigure the toast timeout when its duration or tone changes, and preserve
  hover-paused timeout behavior when an update arrives.
- Remove the duplicated top-level `docs/` tree; `doc/` is the canonical package
  documentation directory used by Pub.

## 0.18.0-dev.5 - Complete Flutter Token Interchange

- Added full `LxTokens` JSON import/export for palette, theme configuration,
  and all foundation token groups.
- Added round-trip coverage for typography settings, motion configuration,
  density, surface style, text direction, accessibility flags, and foundation
  scales.
- Added explicit rejection for custom animation curves that cannot be
  represented portably without loss.
- Exported the adapter from both public package entrypoints.
