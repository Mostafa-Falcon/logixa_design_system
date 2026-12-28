# LxCommandPalette

**Category:** Navigation  
**Description:** Keyboard-friendly command and page launcher.  
**Source:** `lib/src/widgets/lx_command_palette.dart`  

## Usage

```dart
showLxCommandPalette(...)
```

## Public constructor declarations (source extracts)

### `LxCommandItem`

```dart
const LxCommandItem({
    required this.id,
    required this.title,
    required this.onExecute,
    this.subtitle,
    this.group,
    this.icon = Icons.arrow_forward_rounded,
    this.shortcut,
  })
```

### `LxCommandTrigger`

```dart
const LxCommandTrigger({
    super.key,
    required this.onTap,
    this.hint = 'بحث سريع أو أمر...',
    this.shortcut = 'Ctrl+K',
    this.width = 280,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_command_palette.dart`](../../lib/src/widgets/lx_command_palette.dart)
