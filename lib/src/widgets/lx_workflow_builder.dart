import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_palette.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Kind of node rendered by [LxWorkflowBuilder].
enum LxWorkflowNodeKind { trigger, action, condition, delay, approval, end }

/// Palette tone used to colour a workflow node.
enum LxWorkflowTone { primary, accent, success, warning, danger, neutral }

/// A single node (step) in a workflow graph.
///
/// Coordinates are expressed on a logical canvas: [x] and [y] are the top-left
/// of the node in canvas units. The builder scales and pans the canvas, so
/// nodes never need to know about the viewport.
@immutable
class LxWorkflowNode {
  const LxWorkflowNode({
    required this.id,
    required this.title,
    required this.kind,
    this.subtitle,
    this.x = 0,
    this.y = 0,
    this.tone,
    this.badge,
    this.locked = false,
  });

  final String id;
  final String title;
  final LxWorkflowNodeKind kind;
  final String? subtitle;
  final double x;
  final double y;
  final LxWorkflowTone? tone;

  /// Optional short status label rendered on the node (e.g. `3 steps`).
  final String? badge;
  final bool locked;

  LxWorkflowNode copyWith({
    String? title,
    String? subtitle,
    double? x,
    double? y,
    LxWorkflowTone? tone,
    String? badge,
    bool? locked,
  }) => LxWorkflowNode(
    id: id,
    title: title ?? this.title,
    kind: kind,
    subtitle: subtitle ?? this.subtitle,
    x: x ?? this.x,
    y: y ?? this.y,
    tone: tone ?? this.tone,
    badge: badge ?? this.badge,
    locked: locked ?? this.locked,
  );
}

/// Directed connection between two workflow nodes.
@immutable
class LxWorkflowEdge {
  const LxWorkflowEdge({
    required this.fromId,
    required this.toId,
    this.label,
    this.tone,
  });

  final String fromId;
  final String toId;
  final String? label;
  final LxWorkflowTone? tone;
}

/// Visual workflow builder: a pannable, zoomable canvas of nodes and directed
/// edges with drag-to-move, connector creation and selection.
///
/// The widget never mutates its inputs. Every interaction reports the next
/// [nodes]/[edges] lists through [onChanged] and [onEdgeChanged] so the parent
/// stays the single source of truth.
class LxWorkflowBuilder extends StatefulWidget {
  const LxWorkflowBuilder({
    super.key,
    required this.nodes,
    required this.onChanged,
    this.edges = const <LxWorkflowEdge>[],
    this.onEdgeChanged,
    this.onNodeTap,
    this.onNodeDelete,
    this.onEdgeTap,
    this.nodeWidth = 200,
    this.nodeHeight = 68,
    this.canvasMinWidth = 900,
    this.canvasMinHeight = 560,
    this.title = 'Workflow',
    this.emptyLabel = 'No steps yet. Add a node to begin.',
    this.copySuffix = ' (copy)',
  }) : assert(nodeWidth > 0, 'nodeWidth must be positive'),
       assert(nodeHeight > 0, 'nodeHeight must be positive');

  final List<LxWorkflowNode> nodes;
  final List<LxWorkflowEdge> edges;
  final ValueChanged<List<LxWorkflowNode>> onChanged;
  final ValueChanged<List<LxWorkflowEdge>>? onEdgeChanged;
  final ValueChanged<LxWorkflowNode>? onNodeTap;
  final ValueChanged<LxWorkflowNode>? onNodeDelete;
  final ValueChanged<LxWorkflowEdge>? onEdgeTap;

  /// Logical node size in canvas units.
  final double nodeWidth;
  final double nodeHeight;
  final double canvasMinWidth;
  final double canvasMinHeight;
  final String title;
  final String emptyLabel;

  /// Suffix appended when duplicating a node.
  final String copySuffix;

  @override
  State<LxWorkflowBuilder> createState() => _LxWorkflowBuilderState();
}

class _LxWorkflowBuilderState extends State<LxWorkflowBuilder> {
  static const _grid = 20.0;
  static const _padding = 24.0;

  String? _dragNodeId;
  double _dragNodeX = 0;
  double _dragNodeY = 0;
  String? _selectedNodeId;
  String? _connectFromId;

  double _scale = 1;
  Offset _pan = Offset.zero;

  double get _canvasWidth {
    var maxX = widget.canvasMinWidth;
    for (final node in widget.nodes) {
      maxX = math.max(maxX, node.x + widget.nodeWidth + _padding);
    }
    return maxX;
  }

