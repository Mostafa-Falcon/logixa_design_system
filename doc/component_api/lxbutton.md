# LxButton

**Category:** Actions  
**Description:** Buttons with variants, sizes, icons and loading states.  
**Source:** `lib/src/widgets/lx_button.dart`  

## Usage

```dart
LxButton(label: 'Save', onPressed: () {})
```

## Public constructor declarations (source extracts)

### `LxButton`

```dart
const LxButton({
    super.key,
    required this.label,
    this.icon,
    this.trailingIcon,
    this.onPressed,
    this.variant = LxButtonVariant.primary,
    this.size = LxButtonSize.medium,
    this.expanded = false,
    this.loading = false,
    this.height,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_button.dart`](../../lib/src/widgets/lx_button.dart)
