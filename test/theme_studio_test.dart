import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  group('LX Theme Studio', () {
    test('motion can be controlled explicitly', () {
      final controller = LxThemeController()..setMotion(false);
      expect(controller.enableMotion, isFalse);
      controller.setMotion(true);
      expect(controller.enableMotion, isTrue);
      controller.dispose();
    });

    test('theme JSON round-trips palettes and runtime settings', () {
      final original = LxThemeController()
        ..setDark(true)
        ..setMotion(false)
        ..setRadius(22)
        ..setPalettes(
          light: const LxPalette.standard().copyWith(
            primary: const Color(0xFF8844CC),
            accent: const Color(0xFF11AA99),
          ),
        );
      final json = original.exportThemeJson();
      final restored = LxThemeController()..importThemeJson(json);
      expect(restored.isDark, isTrue);
      expect(restored.enableMotion, isFalse);
      expect(restored.radius, 22);
      expect(restored.lightPalette.primary, const Color(0xFF8844CC));
      expect(restored.lightPalette.accent, const Color(0xFF11AA99));
      original.dispose();
      restored.dispose();
    });

    test('JSON profile preserves brand palette behind high contrast', () {
      final original = LxThemeController();
      original.setPalettes(
        light: original.lightPalette.copyWith(primary: const Color(0xFF7755AA)),
      );
      original.setHighContrast(true);
      final restored = LxThemeController()
        ..importThemeJson(original.exportThemeJson());
      expect(restored.highContrast, isTrue);
      expect(restored.lightPalette.textPrimary, Colors.black);
      restored.setHighContrast(false);
      expect(restored.lightPalette.primary, const Color(0xFF7755AA));
      original.dispose();
      restored.dispose();
    });

    test('invalid theme JSON does not partially mutate controller', () {
      final controller = LxThemeController();
      final originalPrimary = controller.lightPalette.primary;
      expect(
        () => controller.importThemeJson(
          '{"schemaVersion":1,"isDark":true,"radius":1000}',
        ),
        throwsFormatException,
      );
      expect(controller.isDark, isFalse);
      expect(controller.lightPalette.primary, originalPrimary);
      controller.dispose();
    });

    test('high contrast restores the original brand palette', () {
      const brand = LxPalette.standard();
      final controller = LxThemeController()..setHighContrast(true);
      expect(controller.highContrast, isTrue);
      expect(controller.lightPalette.textPrimary, Colors.black);
      controller.setHighContrast(false);
      expect(controller.highContrast, isFalse);
      expect(controller.lightPalette.primary, brand.primary);
      expect(controller.lightPalette.background, brand.background);
      controller.dispose();
    });

    testWidgets('studio renders controls and applies a brand preset', (
      tester,
    ) async {
      final controller = LxThemeController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: LxThemeStudio(controller: controller),
            ),
          ),
        ),
      );

      expect(find.text('Theme Studio'), findsOneWidget);
      expect(find.text('Brand colors'), findsOneWidget);
      expect(find.text('Visual depth'), findsOneWidget);
      await tester.tap(find.text('Violet'));
      await tester.pumpAndSettle();
      expect(controller.lightPalette.primary, const Color(0xFF7C3AED));
      controller.dispose();
    });
  });
}
