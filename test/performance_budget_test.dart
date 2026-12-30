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

      expect(find.text('SKU-1'), findsOneWidget);
      expect(sw.elapsedMilliseconds, lessThan(4000));
    },
  );
}
