import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

Widget _motionHost({required bool enableMotion, required Widget child}) {
  return MaterialApp(
    home: Theme(
      data: LxTheme.build(
        LxTokens(
          palette: const LxPalette.standard(),
          enableMotion: enableMotion,
        ),
      ),
      child: Scaffold(body: child),
    ),
  );
}

double _opacityOf(WidgetTester tester) {
  // Scope to the entrance so Material's own transitions are not counted.
  final fade = tester.widget<FadeTransition>(
    find.descendant(
      of: find.byType(LxEntrance),
      matching: find.byType(FadeTransition),
    ),
  );
  return fade.opacity.value;
}

void main() {
  group('LxEntrance reduced-motion toggling', () {
    testWidgets(
      'enabling reduced motion during the delay completes instantly',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _motionHost(
            enableMotion: true,
            child: const LxEntrance(
              delay: Duration(milliseconds: 500),
              child: Text('Hero'),
            ),
          ),
        );
        await tester.pump();
        // Still waiting for the delay: hidden.
        expect(_opacityOf(tester), 0);

        // Reduced motion turns on while the timer is pending.
        await tester.pumpWidget(
          _motionHost(
            enableMotion: false,
            child: const LxEntrance(
              delay: Duration(milliseconds: 500),
              child: Text('Hero'),
            ),
          ),
        );
        await tester.pump();
        expect(_opacityOf(tester), 1);

        // The pending timer must not restart the animation later.
        await tester.pump(const Duration(seconds: 1));
        expect(_opacityOf(tester), 1);
        expect(find.byType(LxEntrance), findsOneWidget);
      },
    );

    testWidgets('enabling reduced motion mid-animation snaps to the end', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _motionHost(
          enableMotion: true,
          child: const LxEntrance(
            duration: Duration(milliseconds: 400),
            child: Text('Hero'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final mid = _opacityOf(tester);
      expect(mid, greaterThan(0));
      expect(mid, lessThan(1));

      await tester.pumpWidget(
        _motionHost(
          enableMotion: false,
          child: const LxEntrance(
            duration: Duration(milliseconds: 400),
            child: Text('Hero'),
          ),
        ),
      );
      await tester.pump();
      expect(_opacityOf(tester), 1);
    });

    testWidgets('reduced motion from the start renders at full opacity', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _motionHost(
          enableMotion: false,
          child: const LxEntrance(
            delay: Duration(milliseconds: 500),
            child: Text('Hero'),
          ),
        ),
      );
      await tester.pump();
      expect(_opacityOf(tester), 1);
      await tester.pump(const Duration(seconds: 1));
      expect(_opacityOf(tester), 1);
    });
  });

  group('Route matching helpers', () {
    test('normalizes query, fragment and trailing slashes', () {
      expect(normalizeLxRoute('/products?tab=1'), '/products');
      expect(normalizeLxRoute('/orders/123/#top'), '/orders/123');
      expect(normalizeLxRoute(''), '/');
    });

    test('nested routes match but sibling prefixes do not', () {
      expect(lxRouteMatches('/products', '/products'), isTrue);
      expect(lxRouteMatches('/products', '/products?page=2'), isTrue);
      expect(lxRouteMatches('/products', '/products-old'), isFalse);
      expect(lxRouteMatches('/orders', '/orders/123'), isTrue);
      expect(lxRouteMatches('/orders', '/orders/123?edit=1'), isTrue);
      expect(lxRouteMatches('/', '/anything'), isTrue);
    });

    test('deepest entry wins for dynamic routes', () {
      const entries = <LxNavEntry>[
        LxNavEntry(route: '/', label: 'Home', icon: Icons.home),
        LxNavEntry(route: '/orders', label: 'Orders', icon: Icons.list),
        LxNavEntry(route: '/orders/new', label: 'New order', icon: Icons.add),
      ];
      expect(matchLxRouteEntry(entries, '/orders/123')?.label, 'Orders');
      expect(matchLxRouteEntry(entries, '/orders/new')?.label, 'New order');
      expect(matchLxRouteEntry(entries, '/unknown')?.label, 'Home');
    });

    test('nested children are searched', () {
      const entries = <LxNavEntry>[
        LxNavEntry(
          route: '/inventory',
          label: 'Inventory',
          icon: Icons.inventory,
          children: <LxNavEntry>[
            LxNavEntry(
              route: '/inventory/items',
              label: 'Items',
              icon: Icons.category,
            ),
          ],
        ),
      ];
      expect(matchLxRouteEntry(entries, '/inventory/items/42')?.label, 'Items');
    });
  });
}
