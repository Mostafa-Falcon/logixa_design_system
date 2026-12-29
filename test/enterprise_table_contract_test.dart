import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Row model with an explicit identity key so the tests can verify selection
/// persistence across pages when the server returns fresh instances.
class _Row {
  const _Row(this.id, this.name, this.price);

  final String id;
  final String name;
  final int price;
}

Widget _host(Widget child) {
  return MaterialApp(
    theme: LxTheme.build(LxTokens.fallback.copyWith(useGoogleFonts: false)),
    home: Scaffold(
      body: SingleChildScrollView(child: SizedBox(width: 1100, child: child)),
    ),
  );
}

List<LxTableColumn<_Row>> _columns() => <LxTableColumn<_Row>>[
  LxTableColumn<_Row>(
    key: 'name',
    label: 'الاسم',
    sortValue: (_Row r) => r.name,
    cellBuilder: (BuildContext _, _Row r) => Text(r.name),
  ),
  LxTableColumn<_Row>(
    key: 'price',
    label: 'السعر',
    numeric: true,
    sortValue: (_Row r) => r.price,
    cellBuilder: (BuildContext _, _Row r) => Text('${r.price}'),
  ),
];

/// Pages of a fake backend: page 1 and page 2 each hold two rows.
List<_Row> _serverPage(int page) => page == 1
    ? const <_Row>[_Row('1', 'أ', 10), _Row('2', 'ب', 20)]
    : const <_Row>[_Row('3', 'ج', 30), _Row('4', 'د', 40)];

