import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_action_menu.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';
import 'package:logixa_design_system/src/widgets/lx_column_picker.dart';
import 'package:logixa_design_system/src/widgets/lx_empty_state.dart';
import 'package:logixa_design_system/src/widgets/lx_error_state.dart';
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

/// Controls whether [LxEnterpriseTable] filters, sorts, and paginates its
/// [LxEnterpriseTable.items] locally or treats them as one server-provided
/// slice.
enum LxTableDataMode {
  /// The table filters ([LxEnterpriseTable.searchMatcher]), sorts by column
  /// and paginates [LxEnterpriseTable.items] on the client. This is the
  /// default and keeps the original 1.x behaviour.
  client,

  /// [LxEnterpriseTable.items] are treated as the rows of the current page as
  /// delivered by a backend. The table never filters, sorts, or slices the
  /// list; instead it surfaces the user's intent through
  /// [LxEnterpriseTable.onQueryChanged], [LxEnterpriseTable.onSortChanged],
  /// [LxEnterpriseTable.onPageChanged] and [LxEnterpriseTable.onPageSizeChanged]
  /// and renders the totals supplied by the caller.
  server,
}

/// Immutable description of the user's current table request.
///
/// In [LxTableDataMode.server] every user interaction that would change the
/// data set (search text, sort column, page, page size, refresh, retry) is
/// reported through [LxEnterpriseTable.onQueryChanged] as one of these
/// values, so the host app can translate it into an API call without the
/// design system depending on any networking layer.
@immutable
class LxTableQuery {
  const LxTableQuery({
    this.search = '',
    this.sortKey,
    this.sortAscending = true,
    this.page = 1,
    this.pageSize = 25,
  });

  /// Current search text (empty when no search is active).
  final String search;

  /// Key of the sorted column, or `null` when unsorted.
  final String? sortKey;

  /// Sort direction for [sortKey]. Always `true` when [sortKey] is `null`.
  final bool sortAscending;

  /// 1-indexed page number.
  final int page;

  /// Number of rows requested per page.
  final int pageSize;

