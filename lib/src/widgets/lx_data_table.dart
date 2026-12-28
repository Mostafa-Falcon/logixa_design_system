import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';
import 'package:logixa_design_system/src/widgets/lx_empty_state.dart';
import 'package:logixa_design_system/src/widgets/lx_skeleton.dart';

/// Responsive data table wrapped in an [LxCard] with branded header row,
/// loading skeleton state, optional toolbar/footer slots, and optional
/// mobile card list fallback via [mobileItemBuilder].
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
        child: Column(
          children: <Widget>[
            for (var i = 0; i < rows.length; i++) ...<Widget>[
              mobileItemBuilder!(context, i),
              if (i < rows.length - 1) const SizedBox(height: 10),
            ],
          ],
        ),
      );
    } else {
      body = LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                columns: <DataColumn>[
                  for (final title in columns) DataColumn(label: Text(title)),
                ],
                rows: rows,
                columnSpacing: columnSpacing,
                horizontalMargin: horizontalMargin,
                headingRowHeight: 48,
                headingRowColor: WidgetStateProperty.all(
                  palette.effectiveSurfaceSubtle,
                ),
                headingTextStyle: tokens.label,
                dataTextStyle: tokens.body,
                dataRowMinHeight: 52,
                dataRowMaxHeight: 62,
                border: TableBorder(
                  horizontalInside: BorderSide(
                    color: palette.border.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ),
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
