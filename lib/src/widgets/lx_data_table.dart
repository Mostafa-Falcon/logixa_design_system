import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';
import 'package:logixa_design_system/src/widgets/lx_empty_state.dart';
import 'package:logixa_design_system/src/widgets/lx_skeleton.dart';
import 'package:logixa_design_system/src/widgets/lx_virtual_table.dart';

/// Responsive data table wrapped in an [LxCard] with branded header row,
/// loading skeleton state, optional toolbar/footer slots, and optional
/// mobile card list fallback via [mobileItemBuilder].
///
/// Rows are rendered lazily through a `ListView.builder`, so only the rows
/// visible in the viewport are built. The pinned header row scrolls
/// horizontally with the body so columns stay aligned for large datasets.
class LxDataTable extends StatelessWidget {
  const LxDataTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.emptyTitle,
    this.emptySubtitle,
    this.emptyIcon = Icons.inbox_rounded,
    this.emptyAction,
    this.columnSpacing = 26,
    this.horizontalMargin = 22,
    this.loading = false,
    this.header,
    this.footer,
    this.mobileItemBuilder,
  });

  final List<String> columns;
  final List<DataRow> rows;
  final String emptyTitle;
  final String? emptySubtitle;
  final IconData emptyIcon;
  final Widget? emptyAction;
  final double columnSpacing;
  final double horizontalMargin;
  final bool loading;
  final Widget? header;
  final Widget? footer;
  final Widget Function(BuildContext context, int index)? mobileItemBuilder;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isMobile = LxResponsive.isMobile(context);

    Widget body;
    if (loading) {
      body = Semantics(
        label: 'Loading table',
        liveRegion: true,
        child: const ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.all(18),
            child: Column(
              children: <Widget>[
                LxSkeleton(height: 40),
                SizedBox(height: 12),
                LxSkeleton(height: 44),
                SizedBox(height: 10),
                LxSkeleton(height: 44),
                SizedBox(height: 10),
                LxSkeleton(height: 44),
              ],
            ),
          ),
        ),
      );
    } else if (rows.isEmpty) {
      body = Center(
        child: LxEmptyState(
          title: emptyTitle,
          subtitle: emptySubtitle,
          icon: emptyIcon,
          action: emptyAction,
        ),
      );
    } else if (isMobile && mobileItemBuilder != null) {
      body = Padding(
        padding: const EdgeInsets.all(12),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rows.length,
          separatorBuilder: (BuildContext context, int index) =>
              const SizedBox(height: 10),
          itemBuilder: (BuildContext context, int i) =>
              mobileItemBuilder!(context, i),
        ),
      );
    } else {
      body = LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // Natural width of the table: enough room for every column plus the
          // configured spacing and margins. The table scrolls horizontally
          // when the viewport is narrower.
          final viewportWidth =
              constraints.hasBoundedWidth && constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : 0.0;
          final minTableWidth = viewportWidth.clamp(0.0, double.infinity);
          return LxVirtualTable(
            columns: <Widget>[
              for (final title in columns)
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
            rowCount: rows.length,
            minTableWidth: minTableWidth,
            columnSpacing: columnSpacing,
            horizontalMargin: horizontalMargin,
            headingHeight: 48,
            rowHeight: kLxTableRowHeight,
            rowBuilder: (BuildContext context, int index) {
              final row = rows[index];
              return <Widget>[for (final cell in row.cells) cell.child];
            },
          );
        },
      );
    }

    return LxCard(
      padding: EdgeInsets.zero,
      hoverElevation: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (header != null) ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: header,
            ),
            Divider(color: palette.border, height: 1),
          ],
          body,
          if (footer != null) ...<Widget>[
            Divider(color: palette.border, height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: footer,
            ),
          ],
        ],
      ),
    );
  }
}
