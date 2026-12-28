import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Drag-and-drop reorderable list with token-aware surfaces, grab handles,
/// optional undo history and full keyboard / semantics move actions.
///
/// ```dart
/// LxReorderableList<Todo>(
///   items: todos,
///   onReorder: (oldIndex, newIndex) {
///     final moved = todos.removeAt(oldIndex);
///     todos.insert(newIndex, moved);
///   },
///   itemBuilder: (context, todo, index) => LxListTile(title: todo.title),
/// );
/// ```
class LxReorderableList<T> extends StatefulWidget {
  /// Creates a reorderable list.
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
  });

  /// Items in display order.
  final List<T> items;

  /// Called with the standard Flutter reorder semantics: `newIndex` is computed
  /// before the removed item is reinserted, so callers adjust when moving down
  /// (the typical `final target = newIndex > oldIndex ? newIndex - 1 : newIndex`
  /// pattern).
  final void Function(int oldIndex, int newIndex) onReorder;

  /// Builds the visual content of one row (without the drag handle).
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Optional hook invoked after a move with `(item, fromIndex, toIndex)`,
  /// where `toIndex` is already adjusted for downward moves.
  final void Function(T item, int fromIndex, int toIndex)? onMoved;

  /// Outer list padding.
  final EdgeInsets? padding;

  /// Vertical gap between rows.
  final double spacing;

  /// Whether rows can be dragged.
  final bool enableReorder;

  /// Icon shown on the drag handle.
  final IconData dragHandleIcon;

  /// Whether the trailing drag handle is rendered.
  final bool showDragHandles;

  /// Rendered when [items] is empty.
  final Widget? emptyPlaceholder;

  /// Optional widget pinned above the rows.
  final Widget? header;

  /// Whether the list sizes itself to its content.
  final bool shrinkWrap;

  /// Optional scroll physics.
  final ScrollPhysics? physics;

  /// Optional undo callback invoked from the toast after a drag move.
  final VoidCallback? onUndo;

  /// Label for the undo action in the toast.
  final String undoLabel;

  /// How long the undo toast stays visible.
  final Duration undoDuration;

  /// Applies the standard "adjust newIndex when moving down" reorder logic
  /// and reports the move to [onMoved].
  void _applyMove(int oldIndex, int newIndex) {
    final target = newIndex > oldIndex ? newIndex - 1 : newIndex;
    onReorder(oldIndex, newIndex);
    if (target != oldIndex && oldIndex >= 0 && oldIndex < items.length) {
      onMoved?.call(items[oldIndex], oldIndex, target);
    }
  }

  /// Moves [index] by [delta] (`-1` up, `+1` down) — used by keyboard actions.
  void _moveBy(int index, int delta) {
    final target = index + delta;
    if (!enableReorder || target < 0 || target >= items.length) return;
    onReorder(index, target > index ? target + 1 : target);
    onMoved?.call(items[index], index, target);
  }

  @override
  State<LxReorderableList<T>> createState() => _LxReorderableListState<T>();
}

class _LxReorderableListState<T> extends State<LxReorderableList<T>> {
  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);

    if (widget.items.isEmpty) {
      return Padding(
        padding: widget.padding ?? EdgeInsets.all(tokens.spacing.md),
        child: widget.emptyPlaceholder ?? const SizedBox.shrink(),
      );
    }

    final rows = ReorderableListView.builder(
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics,
      padding: widget.padding ?? EdgeInsets.all(tokens.spacing.sm),
      buildDefaultDragHandles: false,
      itemCount: widget.items.length,
      onReorder: widget._applyMove,
      proxyDecorator: (child, index, animation) {
        // Elevated lifted proxy with subtle scale — no custom theme guesswork.
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            final t = Curves.easeOutCubic.transform(animation.value);
            return Transform.scale(
              scale: 1 + 0.015 * t,
              child: Material(
                color: Colors.transparent,
                elevation: 8 * t * (tokens.enable3D ? 1 : 0.4),
                borderRadius: BorderRadius.circular(tokens.radius),
                shadowColor: tokens.palette.effectiveShadow,
                child: child,
              ),
            );
          },
        );
      },
      itemBuilder: (context, index) {
        final item = widget.items[index];
        return Padding(
          key: ValueKey<Object?>(item ?? index),
          padding: EdgeInsets.only(
            bottom: index == widget.items.length - 1 ? 0 : widget.spacing,
          ),
          child: _LxReorderableRow(
            index: index,
            item: item,
            enabled: widget.enableReorder,
            showHandle: widget.showDragHandles,
            handleIcon: widget.dragHandleIcon,
            onMoveUp: () => widget._moveBy(index, -1),
            onMoveDown: () => widget._moveBy(index, 1),
            onUndo: widget.onUndo,
            undoLabel: widget.undoLabel,
            undoDuration: widget.undoDuration,
            child: widget.itemBuilder(context, item, index),
          ),
        );
      },
    );

    if (widget.header == null) return rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[widget.header!, rows],
    );
  }
}

