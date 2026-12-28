import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  group('LX visual engine', () {
    test('shadow presets expose expected recipes', () {
      expect(LxShadowPresets.none(), isEmpty);
      expect(LxShadowPresets.subtle(Colors.black), hasLength(1));
      expect(LxShadowPresets.floating(Colors.black), hasLength(2));
      expect(LxShadowPresets.dramatic(Colors.black), hasLength(2));
      expect(
        LxShadowPresets.neumorphic(Colors.black, Colors.white),
        hasLength(2),
      );
    });

    testWidgets('material surface renders every material preset', (
      tester,
    ) async {
      for (final preset in LxMaterialPreset.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: LxMaterialSurface(
                  preset: preset,
                  child: Text('Material ${preset.name}'),
                ),
              ),
            ),
          ),
        );
        expect(find.text('Material ${preset.name}'), findsOneWidget);
      }
    });

    testWidgets('glass and frosted materials apply backdrop filtering', (
      tester,
    ) async {
      for (final preset in [LxMaterialPreset.glass, LxMaterialPreset.frosted]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LxMaterialSurface(
                preset: preset,
                child: const Text('Blurred surface'),
              ),
            ),
          ),
        );
        expect(find.byType(BackdropFilter), findsOneWidget);
      }
    });

    testWidgets('parallax renders safely with unbounded height', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: const [
                LxParallax(child: SizedBox(height: 120, child: Text('Depth'))),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Depth'), findsOneWidget);
    });

    testWidgets('parallax respects reduced motion', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(body: LxParallax(child: Text('Reduced motion'))),
          ),
        ),
      );
      expect(find.text('Reduced motion'), findsOneWidget);
    });
  });
}
