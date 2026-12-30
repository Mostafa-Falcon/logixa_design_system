/// Shared geometry and primitives for Logixa's virtualized tables.
///
/// Both `LxDataTable` and `LxEnterpriseTable` render rows inside a
/// `ListView.builder`, so a viewport only ever builds the rows that are
/// visible plus a small overscan. This keeps very large datasets cheap to
/// scroll and dispose while preserving the Material table look (header row,
/// per-row borders, selection and pointer states).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Height of the pinned table header row.
const double kLxTableHeaderHeight = 48;

/// Height of a single body row.
///
/// Rows are fixed-height so the list can be virtualized with an `itemExtent`
/// without measuring every child up front. Because of that, a cell is always
/// laid out on one line and truncated with an ellipsis — see the
/// [LxVirtualTable] docs for what to do when you need multi-line or
/// variable-height content.
const double kLxTableRowHeight = 52;

/// Height of a compact body row.
const double kLxTableCompactRowHeight = 42;

/// Vertical overscan applied above and below the viewport so quick scrolls do
/// not show empty gaps while the next rows are built.
const double kLxTableOverscan = 320;

/// Height of the table viewport when placed in an unbounded vertical context.
///
/// A `ListView` needs a bounded main-axis extent; when the table is placed
/// inside a `SingleChildScrollView` the incoming height is unbounded, so we
/// cap the viewport and let the inner list scroll.
const double kLxTableUnboundedViewport = 420;

/// Total height of [rowCount] fixed-height rows.
double lxTableBodyHeight(
  int rowCount, {
  double rowHeight = kLxTableRowHeight,
}) => rowCount * rowHeight;

/// Resolves the height of a table viewport.
///
/// Uses the incoming bounded height when available, otherwise falls back to
/// [kLxTableUnboundedViewport]. The viewport never exceeds the full body
/// height, so short tables do not reserve empty scroll space.
double lxTableResolveViewportHeight(
  BoxConstraints constraints,
  int rowCount, {
  double rowHeight = kLxTableRowHeight,
  double headingHeight = 0,
  double? maxViewportHeight,
}) {
  final bodyHeight = lxTableBodyHeight(rowCount, rowHeight: rowHeight);
  if (bodyHeight <= 0) return 0;
  final totalHeight = headingHeight + bodyHeight;
  final fallback =
      (maxViewportHeight ?? kLxTableUnboundedViewport) + headingHeight;
  final bounded = constraints.hasBoundedHeight && constraints.maxHeight.isFinite
      ? math.min(constraints.maxHeight, fallback)
      : fallback;
  return math.min(totalHeight, bounded);
}

/// A virtualized table that pins a header row and lazily builds body rows.
///
/// Columns are laid out with equal flex so the header and every body row
/// share the same cell geometry. The horizontal extent is driven by
/// [minTableWidth], keeping the header and rows aligned inside one scroll
/// view.
///
/// ## Virtualization limits
///
/// The table trades layout flexibility for O(viewport) build cost:
///
/// - **Fixed row height.** Every body row is exactly [rowHeight] tall
///   (52 px by default, 42 px for `LxDataTable` compact rows) and the list is
///   driven by `ListView.builder(itemExtent: rowHeight)`. Rows do not grow
///   with their content, so variable-height rows are not supported.
/// - **Single-line cells.** Each cell is laid out on one line and truncated
///   with an ellipsis. A cell widget that asks for more lines (for example
///   `Text(..., maxLines: 3)`) is clamped back to one line with
///   [TextOverflow.ellipsis], so multi-line content can never grow past the
///   fixed row height or overlap the next row.
/// - **Small screens.** Below [minTableWidth] the header and body scroll
///   horizontally together; columns keep their flex ratios and are never
///   squeezed below the minimum table width.
///
/// When a design needs multi-line or variable-height cells, render the data
/// with a non-virtualized layout (a `Column` of cards, or a `ListView` with
/// `prototypeItem`/`SliverList` whose children size themselves) instead of
/// [LxVirtualTable]. Keeping [LxVirtualTable] for dense, uniform rows is what
/// makes 10k+ row tables cheap.
class LxVirtualTable extends StatelessWidget {
  const LxVirtualTable({
    super.key,
    required this.columns,
    required this.rowCount,
    required this.rowBuilder,
    required this.minTableWidth,
    this.columnSpacing = 22,
    this.horizontalMargin = 18,
    this.headingHeight = kLxTableHeaderHeight,
    this.rowHeight = kLxTableRowHeight,
    this.columnFlex,
    this.controller,
    this.maxViewportHeight,
    this.onRowTap,
  });

  /// Header cells, already built as widgets.
  final List<Widget> columns;

  /// Number of body rows to render lazily.
  final int rowCount;

  /// Builds the cells for the row at the given index.
  final List<Widget> Function(BuildContext context, int index) rowBuilder;

  /// Minimum width of the table; the table grows horizontally past this.
  final double minTableWidth;
  final double columnSpacing;
  final double horizontalMargin;
  final double headingHeight;
  final double rowHeight;

