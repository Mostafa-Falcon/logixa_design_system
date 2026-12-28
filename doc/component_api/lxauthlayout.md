# LxAuthLayout

**Category:** Application Patterns  
**Description:** Reusable authentication page composition.  
**Source:** `lib/src/widgets/lx_auth_layout.dart`  

## Usage

```dart
LxAuthLayout(...)
```

## Public constructor declarations (source extracts)

### `LxAuthLayout`

```dart
const LxAuthLayout({
    super.key,
    required this.brandTitle,
    required this.brandSubtitle,
    required this.form,
    this.logoAsset = '',
    this.brandWidget,
    this.highlights = const <LxAuthHighlight>[],
    this.footer,
    this.topActions = const <Widget>[],
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_auth_layout.dart`](../../lib/src/widgets/lx_auth_layout.dart)