void main() {
  testWidgets(
    'server mode emits one LxTableQuery per interaction and never slices items',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final queries = <LxTableQuery>[];
      var page = 1;

      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return LxEnterpriseTable<_Row>(
                dataMode: LxTableDataMode.server,
                items: _serverPage(page),
                columns: _columns(),
                totalCount: 4,
                pageSizeOptions: const <int>[2, 10, 25],
                initialPageSize: 2,
                onQueryChanged: queries.add,
                onPageChanged: (int p) => setState(() => page = p),
              );
            },
          ),
        ),
      );

      // Two rows from the server page are rendered, and the summary reflects
      // the server-provided total rather than `items.length`.
      expect(find.text('أ'), findsOneWidget);
      expect(find.text('ج'), findsNothing);
      expect(find.textContaining('من إجمالي 4'), findsOneWidget);

      // Search: page resets to 1 and one query is emitted.
      await tester.enterText(find.byType(TextField).first, 'س');
      await tester.pump();
      expect(queries.last.search, 'س');
      expect(queries.last.page, 1);
      expect(queries.last.pageSize, 2);

      // Sort by name: emitted with the column key and ascending direction.
      await tester.tap(find.text('الاسم'));
      await tester.pump();
      expect(queries.last.sortKey, 'name');
      expect(queries.last.sortAscending, isTrue);

      // Toggling again flips the direction.
      await tester.tap(find.text('الاسم'));
      await tester.pump();
      expect(queries.last.sortKey, 'name');
      expect(queries.last.sortAscending, isFalse);

      // Navigating to page 2 asks the server for page 2 and renders its rows.
      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pumpAndSettle();
      expect(queries.last.page, 2);
      expect(page, 2);
      expect(find.text('ج'), findsOneWidget);
      expect(find.text('أ'), findsNothing);

      // Changing the page size emits page 1 and the new size.
      await tester.tap(find.text('2').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('10').last);
      await tester.pumpAndSettle();
      expect(queries.last.pageSize, 10);
      expect(queries.last.page, 1);
    },
  );

  testWidgets(
    'error state with retry replaces rows and refresh triggers a query',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      String? error = 'تعذّر الاتصال بالخادم';
      var retried = 0;
      var refreshed = 0;
      final queries = <LxTableQuery>[];

      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return LxEnterpriseTable<_Row>(
                dataMode: LxTableDataMode.server,
                items: _serverPage(1),
                columns: _columns(),
                totalCount: 2,
                error: error,
                onRetry: () {
                  retried++;
                  setState(() => error = null);
                },
                onRefresh: () => refreshed++,
                onQueryChanged: queries.add,
              );
            },
          ),
        ),
      );

      expect(find.text('تعذّر تحميل البيانات'), findsOneWidget);
      expect(find.text('أ'), findsNothing);

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(retried, 1);
      expect(find.text('تعذّر تحميل البيانات'), findsNothing);
      expect(find.text('أ'), findsOneWidget);
      expect(queries, isNotEmpty);

      final beforeRefresh = queries.length;
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pump();
      expect(refreshed, 1);
      expect(queries.length, beforeRefresh + 1);
    },
  );

  testWidgets(
    'selection survives paging and refresh when the host owns selectedItems',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      var page = 1;
      var selected = <_Row>{};

      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return LxEnterpriseTable<_Row>(
                dataMode: LxTableDataMode.server,
                items: _serverPage(page),
                columns: _columns(),
                totalCount: 4,
                pageSizeOptions: const <int>[2, 10, 25],
                initialPageSize: 2,
                selectable: true,
                selectionKey: (_Row r) => r.id,
                selectedItems: selected,
                onSelectionChanged: (Set<_Row> next) =>
                    setState(() => selected = next),
                bulkActionsBuilder: (List<_Row> rows) => <Widget>[
                  Text('إجراء ${rows.length}'),
                ],
                onPageChanged: (int p) => setState(() => page = p),
              );
            },
          ),
        ),
      );

      // Select the first row of page 1 (the second checkbox is row 1).
      final pageOneCheckboxes = find.byType(Checkbox);
      await tester.tap(pageOneCheckboxes.at(1));
      await tester.pump();
      expect(selected.map((_Row r) => r.id), <String>['1']);
      expect(find.text('إجراء 1'), findsOneWidget);

      // Go to page 2, select its first row, then come back to page 1.
      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox).at(1));
      await tester.pump();
      expect(selected.map((_Row r) => r.id).toSet(), <String>{'1', '3'});
      expect(find.text('إجراء 2'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Previous page'));
      await tester.pumpAndSettle();
      // Row 1 is still selected on page 1 even though the server handed back
      // a fresh _Row instance.
      expect(find.text('أ'), findsOneWidget);
      expect(find.text('إجراء 2'), findsOneWidget);

      // Clear selection from the bulk bar.
      await tester.tap(find.text('إلغاء التحديد'));
      await tester.pump();
      expect(selected, isEmpty);
    },
  );

  testWidgets('load-more footer shows while hasMore and reports presses', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    var loadMoreCalls = 0;
    var loadingMore = false;

    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return LxEnterpriseTable<_Row>(
              dataMode: LxTableDataMode.server,
              items: _serverPage(1),
              columns: _columns(),
              totalCount: 4,
              hasMore: true,
              loadingMore: loadingMore,
              onLoadMore: () {
                loadMoreCalls++;
                setState(() => loadingMore = true);
              },
            );
          },
        ),
      ),
    );

    expect(find.text('تحميل المزيد'), findsOneWidget);
    await tester.tap(find.text('تحميل المزيد'));
    await tester.pump();
    expect(loadMoreCalls, 1);
    expect(loadingMore, isTrue);
  });

  testWidgets(
    'controlled visible columns and search-aware empty title are honoured',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      var visible = <String>{'name'};

      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return LxEnterpriseTable<_Row>(
                items: const <_Row>[],
                columns: _columns(),
                searchMatcher: (_Row r, String q) => r.name.contains(q),
                controlledVisibleColumns: visible,
                onVisibleColumnsChanged: (Set<String> next) =>
                    setState(() => visible = next),
                emptyTitleForSearch: 'لا نتائج لهذا البحث',
              );
            },
          ),
        ),
      );

      // Controlled visibility hides the price column.
      expect(find.text('السعر'), findsNothing);

      // Searching swaps the empty state title.
      await tester.enterText(find.byType(TextField).first, 'abc');
      await tester.pump();
      expect(find.text('لا نتائج لهذا البحث'), findsOneWidget);
      expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);

      // Column picker reports the new visible set to the host.
      await tester.tap(find.text('تخصيص الأعمدة'));
      await tester.pumpAndSettle();
      expect(find.text('إظهار وإخفاء الأعمدة'), findsOneWidget);
      // The popover renders in the root overlay, so the 'السعر' row lives
      // outside the table subtree; pick the last matching label in the tree.
      await tester.tap(
        find
            .ancestor(of: find.text('السعر'), matching: find.byType(InkWell))
            .first,
      );
      await tester.pumpAndSettle();
      expect(visible, contains('price'));
    },
  );

  testWidgets(
    'client mode keeps local paging when totalCount is not provided',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final rows = <_Row>[for (var i = 0; i < 7; i++) _Row('$i', 'صف $i', i)];

      await tester.pumpWidget(
        _host(
          LxEnterpriseTable<_Row>(
            items: rows,
            columns: _columns(),
            pageSizeOptions: const <int>[3, 10],
            initialPageSize: 3,
          ),
        ),
      );

      expect(find.textContaining('من إجمالي 7'), findsOneWidget);
      expect(find.text('صف 0'), findsOneWidget);
      expect(find.text('صف 4'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pumpAndSettle();
      expect(find.text('صف 3'), findsOneWidget);
    },
  );

  test('LxTableQuery copyWith and value equality behave as a value object', () {
    const base = LxTableQuery(
      search: 'abc',
      sortKey: 'name',
      sortAscending: true,
      page: 2,
      pageSize: 25,
    );

    expect(base, const LxTableQuery(search: 'abc', sortKey: 'name', page: 2));
    expect(
      base.copyWith(page: 3),
      const LxTableQuery(search: 'abc', sortKey: 'name', page: 3, pageSize: 25),
    );
    final cleared = base.copyWith(clearSort: true);
    expect(cleared.sortKey, isNull);
    expect(cleared.sortAscending, isTrue);
    expect(base.hashCode, isNot(cleared.hashCode));
  });
}
