# LxPickerSheet

**Category:** Overlays  
**Description:** Mobile-friendly picker sheet pattern.  
**Source:** `lib/src/widgets/lx_picker_sheet.dart`  

## Usage

```dart
LxPickerSheet(...)
```

## Public API declarations (source extracts)

### `showLxPickerSheet`

```dart
Future<T?> showLxPickerSheet<T>({
  required BuildContext context,
  required String title,
  required List<T> items,
  required String Function(T item) itemTitle,
  String? subtitle,
  T? selectedValue,
  String Function(T item)? itemSubtitle,
  Widget Function(BuildContext context, T item)? leadingBuilder,
  String searchHint = 'ابحث للاختيار...',
  String emptyTitle = 'لا توجد عناصر مطابقة',
  bool searchable = true,
})
```

> Function/static API declarations are extracted from the source module. Consult the source for related types and behavior.

## Source file

[`lx_picker_sheet.dart`](../../lib/src/widgets/lx_picker_sheet.dart)
