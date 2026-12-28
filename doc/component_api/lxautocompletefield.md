# LxAutocompleteField

**Category:** Forms  
**Description:** Search-assisted text entry with suggestions.  
**Source:** `lib/src/widgets/lx_autocomplete.dart`  

## Usage

```dart
LxAutocompleteField<T>(...)
```

## Public constructor declarations (source extracts)

### `LxAutocompleteField`

```dart
const LxAutocompleteField({
    super.key,
    required this.items,
    required this.itemTitle,
    required this.onSelected,
    this.hint = 'ابحث بالاسم أو الباركود...',
    this.resultsHeaderLabel = 'نتائج البحث المباشرة',
    this.keyboardHint = 'تنقل بالأسهم (↑ ↓) واضغط Enter',
    this.selectedBadgeLabel = 'محدد ↵',
    this.shortcutBadge = 'F2',
    this.itemSubtitle,
    this.itemTrailing,
    this.itemBadge,
    this.onQueryChanged,
    this.onScanTap,
    this.filter,
    this.controller,
    this.maxDropdownHeight = 320,
    this.pillShape = true,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_autocomplete.dart`](../../lib/src/widgets/lx_autocomplete.dart)