  double get _canvasHeight {
    var maxY = widget.canvasMinHeight;
    for (final node in widget.nodes) {
      maxY = math.max(maxY, node.y + widget.nodeHeight + _padding);
    }
    return maxY;
  }

  LxWorkflowNode? _findNode(String? id) {
    if (id == null) return null;
    for (final node in widget.nodes) {
      if (node.id == id) return node;
    }
    return null;
  }

  void _replaceNode(LxWorkflowNode updated) {
    widget.onChanged(<LxWorkflowNode>[
      for (final node in widget.nodes)
        if (node.id == updated.id) updated else node,
    ]);
  }

  void _startDrag(LxWorkflowNode node) {
    if (node.locked) return;
    setState(() {
      _dragNodeId = node.id;
      _selectedNodeId = node.id;
      _dragNodeX = node.x;
      _dragNodeY = node.y;
    });
  }

  void _onDragUpdate(DragUpdateDetails details, LxWorkflowNode node) {
    if (_dragNodeId != node.id) return;
    final deltaX = details.primaryDelta ?? 0;
    final deltaY = details.delta.dy;
    final nextX = (_dragNodeX + deltaX / _scale).clamp(0.0, _canvasWidth);
    final nextY = (_dragNodeY + deltaY / _scale).clamp(0.0, _canvasHeight);
    _dragNodeX = nextX;
    _dragNodeY = nextY;
    _replaceNode(node.copyWith(x: nextX, y: nextY));
  }

  void _onDragEnd(LxWorkflowNode node) {
    if (_dragNodeId != node.id) return;
    // Snap to the logical grid so layouts stay tidy when released.
    final snapped = node.copyWith(
      x: (_dragNodeX / _grid).round() * _grid,
      y: (_dragNodeY / _grid).round() * _grid,
    );
    _dragNodeId = null;
    _replaceNode(snapped);
  }

  void _handleTap(LxWorkflowNode node) {
    setState(() {
      _selectedNodeId = node.id;
      if (_connectFromId == null) {
        _connectFromId = node.id;
      } else if (_connectFromId == node.id) {
        _connectFromId = null;
      } else {
        _connectNodes(_connectFromId!, node.id);
        _connectFromId = null;
      }
    });
    widget.onNodeTap?.call(node);
  }

  void _connectNodes(String fromId, String toId) {
    if (widget.onEdgeChanged == null) return;
    final exists = widget.edges.any(
      (edge) => edge.fromId == fromId && edge.toId == toId,
    );
    if (exists || fromId == toId) return;
    widget.onEdgeChanged!(<LxWorkflowEdge>[
      ...widget.edges,
      LxWorkflowEdge(fromId: fromId, toId: toId),
    ]);
  }

  /// Whether a node card at [x]/[y] would overlap an existing node.
  bool _overlapsExisting(double x, double y, {String? ignoreId}) {
    for (final node in widget.nodes) {
      if (node.id == ignoreId) continue;
      final overlapsX =
          x < node.x + widget.nodeWidth && x + widget.nodeWidth > node.x;
      final overlapsY =
          y < node.y + widget.nodeHeight && y + widget.nodeHeight > node.y;
      if (overlapsX && overlapsY) return true;
    }
    return false;
  }

  void _addNode() {
    // Scan a 4-column grid for the first slot that does not overlap a node.
    final stepX = widget.nodeWidth + _grid * 2;
    final stepY = widget.nodeHeight + _grid * 2;
    var slot = 0;
    var x = _padding;
    var y = _padding;
    while (_overlapsExisting(x, y)) {
      slot += 1;
      x = _padding + (slot % 4) * stepX;
      y = _padding + (slot ~/ 4) * stepY;
      // Guard against a pathological all-occupied canvas: append below.
      if (slot > 200) {
        y = widget.nodes.fold<double>(_padding, (max, node) {
          final bottom = node.y + widget.nodeHeight + _grid * 2;
          return bottom > max ? bottom : max;
        });
        x = _padding;
        break;
      }
    }
    var id = 'node-${widget.nodes.length + 1}';
    var suffix = widget.nodes.length + 2;
    while (widget.nodes.any((node) => node.id == id)) {
      id = 'node-$suffix';
      suffix += 1;
    }
    final node = LxWorkflowNode(
      id: id,
      title: 'New step',
      kind: LxWorkflowNodeKind.action,
      x: x,
      y: y,
    );
    widget.onChanged(<LxWorkflowNode>[...widget.nodes, node]);
    setState(() => _selectedNodeId = node.id);
  }