  LxTableQuery copyWith({
    String? search,
    String? sortKey,
    bool? sortAscending,
    int? page,
    int? pageSize,
    bool clearSort = false,
  }) {
    return LxTableQuery(
      search: search ?? this.search,
      sortKey: clearSort ? null : (sortKey ?? this.sortKey),
      sortAscending: sortAscending ?? this.sortAscending,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LxTableQuery &&
        other.search == search &&
        other.sortKey == sortKey &&
        other.sortAscending == sortAscending &&
        other.page == page &&
        other.pageSize == pageSize;
  }

  @override
  int get hashCode =>
      Object.hash(search, sortKey, sortAscending, page, pageSize);

  @override
  String toString() =>
      'LxTableQuery(search: "$search", sortKey: $sortKey, '
      'sortAscending: $sortAscending, page: $page, pageSize: $pageSize)';
}

/// Full-featured enterprise ERP data grid with live search, column sorting,
/// column visibility toggle, density switch, row selection + bulk actions,
/// export/print/refresh toolbar buttons, pagination, and automatic mobile
/// cards.
///
/// ## Client mode (default)
///
/// The table filters, sorts and paginates [items] locally. Use
/// [searchMatcher] to enable live search and [LxTableColumn.sortValue] to
/// make a column sortable.
///
/// ## Server mode
///
/// Pass [dataMode] = [LxTableDataMode.server] and provide [totalCount].
/// [items] are then treated as the rows of the page currently requested via
/// [onQueryChanged] (search, sort, page, page size, refresh and retry are all
/// reported through that single callback). The table renders the totals from
/// [totalCount], keeps [selectedItems] across pages when the host app owns
/// selection, and can render a first-class error state with retry, a
/// "load more" footer for infinite scrolling, and incremental loading.
///
/// ```dart
/// LxEnterpriseTable<Order>(
///   dataMode: LxTableDataMode.server,
///   items: state.rows,
///   columns: columns,
///   totalCount: state.total,
///   loading: state.loading,
///   error: state.error,
///   onQueryChanged: (LxTableQuery query) => controller.load(query),
///   onRetry: controller.retry,
///   selectedItems: state.selected,
///   onSelectionChanged: (Set<Order> selected) =>
///       controller.setSelected(selected),
///   selectionKey: (Order order) => order.id,
/// )
/// ```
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
    this.dataMode = LxTableDataMode.client,
    this.totalCount,
    this.onQueryChanged,
    this.onPageChanged,
    this.onPageSizeChanged,
    this.onSortChanged,
    this.onSearchChanged,
    this.initialSortKey,
    this.initialSortAscending = true,
    this.selectedItems,
    this.onSelectionChanged,
    this.selectionKey,
    this.controlledVisibleColumns,
    this.onVisibleColumnsChanged,
    this.error,
    this.onRetry,
    this.emptyTitleForSearch,
    this.hasMore,
    this.onLoadMore,
    this.loadingMore = false,
    this.loadMoreLabel = 'تحميل المزيد',
    this.selectionAcrossPagesLabel,
  });

  final LxTableExportAdapter<T>? exportAdapter;

  /// Rows for the current page. In [LxTableDataMode.client] this is the full
  /// data set; in [LxTableDataMode.server] it is only the current page.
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

  // ---------------------------------------------------------------------------
  // Server-side / controlled contracts
  // ---------------------------------------------------------------------------

  /// Whether [items] are filtered, sorted and paginated locally
  /// ([LxTableDataMode.client]) or treated as one server-provided slice
  /// ([LxTableDataMode.server]).
  final LxTableDataMode dataMode;

  /// Total number of rows matching the current search on the server.
  ///
  /// Required in [LxTableDataMode.server] to compute pagination and the
  /// summary; ignored in client mode (where `items.length` is the total).
  final int? totalCount;

  /// Called with the full request description whenever the user changes the
  /// search text, sort, page, page size, or presses refresh/retry.
  final ValueChanged<LxTableQuery>? onQueryChanged;

  /// Called when the user requests a specific page (1-indexed).
  final ValueChanged<int>? onPageChanged;

  /// Called when the user picks a new page size from the toolbar.
  final ValueChanged<int>? onPageSizeChanged;

  /// Called when the user toggles a column's sort. The key is `null` when the
  /// user clears the sort, or the column key otherwise.
  final void Function(String? sortKey, bool ascending)? onSortChanged;

  /// Called with the debounced search text whenever it changes.
  final ValueChanged<String>? onSearchChanged;

  /// Initial sort column key. Combined with [initialSortAscending].
  final String? initialSortKey;

  /// Initial sort direction for [initialSortKey].
  final bool initialSortAscending;

  /// Host-owned selection for [LxTableDataMode.server] (or any controlled
  /// table). When provided, the table renders these rows as selected instead
  /// of its internal set and reports changes through [onSelectionChanged].
  final Set<T>? selectedItems;

  /// Called whenever the selection changes (row checkbox, page header
  /// checkbox, clear selection).
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Identity extractor used to match rows across pages and refreshes.
  ///
  /// When `null`, rows are compared with `==`. Provide this when the backend
  /// returns fresh instances on every request so selection survives paging
  /// and refresh.
  final Object Function(T item)? selectionKey;

  /// Controlled set of visible column keys. When provided the table renders
  /// exactly these columns and reports toggles via [onVisibleColumnsChanged].
  final Set<String>? controlledVisibleColumns;

  /// Called with the new visible column key set when the user toggles a
  /// column in [LxColumnPicker].
  final ValueChanged<Set<String>>? onVisibleColumnsChanged;

  /// When non-null, the table shows an error state with [onRetry] instead of
  /// rows. Only rendered when [loading] is `false`.
  final String? error;

  /// Called when the user taps retry in the error state, or presses the
  /// toolbar refresh button (when [onRefresh] is null).
  final VoidCallback? onRetry;

  /// Title shown in the empty state when a search text is active. Falls back
  /// to [emptyTitle].
  final String? emptyTitleForSearch;

  /// Whether the server has more rows beyond [items]. When `true` and
  /// [onLoadMore] is set, a "load more" footer is rendered.
  final bool? hasMore;

  /// Called when the user taps the "load more" footer (infinite scroll).
  final VoidCallback? onLoadMore;

  /// Whether an incremental "load more" request is in flight.
  final bool loadingMore;

  /// Label of the "load more" footer button.
  final String loadMoreLabel;

  /// Optional label shown in the bulk bar when rows are selected across
  /// multiple pages (server mode). Falls back to the standard count text.
  final String Function(int count)? selectionAcrossPagesLabel;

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
    _sortKey = widget.initialSortKey;
    _sortAsc = widget.initialSortAscending;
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
      final currentKeys = _itemKeys(widget.items);
      _selected.removeWhere((T item) => !currentKeys.contains(_keyOf(item)));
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

  // ---------------------------------------------------------------------------
  // Identity helpers
  // ---------------------------------------------------------------------------

  Object _keyOf(T item) => widget.selectionKey?.call(item) ?? (item as Object);

  Set<Object> _itemKeys(Iterable<T> items) => items.map(_keyOf).toSet();

  bool _isSelected(T item, Set<T> selected) {
    if (widget.selectionKey == null) return selected.contains(item);
    final key = _keyOf(item);
    return selected.any((T s) => _keyOf(s) == key);
  }

  Set<T> get _effectiveSelected => widget.selectedItems ?? _selected;

  void _applySelection(Set<T> next) {
    if (widget.selectedItems != null) {
      // Controlled mode: the host app owns the set, but we still emit the
      // change so a StatefulBuilder-style parent can rebuild.
      setState(() {});
    } else {
      setState(() {
        _selected
          ..clear()
          ..addAll(next);
      });
    }
    widget.onSelectionChanged?.call(Set<T>.unmodifiable(next));
  }

  void _toggleRowSelection(T item, bool selected) {
    final current = Set<T>.of(_effectiveSelected);
    if (selected) {
      if (!_isSelected(item, current)) current.add(item);
    } else {
      current.removeWhere((T s) => _keyOf(s) == _keyOf(item));
    }
    _applySelection(current);
  }

  void _togglePageSelection(List<T> pageItems, bool selected) {
    final current = Set<T>.of(_effectiveSelected);
    if (selected) {
      for (final item in pageItems) {
        if (!_isSelected(item, current)) current.add(item);
      }
    } else {
      final pageKeys = _itemKeys(pageItems);
      current.removeWhere((T s) => pageKeys.contains(_keyOf(s)));
    }
    _applySelection(current);
  }

  // ---------------------------------------------------------------------------
  // Client-side processing
  // ---------------------------------------------------------------------------

  List<T> get _processedItems {
    if (widget.dataMode == LxTableDataMode.server) {
      // Server rows are already filtered/sorted/sliced by the backend.
      return List<T>.of(widget.items);
    }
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

  // ---------------------------------------------------------------------------
  // Interaction handlers (shared between client and server modes)
  // ---------------------------------------------------------------------------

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
    widget.onSortChanged?.call(_sortKey, _sortAsc);
    _emitQuery();
  }

  void _toggleColumn(String key) {
    // Toggling must start from the columns the user actually sees: in
    // controlled mode that is the host-provided set, not the internal one.
    final next = Set<String>.of(_effectiveVisibleKeys);
    if (next.contains(key)) {
      if (next.length > 1) next.remove(key);
    } else {
      next.add(key);
    }
    setState(() {
      _visibleKeys
        ..clear()
        ..addAll(next);
    });
    widget.onVisibleColumnsChanged?.call(Set<String>.unmodifiable(next));
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value;
      _page = 1;
    });
    widget.onSearchChanged?.call(value);
    _emitQuery();
  }

  void _onPageSizeSelected(int size) {
    setState(() {
      _pageSize = size;
      _page = 1;
    });
    widget.onPageSizeChanged?.call(size);
    _emitQuery();
  }

  void _onPageRequested(int page) {
    setState(() => _page = page);
    widget.onPageChanged?.call(page);
    _emitQuery();
  }

  void _onRefreshPressed() {
    final refresh = widget.onRefresh ?? widget.onRetry;
    refresh?.call();
    _emitQuery();
  }

  /// Builds the current query description and notifies `onQueryChanged`.
  void _emitQuery() {
    widget.onQueryChanged?.call(
      LxTableQuery(
        search: _query,
        sortKey: _sortKey,
        sortAscending: _sortAsc,
        page: _page,
        pageSize: _pageSize,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // View helpers
  // ---------------------------------------------------------------------------

  Set<String> get _effectiveVisibleKeys =>
      widget.controlledVisibleColumns ?? _visibleKeys;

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
    final isServer = widget.dataMode == LxTableDataMode.server;

    // Client mode computes the page slice locally. Server mode receives the
    // rows of the current page and uses `totalCount` for pagination.
    final List<T> pageItems;
    final int totalCount;
    final int totalPages;
    int startIdx;
    int endIdx;

    if (isServer) {
      pageItems = List<T>.of(widget.items);
      totalCount = widget.totalCount ?? widget.items.length;
      totalPages = math.max(1, (totalCount / _pageSize).ceil()).clamp(1, 9999);
      if (_page > totalPages) _page = totalPages;
      startIdx = ((_page - 1) * _pageSize).clamp(0, totalCount);
      endIdx = (startIdx + pageItems.length).clamp(0, totalCount);
    } else {
      final filtered = _processedItems;
      totalCount = filtered.length;
      totalPages = (totalCount / _pageSize).ceil().clamp(1, 9999);
      if (_page > totalPages) _page = totalPages;
      startIdx = ((_page - 1) * _pageSize).clamp(0, totalCount);
      endIdx = (startIdx + _pageSize).clamp(0, totalCount);
      pageItems = filtered.sublist(startIdx, endIdx);
    }

    final visibleKeys = _effectiveVisibleKeys;
    final visibleColumns = widget.columns
        .where((LxTableColumn<T> c) => visibleKeys.contains(c.key))
        .toList();

    final selected = _effectiveSelected;
    final allPageSelected =
        pageItems.isNotEmpty &&
        pageItems.every((T item) => _isSelected(item, selected));

    final showSearch = widget.searchMatcher != null || isServer;

    final toolbar = Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        if (showSearch)
          LxSearchBar(
            hint: widget.searchHint,
            width: isMobile ? double.infinity : 280,
            expanded: isMobile,
            onChanged: _onSearchChanged,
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
                onSelected: _onPageSizeSelected,
              ),
              LxColumnPicker(
                columns: <LxColumnOption>[
                  for (final col in widget.columns)
                    LxColumnOption(
                      key: col.key,
                      label: col.label,
                      visible: visibleKeys.contains(col.key),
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
            if (widget.onRefresh != null || widget.onRetry != null)
              LxIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'تحديث',
                color: palette.primary,
                filled: true,
                size: 38,
                onPressed: _onRefreshPressed,
              ),
          ],
        ),
      ],
    );

    final bulkBar = widget.selectable && selected.isNotEmpty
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
                      widget.selectionAcrossPagesLabel?.call(selected.length) ??
                          'تم تحديد ${selected.length} عنصر',
                      style: tokens.label.copyWith(color: palette.primary),
                    ),
                    TextButton(
                      onPressed: () => _applySelection(<T>{}),
                      child: const Text('إلغاء التحديد'),
                    ),
                  ],
                ),
                if (widget.bulkActionsBuilder != null)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.bulkActionsBuilder!(selected.toList()),
                  ),
              ],
            ),
          )
        : null;

    Widget tableBody;
    final hasError = widget.error != null && widget.error!.isNotEmpty;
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
    } else if (hasError) {
      // Retry is wired to `onRetry`, or falls back to `onRefresh` so a host
      // that only provides refresh still gets a working recovery action.
      final retry = widget.onRetry ?? widget.onRefresh;
      tableBody = Center(
        child: LxErrorState(
          title: 'تعذّر تحميل البيانات',
          subtitle: widget.error,
          onRetry: retry == null
              ? null
              : () {
                  retry();
                  _emitQuery();
                },
          wrappedInCard: false,
        ),
      );
    } else if (pageItems.isEmpty) {
      final isSearching = _query.trim().isNotEmpty;
      tableBody = Center(
        child: LxEmptyState(
          title: isSearching && widget.emptyTitleForSearch != null
              ? widget.emptyTitleForSearch!
              : widget.emptyTitle,
          subtitle: widget.emptySubtitle,
          icon: isSearching ? Icons.search_off_rounded : Icons.inbox_rounded,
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
                  selected: _isSelected(pageItems[i], selected),
                  selectable: widget.selectable,
                  rowActionsBuilder: widget.rowActionsBuilder,
                  onRowAction: widget.onRowAction,
                  onTap: widget.onRowTap != null
                      ? () => widget.onRowTap!(pageItems[i])
                      : null,
                  onToggleSelect: (bool v) =>
                      _toggleRowSelection(pageItems[i], v),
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
                  onChanged: (bool? v) =>
                      _togglePageSelection(pageItems, v ?? false),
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
                      value: _isSelected(item, selected),
                      onChanged: (bool? v) =>
                          _toggleRowSelection(item, v ?? false),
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
                onChanged: (bool? v) =>
                    _togglePageSelection(pageItems, v ?? false),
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
                    value: _isSelected(item, selected),
                    onChanged: (bool? v) =>
                        _toggleRowSelection(item, v ?? false),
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

    final loadMoreFooter =
        widget.onLoadMore != null && (widget.hasMore ?? false)
        ? _LoadMoreFooter(
            label: widget.loadMoreLabel,
            loading: widget.loadingMore,
            onPressed: widget.onLoadMore!,
          )
        : null;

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
          if (loadMoreFooter != null) ...<Widget>[
            Divider(color: palette.border, height: 1),
            loadMoreFooter,
          ],
          Divider(color: palette.border, height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: LxPagination(
              currentPage: _page,
              totalPages: totalPages,
              summary: summaryText,
              onPageChanged: _onPageRequested,
            ),
          ),
        ],
      ),
    );
  }
}

/// Incremental loading footer shown below the table body when the host app
/// reports more rows on the server ([LxEnterpriseTable.hasMore]).
class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Center(
        child: LxButton(
          label: label,
          icon: Icons.expand_more_rounded,
          size: LxButtonSize.small,
          variant: LxButtonVariant.outline,
          loading: loading,
          onPressed: onPressed,
        ),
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
