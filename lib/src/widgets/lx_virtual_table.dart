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

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Height of the pinned table header row.
const double kLxTableHeaderHeight = 48;

/// Height of a single body row. Rows are fixed-height so the list can be
/// virtualized without measuring every child up front.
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
  double? maxViewportHeight,
}) {
  final bodyHeight = lxTableBodyHeight(rowCount, rowHeight: rowHeight);
  if (bodyHeight <= 0) return 0;
  final fallback = maxViewportHeight ?? kLxTableUnboundedViewport;
  final bounded = constraints.hasBoundedHeight && constraints.maxHeight.isFinite
      ? math.min(constraints.maxHeight, fallback)
      : fallback;
  return math.min(bodyHeight, bounded);
}

/// A virtualized table that pins a header row and lazily builds body rows.
///
/// Columns are laid out with equal flex so the header and every body row
/// share the same cell geometry. The horizontal extent is driven by
/// [minTableWidth], keeping the header and rows aligned inside one scroll
/// view.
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
        );
      },
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final viewportHeight = lxTableResolveViewportHeight(
          constraints,
          rowCount,
          rowHeight: rowHeight,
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
class _LxVirtualTableRow extends StatelessWidget {
  const _LxVirtualTableRow({
    required this.height,
    required this.minTableWidth,
    required this.columnSpacing,
    required this.horizontalMargin,
    required this.columnFlex,
    required this.decoration,
    required this.style,
    required this.cells,
  });

  final double height;
  final double minTableWidth;
  final double columnSpacing;
  final double horizontalMargin;
  final List<int> columnFlex;
  final BoxDecoration decoration;
  final TextStyle style;
  final List<Widget> cells;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: minTableWidth,
      decoration: decoration,
      padding: EdgeInsetsDirectional.only(
        start: horizontalMargin,
        end: horizontalMargin,
      ),
      child: Row(
        children: <Widget>[
          for (var i = 0; i < cells.length; i++) ...<Widget>[
            Expanded(
              flex: i < columnFlex.length ? columnFlex[i] : 1,
              child: DefaultTextStyle(
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: cells[i],
                ),
              ),
            ),
            if (i < cells.length - 1) SizedBox(width: columnSpacing),
          ],
        ],
      ),
    );
  }
}