  void _duplicateSelected() {
    final node = _findNode(_selectedNodeId);
    if (node == null) return;
    final copy = node.copyWith(
      title: '${node.title}${widget.copySuffix}',
      x: node.x + _grid * 2,
      y: node.y + _grid * 2,
    );
    final duplicated = LxWorkflowNode(
      id: '${node.id}-${widget.nodes.length + 1}',
      title: copy.title,
      kind: copy.kind,
      subtitle: copy.subtitle,
      x: copy.x,
      y: copy.y,
      tone: copy.tone,
      badge: copy.badge,
    );
    widget.onChanged(<LxWorkflowNode>[...widget.nodes, duplicated]);
    setState(() => _selectedNodeId = duplicated.id);
  }

  void _deleteSelected() {
    final node = _findNode(_selectedNodeId);
    if (node == null || node.locked) return;
    widget.onChanged(<LxWorkflowNode>[
      for (final item in widget.nodes)
        if (item.id != node.id) item,
    ]);
    widget.onEdgeChanged?.call(<LxWorkflowEdge>[
      for (final edge in widget.edges)
        if (edge.fromId != node.id && edge.toId != node.id) edge,
    ]);
    widget.onNodeDelete?.call(node);
    setState(() => _selectedNodeId = null);
  }

  void _zoomBy(double factor) {
    setState(() => _scale = (_scale * factor).clamp(0.5, 2.0));
  }

  void _resetView() {
    setState(() {
      _scale = 1;
      _pan = Offset.zero;
    });
  }

  Color _toneColor(LxWorkflowTone? tone, LxPalette palette) {
    switch (tone) {
      case LxWorkflowTone.primary:
        return palette.primary;
      case LxWorkflowTone.accent:
        return palette.accent;
      case LxWorkflowTone.success:
        return palette.success;
      case LxWorkflowTone.warning:
        return palette.warning;
      case LxWorkflowTone.danger:
        return palette.danger;
      case LxWorkflowTone.neutral:
      case null:
        return palette.textMuted;
    }
  }

