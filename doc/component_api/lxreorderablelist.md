# LxReorderableList

**Category:** Data & Analytics  
**Description:** Drag-and-drop reorderable list with grab handles, keyboard move actions and optional undo.  
**Source:** `lib/src/widgets/lx_reorderable_list.dart`  

## Usage

```dart
LxReorderableList<T>(items: items, onReorder: reorder, itemBuilder: row)
```

## Public constructor declarations (source extracts)

### `LxReorderableList`

```dart
const LxReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    this.onMoved,
    this.padding,
    this.spacing = 8,
    this.enableReorder = true,
    this.dragHandleIcon = Icons.drag_indicator_rounded,
    this.showDragHandles = true,
    this.emptyPlaceholder,
    this.header,
    this.shrinkWrap = false,
    this.physics,
    this.onUndo,
    this.undoLabel = 'تراجع',
    this.undoDuration = const Duration(seconds: 4),
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_reorderable_list.dart`](../../lib/src/widgets/lx_reorderable_list.dart)
