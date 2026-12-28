# LxInput

**Category:** Forms  
**Description:** Text input with labels, hints, validation and visual variants.  
**Source:** `lib/src/widgets/lx_input.dart`  

## Usage

```dart
LxInput(label: 'Email')
```

## Public constructor declarations (source extracts)

### `LxInput`

```dart
const LxInput({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.hint,
    this.helperText,
    this.statusMessage,
    this.icon,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
    this.showCounter = false,
    this.clearable = false,
    this.prefixText,
    this.suffixText,
    this.keyboardShortcut,
    this.suffix,
    this.onChanged,
    this.onFieldSubmitted,
    this.onClear,
    this.onTap,
    this.readOnly = false,
    this.enabled = true,
    this.ltrText = false,
    this.focusNode,
    this.variant = LxInputVariant.outlined,
    this.size = LxInputSize.medium,
    this.status = LxInputStatus.normal,
    this.requiredField = false,
    this.textAlign,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_input.dart`](../../lib/src/widgets/lx_input.dart)
