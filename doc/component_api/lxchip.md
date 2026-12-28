# LxChip

**Category:** Actions  
**Description:** Standalone interactive, selectable, and removable chip/tag component.  
**Source:** `lib/src/widgets/lx_chip.dart`  

## Usage

```dart
LxChip(label: 'Active', selected: true, onTap: toggle)
```

## Public constructor declarations (source extracts)

### `LxChip`

```dart
const LxChip({
    super.key,
    required this.label,
    this.selected = false,
    this.enabled = true,
    this.onTap,
    this.onDeleted,
    this.leading,
    this.icon,
    this.deleteTooltip = 'إزالة',
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_chip.dart`](../../lib/src/widgets/lx_chip.dart)
