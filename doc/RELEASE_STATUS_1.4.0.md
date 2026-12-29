# Release Status — Logixa Design System 1.4.0

**Status: release.** `1.4.0` is a quality-stabilization minor release on the
1.3 line. It closes the P0/P1 gaps from the 1.3.8 review: theme persistence
races and validation, form validator/dirty/async contracts, overlay and focus
policy, the keyboard navigation matrix, live reduced-motion toggling, shell
route matching and enterprise table server-side contracts. No new components
and no breaking API changes.

## Current package versions

- Flutter package: `logixa_design_system` `1.4.0`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What ships in 1.4.0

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

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package) | clean |
| Package tests | **427/427** passing |
| `scripts/validate_release.py` | **39/39** checks passed |
| Public API snapshot | regenerated, additive only (no removals) |

The 1.0 API surface is unchanged; 1.4.0 is additive relative to 1.3.8.
