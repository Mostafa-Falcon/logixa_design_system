import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Immutable node model used by [LxTreeView].
@immutable
class LxTreeNode<T> {
  const LxTreeNode({
    required this.id,
    required this.label,
    this.value,
    this.icon,
    this.children = const [],
    this.subtitle,
  });

  final String id;
  final String label;
  final T? value;
  final IconData? icon;
  final List<LxTreeNode<T>> children;
  final String? subtitle;

  bool get hasChildren => children.isNotEmpty;
}

/// Expandable hierarchical tree with optional single-node selection.
class LxTreeView<T> extends StatefulWidget {
  const LxTreeView({
    super.key,
    required this.nodes,
    this.selectedId,
    this.onSelected,
    this.initiallyExpandedIds = const <String>{},
    this.indent = 20,
  });

  final List<LxTreeNode<T>> nodes;
  final String? selectedId;
  final ValueChanged<LxTreeNode<T>>? onSelected;
  final Set<String> initiallyExpandedIds;
  final double indent;

  @override
  State<LxTreeView<T>> createState() => _LxTreeViewState<T>();
}

class _LxTreeViewState<T> extends State<LxTreeView<T>> {
  late Set<String> _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = Set<String>.of(widget.initiallyExpandedIds);
  }

  @override
  void didUpdateWidget(covariant LxTreeView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initiallyExpandedIds != widget.initiallyExpandedIds) {
      _expanded = Set<String>.of(widget.initiallyExpandedIds);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: widget.nodes.map((node) => _buildNode(node, 0)).toList(),
  );

  Widget _buildNode(LxTreeNode<T> node, int depth) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final expanded = _expanded.contains(node.id);
    final selected = widget.selectedId == node.id;
    final accent = palette.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: EdgeInsetsDirectional.only(start: depth * widget.indent),
          child: Material(
            color: selected
                ? accent.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(tokens.radius - 5),
            child: InkWell(
              borderRadius: BorderRadius.circular(tokens.radius - 5),
              onTap: () {
                if (node.hasChildren) {
                  setState(() {
                    if (expanded) {
                      _expanded.remove(node.id);
                    } else {
                      _expanded.add(node.id);
                    }
                  });
                }
                widget.onSelected?.call(node);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
                child: Row(
                  children: <Widget>[
                    if (node.hasChildren)
                      Icon(
                        expanded
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.chevron_right_rounded,
                        size: 19,
                        color: palette.textMuted,
                      )
                    else
                      const SizedBox(width: 19),
                    if (node.icon != null) ...<Widget>[
                      const SizedBox(width: 5),
                      Icon(
                        node.icon,
                        size: 18,
                        color: selected ? accent : palette.textSecondary,
                      ),
                    ],
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            node.label,
                            style: tokens.label.copyWith(
                              color: selected ? accent : palette.textPrimary,
                            ),
                          ),
                          if (node.subtitle != null)
                            Text(node.subtitle!, style: tokens.caption),
                        ],
                      ),
                    ),
                    if (selected)
                      Icon(Icons.check_circle_rounded, size: 17, color: accent),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (node.hasChildren && expanded)
          ...node.children.map((child) => _buildNode(child, depth + 1)),
      ],
    );
  }
}
