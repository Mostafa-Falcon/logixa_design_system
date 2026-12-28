# LxSheet

**Category:** Overlays  
**Description:** Modal and bottom-sheet composition helpers.  
**Source:** `lib/src/widgets/lx_sheet.dart`  

## Usage

```dart
LxSheet(...)
```

## Public API declarations (source extracts)

### `showLxAdaptiveSheet`

```dart
Future<T?> showLxAdaptiveSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  String? subtitle,
  List<Widget> actions = const <Widget>[],
  double desktopMaxWidth = 560,
})
```

> Function/static API declarations are extracted from the source module. Consult the source for related types and behavior.

## Source file

[`lx_sheet.dart`](../../lib/src/widgets/lx_sheet.dart)
