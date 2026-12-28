import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  group('Visual & Layout Regression Tests', () {
    testWidgets('Renders 3D light card and buttons correctly', (
      WidgetTester tester,
    ) async {
      final controller = LxThemeController();

      await tester.pumpWidget(
        LxThemeScope(
          controller: controller,
          child: MaterialApp(
            theme: controller.themeData,
            home: Scaffold(
              body: Center(
                child: LxCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const LxText.heading('كارت 3D اختباري'),
                      const SizedBox(height: 12),
                      LxButton(label: 'تأكيد العملية', onPressed: () {}),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('كارت 3D اختباري'), findsOneWidget);
      expect(find.text('تأكيد العملية'), findsOneWidget);
      expect(controller.tokens.enable3D, isTrue);
      expect(controller.tokens.palette.isDark, isFalse);
    });

    testWidgets('Renders 3D dark palette and LTR direction correctly', (
      WidgetTester tester,
    ) async {
      final controller = LxThemeController(
        isDark: true,
        textDirection: TextDirection.ltr,
      );

      await tester.pumpWidget(
        LxThemeScope(
          controller: controller,
          child: MaterialApp(
            theme: controller.themeData,
            home: Scaffold(
              body: Center(
                child: LxCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const LxText.heading('Dark 3D Surface'),
                      const SizedBox(height: 12),
                      LxButton(label: 'Execute', onPressed: () {}),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Dark 3D Surface'), findsOneWidget);
      expect(find.text('Execute'), findsOneWidget);
      expect(controller.tokens.palette.isDark, isTrue);
      expect(controller.tokens.textDirection, TextDirection.ltr);
    });

    testWidgets('Persists theme changes via LxThemeStorageAdapter mock', (
      WidgetTester tester,
    ) async {
      final adapter = _TestThemeStorageAdapter();
      final controller = LxThemeController(storageAdapter: adapter)
        ..setDark(true)
        ..setDirection(TextDirection.ltr)
        ..setDensity(LxDensity.compact);

      expect(controller.isDark, isTrue);
      expect(adapter.savedDark, isTrue);
      expect(adapter.savedDirection, TextDirection.ltr);
      expect(adapter.savedDensity, LxDensity.compact);
    });
  });
}

class _TestThemeStorageAdapter implements LxThemeStorageAdapter {
  bool? savedDark;
  TextDirection? savedDirection;
  LxDensity? savedDensity;

  @override
  Future<void> saveThemeMode(bool isDark) async {
    savedDark = isDark;
  }

  @override
  Future<bool?> loadThemeMode() async => savedDark;

  @override
  Future<void> saveTextDirection(TextDirection direction) async {
    savedDirection = direction;
  }

  @override
  Future<TextDirection?> loadTextDirection() async => savedDirection;

  @override
  Future<void> saveDensity(LxDensity density) async {
    savedDensity = density;
  }

  @override
  Future<LxDensity?> loadDensity() async => savedDensity;
}
