# Release Status — Logixa Design System 1.3.6

**Status: release.** `1.3.6` restores row taps on the desktop data grid after
the `1.3.4` virtualization rewrite, and keeps the `1.3.5` single-line table
contract intact. No new components and no breaking API changes.

## Current package versions

- Flutter package: `logixa_design_system` `1.3.6`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What ships in 1.3.6

- **`LxVirtualTable.onRowTap`.** The virtualized table accepts an optional
  `onRowTap` callback that receives the tapped row index. When it is set,
  every body row becomes an interactive target: pointer cursor, a subtle
  hover tint and a pressed tint drawn in an overlay so the fixed row height
  never shifts. Nested interactive cells (checkboxes, action menus, buttons)
  keep their own tap first; the row handler only fires when the tap reaches
  the row itself.
- **`LxEnterpriseTable` desktop taps.** The grid now passes `onRowTap` to all
  three desktop segments — the plain grid, the sticky leading-column table and
  the scrollable sticky segment — so a tap on any cell reports the row again.
  This restores the `DataTable.onSelectChanged` behavior that the `1.3.4`
  virtualization rewrite had dropped from the desktop path (the mobile card
  path was still wired).
- **Tests.** 5 new widget tests in `test/virtual_table_advanced_test.dart`
  cover a row tap reporting its index, no pointer handler when `onRowTap` is
  null, nested controls winning the tap, and the desktop and sticky-column
  grids of `LxEnterpriseTable`.

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package) | clean |
| Package tests | **374/374** passing (369 previous + 5 new) |
| `scripts/validate_release.py` | **39/39** checks passed |
| Public API snapshot | unchanged (no public surface change) |

The 1.0 API surface is unchanged; 1.3.6 is additive relative to 1.3.5.
