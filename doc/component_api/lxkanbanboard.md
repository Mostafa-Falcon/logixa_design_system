# LxKanbanBoard

**Category:** Project & Workflow  
**Description:** Drag-and-drop workflow board with customizable task cards and lanes.  
**Source:** `lib/src/widgets/lx_kanban_board.dart`  

## Usage

```dart
LxKanbanBoard(...)
```

## Public constructor declarations (source extracts)

### `LxKanbanBoard`

```dart
const LxKanbanBoard({
    super.key,
    required this.columns,
    required this.onCardMoved,
    this.onCardTap,
    this.columnWidth = 288,
    this.cardBuilder,
    this.emptyLabel = 'اسحب بطاقة إلى هنا',
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_kanban_board.dart`](../../lib/src/widgets/lx_kanban_board.dart)
