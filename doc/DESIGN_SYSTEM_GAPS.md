# Design System Gap Audit

This document distinguishes implemented capabilities from planned work. It avoids
claiming that visual UI effects are equivalent to a full 3D rendering engine.

## Implemented foundation

- Brand palettes, light/dark and high-contrast treatments.
- Centralized radius, border, elevation, focus, motion, layer and control tokens.
- Density, spacing, typography and responsive layout primitives.
- RTL/LTR-aware navigation, overlays, inputs, tables and domain widgets.
- Form state and validation helpers.

## Visual and motion capabilities

| Capability | Current implementation | Remaining work |
|---|---|---|
| Entrance motion | `LxEntrance` | Stagger orchestration and route transition recipes |
| Animated values | `LxAnimatedCounter` | Additional reusable chart and state transitions |
| Perspective UI | `LxTiltSurface` | More device/browser profiling and golden coverage |
| Directional light | Pointer-position radial highlight in `LxTiltSurface` | Shared lighting/material tokens |
| Frosted glass | `LxGlassSurface` | Performance presets and platform-specific fallbacks |
| Glow | `LxGlow` | Theme-aware semantic glow recipes |
| Motion personalities | `LxMotionPreset` / `LxMotionSpec` | Integrate presets into existing animation widgets consistently |
| True 3D rendering | Not provided | Requires a separate renderer/scene integration; not part of the lightweight core |

## High-value component gaps

- ~~Calendar and scheduling patterns.~~ Delivered: `LxCalendar`, `LxScheduler` (0.17.0-dev.15).
- ~~Kanban and hierarchical tree views.~~ Delivered in 0.14.0: `LxKanbanBoard`, `LxTreeView<T>`.
- ~~Advanced chart families (area, scatter, radar, heatmap and funnel).~~ Delivered: `LxAreaChart`, `LxScatterChart`, `LxRadarChart`, `LxHeatmap`, `LxFunnelChart`, `LxGaugeChart`, `LxFinancialChart` (0.17.0-dev.15).
- ~~Workflow builder and timeline patterns.~~ Delivered: `LxAuditTimeline`, `LxActivityFeed` (0.17.0-dev.15), `LxTimelineEditor` and `LxWorkflowBuilder` (0.17.0).
- ~~More complete onboarding, subscription and permission-management templates.~~ Delivered: `LxOnboardingCarousel`, `LxWizard`, `LxSubscriptionCards`, `LxPermissionPrompt`, `LxSettingsLayout`, `LxProfileLayout` (0.17.0-dev.15).
- ~~Rich-text editing and media-player adapters.~~ Delivered: `LxMarkdown` / `LxMarkdownEditor`, `LxAudioWaveform` / `LxVideoSurface` (0.17.0).
- ~~Advanced filters, timeline editor, color picker, file manager and location picker.~~ Delivered: `LxAdvancedFilterBuilder` / `LxFilterFacet`, `LxColorPicker` / `LxGradientEditor`, `LxTimelineEditor`, `LxFileManager`, `LxLocationPicker` (0.17.0).
- Still open: true 3D scene rendering.

These should be added as optional, composable modules rather than forcing every
application to depend on all domain-specific features.

## Quality and release gaps

- Expand golden tests across themes, density, directionality and accessibility modes.
- Test animation lifecycle, pointer exit, nested scrolling and reduced-motion behavior.
- Benchmark blur and layered shadows on low-end devices.
- Verify the minimum Flutter/Dart SDK pair using an actual supported toolchain.
- Keep README, changelog, roadmap and compatibility metadata synchronized.


## Delivered in 0.11.0

- `LxThemeStudio` now provides an optional live theme control surface.
- Brand presets, light/dark mode, 3D depth, surface style, motion, haptics, high contrast, density, radius, font family, and text direction can be changed at runtime.
- High-contrast mode restores the user's previous brand palettes when disabled.
- Remaining theme tooling: custom color picker, theme JSON import/export, named preset persistence, and a full component playground.


## Delivered in 0.12.0

- Added an example-only interactive component playground for foundational
  button, card, input, switch, and badge widgets.
- Added live property controls and copyable usage snippets.
- Remaining gap: this is an initial catalog slice, not yet a complete searchable
  catalog of every public widget and every state/variant.


## Delivered in 0.13.0

- Added a searchable, category-filtered component-family explorer to the example app.
- Added source-file references and usage starting points for the catalog entries.
- The catalog is intentionally example-only; live previews for every component, generated API metadata, and theme/state screenshot capture remain future work.


## Delivered in 0.14.0

- Kanban workflow lanes with drag-and-drop movement callbacks; application state remains parent-owned.
- Generic expandable tree view with typed node values and selection callbacks.
- Calendar/scheduler, rich-text adapter and additional advanced chart families remain future work.
- Runtime validation still requires the declared Flutter/Dart SDK.


## Delivered in 0.15.0

- Added page route choreography and scroll-aware reveal primitives.
- Added a reusable staggered sequence layout.
- Remaining motion work: golden coverage, route/scroll performance profiling and behavior review across RTL/LTR and reduced-motion settings.


## Delivered in 0.16.0

- Custom HSV color editing for primary/accent brand colors in Theme Studio.
- Versioned JSON import/export for complete theme settings and both palettes.
- Optional complete-profile persistence adapter contract; backend remains host-app supplied.
- Imported profiles are validated before controller mutation.

## Remaining before 1.0.0

- Full per-widget live preview coverage and generated component metadata.
- Framework-neutral token schema and independent React/Next.js package.
- Calendar/scheduler, rich-text adapter and remaining advanced chart families.
- Full golden/accessibility/performance matrix and actual SDK/platform compatibility runs.
- API freeze, migration policy, package dry-run and downstream release-candidate validation.
