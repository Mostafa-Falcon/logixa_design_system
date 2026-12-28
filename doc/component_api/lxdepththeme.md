# LxDepthTheme

**Category:** Visual & Motion  
**Description:** Inherited depth preset that material surfaces opt into.  
**Source:** `lib/src/widgets/lx_visual_engine.dart`  

## Usage

```dart
LxDepthTheme(preset: LxDepthPreset.metallic, child: content)
```

## Public constructor declarations (source extracts)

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

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_visual_engine.dart`](../../lib/src/widgets/lx_visual_engine.dart)
