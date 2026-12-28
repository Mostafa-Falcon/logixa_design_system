# LxAdvancedFilterBuilder

**Category:** Forms  
**Description:** Rule-based filter builder with per-field operators and value editors.  
**Source:** `lib/src/widgets/lx_advanced_filters.dart`  

## Usage

```dart
LxAdvancedFilterBuilder(fields: fields, conditions: conditions, onChanged: onChanged)
```

## Public constructor declarations (source extracts)

### `LxAdvancedFilterBuilder`

```dart
const LxAdvancedFilterBuilder({
    super.key,
    required this.fields,
    required this.conditions,
    required this.onChanged,
    this.onApply,
    this.onClear,
    this.title = 'Filters',
    this.addLabel = 'Add filter',
    this.applyLabel = 'Apply filters',
    this.emptyLabel = 'No filters applied',
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_advanced_filters.dart`](../../lib/src/widgets/lx_advanced_filters.dart)
