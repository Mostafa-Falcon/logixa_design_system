# Release Status — Logixa Design System 1.4.2

**Status: release.** `1.4.2` is a patch on the `1.4.0` line. It serializes
theme preference persistence per storage slot, restructures `LxSidebar` for the
compact/expanded layouts, tightens `LxShell` route matching and `LxButton` label
alignment, and regenerates the golden baselines. No breaking API changes.

## Current package versions

- Flutter package: `logixa_design_system` `1.4.2`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What shipped in 1.4.0 (carried in 1.4.2)

- **Theme persistence is race-free and validated.** `loadFromStorage()` and
  `loadProfile()` capture a generation counter, await every adapter read and
  discard stale results; controller mutations and `_persist()` bump the
  generation so an older in-flight read can never overwrite newer state, and
  no notification fires after `dispose()`. `importThemeJson()` rejects
  unknown keys, validates `fontFamily`, and falls back to the
  pre-high-contrast palette.
- **Form validation contracts.** `LxFormValidators` adds `integer`,
  `decimal`, `positive`, `negative`, `range` and `currency`, and fixes
  `email` and `numeric`. `LxFormController` deep-compares values for
  `isDirty`, runs async validators with per-field tokens (stale results are
  dropped), exposes `isValidating` / `isFieldValidating()` /
  `validateAsync()`, and cancels in-flight validation on `reset()`.
- **Overlay, focus and keyboard policy.** `LxOverlayEntryController` owns
  focus restoration (never steals focus the user moved elsewhere).
  `LxPopover` re-anchors on rotation without duplicate `onOpenChanged`.
  `LxDropdown` gains `disabledItems` with full keyboard support; `LxTabs`
  and `LxRadioGroup` are keyboard operable (RTL-mirrored arrows, Home/End,
  Space/Enter).
- **Reduced motion toggles live.** `LxEntrance` cancels pending delays and
  snaps when `MediaQuery.disableAnimations` turns on, and re-schedules when
  it turns off.
- **Shell route matching.** `LxShell`, `LxSidebar` and `LxBottomNavBar`
  share `normalizeLxRoute` / `lxRouteMatches` / `matchLxRouteEntry`; nested
  routes highlight correctly without prefix collisions.
- **Enterprise table server contracts.** `LxEnterpriseTable<T>` gains
  `dataMode: LxTableDataMode.server`, `LxTableQuery` (search, sort, page,
  page size) via `onQueryChanged`, `totalCount`, `error` + `onRetry`,
  `hasMore` + `onLoadMore` + `loadingMore`, controlled `selectedItems` /
  `onSelectionChanged` / `selectionKey` (selection survives paging and
  refresh) and controlled `controlledVisibleColumns` /
  `onVisibleColumnsChanged`. Client mode stays the default and unchanged.
- **Tests.** 49 new tests in six files (theme persistence races, form
  contracts, keyboard matrix, overlay focus/resize, reduced-motion toggle,
  enterprise table contracts).

## Added in 1.4.2

- **Theme persistence queue lifecycle.** `LxThemeController` serializes theme
  preference writes per storage slot so concurrent `save`/`load` calls cannot
  interleave, and finishes the queue cleanly on `dispose()`.
  `test/theme_persistence_race_test.dart` covers the race.
- **Sidebar and shell refinements.** `LxSidebar` has a restructured
  compact/expanded layout, `LxShell` route matching is stricter, and
  `LxButton` label alignment is consistent across sizes.
- **Goldens and tests.** Golden baselines regenerated after the widget
  refinements; `test/navigation_shell_test.dart` and new general-widget tests
  cover the behaviour.
- **Release workflow.** `dart-lang/setup-dart@v1` runs before the Flutter
  action so the publish job authenticates with a short-lived OIDC token
  instead of blocking on the interactive browser login.

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package) | clean |
| Package tests | **435/435** passing |
| `scripts/validate_release.py` | **39/39** checks passed |
| Public API snapshot | regenerated, additive only (no removals) |

The 1.0 API surface is unchanged; 1.4.1 is additive relative to 1.3.8 and
identical in API to 1.4.0.
