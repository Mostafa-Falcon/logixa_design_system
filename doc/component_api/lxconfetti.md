# LxConfetti

**Category:** Visual & Motion  
**Description:** Deterministic celebratory confetti burst with a controller.  
**Source:** `lib/src/widgets/lx_motion_engine.dart`  

## Usage

```dart
LxConfetti(controller: controller, child: content)
```

## Public constructor declarations (source extracts)

### `LxConfetti`

```dart
const LxConfetti({
    super.key,
    required this.child,
    this.controller,
    this.duration = const Duration(milliseconds: 1400),
    this.particleCount = 42,
    this.colors,
    this.origin = const Alignment(0.5, 0.4),
    this.spread = 1.0,
    this.enabled = true,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_motion_engine.dart`](../../lib/src/widgets/lx_motion_engine.dart)
