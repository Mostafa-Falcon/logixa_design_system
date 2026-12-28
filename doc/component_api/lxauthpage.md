# LxAuthPage

**Category:** Application Patterns  
**Description:** Composable authentication page with login, register and reset modes.  
**Source:** `lib/src/views/lx_view_templates.dart`  

## Usage

```dart
LxAuthPage(mode: LxAuthFormMode.login, onSubmit: onSubmit)
```

## Public constructor declarations (source extracts)

### `LxAuthPage`

```dart
const LxAuthPage({
    super.key,
    this.mode = LxAuthFormMode.login,
    this.brandTitle = 'Logixa',
    this.brandSubtitle = 'Sign in to continue',
    this.submitLabel,
    this.onSubmit,
    this.onModeChanged,
    this.highlights = const <LxAuthHighlight>[],
    this.footer,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_view_templates.dart`](../../lib/src/views/lx_view_templates.dart)
