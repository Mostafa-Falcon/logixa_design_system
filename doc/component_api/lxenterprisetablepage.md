# LxEnterpriseTablePage

**Category:** ERP & Tables  
**Description:** Page chrome for LxEnterpriseTable: header, optional filter bar and responsive table.  
**Source:** `lib/src/views/lx_view_templates.dart`  

## Usage

```dart
LxEnterpriseTablePage<T>(title: title, items: rows, columns: columns)
```

## Public constructor declarations (source extracts)

### `LxEnterpriseTablePage`

```dart
const LxEnterpriseTablePage({
    super.key,
    required this.title,
    required this.items,
    required this.columns,
    this.subtitle,
    this.actions = const <Widget>[],
    this.searchHint,
    this.filters,
    this.onRefresh,
    this.selectable = false,
    this.padding = const EdgeInsets.all(24),
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_view_templates.dart`](../../lib/src/views/lx_view_templates.dart)
