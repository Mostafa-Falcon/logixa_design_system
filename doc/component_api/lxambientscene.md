# LxAmbientScene

**Category:** Visual & Motion  
**Description:** Ambient lighting backdrop that follows the pointer.  
**Source:** `lib/src/widgets/lx_visual_engine.dart`  

## Usage

```dart
LxAmbientScene(preset: LxDepthPreset.neon, child: content)
```

## Public constructor declarations (source extracts)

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

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_visual_engine.dart`](../../lib/src/widgets/lx_visual_engine.dart)