/// One row: content + drag handle + keyboard move semantics.
class _LxReorderableRow extends StatefulWidget {
  const _LxReorderableRow({
    required this.index,
    required this.item,
    required this.enabled,
    required this.showHandle,
    required this.handleIcon,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.child,
    required this.undoLabel,
    required this.undoDuration,
    this.onUndo,
  });

  final int index;
  final Object? item;
  final bool enabled;
  final bool showHandle;
  final IconData handleIcon;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final Widget child;
  final VoidCallback? onUndo;
  final String undoLabel;
  final Duration undoDuration;

  @override
  State<_LxReorderableRow> createState() => _LxReorderableRowState();
}

class _LxReorderableRowState extends State<_LxReorderableRow> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'LxReorderableRow');

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final index = widget.index;
    final enabled = widget.enabled;
    final showHandle = widget.showHandle;
    final handleIcon = widget.handleIcon;
    final onMoveUp = widget.onMoveUp;
    final onMoveDown = widget.onMoveDown;
    final child = widget.child;
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    final content = Material(
      color: palette.effectiveSurfaceElevated,
      borderRadius: BorderRadius.circular(tokens.radius),
      child: InkWell(
        focusColor: Colors.transparent,
        borderRadius: BorderRadius.circular(tokens.radius),
        onTap: () {
          _focusNode.requestFocus();
          _showUndoToast(context);
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(tokens.radius),
            border: Border.all(
              color: palette.border.withValues(
                alpha: palette.isDark ? 0.8 : 0.9,
              ),
            ),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.spacing.md,
                    vertical: tokens.spacing.sm,
                  ),
                  child: child,
                ),
              ),
              if (showHandle)
                ReorderableDragStartListener(
                  index: index,
                  enabled: enabled,
                  child: Semantics(
                    button: true,
                    label: 'إعادة ترتيب العنصر $index',
                    customSemanticsActions:
                        <CustomSemanticsAction, VoidCallback>{
                          const CustomSemanticsAction(label: 'تحريك لأعلى'):
                              onMoveUp,
                          const CustomSemanticsAction(label: 'تحريك لأسفل'):
                              onMoveDown,
                        },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.spacing.sm,
                        vertical: tokens.spacing.md,
                      ),
                      child: Icon(
                        handleIcon,
                        size: 20,
                        color: palette.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (!enabled) return content;

    // Keyboard support: Ctrl+ArrowUp/Down moves the focused row. The Focus
    // node wraps the row so tapping it (or dragging) gives it key focus.
    return Focus(
      focusNode: _focusNode,
      onKeyEvent: (node, event) {
        if (event is KeyUpEvent) return KeyEventResult.ignored;
        if (!HardwareKeyboard.instance.isControlPressed) {
          return KeyEventResult.ignored;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
          onMoveUp();
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
          onMoveDown();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: content,
    );
  }

  void _showUndoToast(BuildContext context) {
    final callback = widget.onUndo;
    if (callback == null) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: widget.undoDuration,
          content: Text(widget.undoLabel),
          action: SnackBarAction(label: widget.undoLabel, onPressed: callback),
        ),
      );
  }
}
