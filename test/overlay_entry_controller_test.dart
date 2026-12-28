import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/src/overlays/lx_overlay_entry_controller.dart';

void main() {
  testWidgets('overlay controller inserts, rebuilds, and removes safely', (
    WidgetTester tester,
  ) async {
    final controller = LxOverlayEntryController();
    var label = 'first overlay';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) {
              return TextButton(
                key: const Key('overlay-host'),
                onPressed: () {
                  controller.show(
                    context,
                    builder: (_) => Positioned(
                      top: 12,
                      left: 12,
                      child: Material(child: Text(label)),
                    ),
                  );
                },
                child: const Text('open'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('overlay-host')));
    await tester.pump();
    expect(find.text('first overlay'), findsOneWidget);
    expect(controller.isMounted, isTrue);

    label = 'updated overlay';
    controller.markNeedsBuild();
    await tester.pump();
    expect(find.text('updated overlay'), findsOneWidget);
    expect(find.text('first overlay'), findsNothing);

    controller
      ..remove()
      ..remove();
    await tester.pump();
    expect(find.text('updated overlay'), findsNothing);
    expect(controller.isMounted, isFalse);

    controller.dispose();
  });

  testWidgets('overlay controller replaces its previous entry', (
    WidgetTester tester,
  ) async {
    final controller = LxOverlayEntryController();
    late BuildContext hostContext;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            hostContext = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );

    controller.show(
      hostContext,
      builder: (_) =>
          const Positioned(top: 0, child: Material(child: Text('old'))),
    );
    await tester.pump();
    controller.show(
      hostContext,
      builder: (_) =>
          const Positioned(top: 0, child: Material(child: Text('new'))),
    );
    await tester.pump();

    expect(find.text('old'), findsNothing);
    expect(find.text('new'), findsOneWidget);
    controller.dispose();
  });
}
