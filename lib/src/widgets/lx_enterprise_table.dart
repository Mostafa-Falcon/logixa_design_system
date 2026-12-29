import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_action_menu.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';
import 'package:logixa_design_system/src/widgets/lx_column_picker.dart';
import 'package:logixa_design_system/src/widgets/lx_empty_state.dart';
import 'package:logixa_design_system/src/widgets/lx_pagination.dart';
import 'package:logixa_design_system/src/widgets/lx_search_bar.dart';
import 'package:logixa_design_system/src/widgets/lx_skeleton.dart';
import 'package:logixa_design_system/src/widgets/lx_virtual_table.dart';

/// Column definition for [LxEnterpriseTable].
@immutable
class LxTableColumn<T> {
  const LxTableColumn({
    required this.key,
    required this.label,
    required this.cellBuilder,
    this.sortValue,
    this.visibleByDefault = true,
    this.numeric = false,
  });

  final String key;
  final String label;
  final Widget Function(BuildContext context, T item) cellBuilder;
  final Comparable<Object>? Function(T item)? sortValue;
  final bool visibleByDefault;
  final bool numeric;
}

/// Lightweight interface for custom table export actions (Excel, CSV, PDF)
/// without pulling heavy file-writing libraries into logixa_design_system.
abstract interface class LxTableExportAdapter<T> {
  /// Invoked when the user triggers a CSV export action.
  Future<void> exportCsv(
    BuildContext context,
    List<T> data,
    List<LxTableColumn<T>> columns,
  );

  /// Invoked when the user triggers a PDF/Print export action.
  Future<void> exportPdf(
    BuildContext context,
    List<T> data,
    List<LxTableColumn<T>> columns,
  );
}

/// Full-featured enterprise ERP data grid with live search, column sorting,
/// column visibility toggle, density switch, row selection + bulk actions,
/// export/print/refresh toolbar buttons, pagination, and automatic mobile cards.
class LxEnterpriseTable<T> extends StatefulWidget {
  const LxEnterpriseTable({
    super.key,
    required this.items,
    required this.columns,
    this.emptyTitle = 'لا توجد بيانات مطابقة',
    this.emptySubtitle,
    this.searchHint = 'بحث سريع في الجدول...',
    this.searchMatcher,
    this.selectable = false,
    this.stickyLeadingColumns = 0,
    this.bulkActionsBuilder,
    this.rowActionsBuilder,
    this.onRowAction,
    this.onRowTap,
    this.mobileCardBuilder,
    this.loading = false,
    this.pageSizeOptions = const <int>[10, 25, 50],
    this.initialPageSize = 25,
    this.exportAdapter,
    this.onExportExcel,
    this.onExportCsv,
    this.onPrint,
    this.onRefresh,
  });

  final LxTableExportAdapter<T>? exportAdapter;

  final List<T> items;
  final List<LxTableColumn<T>> columns;
  final String emptyTitle;
  final String? emptySubtitle;
  final String searchHint;
  final bool Function(T item, String query)? searchMatcher;
  final bool selectable;
  final int stickyLeadingColumns;
  final List<Widget> Function(List<T> selected)? bulkActionsBuilder;
  final List<LxActionMenuItem<String>> Function(T item)? rowActionsBuilder;
  final void Function(T item, String action)? onRowAction;
  final ValueChanged<T>? onRowTap;
  final Widget Function(BuildContext context, T item)? mobileCardBuilder;
  final bool loading;
  final List<int> pageSizeOptions;
  final int initialPageSize;
  final VoidCallback? onExportExcel;
  final VoidCallback? onExportCsv;
  final VoidCallback? onPrint;
  final VoidCallback? onRefresh;

  @override
  State<LxEnterpriseTable<T>> createState() => _LxEnterpriseTableState<T>();
}

class _LxEnterpriseTableState<T> extends State<LxEnterpriseTable<T>> {
  String _query = '';
  String? _sortKey;
  bool _sortAsc = true;
  bool _compact = false;
  late int _pageSize;
  int _page = 1;
  late Set<String> _visibleKeys;
  final Set<T> _selected = <T>{};

