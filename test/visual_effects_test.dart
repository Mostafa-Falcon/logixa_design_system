import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  group('LX visual effects', () {
    test('motion presets expose ordered timing scales', () {
      for (final preset in LxMotionPreset.values) {
        final spec = LxMotionSpec.fromPreset(preset);
        expect(
          spec.fast.inMilliseconds,
          lessThanOrEqualTo(spec.normal.inMilliseconds),
        );
        expect(
          spec.normal.inMilliseconds,
          lessThanOrEqualTo(spec.slow.inMilliseconds),
        );
      }
    });

    testWidgets('motion switcher replaces keyed content', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LxMotionSwitcher(
              child: Text('First state', key: ValueKey('first')),
            ),
          ),
        ),
      );
      expect(find.text('First state'), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LxMotionSwitcher(
              child: Text('Second state', key: ValueKey('second')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Second state'), findsOneWidget);
    });

    testWidgets('glass surface renders its child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(child: LxGlassSurface(child: Text('Glass content'))),
          ),
        ),
      );

      expect(find.text('Glass content'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    testWidgets('tilt surface renders and handles pointer exit', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 280,
                height: 160,
                child: LxTiltSurface(child: Text('Tilt content')),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Tilt content'), findsOneWidget);
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      final center = tester.getCenter(find.text('Tilt content'));
      await gesture.addPointer(location: center);
      await gesture.moveTo(center + const Offset(20, 10));
      await tester.pump();
      await gesture.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      await gesture.removePointer();
    });

    testWidgets('glow wrapper renders its child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(child: LxGlow(child: Text('Glow content'))),
          ),
        ),
      );

      expect(find.text('Glow content'), findsOneWidget);
      expect(find.byType(LxGlow), findsOneWidget);
    });
  });
}
