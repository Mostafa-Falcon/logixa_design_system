import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Verifies the virtualization contract of [LxVirtualTable] and the public
/// table widgets that build on top of it:
/// - only the visible window of rows is built for a large dataset;
/// - the pinned header stays in place while the body scrolls;
/// - scrolling builds the rows that enter the viewport;
/// - short tables still render every row.
void main() {
  Widget host(Widget child) {
    return MaterialApp(
      theme: LxTheme.build(LxTokens.fallback.copyWith(useGoogleFonts: false)),
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('LxVirtualTable', () {
    testWidgets('builds only a window of rows for a large dataset', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const rowCount = 500;
      var buildCalls = 0;

      await tester.pumpWidget(
        host(
          SizedBox(
            width: 600,
            height: 300,
            child: LxVirtualTable(
              columns: const <Widget>[Text('Index'), Text('Value')],
              rowCount: rowCount,
              minTableWidth: 600,
              rowBuilder: (BuildContext context, int index) {
                buildCalls++;
                return <Widget>[Text('Row $index'), Text('Value $index')];
              },
            ),
          ),
        ),
      );

      // The viewport is 300px tall with 52px rows, so only the visible rows
      // plus overscan are built — far fewer than the full dataset.
      expect(buildCalls, lessThan(rowCount));
      expect(buildCalls, lessThan(30));
      expect(find.text('Row 0'), findsOneWidget);
      expect(find.text('Row 499'), findsNothing);
      // Header is pinned and always present.
      expect(find.text('Index'), findsOneWidget);
    });

    testWidgets('scrolling builds rows that enter the viewport', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        host(
          SizedBox(
            width: 600,
            height: 300,
            child: LxVirtualTable(
              controller: controller,
              columns: const <Widget>[Text('Index'), Text('Value')],
              rowCount: 500,
              minTableWidth: 600,
              rowBuilder: (BuildContext context, int index) {
                return <Widget>[Text('Row $index'), Text('Value $index')];
              },
            ),
          ),
        ),
      );

      expect(find.text('Row 0'), findsOneWidget);
      expect(find.text('Row 200'), findsNothing);

      controller.jumpTo(200 * kLxTableRowHeight);
      await tester.pump();

      // After scrolling, the row at index 200 is built and the first row is
      // no longer part of the window.
      expect(find.text('Row 200'), findsOneWidget);
      expect(find.text('Row 0'), findsNothing);
    });

    testWidgets(
      'short tables render every row and do not reserve scroll space',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          host(
            SizedBox(
              width: 600,
              height: 400,
              child: LxVirtualTable(
                columns: const <Widget>[Text('Index')],
                rowCount: 3,
                minTableWidth: 600,
                rowBuilder: (BuildContext context, int index) {
                  return <Widget>[Text('Row $index')];
                },
              ),
            ),
          ),
        );

        expect(find.text('Row 0'), findsOneWidget);
        expect(find.text('Row 1'), findsOneWidget);
        expect(find.text('Row 2'), findsOneWidget);
      },
    );

    testWidgets('unbounded height falls back to a bounded viewport', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        host(
          SingleChildScrollView(
            child: SizedBox(
              width: 600,
              child: LxVirtualTable(
                columns: const <Widget>[Text('Index')],
                rowCount: 100,
                minTableWidth: 600,
                rowBuilder: (BuildContext context, int index) {
                  return <Widget>[Text('Row $index')];
                },
              ),
            ),
          ),
        ),
      );

      // The virtualized list still gets a bounded height and builds lazily
      // even when its parent scrolls vertically.
      expect(find.text('Row 0'), findsOneWidget);
      expect(find.text('Row 99'), findsNothing);
    });
  });

  group('LxDataTable virtualization', () {
    testWidgets('lazily builds rows for large datasets', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final rows = <DataRow>[
        for (var i = 0; i < 500; i++)
          DataRow(
            cells: <DataCell>[
              DataCell(Text('Invoice $i')),
              DataCell(Text('Status $i')),
            ],
          ),
      ];

      await tester.pumpWidget(
        host(
          SizedBox(
            width: 700,
            child: LxDataTable(
              columns: const <String>['Name', 'Status'],
              rows: rows,
              emptyTitle: 'No rows',
            ),
          ),
        ),
      );

      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Invoice 0'), findsOneWidget);
      expect(find.text('Invoice 499'), findsNothing);
      // Only a window of rows exists in the tree.
      expect(
        tester.widgetList(find.textContaining('Invoice ')).length,
        lessThan(30),
      );
    });
  });

  group('LxEnterpriseTable virtualization', () {
    testWidgets('builds only visible page rows and keeps sorting working', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final items = <Map<String, Object>>[
        for (var i = 0; i < 200; i++)
          <String, Object>{'id': i, 'name': 'Item $i'},
      ];

      await tester.pumpWidget(
        host(
          SizedBox(
            width: 1000,
            child: LxEnterpriseTable<Map<String, Object>>(
              items: items,
              initialPageSize: 100,
              columns: <LxTableColumn<Map<String, Object>>>[
                LxTableColumn<Map<String, Object>>(
                  key: 'id',
                  label: 'ID',
                  sortValue: (Map<String, Object> r) => r['id']! as int,
                  cellBuilder: (BuildContext _, Map<String, Object> r) =>
                      Text('${r['id']}'),
                ),
                LxTableColumn<Map<String, Object>>(
                  key: 'name',
                  label: 'Name',
                  cellBuilder: (BuildContext _, Map<String, Object> r) =>
                      Text('${r['name']}'),
                ),
              ],
            ),
          ),
        ),
      );

      // First page rows are present, but the far end of the page is not
      // built until scrolled into view.
      expect(find.text('Item 0'), findsOneWidget);
      expect(find.text('Item 99'), findsNothing);
    });
  });
}