  /// Optional per-column flex values. Defaults to equal flex for every column.
  final List<int>? columnFlex;

  /// Optional controller for programmatic scrolling of the inner list.
  final ScrollController? controller;

  /// Optional cap on the table viewport height. Defaults to
  /// [kLxTableUnboundedViewport] when the incoming height is unbounded.
  final double? maxViewportHeight;

  /// Called with the row index when a body row is tapped.
  ///
  /// When non-null every body row becomes an interactive target with pointer
  /// feedback (hover and pressed tint). Nested interactive cells — checkboxes,
  /// action menus, buttons — still receive their own taps first; the row
  /// handler only fires when the tap reaches the row itself.
  final ValueChanged<int>? onRowTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final border = palette.border.withValues(alpha: 0.65);
    final flex = _resolveFlex(columns.length);

    final header = _LxVirtualTableRow(
      height: headingHeight,
      minTableWidth: minTableWidth,
      columnSpacing: columnSpacing,
      horizontalMargin: horizontalMargin,
      columnFlex: flex,
      decoration: BoxDecoration(
        color: palette.effectiveSurfaceSubtle,
        border: Border(bottom: BorderSide(color: border)),
      ),
      style: tokens.label,
      cells: columns,
    );

    final list = ListView.builder(
      controller: controller,
      padding: EdgeInsets.zero,
      itemCount: rowCount,
      itemExtent: rowHeight,
      cacheExtent: kLxTableOverscan,
      itemBuilder: (BuildContext context, int index) {
        return _LxVirtualTableRow(
          height: rowHeight,
          minTableWidth: minTableWidth,
          columnSpacing: columnSpacing,
          horizontalMargin: horizontalMargin,
          columnFlex: flex,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: border)),
          ),
          style: tokens.body,
          cells: rowBuilder(context, index),
          onTap: onRowTap == null ? null : () => onRowTap!(index),
        );
      },
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final viewportHeight = lxTableResolveViewportHeight(
          constraints,
          rowCount,
          rowHeight: rowHeight,
          headingHeight: headingHeight,
          maxViewportHeight: maxViewportHeight,
        );
        return SizedBox(
          height: viewportHeight,
          child: _LxHorizontalTableScroll(
            minTableWidth: minTableWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                header,
                Expanded(child: list),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Builds a flex list for [columnCount] columns.
  List<int> _resolveFlex(int columnCount) {
    final provided = columnFlex;
    if (provided != null && provided.length == columnCount) {
      return provided;
    }
    return List<int>.filled(columnCount, 1);
  }
}

/// Shared horizontal scroll wrapper that guarantees both the header and the
/// virtualized rows are at least [minTableWidth] wide.
class _LxHorizontalTableScroll extends StatelessWidget {
  const _LxHorizontalTableScroll({
    required this.minTableWidth,
    required this.child,
  });

  final double minTableWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(width: minTableWidth, child: child),
    );
  }
}

/// One header or body row with flex columns and a per-row border.
///
/// When [onTap] is set the row becomes an interactive target: it shows a
/// pointer cursor, a tinted hover state and a slightly stronger pressed tint
/// so a tap on any cell reads as a tap on the whole row.
class _LxVirtualTableRow extends StatefulWidget {
  const _LxVirtualTableRow({
    required this.height,
    required this.minTableWidth,
    required this.columnSpacing,
    required this.horizontalMargin,
    required this.columnFlex,
    required this.decoration,
    required this.style,
    required this.cells,
    this.onTap,
  });

  final double height;
  final double minTableWidth;
  final double columnSpacing;
  final double horizontalMargin;
  final List<int> columnFlex;
  final BoxDecoration decoration;
  final TextStyle style;
  final List<Widget> cells;
  final VoidCallback? onTap;

  @override
  State<_LxVirtualTableRow> createState() => _LxVirtualTableRowState();
}

class _LxVirtualTableRowState extends State<_LxVirtualTableRow> {
  bool _hovered = false;
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = LxTokens.of(context).palette;
    final onTap = widget.onTap;

    Widget row = Container(
      height: widget.height,
      width: widget.minTableWidth,
      decoration: widget.decoration,
      padding: EdgeInsetsDirectional.only(
        start: widget.horizontalMargin,
        end: widget.horizontalMargin,
      ),
      child: Row(
        children: <Widget>[
          for (var i = 0; i < widget.cells.length; i++) ...<Widget>[
            Expanded(
              flex: i < widget.columnFlex.length ? widget.columnFlex[i] : 1,
              child: DefaultTextStyle(
                style: widget.style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: _LxSingleLineAlign(
                  alignment: AlignmentDirectional.centerStart,
                  child: widget.cells[i],
                ),
              ),
            ),
            if (i < widget.cells.length - 1)
              SizedBox(width: widget.columnSpacing),
          ],
        ],
      ),
    );

    if (onTap == null) return row;