  IconData _kindIcon(LxWorkflowNodeKind kind) {
    switch (kind) {
      case LxWorkflowNodeKind.trigger:
        return Icons.bolt_rounded;
      case LxWorkflowNodeKind.action:
        return Icons.play_circle_outline_rounded;
      case LxWorkflowNodeKind.condition:
        return Icons.call_split_rounded;
      case LxWorkflowNodeKind.delay:
        return Icons.timer_outlined;
      case LxWorkflowNodeKind.approval:
        return Icons.fact_check_outlined;
      case LxWorkflowNodeKind.end:
        return Icons.flag_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final width = _canvasWidth;
    final height = _canvasHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                widget.title,
                style: tokens.label.copyWith(
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Zoom out',
              onPressed: () => _zoomBy(0.9),
              icon: const Icon(Icons.zoom_out_rounded, size: 18),
            ),
            Text('${(_scale * 100).round()}%', style: tokens.caption),
            IconButton(
              tooltip: 'Zoom in',
              onPressed: () => _zoomBy(1.1),
              icon: const Icon(Icons.zoom_in_rounded, size: 18),
            ),
            IconButton(
              tooltip: 'Reset view',
              onPressed: _resetView,
              icon: const Icon(Icons.center_focus_strong_rounded, size: 18),
            ),
            IconButton(
              tooltip: 'Add node',
              onPressed: _addNode,
              icon: const Icon(Icons.add_rounded, size: 20),
            ),
            IconButton(
              tooltip: 'Duplicate selected',
              onPressed: _selectedNodeId == null ? null : _duplicateSelected,
              icon: const Icon(Icons.copy_rounded, size: 18),
            ),
            IconButton(
              tooltip: 'Delete selected',
              onPressed: _selectedNodeId == null ? null : _deleteSelected,
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (widget.nodes.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: palette.surfaceSubtle ?? palette.surface,
              borderRadius: BorderRadius.circular(tokens.radius - 6),
              border: Border.all(color: palette.border),
            ),
            child: Text(
              widget.emptyLabel,
              textAlign: TextAlign.center,
              style: tokens.caption,
            ),
          )
        else
          Container(
            height: 420,
            decoration: BoxDecoration(
              color: palette.surfaceSubtle ?? palette.surface,
              borderRadius: BorderRadius.circular(tokens.radius - 4),
              border: Border.all(color: palette.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanUpdate: (details) =>
                  setState(() => _pan = _pan + details.delta),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: width,
                  height: height,
                  child: Transform.translate(
                    offset: _pan,
                    child: Transform.scale(
                      scale: _scale,
                      alignment: Alignment.topLeft,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          const Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(painter: _LxGridPainter()),
                            ),
                          ),
                          // Edges are painted under the node cards.
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _LxEdgePainter(
                                nodes: widget.nodes,
                                edges: widget.edges,
                                nodeWidth: widget.nodeWidth,
                                nodeHeight: widget.nodeHeight,
                                colorFor: (tone) => _toneColor(tone, palette),
                                labelStyle: tokens.caption.copyWith(
                                  color: palette.textMuted,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                          for (final node in widget.nodes)
                            Positioned(
                              left: node.x,
                              top: node.y,
                              width: widget.nodeWidth,
                              height: widget.nodeHeight,
                              child: _buildNode(context, node, palette, tokens),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        Text(
          _connectFromId == null
              ? 'Tap a node to select. Tap two nodes in turn to connect them.'
              : 'Select the target node to finish the connection.',
          style: tokens.caption,
        ),
      ],
    );
  }

  Widget _buildNode(
    BuildContext context,
    LxWorkflowNode node,
    LxPalette palette,
    LxTokens tokens,
  ) {
    final selected = node.id == _selectedNodeId;
    final connecting = node.id == _connectFromId;
    final tone = _toneColor(node.tone, palette);
    final accent = connecting ? palette.primary : tone;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _handleTap(node),
      onPanStart: (_) => _startDrag(node),
      onPanUpdate: (details) => _onDragUpdate(details, node),
      onPanEnd: (_) => _onDragEnd(node),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(tokens.radius - 4),
          border: Border.all(
            color: selected || connecting ? palette.primary : palette.border,
            width: selected || connecting ? 1.6 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_kindIcon(node.kind), size: 16, color: accent),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      node.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.label.copyWith(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (node.subtitle != null)
                      Text(
                        node.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.caption,
                      ),
                  ],
                ),
              ),
              if (node.badge != null) ...<Widget>[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    node.badge!,
                    style: tokens.caption.copyWith(color: tone, fontSize: 10),
                  ),
                ),
              ],
              if (node.locked)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4),
                  child: Icon(
                    Icons.lock_rounded,
                    size: 12,
                    color: palette.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Faint logical grid drawn behind the workflow canvas.
class _LxGridPainter extends CustomPainter {
  const _LxGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x14000000)
      ..strokeWidth = 1;
    const step = 20.0;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LxGridPainter oldDelegate) => false;
}

/// Paints curved connectors between workflow nodes with optional labels.
class _LxEdgePainter extends CustomPainter {
  const _LxEdgePainter({
    required this.nodes,
    required this.edges,
    required this.nodeWidth,
    required this.nodeHeight,
    required this.colorFor,
    required this.labelStyle,
  });

  final List<LxWorkflowNode> nodes;
  final List<LxWorkflowEdge> edges;
  final double nodeWidth;
  final double nodeHeight;
  final Color Function(LxWorkflowTone?) colorFor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final byId = <String, LxWorkflowNode>{
      for (final node in nodes) node.id: node,
    };
    for (final edge in edges) {
      final from = byId[edge.fromId];
      final to = byId[edge.toId];
      if (from == null || to == null) continue;
      final start = Offset(from.x + nodeWidth, from.y + nodeHeight / 2);
      final end = Offset(to.x, to.y + nodeHeight / 2);
      final color = colorFor(edge.tone);
      final paint = Paint()
        ..color = color
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;

      final midX = (start.dx + end.dx) / 2;
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(midX, start.dy, midX, end.dy, end.dx, end.dy);
      canvas.drawPath(path, paint);

      // Arrow head at the target input.
      final arrow = Path()
        ..moveTo(end.dx, end.dy)
        ..lineTo(end.dx - 7, end.dy - 4)
        ..lineTo(end.dx - 7, end.dy + 4)
        ..close();
      canvas.drawPath(arrow, Paint()..color = color);

      if (edge.label != null) {
        final painter = TextPainter(
          text: TextSpan(text: edge.label, style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        painter.paint(canvas, Offset(midX - painter.width / 2, start.dy - 14));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LxEdgePainter oldDelegate) =>
      oldDelegate.nodes != nodes ||
      oldDelegate.edges != edges ||
      oldDelegate.nodeWidth != nodeWidth ||
      oldDelegate.nodeHeight != nodeHeight;
}