  @override
  void initState() {
    super.initState();
    _pageSize = widget.initialPageSize;
    _visibleKeys = <String>{
      for (final col in widget.columns)
        if (col.visibleByDefault) col.key,
    };
    if (_visibleKeys.isEmpty && widget.columns.isNotEmpty) {
      _visibleKeys.add(widget.columns.first.key);
    }
  }

  @override
  void didUpdateWidget(covariant LxEnterpriseTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      final currentSet = widget.items.toSet();
      _selected.removeWhere((T item) => !currentSet.contains(item));
    }
    if (oldWidget.columns != widget.columns) {
      final validKeys = widget.columns
          .map((LxTableColumn<T> c) => c.key)
          .toSet();
      _visibleKeys.removeWhere((String k) => !validKeys.contains(k));
      if (_visibleKeys.isEmpty && widget.columns.isNotEmpty) {
        _visibleKeys.add(widget.columns.first.key);
      }
    }
  }

  List<T> get _processedItems {
    final q = _query.trim().toLowerCase();
    final list = q.isEmpty || widget.searchMatcher == null
        ? List<T>.of(widget.items)
        : widget.items
              .where((T item) => widget.searchMatcher!(item, q))
              .toList();

    if (_sortKey != null) {
      final col = widget.columns.cast<LxTableColumn<T>?>().firstWhere(
        (LxTableColumn<T>? c) => c?.key == _sortKey,
        orElse: () => null,
      );
      if (col != null && col.sortValue != null) {
        list.sort((T a, T b) {
          final va = col.sortValue!(a);
          final vb = col.sortValue!(b);
          if (va == null && vb == null) return 0;
          if (va == null) return _sortAsc ? -1 : 1;
          if (vb == null) return _sortAsc ? 1 : -1;
          final cmp = Comparable.compare(va, vb);
          return _sortAsc ? cmp : -cmp;
        });
      }
    }
    return list;
  }

  void _toggleSort(String key) {
    setState(() {
      if (_sortKey == key) {
        _sortAsc = !_sortAsc;
      } else {
        _sortKey = key;
        _sortAsc = true;
      }
      _page = 1;
    });
  }

  void _toggleColumn(String key) {
    setState(() {
      if (_visibleKeys.contains(key)) {
        if (_visibleKeys.length > 1) _visibleKeys.remove(key);
      } else {
        _visibleKeys.add(key);
      }
    });
  }

  /// Builds a header cell, adding the sort affordance when the column is
  /// sortable.
  Widget _buildHeaderCell(LxTableColumn<T> col) {
    if (col.sortValue == null) return Text(col.label);
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return InkWell(
      onTap: () => _toggleSort(col.key),
      borderRadius: BorderRadius.circular(6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: Text(
              col.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            _sortKey == col.key
                ? (_sortAsc
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded)
                : Icons.swap_vert_rounded,
            size: 15,
            color: _sortKey == col.key ? palette.primary : palette.textMuted,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isMobile = LxResponsive.isMobile(context);

    final filtered = _processedItems;
    final totalCount = filtered.length;
    final totalPages = (totalCount / _pageSize).ceil().clamp(1, 9999);
    if (_page > totalPages) _page = totalPages;
    final startIdx = ((_page - 1) * _pageSize).clamp(0, totalCount);
    final endIdx = (startIdx + _pageSize).clamp(0, totalCount);
    final pageItems = filtered.sublist(startIdx, endIdx);
    final visibleColumns = widget.columns
        .where((LxTableColumn<T> c) => _visibleKeys.contains(c.key))
        .toList();

    final allPageSelected =
        pageItems.isNotEmpty && pageItems.every(_selected.contains);

    final toolbar = Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        if (widget.searchMatcher != null)
          LxSearchBar(
            hint: widget.searchHint,
            width: isMobile ? double.infinity : 280,
            expanded: isMobile,
            onChanged: (String v) => setState(() {
              _query = v;
              _page = 1;
            }),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            if (!isMobile) ...<Widget>[
              Text('عرض', style: tokens.caption),
              LxPillSelect<int>(
                value: _pageSize,
                items: widget.pageSizeOptions,
                onSelected: (int v) => setState(() {
                  _pageSize = v;
                  _page = 1;
                }),
              ),
              LxColumnPicker(
                columns: <LxColumnOption>[
                  for (final col in widget.columns)
                    LxColumnOption(
                      key: col.key,
                      label: col.label,
                      visible: _visibleKeys.contains(col.key),
                    ),
                ],
                onToggle: _toggleColumn,
              ),
              LxIconButton(
                icon: _compact
                    ? Icons.view_agenda_outlined
                    : Icons.density_small_rounded,
                tooltip: _compact ? 'عرض مريح' : 'عرض مضغوط',
                filled: true,
                size: 38,
                onPressed: () => setState(() => _compact = !_compact),
              ),
            ],
            if (widget.onExportExcel != null)
              LxIconButton(
                icon: Icons.table_view_rounded,
                tooltip: 'تصدير Excel',
                color: palette.success,
                filled: true,
                size: 38,
                onPressed: widget.onExportExcel,
              ),
            if (widget.onExportCsv != null)
              LxIconButton(
                icon: Icons.download_rounded,
                tooltip: 'تصدير CSV',
                color: palette.primary,
                filled: true,
                size: 38,
                onPressed: widget.onExportCsv,
              ),
            if (widget.onPrint != null)
              LxIconButton(
                icon: Icons.print_rounded,
                tooltip: 'طباعة',
                filled: true,
                size: 38,
                onPressed: widget.onPrint,
              ),
            if (widget.onRefresh != null)
              LxIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'تحديث',
                color: palette.primary,
                filled: true,
                size: 38,
                onPressed: widget.onRefresh,
              ),
          ],
        ),
      ],
    );

    final bulkBar = widget.selectable && _selected.isNotEmpty
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: palette.primary.withValues(alpha: 0.08),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: palette.primary,
                    ),
                    Text(
                      'تم تحديد ${_selected.length} عنصر',
                      style: tokens.label.copyWith(color: palette.primary),
                    ),
                    TextButton(
                      onPressed: () => setState(_selected.clear),
                      child: const Text('إلغاء التحديد'),
                    ),
                  ],
                ),
                if (widget.bulkActionsBuilder != null)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.bulkActionsBuilder!(_selected.toList()),
                  ),
              ],
            ),
          )
        : null;

    Widget tableBody;
    if (widget.loading) {
      tableBody = const Padding(
        padding: EdgeInsets.all(18),
        child: Column(
          children: <Widget>[
            LxSkeleton(height: 40),
            SizedBox(height: 12),
            LxSkeleton(height: 42),
            SizedBox(height: 10),
            LxSkeleton(height: 42),
            SizedBox(height: 10),
            LxSkeleton(height: 42),
          ],
        ),
      );
    } else if (pageItems.isEmpty) {
      tableBody = Center(
        child: LxEmptyState(
          title: widget.emptyTitle,
          subtitle: widget.emptySubtitle,
        ),
      );
    } else if (isMobile) {
      tableBody = Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: <Widget>[
            for (var i = 0; i < pageItems.length; i++) ...<Widget>[
              if (widget.mobileCardBuilder != null)
                widget.mobileCardBuilder!(context, pageItems[i])
              else
                _AutoMobileRowCard<T>(
                  item: pageItems[i],
                  columns: visibleColumns,
                  selected: _selected.contains(pageItems[i]),
                  selectable: widget.selectable,
                  rowActionsBuilder: widget.rowActionsBuilder,
                  onRowAction: widget.onRowAction,
                  onTap: widget.onRowTap != null
                      ? () => widget.onRowTap!(pageItems[i])
                      : null,
                  onToggleSelect: (bool v) => setState(() {
                    if (v) {
                      _selected.add(pageItems[i]);
                    } else {
                      _selected.remove(pageItems[i]);
                    }
                  }),
                ),
              if (i < pageItems.length - 1) const SizedBox(height: 10),
            ],
          ],
        ),
      );
    } else {
      tableBody = LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final headingHeight = _compact ? 42.0 : 48.0;
          final rowHeight = _compact
              ? kLxTableCompactRowHeight
              : kLxTableRowHeight;
          final viewportWidth =
              constraints.hasBoundedWidth && constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : 0.0;
          final minTableWidth = viewportWidth.clamp(0.0, double.infinity);
          final stickyCount = widget.stickyLeadingColumns.clamp(
            0,
            visibleColumns.length,
          );

          // When the caller pins leading columns we render two side-by-side
          // virtualized tables: the fixed left segment and the horizontally
          // scrollable right segment.
          if (stickyCount > 0 && visibleColumns.isNotEmpty) {
            final stickyCols = visibleColumns.sublist(0, stickyCount);
            final scrollableCols = visibleColumns.sublist(stickyCount);
            final hasScrollable = scrollableCols.isNotEmpty;
            final hasActions = widget.rowActionsBuilder != null;

            final stickyWidth = math.min(
              minTableWidth * 0.45,
              math.max(180, stickyCols.length * 140 + 70).toDouble(),
            );
            final scrollableWidth = hasScrollable || hasActions
                ? math.max(minTableWidth - stickyWidth, 320).toDouble()
                : 0.0;

            final stickyHeader = <Widget>[
              if (widget.selectable)
                Checkbox(
                  value: allPageSelected,
                  onChanged: (bool? v) {
                    setState(() {
                      if (v ?? false) {
                        _selected.addAll(pageItems);
                      } else {
                        _selected.removeAll(pageItems);
                      }
                    });
                  },
                ),
              for (final col in stickyCols) _buildHeaderCell(col),
            ];
            final scrollableHeader = <Widget>[
              for (final col in scrollableCols) _buildHeaderCell(col),
              if (hasActions) const Text('الخيارات'),
            ];

            final stickyTable = LxVirtualTable(
              columns: stickyHeader,
              rowCount: pageItems.length,
              minTableWidth: stickyWidth,
              columnSpacing: 18,
              horizontalMargin: 14,
              headingHeight: headingHeight,
              rowHeight: rowHeight,
              onRowTap: widget.onRowTap == null
                  ? null
                  : (int index) => widget.onRowTap!(pageItems[index]),
              rowBuilder: (BuildContext context, int index) {
                final item = pageItems[index];
                return <Widget>[
                  if (widget.selectable)
                    Checkbox(
                      value: _selected.contains(item),
                      onChanged: (bool? v) {
                        setState(() {
                          if (v ?? false) {
                            _selected.add(item);
                          } else {
                            _selected.remove(item);
                          }
                        });
                      },
                    ),
                  for (final col in stickyCols) col.cellBuilder(context, item),
                ];
              },
            );

            final scrollableTable = hasScrollable || hasActions
                ? LxVirtualTable(
                    columns: scrollableHeader,
                    rowCount: pageItems.length,
                    minTableWidth: scrollableWidth,
                    columnSpacing: 22,
                    horizontalMargin: 18,
                    headingHeight: headingHeight,
                    rowHeight: rowHeight,
                    onRowTap: widget.onRowTap == null
                        ? null
                        : (int index) => widget.onRowTap!(pageItems[index]),
                    rowBuilder: (BuildContext context, int index) {
                      final item = pageItems[index];
                      return <Widget>[
                        for (final col in scrollableCols)
                          col.cellBuilder(context, item),
                        if (hasActions)
                          LxActionMenu<String>(
                            items: widget.rowActionsBuilder!(item),
                            onSelected: (String action) =>
                                widget.onRowAction?.call(item, action),
                          ),
                      ];
                    },
                  )
                : null;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    border: BorderDirectional(
                      end: BorderSide(color: palette.border, width: 1.5),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: palette.effectiveShadow.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(2, 0),
                      ),
                    ],
                  ),
                  child: SizedBox(width: stickyWidth, child: stickyTable),
                ),
                if (scrollableTable != null)
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: scrollableWidth,
                        child: scrollableTable,
                      ),
                    ),
                  ),
              ],
            );
          }

          final columns = <Widget>[
            if (widget.selectable)
              Checkbox(
                value: allPageSelected,
                onChanged: (bool? v) {
                  setState(() {
                    if (v ?? false) {
                      _selected.addAll(pageItems);
                    } else {
                      _selected.removeAll(pageItems);
                    }
                  });
                },
              ),
            for (final col in visibleColumns) _buildHeaderCell(col),
            if (widget.rowActionsBuilder != null) const Text('الخيارات'),
          ];

          return LxVirtualTable(
            columns: columns,
            rowCount: pageItems.length,
            minTableWidth: minTableWidth,
            columnSpacing: 22,
            horizontalMargin: 18,
            headingHeight: headingHeight,
            rowHeight: rowHeight,
            onRowTap: widget.onRowTap == null
                ? null
                : (int index) => widget.onRowTap!(pageItems[index]),
            rowBuilder: (BuildContext context, int index) {
              final item = pageItems[index];
              return <Widget>[
                if (widget.selectable)
                  Checkbox(
                    value: _selected.contains(item),
                    onChanged: (bool? v) {
                      setState(() {
                        if (v ?? false) {
                          _selected.add(item);
                        } else {
                          _selected.remove(item);
                        }
                      });
                    },
                  ),
                for (final col in visibleColumns)
                  col.cellBuilder(context, item),
                if (widget.rowActionsBuilder != null)
                  LxActionMenu<String>(
                    items: widget.rowActionsBuilder!(item),
                    onSelected: (String action) =>
                        widget.onRowAction?.call(item, action),
                  ),
              ];
            },
          );
        },
      );
    }

    final summaryText = totalCount == 0
        ? '0 سجلات'
        : 'عرض ${startIdx + 1} إلى $endIdx من إجمالي $totalCount';

    return LxCard(
      padding: EdgeInsets.zero,
      hoverElevation: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: toolbar,
          ),
          Divider(color: palette.border, height: 1),
          if (bulkBar != null) ...<Widget>[
            bulkBar,
            Divider(color: palette.border, height: 1),
          ],
          tableBody,
          Divider(color: palette.border, height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: LxPagination(
              currentPage: _page,
              totalPages: totalPages,
              summary: summaryText,
              onPageChanged: (int p) => setState(() => _page = p),
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoMobileRowCard<T> extends StatelessWidget {
  const _AutoMobileRowCard({
    required this.item,
    required this.columns,
    required this.selected,
    required this.selectable,
    required this.onToggleSelect,
    this.rowActionsBuilder,
    this.onRowAction,
    this.onTap,
  });

  final T item;
  final List<LxTableColumn<T>> columns;
  final bool selected;
  final bool selectable;
  final ValueChanged<bool> onToggleSelect;
  final List<LxActionMenuItem<String>> Function(T item)? rowActionsBuilder;
  final void Function(T item, String action)? onRowAction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return LxCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (selectable || rowActionsBuilder != null)
            Row(
              children: <Widget>[
                if (selectable)
                  Checkbox(
                    value: selected,
                    onChanged: (bool? v) => onToggleSelect(v ?? false),
                  ),
                const Spacer(),
                if (rowActionsBuilder != null)
                  LxActionMenu<String>(
                    items: rowActionsBuilder!(item),
                    onSelected: (String action) =>
                        onRowAction?.call(item, action),
                  ),
              ],
            ),
          for (var i = 0; i < columns.length; i++) ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  flex: 4,
                  child: Text(columns[i].label, style: tokens.caption),
                ),
                Expanded(
                  flex: 6,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: columns[i].cellBuilder(context, item),
                  ),
                ),
              ],
            ),
            if (i < columns.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
