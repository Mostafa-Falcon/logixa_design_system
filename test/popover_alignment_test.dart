import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  testWidgets('matched popover preserves a compact trigger width', (
    WidgetTester tester,
  ) async {
    const triggerKey = ValueKey<String>('compact-trigger');
    const menuKey = ValueKey<String>('compact-menu');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: LxPopover(
              matchTriggerWidth: true,
              alignment: LxPopoverAlignment.center,
              triggerBuilder: (context, isOpen, toggle) => SizedBox(
                key: triggerKey,
                width: 86,
                height: 36,
                child: GestureDetector(
                  onTap: toggle,
                  child: const ColoredBox(color: Colors.blue),
                ),
              ),
              contentBuilder: (context, close) =>
                  const SizedBox(key: menuKey, height: 72, child: Text('Menu')),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(triggerKey));
    await tester.pumpAndSettle();

    // The content is inset by the 1px border on each side. Assert the
    // decorated popover surface width, which includes that border.
    expect(tester.getSize(find.byType(Container).last).width, 86);
  });

  testWidgets('center alignment centers a wider popover over its trigger', (
    WidgetTester tester,
  ) async {
    const triggerKey = ValueKey<String>('center-trigger');
    const menuKey = ValueKey<String>('center-menu');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: LxPopover(
              width: 180,
              alignment: LxPopoverAlignment.center,
              triggerBuilder: (context, isOpen, toggle) => SizedBox(
                key: triggerKey,
                width: 88,
                height: 36,
                child: GestureDetector(
                  onTap: toggle,
                  child: const ColoredBox(color: Colors.blue),
                ),
              ),
              contentBuilder: (context, close) =>
                  const SizedBox(key: menuKey, height: 72, child: Text('Menu')),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(triggerKey));
    await tester.pumpAndSettle();

    final triggerRect = tester.getRect(find.byKey(triggerKey));
    final menuRect = tester.getRect(find.byKey(menuKey));
    expect(menuRect.center.dx, closeTo(triggerRect.center.dx, 0.01));
  });
  testWidgets('popover flips upward and remains inside a short viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const triggerKey = ValueKey<String>('bottom-trigger');
    const menuKey = ValueKey<String>('bottom-menu');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: LxPopover(
                width: 180,
                maxHeight: 260,
                triggerBuilder: (context, isOpen, toggle) => SizedBox(
                  key: triggerKey,
                  width: 100,
                  height: 36,
                  child: GestureDetector(
                    onTap: toggle,
                    child: const ColoredBox(color: Colors.blue),
                  ),
                ),
                contentBuilder: (context, close) => const SizedBox(
                  key: menuKey,
                  height: 220,
                  child: Text('Menu'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(triggerKey));
    await tester.pumpAndSettle();

    final triggerRect = tester.getRect(find.byKey(triggerKey));
    final menuRect = tester.getRect(find.byKey(menuKey));
    expect(menuRect.bottom, lessThanOrEqualTo(triggerRect.top));
    expect(menuRect.top, greaterThanOrEqualTo(0));
  });
}
