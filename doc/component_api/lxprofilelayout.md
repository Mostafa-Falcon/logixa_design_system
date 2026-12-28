# LxProfileLayout

**Category:** Application Patterns  
**Description:** Responsive profile page with header and facts grid.  
**Source:** `lib/src/widgets/lx_app_templates.dart`  

## Usage

```dart
LxProfileLayout(header: LxProfileHeader(name: "Mona"))
```

## Public constructor declarations (source extracts)

### `LxProfileLayout`

```dart
const LxProfileLayout({
    super.key,
    required this.header,
    this.fields = const <LxProfileField>[],
    this.sections = const <Widget>[],
    this.hero,
    this.maxContentWidth = 880,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_app_templates.dart`](../../lib/src/widgets/lx_app_templates.dart)
