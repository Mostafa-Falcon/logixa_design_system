import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  testWidgets('LxThemeController toggles enableHaptics correctly', (
    WidgetTester tester,
  ) async {
    final controller = LxThemeController();
    addTearDown(controller.dispose);

    expect(controller.enableHaptics, isTrue);
    expect(controller.tokens.enableHaptics, isTrue);

    controller.toggleHaptics();
    expect(controller.enableHaptics, isFalse);
    expect(controller.tokens.enableHaptics, isFalse);

    controller.setHaptics(true);
    expect(controller.enableHaptics, isTrue);
  });

  test('LxFonts caches resolved text styles for identical queries', () {
    const base = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);

    final resolved1 = LxFonts.resolve(
      base,
      fontFamily: 'Cairo',
      useGoogleFonts: false,
    );
    final resolved2 = LxFonts.resolve(
      base,
      fontFamily: 'Cairo',
      useGoogleFonts: false,
    );

    expect(identical(resolved1, resolved2), isTrue);
  });

  testWidgets(
    'LxEnterpriseTable renders sticky columns when stickyLeadingColumns > 0',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final items = <Map<String, String>>[
        <String, String>{'id': '1', 'name': 'Item 1', 'desc': 'Description 1'},
        <String, String>{'id': '2', 'name': 'Item 2', 'desc': 'Description 2'},
      ];

      final columns = <LxTableColumn<Map<String, String>>>[
        LxTableColumn<Map<String, String>>(
          key: 'id',
          label: 'الكود',
          cellBuilder: (context, item) => Text(item['id']!),
        ),
        LxTableColumn<Map<String, String>>(
          key: 'name',
          label: 'الاسم',
          cellBuilder: (context, item) => Text(item['name']!),
        ),
        LxTableColumn<Map<String, String>>(
          key: 'desc',
          label: 'الوصف',
          cellBuilder: (context, item) => Text(item['desc']!),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: Scaffold(
            body: LxEnterpriseTable<Map<String, String>>(
              items: items,
              columns: columns,
              stickyLeadingColumns: 1,
            ),
          ),
        ),
      );

      expect(find.text('الكود'), findsOneWidget);
      expect(find.text('الاسم'), findsOneWidget);
      expect(find.text('الوصف'), findsOneWidget);
      expect(find.text('Item 1'), findsOneWidget);
      // Sticky mode renders two virtualized tables (leading + scrollable).
      expect(find.byType(LxVirtualTable), findsNWidgets(2));
    },
  );
}
