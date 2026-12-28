# LxVisualEffects

**Category:** Visual & Motion  
**Description:** Glass, glow, material and compositing effects.  
**Source:** `lib/src/widgets/lx_visual_effects.dart`  

## Usage

```dart
Visual effect widgets
```

## Public constructor declarations (source extracts)

### `LxMotionSpec`

```dart
const LxMotionSpec({
    required this.fast,
    required this.normal,
    required this.slow,
    required this.curve,
    required this.emphasizedCurve,
  })
```

### `LxMotionSwitcher`

```dart
const LxMotionSwitcher({
    super.key,
    required this.child,
    this.preset = LxMotionPreset.elegant,
    this.duration,
    this.scaleBegin = 0.96,
  })
```

### `LxTiltSurface`

```dart
const LxTiltSurface({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.backgroundColor,
    this.highlightColor,
    this.shadowColor,
    this.maxTilt = 0.045,
    this.depth = 900,
    this.elevation = 18,
    this.enabled = true,
    this.duration = const Duration(milliseconds: 180),
    this.clipBehavior = Clip.antiAlias,
  })
```

### `LxGlassSurface`

```dart
const LxGlassSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.tintColor,
    this.tintOpacity = 0.72,
    this.blur = 14,
    this.borderColor,
    this.shadowColor,
    this.clipBehavior = Clip.antiAlias,
  })
```

### `LxGlow`

```dart
const LxGlow({
    super.key,
    required this.child,
    this.color,
    this.blurRadius = 22,
    this.spreadRadius = 1,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.enabled = true,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_visual_effects.dart`](../../lib/src/widgets/lx_visual_effects.dart)
