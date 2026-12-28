# LxFilterFacet

**Category:** Forms  
**Description:** Faceted value filter with optional search and multi-select.  
**Source:** `lib/src/widgets/lx_advanced_filters.dart`  

## Usage

```dart
LxFilterFacet(label: "Status", values: values, selected: selected, onChanged: onChanged)
```

## Public constructor declarations (source extracts)

### `LxFilterFacet`

```dart
const LxFilterFacet({
    super.key,
    required this.label,
    required this.values,
    required this.selected,
    required this.onChanged,
    this.showSearch = true,
    this.searchHint = 'Search...',
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_advanced_filters.dart`](../../lib/src/widgets/lx_advanced_filters.dart)
