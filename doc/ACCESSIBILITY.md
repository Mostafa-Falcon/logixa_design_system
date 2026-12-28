# Accessibility & Inclusivity Guidance

`logixa_design_system` is built with accessibility (a11y) as a first-class priority for desktop, mobile, and web.

## Key Features

1. **High Contrast Support**:
   - `highContrast: true` on `LxTokens` boosts border emphasis and state contrasts.
   - Built-in color contrast helpers ensure readable text on 3D surfaces.

2. **Reduced Motion**:
   - `enableMotion: false` on `LxTokens` instantly disables entrance animations, modal transitions, and popover slides for users with visual sensitivity.

3. **Screen Readers & Semantics**:
   - Explicit `Semantics` labels on interactive buttons, switches, checkboxes, and dropdown items.
   - `LxText` supports `selectable: true` for full text selection and screen reader compatibility.

4. **Keyboard & Focus Management**:
   - Accessible focus indicators via `LxFoundationTokens.focus`.
   - Popovers and dropdown menus support `Enter`, `Space`, `Arrow Up/Down`, and `Escape` keys with focus restoration upon dismissal.

5. **Visual effects and reduced motion**:
   - `LxTiltSurface` reads the design-system motion setting and platform
     reduced-motion preference, removing its animated transform transition when
     motion is disabled.
   - Glass blur and static glow are decorative effects. Keep text contrast
     independent of the blur/glow treatment and provide a non-blurred surface
     alternative where rendering cost or platform support is a concern.
   - Perspective effects observe pointer/touch movement without taking over the
     gesture arena, preserving nested scroll and control interaction.


## Custom control semantics added in 0.17.0-dev.10

- `LxCheckbox` exposes checked/mixed state, enabled state, and an accessibility tap action.
- `LxSwitch` exposes its toggled state and an accessibility tap action.
- `LxRadioGroup` options expose mutually-exclusive checked/selected state and an activation action.
- `LxSegmentedControl` options expose their label, button role, selected state, and activation action.
- `LxTabs` options expose a tab label (including an optional badge), button role, selected state, and activation action.

These semantics improve assistive-technology discoverability and activation. They do not establish full keyboard navigation, focus-order, contrast, target-size, or platform screen-reader conformance; those audits remain open and must be executed on supported Flutter targets.


See [ACCESSIBILITY_MATRIX.md](ACCESSIBILITY_MATRIX.md) for the control-by-control implementation evidence and remaining audit work.
