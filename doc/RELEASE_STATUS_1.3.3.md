# Release Status — Logixa Design System 1.3.3

**Status: release.** `1.3.3` is the keyboard-accessibility and token-hardening
release of the `1.3.0` line. It ships no new components and no breaking API
changes; every change is additive or a bug fix.

## Current package versions

- Flutter package: `logixa_design_system` `1.3.3`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What ships in 1.3.3

- **`LxDropdown` form identity.** The inner `FormField` keeps a stable key
  across value changes, so a valid selection clears the validation error
  instead of the field being rebuilt and losing its state.
- **WAI-ARIA listbox keyboard navigation.** `LxDropdown` and
  `LxMultiSelectDropdown` now own a real focus node and handle ArrowUp/Down
  (with wrap-around), Home/End, Enter/Space and Escape, with an active-option
  highlight — matching the ARIA Authoring Practices listbox pattern.
- **`LxPopover` focus and motion.** Focus moves into the overlay scope when
  the popover opens, so keyboard events reach menu content; the open animation
  derives from the motion tokens instead of a hard-coded duration.
- **`LxThemeController` storage errors.** Background persistence writes are
  guarded behind `onStorageError` instead of leaving unawaited futures that
  could surface as unhandled errors.
- **Unified `depth3D` bounds.** `LxTokens.minDepth3D` / `maxDepth3D` (0..1.5)
  are the single source of truth for the getter, the controller, JSON import
  and the Theme Studio slider.
- **`LxMotionContext`** — `context.lxMotionEnabled` is the single reduced-motion
  rule combining the token flag with `MediaQuery.disableAnimations`.
- **Token trace** — `lib/src/tokens/token_trace.dart` adds the token-trace
  diagnostics used by the tests and the showcase.
- **Regression tests** for every item above; the public API snapshot was
  refreshed (additive only).

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package) | clean |
| `flutter analyze --fatal-infos` (example) | clean |
| Package tests | **349/349** passing |
| `scripts/validate_release.py` | **39/39** checks passed |
| `dart pub publish --dry-run` | 0 warnings |
| `npm run build` (showcase) | success |

The 1.0 API surface is unchanged; 1.3.3 is additive relative to the published
1.3.2.
