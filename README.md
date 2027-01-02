# logixa_design_system

<!-- LOGIXA:BADGES -->
[![pub.dev](https://img.shields.io/pub/v/logixa_design_system.svg)](https://pub.dev/packages/logixa_design_system)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Dart](https://img.shields.io/badge/Dart-%5E3.13.0-0175C2?logo=dart)](https://dart.dev)
[![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.47.0-02569B?logo=flutter)](https://flutter.dev)
[![Logixa Digital Systems](https://img.shields.io/badge/Logixa-Digital%20Systems-111827?logo=github)](https://logixa-ds.vercel.app/)
<!-- /LOGIXA:BADGES -->

<!-- LOGIXA:COMPANY -->
Built and maintained by **Logixa Digital Systems** — Lead Architect: Eng. Mostafa Mousa (أبو رحيم / Abu Raheem).

A unified, brand-aware, responsive Flutter design system with optional depth and visual effects — for ERP suites, POS terminals, dashboards and mobile apps.

> [logixa-ds.vercel.app](https://logixa-ds.vercel.app/)  ·  MIT licensed  ·  Dart ^3.13.0  ·  Flutter >=3.47.0
<!-- /LOGIXA:COMPANY -->

A unified, **brand-aware, responsive Flutter design system with optional depth and visual effects** for desktop, tablet, and mobile applications — ERP suites, POS terminals, chat & support apps, delivery & maps apps, e-commerce stores, and analytics dashboards.

Current snapshot: **`1.4.2`**.

---

## Highlights

- **Tokens & runtime theming** — `LxTokens` + `LxPalette` (`standard`, `dark`, `highContrastLight`, `highContrastDark`), `LxThemeController` + `LxThemeScope` for live theme, depth, density, high-contrast, motion and RTL/LTR switching.
- **Forms & validation** — `LxFormScope` + `LxFormController` with deep dirty tracking, field errors, async validation with stale-result cancellation, and `LxFormValidators` (`required`, `email`, `minLength`, `maxLength`, `numeric`, `integer`, `decimal`, `positive`, `negative`, `range`, `currency`, `phone`, `compose`).
- **Typography & fonts** — `LxText` (`display`…`onDark`, `LxText.rich`, `selectable`, `tabularFigures`, `gradient`), `LxFonts` and `LxFontPreset`. Google Fonts runtime fetching is optional; offline apps should bundle fonts and disable runtime fetching.
- **Adaptive shells & navigation** — `LxShell`, `LxWindowBar`, `LxSidebar` (rail, pin/unpin, hover-peek, accordion cards), `LxNavbar`, `LxBottomNavBar`, `LxBreadcrumbs`, `LxTabs`, `showLxCommandPalette`, `LxNotificationMenu`; route matching helpers (`normalizeLxRoute`, `lxRouteMatches`, `matchLxRouteEntry`) keep nested paths and RTL keyboards consistent.
- **Motion & visual effects** — `LxPageRoute`, `LxStaggeredSequence`, `LxScrollReveal`, `LxShimmer`, `LxMorph`, `LxConfetti`, `LxDepthTheme`, `LxAmbientScene`, `LxMaterialSurface`, `LxParallax`, `LxTiltSurface`, `LxGlassSurface`, `LxGlow`. Every animation honors reduced motion, including live toggles.
- **Data & ERP** — `LxEnterpriseTable<T>` (client or `LxTableDataMode.server` contracts: `LxTableQuery`, server pagination, error/retry, load-more, cross-page selection, controlled column visibility), `LxDataTable`, `LxStatCard`, `LxFilterBar`, `LxAdvancedFilterBuilder`, `LxFilterFacet`, `LxKanbanBoard`, `LxTreeView<T>`, `LxWorkflowBuilder`, `LxTimelineEditor`, and ten chart families.
- **Composable page templates** — `LxDashboardPage`, `LxAuthPage` and `LxEnterpriseTablePage<T>`, each assembled from reusable parts (`LxDashboardParts.kpiRow`, `LxAuthPage.emailField`, `LxAuthPage.passwordField`) so they can be dismantled and recomposed.
- **Domain modules** — media (`LxAudioWaveform`, `LxVideoSurface`), `LxMarkdown` / `LxMarkdownEditor`, `LxColorPicker`, `LxFileManager`, `LxLocationPicker`, `LxCalendar`, `LxScheduler`, auth & security (`LxSocialLoginButtons`, `LxTwoFactorPanel`, `LxPasskeyPrompt`, `LxSessionManager`).
- **Framework agnostic** — no GetX, BLoC, GoRouter, networking or state-management dependency; integrates through callbacks and `ThemeData.extensions`.
- **Only runtime dependency** — `google_fonts` powers the optional font integration; everything else is built on the Flutter SDK.

## Installation

```yaml
dependencies:
  logixa_design_system: ^1.4.2
```

Requires Dart `^3.13.0` and Flutter `>=3.47.0`.

## Quick start

```dart
import 'package:flutter/material.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

final themeController = LxThemeController();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LxThemeScope(
      controller: themeController,
      child: AnimatedBuilder(
        animation: themeController,
        builder: (context, _) => MaterialApp(
          theme: themeController.themeData,
          home: const MyHomePage(),
        ),
      ),
    );
  }
}
```

Widgets read tokens from the nearest `LxTokens` extension, so switching the controller's palette, density, contrast or motion instantly restyles the whole tree.

## Forms and validation

```dart
final formController = LxFormController();

formController.registerField(
  'email',
  validator: LxFormValidators.email('Please enter a valid email'),
);

LxFormScope(
  notifier: formController,
  child: Column(
    children: [
      LxInput(
        label: 'Email',
        onChanged: (val) => formController.setValue('email', val),
        statusMessage: formController.getError('email'),
        status: formController.getError('email') != null
            ? LxInputStatus.error
            : LxInputStatus.normal,
      ),
      LxButton(
        label: 'Submit',
        onPressed: () {
          if (formController.validate()) {
            // formController.values holds the validated field values.
          }
        },
      ),
    ],
  ),
);
```

### Using with GetX, BLoC, or GoRouter

```dart
LxShell(
  location: currentRoute,
  entries: navEntries,
  groups: navGroups,
  brandTitle: 'Logixa',
  brandSubtitle: 'ERP Suite',
  onNavigate: (route) => Get.toNamed(route), // or context.go(route)
  child: currentBody,
);
```

## Tokens, theming and accessibility

`LxTokens` exposes centralized foundation scales through `foundation` (radius, borders, elevation, focus, motion, layers and control sizes), semantic feedback colors through `semanticColors`, high-contrast presets via `LxPalette.highContrastLight()` / `LxPalette.highContrastDark()`, and density through `LxDensity`.

```dart
final tokens = LxTokens.of(context);
final menuRadius = tokens.foundation.radius.md;
final controlHeight = tokens.foundation.controls.medium;
final successColor = tokens.semanticColors.success;
```

- `enableMotion: false` — or the platform's reduced-motion setting — suppresses design-system animations.
- `highContrast: true` (or `themeController.setHighContrast(true)`) activates WCAG AAA high-contrast light and dark palettes.
- Interactive widgets (`LxButton`, `LxSwitch`, `LxCheckbox`, `LxRadioGroup`, `LxTabs`, `LxSegmentedControl`, `LxBadge`, `LxStatCard`, `LxPageHeader`, …) expose semantic roles, states and actions for screen readers.

### Theme Studio

`LxThemeStudio` is an optional in-app theme editor backed by your existing `LxThemeController`: live light/dark switching, brand color presets and custom HSV editing, 3D depth and surface controls, motion and haptics, contrast, density, corner radius, font presets, Google Fonts, highlight effects, and RTL/LTR direction. It adds no persistence or state-management dependency — pass an `LxThemeStorageAdapter` (or `LxThemeProfileStorageAdapter`) when persistence is required.

```dart
final json = themeController.exportThemeJson();
themeController.importThemeJson(json); // validated before applying
```

```dart
MaterialApp(
  theme: themeController.themeData,
  home: Scaffold(
    body: SingleChildScrollView(
      child: LxThemeStudio(controller: themeController),
    ),
  ),
);
```

Expose the studio in developer/admin tools; it is not intended for every end user unless theme customization is a product feature.

## Offline typography

Google Fonts runtime fetching is enabled by the upstream `google_fonts` default when `useGoogleFonts` is enabled. For offline or restricted-network apps, disable runtime fetching and register the font files in the consuming application:

```dart
LxFonts.configure(allowRuntimeFetching: false);

final tokens = LxTokens.fallback.copyWith(
  fontFamily: 'Cairo', // Must be registered by the host app when using local fonts.
  useGoogleFonts: false,
);
```

The package does not bundle third-party font files; unregistered families fall back to the platform font.

## Guides

### Motion: transitions, scroll reveal and choreography

```dart
Navigator.of(context).push(
  LxPageRoute<void>(
    transition: LxPageTransition.fadeThrough, // fade, slideUp, slideHorizontal, scale, fadeThrough, backdrop, pageRotation
    builder: (_) => const DetailsPage(),
  ),
);

LxScrollReveal(child: const StatCard());

LxStaggeredSequence(
  direction: LxStaggerAxis.horizontal,
  spacing: 12,
  children: const [Chip(label: Text('Alpha')), Chip(label: Text('Beta'))],
);
```

### Motion: staggered entrances, animated gradient and pulse

```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => LxStaggeredEntrance(
    index: index,
    preset: LxMotionPreset.elegant,
    child: ItemTile(item: items[index]),
  ),
);

LxAnimatedGradient(
  colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
  borderRadius: BorderRadius.circular(24),
  padding: const EdgeInsets.all(24),
  child: const Text('A subtle animated hero surface'),
);

LxPulse(child: const Icon(Icons.circle, color: Colors.green));
```

`LxMotionEngine.isEnabled(context)` checks both the active `LxTokens` motion setting and the platform reduced-motion preference. Keep continuous effects limited to small decorative areas.

### Visual engine: materials, lighting and depth

```dart
LxMaterialSurface(
  preset: LxMaterialPreset.holographic, // flat, elevated, neumorphic, glass, frosted, metallic, holographic, neon
  lighting: const LxLighting(intensity: 0.18, followPointer: true),
  child: const YourContent(),
);

LxParallax(intensity: 7, child: const YourCard());

LxTiltSurface(maxTilt: 0.035, elevation: 14, child: const Text('Interactive surface'));

LxGlassSurface(blur: 12, tintOpacity: 0.78, child: const Text('Frosted panel'));
```

These are GPU-composited Flutter UI effects — not a general-purpose 3D scene renderer. `LxShadowPresets` provides `subtle`, `floating`, `dramatic` and `neumorphic` recipes. For dense lists and low-end devices, prefer `flat` or `elevated`, keep blur low, and avoid stacking large backdrop filters.

### Depth themes and design presets

```dart
// Switch the whole visual language with one token value.
final tokens = LxTokens.fallback.copyWith(designPreset: LxDesignPreset.luxury);

// Or scope a depth treatment to a subtree.
LxDepthTheme(
  preset: LxDepthPreset.holographic, // flat, soft, neumorphic, glass, floating3D, metallic, holographic, neon
  child: LxAmbientScene(
    preset: LxDepthPreset.neon,
    child: const LxStatCard(title: 'Revenue', value: r'$48,200', icon: Icons.payments_rounded),
  ),
);
```

### Universal tokens (companion JavaScript workspace)

`LxTokenDocument` provides a framework-neutral, versioned JSON token contract. It validates the schema identifier/version and recursively validates nested token values without depending on Flutter color or typography types. The `LxPalette` adapter exports and restores every required and optional color role using lossless `#AARRGGBB` values.

```dart
final document = LxTokenDocument.decode(tokenJson);
final portableJson = document.encode(pretty: true);
final paletteJson = LxPalette.standard().toTokenDocument().encode();
final restoredPalette = LxTokenDocument.decode(paletteJson).toLxPalette();
```

The JSON Schema and canonical fixture live in `doc/tokens/`. The companion workspace in `packages/` (`@logixa/design-tokens`, `@logixa/design-tokens-react`, `@logixa/token-showcase`, `1.0.0`) validates the same contract, resolves whole-value aliases, generates CSS custom properties and ships React primitives plus a Next.js showcase (production `next build` is verified locally; hosted CI run is pending push). See [Universal Tokens](doc/UNIVERSAL_TOKENS.md) and run `cd packages/logixa-design-tokens && npm test`.

## Components

The example app ships a curated **142-entry** component catalog ([`doc/COMPONENT_CATALOG.md`](doc/COMPONENT_CATALOG.md)) with generated constructor/API pages in [`doc/COMPONENT_API_REFERENCE.md`](doc/COMPONENT_API_REFERENCE.md) and per-widget reference pages under `doc/component_api/`.

| Domain | Widgets |
|---|---|
| **Tokens & Theme** | `LxPalette` (`standard`/`dark`/`highContrastLight`/`highContrastDark`), `LxTokens`, `LxTheme`, `LxThemeController`, `LxThemeScope`, `LxThemeStudio`, `LxSurfaceStyle`, `LxDensity`, `LxSpacing`, `LxGap`, `LxFonts`, `LxFontPreset` |
| **Form & Validation** | `LxFormScope`, `LxFormController`, `LxFormValidators` (`required`/`email`/`minLength`/`maxLength`/`numeric`/`phone`/`compose`) |
| **Typography** | `LxText` (`LxTextVariant`, `LxTextTone`, `LxText.rich`, `LxText.display`…`LxText.onDark`) |
| **Responsive Layout** | `LxBreakpoints`, `LxResponsive`, `LxResponsiveBuilder`, `LxAdaptiveGrid`, `LxSplitView` |
| **Shell & Navigation** | `LxShell`, `LxWindowBar`, `LxSidebar`, `LxNavbar` (optional avatar menu), `LxBottomNavBar`, `LxBreadcrumbs`, `LxTabs`, `LxSegmentedControl`, `showLxCommandPalette`, `LxCommandTrigger`, `LxNotificationMenu`, `LxPopover`, `LxContextMenuRegion`, `LxSpeedDial` |
| **Page Templates & Auth** | `LxAuthLayout`, `LxAuthPage`, `LxDashboardPage`, `LxEnterpriseTablePage<T>`, `LxFormSection`, `LxListTile`, `LxDividerLabel`, `LxStickyFooterBar`, `LxPinPad`, `LxPageHeader` |
| **3D Surfaces & Motion** | `LxCard`, `LxExpansionCard`, `LxImage`, `LxEntrance`, `LxAnimatedCounter`, `LxMotionPreset` (`luxury` preset), `LxMotionSpec`, `LxMotionSwitcher`, `LxShimmer`, `LxMorph`, `LxConfetti`, `LxDepthTheme`, `LxDepthPreset`, `LxAmbientScene`, `LxTiltSurface`, `LxGlassSurface`, `LxGlow`, `LxMaterialSurface`, `LxMaterialPreset`, `LxLighting`, `LxShadowPresets`, `LxParallax`, `LxBrandMark` |
| **Loading & Error States** | `LxLoader` (`spinner`/`pulseDots`/`ring3D`/`linear`), `LxPageLoader`, `LxSkeleton`, `LxSkeletonCard`, `LxSkeletonList`, `LxSkeletonTable`, `LxSkeletonGrid`, `LxAsyncStateBuilder<T>`, `LxErrorState`, `LxOfflineBanner`, `LxEmptyState` |
| **Screenshot & Capture** | `LxCaptureArea`, `LxCaptureController`, `showLxScreenshotShareSheet` (WhatsApp/Save/Print PNG), `LxReceiptCard`, `LxSignaturePad`, `LxSignatureController` |
| **Inputs & Menus** | `LxInput` (variants & status states), `LxDropdown<T>` (3D popover + search), `LxMultiSelectDropdown<T>`, `showLxPickerSheet<T>`, `LxAutocompleteField<T>`, `LxCurrencyInput`, `LxPhoneInput`, `LxNumberStepperField`, `LxTimePickerField`, `LxDatePickerField`, `LxDateRangeField`, `LxSliderField`, `LxRangeSliderField`, `LxOtpInput`, `LxTagInput`, `LxFileUploadZone`, `LxAttachmentCard`, `LxPillSelect<T>`, `LxActionMenu<T>`, `LxRadioGroup<T>`, `LxSearchBar`, `LxSwitch`, `LxSwitchTile`, `LxCheckboxTile` |
| **ERP, Tables & Charts** | `LxStatCard`, `LxEnterpriseTable<T>`, `LxDataTable`, `LxColumnPicker`, `LxBarcodePill`, `LxCopyBadge`, `LxPagination`, `LxFilterBar`, `LxLineChart`, `LxBarChart`, `LxDonutChart`, `LxSparkline`, `LxAreaChart`, `LxScatterChart`, `LxRadarChart`, `LxHeatmap`, `LxFunnelChart`, `LxGaugeChart`, `LxFinancialChart`, `LxStatusChip`, `LxProgressBar`, `LxInfoRow`, `LxDashedDivider`, `LxAvatar`, `LxAvatarGroup`, `LxBadge` |
| **Workflow & Structure** | `LxKanbanBoard`, `LxTreeView<T>`, `LxWorkflowBuilder` (`LxWorkflowNode`, `LxWorkflowEdge`, `LxWorkflowNodeKind`, `LxWorkflowTone`), `LxTimelineEditor` (`LxTimelineTrack`, `LxTimelineClip`) |
| **Chat & Messaging** | `LxChatBubble`, `LxChatComposer`, `LxConversationTile`, `LxTypingIndicator`, `LxChatDateDivider`, `LxVoiceMessageBubble`, `LxChatFileAttachment`, `LxQuickReplies` |
| **Delivery & Maps** | `LxMapOverlayScaffold`, `LxMapControlsDock`, `LxMapLegendPill`, `LxMapStatusBanner`, `LxDeliveryTimeline`, `LxDriverCard`, `LxLocationPicker` (`LxGeoPoint`, `LxGeofence`, `lxDistanceMeters`) |
| **Store & Marketing** | `LxProductCard`, `LxQuantityStepper`, `LxRatingStars`, `LxCategoryChipBar<T>`, `LxPromoBanner`, `LxCouponCard`, `LxCountdownBadge`, `LxCartSummaryCard`, `LxCheckoutStepper` |
| **Feedback & Modals** | `LxToast` (`showLxToast`, `LxToastHandle`, all tones & positions), `LxAlertBanner`, `LxLoadingOverlay`, `showLxAdaptiveSheet`, `showLxConfirmDialog`, `showLxPromptDialog` |
| **Scheduling** | `LxCalendar`, `LxScheduler` |
| **Timelines & Activity** | `LxAuditTimeline`, `LxActivityFeed` |
| **Auth & Security** | `LxSocialLoginButtons` (`LxSocialProvider`), `LxBiometricPrompt` (`LxBiometricStatus`), `LxBiometricButton`, `LxPasskeyPrompt`, `LxTwoFactorPanel`, `LxSessionManager` (`LxSessionInfo`, `LxSessionPlatform`), `LxSecuritySummary`, `LxPinPadScreen` |
| **Application Patterns** | `LxOnboardingCarousel` (`LxOnboardingPage`), `LxWizard` (`LxWizardStep`, `LxStepIndicator`), `LxSettingsLayout`, `LxSettingsSection`, `LxSettingsItem`, `LxSettingsToggle`, `LxSubscriptionCards` (`LxSubscriptionPlan`), `LxPermissionPrompt` (`LxPermissionState`), `LxProfileLayout`, `LxProfileHeader`, `LxProfileField` |
| **Domain Editors** | `LxColorPicker` / `showLxColorPickerDialog` / `LxGradientEditor` (`lxColorToHex`, `lxColorFromHex`), `LxMarkdown` / `LxMarkdownEditor`, `LxAudioWaveform` / `LxVideoSurface` (`LxMediaState`), `LxAdvancedFilterBuilder` / `LxFilterFacet` (`LxFilterField`, `LxFilterCondition`, `LxFilterOperator`), `LxFileManager` (`LxFileEntry`, `LxFilePathSegment`, `lxFormatBytes`) |

### Virtualized tables: limits and alternatives

`LxVirtualTable`, `LxDataTable` and the desktop body of `LxEnterpriseTable`
render rows through a pinned-header `ListView.builder` with a fixed
`itemExtent`, so only the visible window (plus a small overscan) is built.
That is what keeps 10k+ row datasets cheap, and it comes with a deliberate
contract:

- **Fixed row height.** Every body row is exactly 52 px (42 px for compact
  `LxEnterpriseTable` rows). Rows do not grow with their content, so
  variable-height rows are not supported.
- **Single-line cells.** Each cell is laid out on one line and truncated with
  `TextOverflow.ellipsis`. A cell that asks for more lines — for example
  `Text(..., maxLines: 3)` — is rewritten by the table to `maxLines: 1` with
  an ellipsis, so multi-line content can never grow past the fixed row height
  or overlap the next row.
- **Small screens.** Below `minTableWidth` the header and body scroll
  horizontally together and columns keep their flex ratios; they are never
  squeezed below the minimum table width. `LxDataTable` and
  `LxEnterpriseTable` switch to card layouts on mobile widths (`< 600 px`)
  instead of rendering the grid.

When a design needs multi-line or variable-height cells, render the data with
a non-virtualized layout instead — a `Column` of cards, or a `ListView` with
`prototypeItem` / `SliverList` whose children size themselves. Keep
`LxVirtualTable` for dense, uniform rows.

## Example app

The `example/` app hosts the **Component Explorer** (searchable catalog with filters, source references and usage snippets), the **Component Playground** (live previews with property controls, LTR/RTL, light/dark, high contrast, reduced motion, mobile/tablet/desktop viewports, state galleries and generated usage snippets) and the **View templates** showcase (`/templates`) where the three page templates can be switched and inspected. It also includes a dependency-free **mock API server** (`example/mock/mock_server.dart`) for front-end work without a backend:

```bash
dart run example/mock/mock_server.dart          # http://127.0.0.1:8080
```

The example stays out of the published package so it adds no dependencies or runtime weight. See `example/mock/README.md` for the endpoint table, CORS, latency simulation and seeded data.

```bash
cd example
flutter pub get
flutter run
```

## Development checks

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test example
flutter analyze --fatal-infos
flutter test --coverage
(cd example && flutter pub get && flutter analyze && flutter test)
(cd example && flutter build web --release)
dart run example/mock/mock_server.dart       # local mock API on :8080
dart pub publish --dry-run
python scripts/validate_release.py        # static release-integrity audit
python scripts/generate_component_api.py  # regenerate catalog/API docs from source
(cd packages/logixa-design-tokens && npm test)
(cd packages/logixa-design-tokens-react && npm test)
(cd packages/logixa-token-showcase && npm install && npm run build)
```

The package is verified locally: analyzer clean, package tests and example tests green, JavaScript core and React adapter suites green, static release audit green, `dart pub publish --dry-run` with 0 warnings, and a Flutter Web release build succeeding. Twelve golden image baselines cover the RTL/LTR × light/dark matrix for the foundational widget families and are asserted in `test/golden_baseline_test.dart`.

See [Release status](doc/RELEASE_STATUS_1.4.2.md) for the exact per-release test counts and archive size.

Golden baselines are pinned to the font faces bundled under `test/fonts`, so they render identically on every machine. Regenerate them deliberately after an intentional visual change:

```bash
flutter test test/golden_baseline_test.dart --update-goldens
```

Hosted CI (Flutter 3.47/3.50 matrix), the Flutter Web release build and the Next.js showcase production build are configured in `.github/workflows/ci.yml`; `.github/workflows/publish.yml` handles an approved pub.dev release via trusted publishing.

## Documentation

- [Component catalog](doc/COMPONENT_CATALOG.md) and [generated API reference](doc/COMPONENT_API_REFERENCE.md)
- [Universal Tokens](doc/UNIVERSAL_TOKENS.md)
- [Release status](doc/RELEASE_STATUS_1.4.2.md) and [publishing checklist](doc/PUBLISHING.md)
- [Compatibility policy](doc/COMPATIBILITY.md)
- [Accessibility guidance](doc/ACCESSIBILITY.md)
- [Design-system gap audit](doc/DESIGN_SYSTEM_GAPS.md) and [roadmap](doc/ROADMAP.md)
- [Web showcase guide](doc/WEB_DEMO.md)
- [Changelog](CHANGELOG.md)

<!-- LOGIXA:ECOSYSTEM -->
## Part of the Logixa ecosystem

Every Logixa package is **standalone by default** — adopt only what you
need. They are also designed to compose: no package depends on another,
so you can mix and match freely without version lock-in.

| Package | Use it for |
| :--- | :--- |
| **`logixa_design_system`** (this package) | UI kit, theming and ERP widgets |
| [`logixa_state`](https://pub.dev/packages/logixa_state) | Signals, BLoC, commands and Arabic i18n |
| [`logixa_db_sync`](https://pub.dev/packages/logixa_db_sync) | Offline-first SQLite to Supabase sync |
| [`logixa_math`](https://pub.dev/packages/logixa_math) | ERP, payroll, finance and geodesy math |
| [`logixa_logger`](https://pub.dev/packages/logixa_logger) | Structured, privacy-redacting telemetry |
| [`logixa_router`](https://pub.dev/packages/logixa_router) | Typed pure-Dart routing and navigation |
| [`logixa_cli`](https://pub.dev/packages/logixa_cli) | Developer CLI: diagnostics, compatibility and codegen |
| [`logixa_ecosystem`](https://pub.dev/packages/logixa_ecosystem) | Integration guide and verification suite |

Integrations are opt-in and live in the host app, not in the libraries:
bridge `logixa_state` to `logixa_logger` through `LxStateEngine.observer`,
and feed `logixa_db_sync` (`SyncTelemetry.onEvent` / `SyncConfig.logger`),
`logixa_math` (`LxMathTelemetry.onEvent`) and `logixa_router`
(route/guard events) into `logixa_logger` with `LxTelemetryBridge`. See the
[ecosystem guide](https://github.com/Mostafa-Falcon/logixa_ecosystem#readme)
for end-to-end wiring, including the `LogPipeline.minLevel` gotcha that
silently drops `debug` records.

<!-- /LOGIXA:ECOSYSTEM -->

<!-- LOGIXA:FOOTER -->
## License & changelog

MIT — see the [LICENSE](LICENSE) file and the [CHANGELOG](CHANGELOG.md) for release history.

## Credits

Developed by **Logixa Digital Systems** — Lead Architect:
Eng. Mostafa Mousa (أبو رحيم / Abu Raheem).

- **Official showcase**: [logixa-ds.vercel.app](https://logixa-ds.vercel.app/)
- **pub.dev**: [pub.dev/packages/logixa_design_system](https://pub.dev/packages/logixa_design_system)
- **Source**: [github.com/Mostafa-Falcon/logixa_design_system](https://github.com/Mostafa-Falcon/logixa_design_system)

<!-- /LOGIXA:FOOTER -->
