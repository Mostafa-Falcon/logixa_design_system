# Foundation Tokens

**Category:** Foundations  
**Description:** Semantic elevation, motion, radius and interaction token scales.  
**Source:** `lib/src/tokens/lx_foundation_tokens.dart`  

## Usage

```dart
LxFoundationTokens(...)
```

## Public constructor declarations (source extracts)

### `LxRadiusTokens`

```dart
const LxRadiusTokens({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 20,
    this.xxl = 28,
    this.pill = 999,
  })
```

### `LxBorderTokens`

```dart
const LxBorderTokens({
    this.hairline = 0.5,
    this.thin = 1,
    this.medium = 1.5,
    this.strong = 2,
  })
```

### `LxElevationTokens`

```dart
const LxElevationTokens({
    this.none = 0,
    this.low = 1,
    this.medium = 3,
    this.high = 8,
    this.floating = 16,
  })
```

### `LxFocusTokens`

```dart
const LxFocusTokens({
    this.width = 2,
    this.gap = 2,
    this.opacity = 0.24,
    this.minimumTargetSize = 44,
  })
```

### `LxMotionTokens`

```dart
const LxMotionTokens({
    this.instant = Duration.zero,
    this.fast = const Duration(milliseconds: 120),
    this.normal = const Duration(milliseconds: 220),
    this.slow = const Duration(milliseconds: 320),
    this.emphasis = const Duration(milliseconds: 480),
    this.standardCurve = Curves.easeOutCubic,
    this.emphasizedCurve = Curves.easeInOutCubic,
  })
```

### `LxLayerTokens`

```dart
const LxLayerTokens({
    this.base = 0,
    this.raised = 10,
    this.sticky = 20,
    this.dropdown = 100,
    this.overlay = 200,
    this.modal = 300,
    this.toast = 400,
    this.tooltip = 500,
  })
```

### `LxControlSizeTokens`

```dart
const LxControlSizeTokens({
    this.small = 32,
    this.medium = 40,
    this.large = 48,
    this.touch = 52,
  })
```

### `LxFoundationTokens`

```dart
const LxFoundationTokens({
    this.radius = const LxRadiusTokens(),
    this.border = const LxBorderTokens(),
    this.elevation = const LxElevationTokens(),
    this.focus = const LxFocusTokens(),
    this.motion = const LxMotionTokens(),
    this.layers = const LxLayerTokens(),
    this.controls = const LxControlSizeTokens(),
  })
```

### `LxSemanticColorTokens`

```dart
const LxSemanticColorTokens({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.danger,
    required this.onDanger,
    required this.dangerContainer,
    required this.onDangerContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.hover,
    required this.pressed,
    required this.focus,
    required this.selection,
    required this.disabledForeground,
    required this.disabledSurface,
    required this.scrim,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_foundation_tokens.dart`](../../lib/src/tokens/lx_foundation_tokens.dart)
