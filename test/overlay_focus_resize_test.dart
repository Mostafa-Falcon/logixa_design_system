import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';
import 'package:logixa_design_system/src/overlays/lx_overlay_entry_controller.dart';

void main() {
  testWidgets('overlay controller restores focus to the previously focused '
      'node after removal', (WidgetTester tester) async {
    final first = FocusNode(debugLabel: 'first');
    final second = FocusNode(debugLabel: 'second');
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final controller = LxOverlayEntryController();
    final scope = FocusScopeNode(debugLabel: 'overlay scope');
    addTearDown(scope.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[
              Focus(
                focusNode: first,
                child: const SizedBox(width: 60, height: 30, child: Text('A')),
              ),
              Focus(
                focusNode: second,
                child: const SizedBox(width: 60, height: 30, child: Text('B')),
              ),
              Builder(
                builder: (BuildContext context) {
                  return TextButton(
                    onPressed: () {
                      controller
                        ..ownedFocusScope = scope
                        ..show(
                          context,
                          builder: (BuildContext _) => FocusScope(
                            node: scope,
                            child: const Text('overlay'),
                          ),
                        );
                    },
                    child: const Text('open'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );

    first.requestFocus();
    await tester.pump();
    await tester.tap(find.text('open'));
    await tester.pump();
    expect(controller.isMounted, isTrue);

    scope.requestFocus();
    await tester.pump();
    expect(first.hasPrimaryFocus, isFalse);

    controller.remove();
    await tester.pumpAndSettle();
    expect(first.hasPrimaryFocus, isTrue);
  });

  testWidgets('overlay controller does not steal focus moved elsewhere while '
      'open', (WidgetTester tester) async {
    final first = FocusNode(debugLabel: 'first');
    final second = FocusNode(debugLabel: 'second');
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final controller = LxOverlayEntryController();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[
              Focus(
                focusNode: first,
                child: const SizedBox(width: 60, height: 30, child: Text('A')),
              ),
              Focus(
                focusNode: second,
                child: const SizedBox(width: 60, height: 30, child: Text('B')),
              ),
              Builder(
                builder: (BuildContext context) {
                  return TextButton(
                    onPressed: () => controller.show(
                      context,
                      builder: (BuildContext _) => const Text('overlay'),
                    ),
                    child: const Text('open'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );

    first.requestFocus();
    await tester.pump();
    await tester.tap(find.text('open'));
    await tester.pump();

    // The user deliberately moves focus to another control.
    second.requestFocus();
    await tester.pump();
    controller.remove();
    await tester.pumpAndSettle();
    expect(second.hasPrimaryFocus, isTrue);
  });

  testWidgets('open popover re-anchors after a rotation without firing '
      'onOpenChanged twice', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final events = <bool>[];
    final controller = LxPopoverController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LxPopover(
                controller: controller,
                width: 200,
                onOpenChanged: events.add,
                triggerBuilder: (BuildContext _, bool isOpen, VoidCallback _) =>
                    const SizedBox(
                      width: 100,
                      height: 40,
                      child: Text('trigger'),
                    ),
                contentBuilder: (BuildContext _, VoidCallback _) =>
                    const SizedBox(height: 60, child: Text('panel')),
              ),
            ),
          ),
        ),
      ),
    );

    controller.open();
    await tester.pumpAndSettle();
    expect(events, <bool>[true]);
    expect(find.text('panel'), findsOneWidget);

    // Rotate to landscape: the popover stays open and is re-anchored.
    tester.view.physicalSize = const Size(800, 400);
    await tester.pumpAndSettle();
    expect(find.text('panel'), findsOneWidget);
    expect(controller.isOpen, isTrue);
    expect(events, <bool>[true]);

    controller.close();
    await tester.pumpAndSettle();
    expect(events, <bool>[true, false]);
    expect(find.text('panel'), findsNothing);
  });
}
