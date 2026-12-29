import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Verifies the documented behavior of virtualized tables when the content
/// does not fit the virtualization contract:
/// - multi-line content is clamped to a single line with an ellipsis;
/// - variable-height cells never change the fixed row height;
/// - small screens scroll horizontally instead of overflowing;
/// - compact density and explicit row heights are honored;
/// - sticky leading columns keep working through two virtualized tables.
void main() {
  Widget host(Widget child, {double width = 800, double height = 600}) {
    return MaterialApp(
      theme: LxTheme.build(LxTokens.fallback.copyWith(useGoogleFonts: false)),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width, height: height, child: child),
        ),
      ),
    );
  }

  /// Pumps a widget inside a physical viewport of [size] logical pixels.
  Future<void> pumpAt(
    WidgetTester tester,
    Size size,
    Widget child, {
    double hostWidth = 800,
    double hostHeight = 600,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(host(child, width: hostWidth, height: hostHeight));
  }

  group('LxVirtualTable content limits', () {
    testWidgets(
      'multi-line cell content is clamped to one line with an ellipsis',
      (WidgetTester tester) async {
        await pumpAt(
          tester,
          const Size(800, 600),
          LxVirtualTable(
            columns: const <Widget>[Text('Description')],
            rowCount: 3,
            minTableWidth: 600,
            rowBuilder: (BuildContext context, int index) {
              // Each cell asks for three lines and wraps at the column width;
              // the table must clamp it back to a single ellipsized line.
              return <Widget>[
                Text(
                  'Line one\nLine two\nLine three for row $index',
                  maxLines: 3,
                  softWrap: true,
                ),
              ];
            },
          ),
        );

        final cellFinder = find.textContaining('Line one');
        expect(cellFinder, findsNWidgets(3));

        for (final element in cellFinder.evaluate()) {
          final richText = tester.widget<RichText>(
            find.descendant(
              of: find.byWidget(element.widget),
              matching: find.byType(RichText),
            ),
          );
          expect(richText.maxLines, 1);
          expect(richText.overflow, TextOverflow.ellipsis);
          // A clamped single-line cell is exactly one body line tall.
          expect(
            tester.getSize(find.byWidget(element.widget)).height,
            lessThanOrEqualTo(kLxTableRowHeight),
          );
        }

        // The pinned header is not affected by the multi-line body.
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'a cell that wants a taller layout does not change the row height',
      (WidgetTester tester) async {
        await pumpAt(
          tester,
          const Size(800, 600),
          LxVirtualTable(
            columns: const <Widget>[Text('Index'), Text('Details')],
            rowCount: 4,
            minTableWidth: 600,
            rowBuilder: (BuildContext context, int index) {
              return <Widget>[
                Text('Row $index'),
                // Intrinsic height far above the 52 px row: the row must stay
                // fixed so itemExtent virtualization remains exact.
                const SizedBox(height: 200, child: Text('Tall cell')),
              ];
            },
          ),
        );

        expect(tester.takeException(), isNull);

        for (var i = 0; i < 4; i++) {
          final row = tester.getRect(find.text('Row $i'));
          // Every label sits on the same single-line baseline inside its row.
          expect(row.height, lessThanOrEqualTo(kLxTableRowHeight));
        }

        // Consecutive row labels are exactly one fixed row apart.
        final first = tester.getTopLeft(find.text('Row 0')).dy;
        final second = tester.getTopLeft(find.text('Row 1')).dy;
        expect(second - first, kLxTableRowHeight);
      },
    );

    testWidgets('rowHeight override is honored by the virtualized list', (
      WidgetTester tester,
    ) async {
      await pumpAt(
        tester,
        const Size(800, 600),
        LxVirtualTable(
          columns: const <Widget>[Text('Index')],
          rowCount: 10,
          minTableWidth: 600,
          rowHeight: kLxTableCompactRowHeight,
          rowBuilder: (BuildContext context, int index) {
            return <Widget>[Text('Row $index')];
          },
        ),
      );

      final list = tester.widget<ListView>(find.byType(ListView));
      expect(list.itemExtent, kLxTableCompactRowHeight);
      expect(kLxTableCompactRowHeight, 42);

      final first = tester.getTopLeft(find.text('Row 0')).dy;
      final second = tester.getTopLeft(find.text('Row 1')).dy;
      expect(second - first, kLxTableCompactRowHeight);
    });
  });

  group('LxVirtualTable small screens', () {
    testWidgets(
      'keeps minTableWidth and scrolls horizontally on a narrow viewport',
      (WidgetTester tester) async {
        // 360 px is narrower than the 900 px table: the wrapper must scroll
        // instead of squeezing columns or throwing a layout overflow.
        await pumpAt(
          tester,
          const Size(360, 640),
          LxVirtualTable(
            columns: const <Widget>[Text('Name'), Text('Status')],
            rowCount: 50,
            minTableWidth: 900,
            rowBuilder: (BuildContext context, int index) {
              return <Widget>[Text('Row $index'), Text('Status $index')];
            },
          ),
          hostWidth: 360,
          hostHeight: 500,
        );

        expect(tester.takeException(), isNull);

        // The table content keeps its full minimum width.
        final firstRow = find.text('Row 0');
        expect(
          tester
              .getSize(
                find
                    .ancestor(of: firstRow, matching: find.byType(Container))
                    .first,
              )
              .width,
          900,
        );

        // A horizontal scroll view exists and can reach the far edge.
        final horizontalScrollable = find.byWidgetPredicate(
          (Widget widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.right,
        );
        expect(horizontalScrollable, findsOneWidget);
        final scrollable = tester.state<ScrollableState>(horizontalScrollable);
        expect(scrollable.position.maxScrollExtent, 900 - 360);

        // The first column is visible at the start; the table can scroll to
        // reveal the last column without losing the pinned header.
        expect(find.text('Name'), findsOneWidget);
        scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
        await tester.pump();
        expect(find.text('Name'), findsOneWidget);
        expect(find.text('Status 0'), findsOneWidget);
      },
    );

    testWidgets(
      'LxDataTable uses mobile cards on narrow screens when provided',
      (WidgetTester tester) async {
        await pumpAt(
          tester,
          const Size(360, 640),
          LxDataTable(
            columns: const <String>['Invoice', 'Status'],
            rows: const <DataRow>[
              DataRow(
                cells: <DataCell>[
                  DataCell(Text('INV-1')),
                  DataCell(Text('Paid')),
                ],
              ),
            ],
            emptyTitle: 'No rows',
            mobileItemBuilder: (BuildContext context, int index) =>
                const Text('Mobile card 0'),
          ),
          hostWidth: 360,
          hostHeight: 640,
        );

        expect(tester.takeException(), isNull);
        // The card builder replaces the virtualized grid on mobile widths.
        expect(find.text('Mobile card 0'), findsOneWidget);
        expect(find.byType(LxVirtualTable), findsNothing);
      },
    );

    testWidgets(
      'LxEnterpriseTable falls back to mobile cards on narrow screens',
      (WidgetTester tester) async {
        await pumpAt(
          tester,
          const Size(360, 640),
          LxEnterpriseTable<Map<String, Object>>(
            items: const <Map<String, Object>>[
              <String, Object>{'id': 1, 'name': 'Alpha'},
              <String, Object>{'id': 2, 'name': 'Beta'},
            ],
            columns: <LxTableColumn<Map<String, Object>>>[
              LxTableColumn<Map<String, Object>>(
                key: 'name',
                label: 'Name',
                cellBuilder: (BuildContext _, Map<String, Object> r) =>
                    Text('${r['name']}'),
              ),
            ],
          ),
          hostWidth: 360,
          hostHeight: 640,
        );

        expect(tester.takeException(), isNull);
        // Mobile auto cards replace the grid; no virtual table is built.
        expect(find.byType(LxVirtualTable), findsNothing);
        expect(find.text('Alpha'), findsOneWidget);
        expect(find.text('Beta'), findsOneWidget);
      },
    );
  });

  group('LxEnterpriseTable advanced table behavior', () {
    testWidgets(
      'sticky leading columns keep the pinned segment while the rest scrolls',
      (WidgetTester tester) async {
        final items = <Map<String, Object>>[
          for (var i = 0; i < 40; i++)
            <String, Object>{'id': i, 'name': 'Item $i', 'status': 'Open'},
        ];

        await pumpAt(
          tester,
          const Size(1000, 700),
          LxEnterpriseTable<Map<String, Object>>(
            items: items,
            stickyLeadingColumns: 1,
            initialPageSize: 50,
            columns: <LxTableColumn<Map<String, Object>>>[
              LxTableColumn<Map<String, Object>>(
                key: 'id',
                label: 'ID',
                cellBuilder: (BuildContext _, Map<String, Object> r) =>
                    Text('${r['id']}'),
              ),
              LxTableColumn<Map<String, Object>>(
                key: 'name',
                label: 'Name',
                cellBuilder: (BuildContext _, Map<String, Object> r) =>
                    Text('${r['name']}'),
              ),
              LxTableColumn<Map<String, Object>>(
                key: 'status',
                label: 'Status',
                cellBuilder: (BuildContext _, Map<String, Object> r) =>
                    Text('${r['status']}'),
              ),
            ],
          ),
          hostWidth: 1000,
          hostHeight: 700,
        );

        expect(tester.takeException(), isNull);
        // Two synchronized virtualized tables: the pinned leading segment and
        // the horizontally scrollable remainder.
        expect(find.byType(LxVirtualTable), findsNWidgets(2));
        expect(find.text('ID'), findsOneWidget);
        expect(find.text('Name'), findsOneWidget);
        expect(find.text('Item 0'), findsOneWidget);
        // The sticky ID column and the scrollable columns stay aligned.
        final idRow = tester.getRect(find.text('0'));
        final nameRow = tester.getRect(find.text('Item 0'));
        expect((idRow.center.dy - nameRow.center.dy).abs(), lessThan(1));
      },
    );

    testWidgets('long cell text is truncated to one line in the grid', (
      WidgetTester tester,
    ) async {
      final longText = List<String>.filled(
        60,
        'very long description',
      ).join(' ');

      await pumpAt(
        tester,
        const Size(1000, 700),
        LxEnterpriseTable<Map<String, Object>>(
          items: <Map<String, Object>>[
            <String, Object>{'name': longText},
          ],
          columns: <LxTableColumn<Map<String, Object>>>[
            LxTableColumn<Map<String, Object>>(
              key: 'name',
              label: 'Name',
              cellBuilder: (BuildContext _, Map<String, Object> r) =>
                  Text('${r['name']}', maxLines: 4, softWrap: true),
            ),
          ],
        ),
        hostWidth: 1000,
        hostHeight: 700,
      );

      expect(tester.takeException(), isNull);
      final richText = tester.widget<RichText>(
        find.descendant(
          of: find.textContaining('very long description'),
          matching: find.byType(RichText),
        ),
      );
      expect(richText.maxLines, 1);
      expect(richText.overflow, TextOverflow.ellipsis);
    });
  });

  group('LxDataTable advanced table behavior', () {
    testWidgets(
      'multi-line and variable-height cells keep fixed row geometry',
      (WidgetTester tester) async {
        final rows = <DataRow>[
          for (var i = 0; i < 5; i++)
            DataRow(
              cells: <DataCell>[
                DataCell(
                  Text(
                    'Long invoice description for row $i\nsecond line',
                    maxLines: 3,
                  ),
                ),
                const DataCell(SizedBox(height: 140, child: Text('Tall'))),
              ],
            ),
        ];

        await pumpAt(
          tester,
          const Size(800, 600),
          LxDataTable(
            columns: const <String>['Description', 'Height'],
            rows: rows,
            emptyTitle: 'No rows',
          ),
          hostWidth: 800,
          hostHeight: 600,
        );

        expect(tester.takeException(), isNull);

        // Every row label is clamped to a single line inside a 52 px row.
        final firstCell = find.textContaining(
          'Long invoice description for row 0',
        );
        final richText = tester.widget<RichText>(
          find.descendant(of: firstCell, matching: find.byType(RichText)),
        );
        expect(richText.maxLines, 1);
        expect(richText.overflow, TextOverflow.ellipsis);

        final firstTop = tester.getTopLeft(firstCell).dy;
        final secondTop = tester
            .getTopLeft(
              find.textContaining('Long invoice description for row 1'),
            )
            .dy;
        expect(secondTop - firstTop, kLxTableRowHeight);
      },
    );
  });

  group('LxVirtualTable row taps', () {
    testWidgets('a tapped body row reports its index', (
      WidgetTester tester,
    ) async {
      final taps = <int>[];

      await pumpAt(
        tester,
        const Size(800, 600),
        LxVirtualTable(
          columns: const <Widget>[Text('Name')],
          rowCount: 5,
          minTableWidth: 600,
          onRowTap: taps.add,
          rowBuilder: (BuildContext context, int index) => <Widget>[
            Text('Row $index'),
          ],
        ),
      );

      await tester.tap(find.text('Row 2'));
      await tester.pump();

      expect(taps, <int>[2]);
    });

    testWidgets('tapping a row does not fire when onRowTap is null', (
      WidgetTester tester,
    ) async {
      await pumpAt(
        tester,
        const Size(800, 600),
        LxVirtualTable(
          columns: const <Widget>[Text('Name')],
          rowCount: 3,
          minTableWidth: 600,
          rowBuilder: (BuildContext context, int index) => <Widget>[
            Text('Row $index'),
          ],
        ),
      );

      // The row is a plain container: no pointer handler is installed.
      await tester.tap(find.text('Row 1'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('nested cell controls keep their own tap before the row', (
      WidgetTester tester,
    ) async {
      var checked = false;
      final taps = <int>[];

      await pumpAt(
        tester,
        const Size(800, 600),
        LxVirtualTable(
          columns: const <Widget>[Text('Select'), Text('Name')],
          rowCount: 3,
          minTableWidth: 600,
          onRowTap: taps.add,
          rowBuilder: (BuildContext context, int index) => <Widget>[
            Checkbox(
              value: index == 0 && checked,
              onChanged: (bool? v) => checked = v ?? false,
            ),
            Text('Row $index'),
          ],
        ),
      );

      // Tapping the checkbox toggles it without reporting a row tap.
      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();
      expect(checked, isTrue);
      expect(taps, isEmpty);

      // Tapping the text still reports the row.
      await tester.tap(find.text('Row 0'));
      await tester.pump();
      expect(taps, <int>[0]);
    });
  });

  group('LxEnterpriseTable row taps', () {
    testWidgets('desktop grid reports the tapped row', (
      WidgetTester tester,
    ) async {
      final taps = <String>[];

      await pumpAt(
        tester,
        const Size(1000, 700),
        LxEnterpriseTable<String>(
          items: const <String>['Ship order', 'Draft order'],
          columns: <LxTableColumn<String>>[
            LxTableColumn<String>(
              key: 'title',
              label: 'Task',
              cellBuilder: (BuildContext context, String item) => Text(item),
            ),
          ],
          onRowTap: taps.add,
        ),
        hostWidth: 1000,
        hostHeight: 700,
      );

      await tester.tap(find.text('Ship order'));
      await tester.pump();

      expect(taps, <String>['Ship order']);
    });

    testWidgets('sticky leading columns report the tapped row', (
      WidgetTester tester,
    ) async {
      final taps = <String>[];

      await pumpAt(
        tester,
        const Size(1000, 700),
        LxEnterpriseTable<String>(
          items: const <String>['Ship order', 'Draft order'],
          columns: <LxTableColumn<String>>[
            LxTableColumn<String>(
              key: 'title',
              label: 'Task',
              cellBuilder: (BuildContext context, String item) => Text(item),
            ),
            LxTableColumn<String>(
              key: 'status',
              label: 'Status',
              cellBuilder: (BuildContext context, String item) =>
                  const Text('Open'),
            ),
          ],
          stickyLeadingColumns: 1,
          onRowTap: taps.add,
        ),
        hostWidth: 1000,
        hostHeight: 700,
      );

      // The pinned segment carries the row tap for the whole row.
      await tester.tap(find.text('Ship order'));
      await tester.pump();

      expect(taps, <String>['Ship order']);
    });
  });
}
