# LxMorph

**Category:** Visual & Motion  
**Description:** Progress-driven content morph between two widgets.  
**Source:** `lib/src/widgets/lx_motion_engine.dart`  

## Usage

```dart
LxMorph(progress: t, child: content)
```

## Public constructor declarations (source extracts)

### `LxMorph`

```dart
const LxMorph({
    super.key,
    required this.child,
    this.progress = 0,
    this.preset = LxMotionPreset.elegant,
    this.duration,
    this.beginScale = 0.92,
    this.beginRadius = 28,
    this.curve,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_motion_engine.dart`](../../lib/src/widgets/lx_motion_engine.dart)
