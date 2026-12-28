# LxTooltip

**Category:** Feedback  
**Description:** Token-aware tooltip with optional keyboard shortcut hint and high-contrast styling.  
**Source:** `lib/src/widgets/lx_tooltip.dart`  

## Usage

```dart
LxTooltip(message: 'Save changes', shortcut: 'Ctrl+S', child: icon)
```

## Public constructor declarations (source extracts)

### `LxTooltip`

```dart
const LxTooltip({
    super.key,
    required this.message,
    required this.child,
    this.shortcut,
    this.waitDuration = const Duration(milliseconds: 450),
    this.preferBelow = true,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_tooltip.dart`](../../lib/src/widgets/lx_tooltip.dart)
