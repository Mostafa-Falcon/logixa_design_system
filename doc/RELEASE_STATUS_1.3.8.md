# Release Status — Logixa Design System 1.3.8

**Status: release.** `1.3.8` restores a self-consistent release pipeline after
the 1.3.7 publication was blocked by the public API snapshot check, and ships
the controlled `LxDropdown` clearing fix. No new components and no breaking API
changes.

## Current package versions

- Flutter package: `logixa_design_system` `1.3.8`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What ships in 1.3.8

- **Public API snapshot is self-consistent again.** The snapshot generator only
  matched non-generic function declarations, so `lxTraceAsync<T>`,
  `showLxAdaptiveSheet<T>` and `showLxPickerSheet<T>` were written into the
  baseline without ever being detected on the next run. The function regex now
  accepts an optional `<...>` type-parameter clause and the snapshot was
  regenerated (16 additive entries, no removals).
- **Release status docs restored.** `doc/RELEASE_STATUS_1.3.8.md` was added and
  the README version references were refreshed, so the static release audit is
  back to 39/39 checks.
- **Controlled `LxDropdown` can be cleared again.** The field previously
  resolved its value as `widget.value ?? field.value`, so a controlled parent
  that set its state back to `null` fell through to the internal
  `FormFieldState` value and kept showing the old selection. The state now
  tracks the last externally supplied value and treats `widget.value` as
  authoritative whenever the parent passes a non-null value or changes it, so
  clearing to `null` shows the hint again. Uncontrolled usage is unchanged.
- **Validation state survives external updates.** Clearing a stale error in
  `didUpdateWidget` no longer routes through `didChange` (which could re-seed
  the field value); the error is dropped and the field rebuilds.
- **Tests.** 4 new widget tests in `test/accessibility_interaction_test.dart`
  cover the controlled clear-to-null path, the uncontrolled rebuild path, the
  clearable inline button emitting `null`, and an external value swap.

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package) | clean |
| Package tests | **378/378** passing |
| Line coverage | 83.1% (13,366/16,089) |
| `scripts/validate_release.py` | **39/39** checks passed |
| Public API snapshot | regenerated, additive only (no removals) |

The 1.0 API surface is unchanged; 1.3.8 is a patch release on the 1.3 line.
