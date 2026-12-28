# LxTokens

**Category:** Foundations  
**Description:** Semantic design tokens for color, spacing and typography.  
**Source:** `lib/src/tokens/lx_tokens.dart`  

## Usage

```dart
LxTokens.of(context)
```

## Public constructor declarations (source extracts)

### `LxTokens`

```dart
const LxTokens({
    required this.palette,
    this.fontFamily = 'Cairo',
    this.useGoogleFonts = true,
    this.radius = 16,
    this.cardPadding = 20,
    this.motionDuration = const Duration(milliseconds: 220),
    this.motionCurve = Curves.easeOutCubic,
    this.enable3D = true,
    this.enableMotion = true,
    this.enableHaptics = true,
    this.enableHighlight = true,
    this.highContrast = false,
    this.depth3D = 1.0,
    this.surfaceStyle = LxSurfaceStyle.elevated3D,
    this.textDirection = TextDirection.rtl,
    this.density = LxDensity.comfortable,
    this.foundation = LxFoundationTokens.standard,
    this.designPreset = LxDesignPreset.corporate,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_tokens.dart`](../../lib/src/tokens/lx_tokens.dart)
