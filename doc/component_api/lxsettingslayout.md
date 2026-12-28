# LxSettingsLayout

**Category:** Application Patterns  
**Description:** Grouped settings scaffold with dirty-state save bar.  
**Source:** `lib/src/widgets/lx_app_templates.dart`  

## Usage

```dart
LxSettingsLayout(children: sections)
```

## Public constructor declarations (source extracts)

### `LxSettingsLayout`

```dart
const LxSettingsLayout({
    super.key,
    required this.children,
    this.title,
    this.subtitle,
    this.dirty = false,
    this.saving = false,
    this.onSave,
    this.onReset,
    this.saveLabel = 'Save changes',
    this.resetLabel = 'Reset',
    this.maxContentWidth = 720,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_app_templates.dart`](../../lib/src/widgets/lx_app_templates.dart)