    // The tint lives in an overlay so it never shifts the row's geometry:
    // rows stay exactly [widget.height] tall for the virtualized list.
    final tint = _pressed
        ? palette.primary.withValues(alpha: 0.14)
        : _hovered
        ? palette.primary.withValues(alpha: 0.06)
        : Colors.transparent;

    row = Stack(
      children: <Widget>[
        row,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedContainer(
              duration: context.lxMotionDuration(
                const Duration(milliseconds: 120),
              ),
              curve: Curves.easeOut,
              color: tint,
            ),
          ),
        ),
      ],
    );

    row = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: onTap,
        child: row,
      ),
    );

    return row;
  }
}

/// Enforces the single-line cell contract of virtualized rows.
///
/// [DefaultTextStyle.maxLines] is only a default: a `Text` widget with an
/// explicit `maxLines` wins over it. The cell is passed to the table's own
/// [Align] as an argument, and that [Align]'s element is what calls
/// `updateChild` for the cell — so the table replaces it with
/// [_LxSingleLineAlign], an [Align] subclass whose element rewrites the cell
/// before it is mounted.
///
/// The rewrite turns a [Text] / `Text.rich` into the same text with
/// `maxLines: 1` and [TextOverflow.ellipsis], and a raw [RichText] into
/// [_ClampedRichText], which pins the same values on its [RenderParagraph].
/// Any other widget is returned unchanged so non-text cells (icons, chips,
/// checkboxes) keep their exact widget identity and layout.
class _LxSingleLineAlign extends Align {
  const _LxSingleLineAlign({super.alignment, required super.child});

  @override
  SingleChildRenderObjectElement createElement() =>
      _LxSingleLineAlignElement(this);
}

/// [SingleChildRenderObjectElement] that clamps the widget its [Align] child
/// builds.
///
/// [Align] is a [SingleChildRenderObjectWidget], so its element is the one
/// that calls `updateChild` for the cell. Overriding that call lets the
/// table rewrite the cell widget — the only point where it still controls
/// what the cell renders — before the cell's element is mounted.
class _LxSingleLineAlignElement extends SingleChildRenderObjectElement {
  _LxSingleLineAlignElement(_LxSingleLineAlign super.widget);

  @override
  Element? updateChild(Element? child, Widget? newWidget, Object? newSlot) {
    return super.updateChild(child, _clampCellWidget(newWidget), newSlot);
  }
}

/// Rewrites a cell widget so its text is laid out on a single ellipsized line.
///
/// - [Text] and `Text.rich` are rebuilt with `maxLines: 1` and
///   [TextOverflow.ellipsis].
/// - [RichText] is rebuilt as [_ClampedRichText].
/// - Any other widget is returned unchanged so non-text cells keep their
///   exact widget identity and layout.
Widget? _clampCellWidget(Widget? widget) {
  if (widget is RichText && widget is! _ClampedRichText) {
    return _ClampedRichText.from(widget);
  }
  if (widget is Text &&
      (widget.maxLines != 1 || widget.overflow != TextOverflow.ellipsis)) {
    return Text.rich(
      widget.textSpan ?? TextSpan(text: widget.data),
      key: widget.key,
      style: widget.style,
      strutStyle: widget.strutStyle,
      textAlign: widget.textAlign,
      textDirection: widget.textDirection,
      locale: widget.locale,
      softWrap: widget.softWrap,
      overflow: TextOverflow.ellipsis,
      textScaler: widget.textScaler,
      maxLines: 1,
      semanticsLabel: widget.semanticsLabel,
      semanticsIdentifier: widget.semanticsIdentifier,
      textWidthBasis: widget.textWidthBasis,
      textHeightBehavior: widget.textHeightBehavior,
      selectionColor: widget.selectionColor,
    );
  }
  return widget;
}

/// A [RichText] that always renders on a single line with an ellipsis.
///
/// Subclasses [RichText] so it is layout-compatible with the widget it
/// replaces: `Align`, `Expanded` and the rest of the table geometry treat it
/// as the same box. The [RenderParagraph] it creates is pinned to
/// `maxLines: 1` and [TextOverflow.ellipsis].
class _ClampedRichText extends RichText {
  _ClampedRichText.from(RichText source)
    : super(
        text: source.text,
        textAlign: source.textAlign,
        textDirection: source.textDirection,
        locale: source.locale,
        softWrap: source.softWrap,
        overflow: TextOverflow.ellipsis,
        textScaler: source.textScaler,
        maxLines: 1,
        strutStyle: source.strutStyle,
        textWidthBasis: source.textWidthBasis,
        textHeightBehavior: source.textHeightBehavior,
        selectionColor: source.selectionColor,
      );

  @override
  RenderParagraph createRenderObject(BuildContext context) {
    return super.createRenderObject(context)
      ..maxLines = 1
      ..overflow = TextOverflow.ellipsis;
  }

  @override
  void updateRenderObject(BuildContext context, RenderParagraph renderObject) {
    super.updateRenderObject(context, renderObject);
    renderObject
      ..maxLines = 1
      ..overflow = TextOverflow.ellipsis;
  }
}
