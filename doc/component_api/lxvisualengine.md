# LxVisualEngine

**Category:** Visual & Motion  
**Description:** Lighting, depth, shadow and parallax primitives.  
**Source:** `lib/src/widgets/lx_visual_engine.dart`  

## Usage

```dart
Visual engine widgets
```

## Public constructor declarations (source extracts)

### `LxLighting`

```dart
const LxLighting({
    this.enabled = true,
    this.color,
    this.intensity = 0.16,
    this.radius = 1.25,
    this.alignment = Alignment.topLeft,
    this.followPointer = true,
  })
```

### `LxShadowPresets`

```dart
LxMaterialPreset.frosted => LxShadowPresets.none()
```

### `LxMaterialSurface`

```dart
const LxMaterialSurface({
    super.key,
    required this.child,
    this.preset = LxMaterialPreset.elevated,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.color,
    this.accentColor,
    this.borderColor,
    this.shadowColor,
    this.lighting = const LxLighting(),
    this.blur = 14,
    this.elevation = 1,
    this.clipBehavior = Clip.antiAlias,
    this.useDepthTheme = true,
  })
```

### `LxMaterialPresetSet`

```dart
const LxMaterialPresetSet({
    required this.card,
    required this.elevated,
    required this.overlay,
  })
```

### `LxPresetLighting`

```dart
const LxPresetLighting({
    required this.intensity,
    required this.radius,
    this.alignment = Alignment.topLeft,
    this.followPointer = true,
  })
```

### `LxAmbientLighting`

```dart
const LxAmbientLighting({
    this.enabled = true,
    this.alignment = Alignment.topLeft,
    this.intensity = 0.14,
    this.radius = 0.9,
    this.color,
  })
```

### `LxDepthTheme`

```dart
const LxDepthTheme({
    required super.child,
    super.key,
    this.preset = LxDepthPreset.soft,
    LxMaterialPresetSet? materials,
    LxPresetLighting? lighting,
    LxAmbientLighting? ambient,
    this.depth = 1,
  })
```

### `LxAmbientScene`

```dart
const LxAmbientScene({
    super.key,
    required this.child,
    this.preset = LxDepthPreset.soft,
    this.materials,
    this.lighting,
    this.ambient,
    this.depth = 1,
    this.enabled = true,
    this.transparent = false,
    this.padding,
  })
```

### `LxParallax`

```dart
const LxParallax({
    super.key,
    required this.child,
    this.intensity = 8,
    this.depth = 1000,
    this.duration = const Duration(milliseconds: 160),
    this.enabled = true,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_visual_engine.dart`](../../lib/src/widgets/lx_visual_engine.dart)
