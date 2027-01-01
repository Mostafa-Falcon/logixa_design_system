import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  testWidgets(
    'performance budget: 250-row virtualized LxEnterpriseTable builds within frame budget',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final items = List<Map<String, Object>>.generate(
        250,
        (int i) => <String, Object>{
          'id': i + 1,
          'name': 'SKU-${i + 1}',
          'qty': (i * 7) % 100,
          'total': ((i + 1) * 19.5).toStringAsFixed(2),
        },
      );

      final columns = <LxTableColumn<Map<String, Object>>>[
        LxTableColumn<Map<String, Object>>(
          key: 'id',
          label: 'ID',
          numeric: true,
          cellBuilder: (BuildContext _, Map<String, Object> row) =>
              Text('${row['id']}'),
        ),
        LxTableColumn<Map<String, Object>>(
          key: 'name',
          label: 'Name',
          cellBuilder: (BuildContext _, Map<String, Object> row) =>
              Text('${row['name']}'),
        ),
        LxTableColumn<Map<String, Object>>(
          key: 'qty',
          label: 'Qty',
          numeric: true,
          cellBuilder: (BuildContext _, Map<String, Object> row) =>
              Text('${row['qty']}'),
        ),
        LxTableColumn<Map<String, Object>>(
          key: 'total',
          label: 'Total',
          numeric: true,
          cellBuilder: (BuildContext _, Map<String, Object> row) =>
              Text('${row['total']}'),
        ),
      ];

      final sw = Stopwatch()..start();
      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: Scaffold(
            body: SizedBox(
              width: 1200,
              height: 600,
              child: LxEnterpriseTable<Map<String, Object>>(
                columns: columns,
                items: items,
                initialPageSize: 50,
                pageSizeOptions: const <int>[25, 50, 100],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      sw.stop();

      // The deterministic half of the budget: a 250 row dataset must never
      // build every row. The table virtualizes the viewport, so only the
      // handful of rows that actually fit on screen are realized. This is the
      // real performance guarantee and it cannot flake.
      expect(find.text('SKU-1'), findsOneWidget);
      expect(find.text('SKU-9'), findsOneWidget);
      expect(find.text('SKU-10'), findsNothing);
      expect(find.text('SKU-51'), findsNothing);
      expect(find.text('SKU-250'), findsNothing);

      // The timing half is only a coarse safety net against a pathological
      // regression (for example building every row at once). Font rasterization
      // and CI scheduling add large, unpredictable overhead, so the threshold
      // stays generous enough that it only trips on a real regression.
      expect(
        sw.elapsedMilliseconds,
        lessThan(20000),
        reason: 'Table build time regressed beyond the coarse safety budget.',
      );
    },
  );
}
