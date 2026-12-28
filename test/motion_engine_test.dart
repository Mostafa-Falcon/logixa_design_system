import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  group('LX Motion Engine', () {
    test('scales motion preset durations without changing curves', () {
      final base = LxMotionEngine.spec(LxMotionPreset.elegant);
      final half = LxMotionEngine.spec(LxMotionPreset.elegant, scale: 0.5);

      expect(half.fast.inMilliseconds, (base.fast.inMilliseconds / 2).round());
      expect(
        half.normal.inMilliseconds,
        (base.normal.inMilliseconds / 2).round(),
      );
      expect(half.slow.inMilliseconds, (base.slow.inMilliseconds / 2).round());
      expect(half.curve, base.curve);
    });

    testWidgets('staggered entrance renders its child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LxStaggeredEntrance(
              index: 2,
              child: Text('Staggered content'),
            ),
          ),
        ),
      );

      expect(find.text('Staggered content'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
    });

    testWidgets('animated gradient renders its child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LxAnimatedGradient(
              colors: [Colors.blue, Colors.purple],
              child: Text('Gradient content'),
            ),
          ),
        ),
      );

      expect(find.text('Gradient content'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('pulse respects reduced motion', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(body: LxPulse(child: Text('Pulse content'))),
          ),
        ),
      );

      expect(find.text('Pulse content'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('staggered sequence renders every child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LxStaggeredSequence(
              children: [
                Text('First sequence item'),
                Text('Second sequence item'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('First sequence item'), findsOneWidget);
      expect(find.text('Second sequence item'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
    });

    testWidgets('scroll reveal displays content with reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: SingleChildScrollView(
                child: LxScrollReveal(child: Text('Revealed content')),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Revealed content'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('page route transition builds destination', (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                LxPageRoute<void>(
                  transition: LxPageTransition.fade,
                  builder: (_) =>
                      const Scaffold(body: Text('Route destination')),
                ),
              ),
              child: const Text('Open route'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open route'));
      await tester.pumpAndSettle();
      expect(find.text('Route destination'), findsOneWidget);
    });
  });
}
