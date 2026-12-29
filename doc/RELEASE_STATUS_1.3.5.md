# Release Status — Logixa Design System 1.3.5

**Status: release.** `1.3.5` hardens the virtualized tables shipped in `1.3.4`:
the single-line cell contract is now enforced rather than documented, and the
advanced table behaviors are covered by tests. No new components and no
breaking API changes.

## Current package versions

- Flutter package: `logixa_design_system` `1.3.5`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What ships in 1.3.5

- **Enforced single-line cells.** `LxVirtualTable` previously relied on
  `DefaultTextStyle.maxLines`, which a `Text` widget with an explicit
  `maxLines` overrides. Cells that asked for multiple lines could overflow
  the fixed 52 px row and overlap the next row. The table now rewrites a
  `Text` / `Text.rich` cell to `maxLines: 1` with `TextOverflow.ellipsis`
  before it is mounted (and clamps a raw `RichText` on its `RenderParagraph`),
  so multi-line content cannot break the row geometry. Non-text cells (icons,
  chips, checkboxes) keep their exact widget identity.
- **Advanced table behavior tests.** New `test/virtual_table_advanced_test.dart`
  covers: multi-line content clamped to one ellipsized line; a cell that wants
  a 200 px-tall layout does not change the 52 px row height; the `rowHeight`
  override (compact 42 px) is honored by the virtualized list; a 360 px
  viewport keeps `minTableWidth` and scrolls horizontally with no layout
  overflow; `LxDataTable` and `LxEnterpriseTable` fall back to mobile cards on
  narrow screens; sticky leading columns keep the pinned segment aligned with
  the scrollable columns; long text is truncated in both table widgets.
- **Documentation.** `LxVirtualTable` and `kLxTableRowHeight` document the
  virtualization limits, and the README gains a "Virtualized tables: limits
  and alternatives" section (fixed row height, single-line cells,
  small-screen scrolling, and the non-virtualized alternatives for multi-line
  or variable-height content).

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package) | clean |
| Package tests | **369/369** passing (360 previous + 9 new) |
| `scripts/validate_release.py` | **39/39** checks passed |
| Public API snapshot | unchanged (no public surface change) |

The 1.0 API surface is unchanged; 1.3.5 is additive relative to 1.3.4.
