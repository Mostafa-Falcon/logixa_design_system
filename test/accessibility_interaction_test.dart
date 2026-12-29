import 'dart:ui' show SemanticsAction, SemanticsFlag;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void _ignorePageChange(int _) {}
void _ignoreNullableBoolChange(bool? _) {}

void main() {
  testWidgets('popover restores focus to the previously focused control', (
    WidgetTester tester,
  ) async {
    final focusNode = FocusNode(debugLabel: 'popover-trigger-focus');
    addTearDown(focusNode.dispose);
    final controller = LxPopoverController();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Focus(
            focusNode: focusNode,
            child: LxPopover(
              controller: controller,
              triggerBuilder: (context, isOpen, toggle) => GestureDetector(
                onTap: toggle,
                child: const SizedBox(
                  width: 100,
                  height: 40,
                  child: Text('Open menu'),
                ),
              ),
              contentBuilder: (context, close) =>
                  const SizedBox(height: 80, child: Text('Menu content')),
            ),
          ),
        ),
      ),
    );

    focusNode.requestFocus();
    await tester.pump();
    expect(focusNode.hasPrimaryFocus, isTrue);

    controller.open();
    await tester.pumpAndSettle();
    expect(controller.isOpen, isTrue);

    // Focus must leave the page and enter the overlay while the popover is
    // open, otherwise keyboard events keep hitting the trigger underneath.
    expect(focusNode.hasPrimaryFocus, isFalse);
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'LxPopover overlay focus scope',
    );

    controller.close();
    await tester.pumpAndSettle();
    expect(controller.isOpen, isFalse);
    expect(focusNode.hasPrimaryFocus, isTrue);
  });

  testWidgets('dropdown opens from the keyboard and exposes its option', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LxDropdown<String>(
            value: null,
            hint: 'Choose a branch',
            items: const <String>['Main branch', 'North branch'],
            onChanged: (_) {},
          ),
        ),
      ),
    );

    final triggerContext = tester.element(find.text('Choose a branch'));
    Focus.of(triggerContext).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('Main branch'), findsOneWidget);
    expect(find.text('North branch'), findsOneWidget);
  });
  testWidgets('multi-select trigger supports keyboard activation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LxMultiSelectDropdown<String>(
            selectedValues: const <String>[],
            items: const <String>['Sales', 'Inventory'],
            onChanged: (_) {},
          ),
        ),
      ),
    );

    final triggerContext = tester.element(find.text('اختر عنصراً أو أكثر...'));
    Focus.of(triggerContext).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();

    expect(find.text('Sales'), findsOneWidget);
    expect(find.text('Inventory'), findsOneWidget);
  });

  testWidgets('tabs expose selected state and an accessible tap action', (
    WidgetTester tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LxTabs(
              tabs: <LxTabItem>[
                LxTabItem(label: 'Overview', badge: '3'),
                LxTabItem(label: 'Activity'),
              ],
              currentIndex: 0,
              onChanged: _ignorePageChange,
            ),
          ),
        ),
      );

      final selectedTabNode = tester
          .element(find.bySemanticsLabel('Overview, 3'))
          .renderObject!
          .debugSemantics!;
      final selectedTab = selectedTabNode.getSemanticsData();
      expect(selectedTab.hasFlag(SemanticsFlag.isButton), isTrue);
      expect(selectedTab.hasFlag(SemanticsFlag.isSelected), isTrue);
      expect(selectedTab.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
      expect(selectedTab.hasFlag(SemanticsFlag.isEnabled), isTrue);
      expect(selectedTab.hasAction(SemanticsAction.tap), isTrue);

      final unselectedTabNode = tester
          .element(find.bySemanticsLabel('Activity'))
          .renderObject!
          .debugSemantics!;
      final unselectedTab = unselectedTabNode.getSemanticsData();
      expect(unselectedTab.hasFlag(SemanticsFlag.isButton), isTrue);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('checkbox exposes checked and mixed semantics states', (
    WidgetTester tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                LxCheckbox(value: true, onChanged: _ignoreNullableBoolChange),
                LxCheckbox(
                  value: null,
                  tristate: true,
                  onChanged: _ignoreNullableBoolChange,
                ),
              ],
            ),
          ),
        ),
      );

      final checkedNode = tester
          .element(find.byType(LxCheckbox).first)
          .renderObject!
          .debugSemantics!
          .getSemanticsData();
      expect(checkedNode.hasFlag(SemanticsFlag.hasCheckedState), isTrue);
      expect(checkedNode.hasFlag(SemanticsFlag.isChecked), isTrue);
      expect(checkedNode.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
      expect(checkedNode.hasFlag(SemanticsFlag.isEnabled), isTrue);
      expect(checkedNode.hasAction(SemanticsAction.tap), isTrue);

      final mixedNode = tester
          .element(find.byType(LxCheckbox).last)
          .renderObject!
          .debugSemantics!
          .getSemanticsData();
      expect(mixedNode.hasFlag(SemanticsFlag.hasCheckedState), isTrue);
      expect(mixedNode.hasFlag(SemanticsFlag.isCheckStateMixed), isTrue);
      expect(mixedNode.hasFlag(SemanticsFlag.isEnabled), isTrue);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('pagination clamps invalid pages to the valid range', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LxPagination(
            currentPage: 99,
            totalPages: 5,
            onPageChanged: _ignorePageChange,
          ),
        ),
      ),
    );

    expect(find.text('5 / 5'), findsOneWidget);
  });

  testWidgets('pagination uses direction-aware previous and next controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.ltr,
          child: Scaffold(
            body: LxPagination(
              currentPage: 2,
              totalPages: 4,
              onPageChanged: _ignorePageChange,
            ),
          ),
        ),
      ),
    );

    final left = tester.getRect(find.byIcon(Icons.chevron_left_rounded));
    final right = tester.getRect(find.byIcon(Icons.chevron_right_rounded));
    expect(left.center.dx, lessThan(right.center.dx));
  });

  testWidgets('dropdown keeps its FormField identity when the value changes', (
    WidgetTester tester,
  ) async {
    String? value;
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Form(
                key: formKey,
                child: LxDropdown<String>(
                  value: value,
                  label: 'Branch',
                  hint: 'Select a branch',
                  items: const <String>['Main', 'North'],
                  validator: (String? selected) =>
                      selected == null ? 'Required' : null,
                  onChanged: (String? next) => setState(() => value = next),
                ),
              );
            },
          ),
        ),
      ),
    );

    // Invalid state must survive picking a valid value instead of recreating
    // the field and silently dropping its validation state.
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);

    await tester.tap(find.text('Select a branch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('North'));
    await tester.pumpAndSettle();

    expect(value, 'North');
    expect(find.text('Required'), findsNothing);
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets(
    'dropdown menu navigates with arrows, Home, End, Enter and Escape',
    (WidgetTester tester) async {
      String? value;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return LxDropdown<String>(
                  value: value,
                  label: 'Branch',
                  hint: 'Select a branch',
                  items: const <String>['Main', 'North', 'South'],
                  onChanged: (String? next) => setState(() => value = next),
                );
              },
            ),
          ),
        ),
      );

      // Open from the keyboard, then move to the last option with End.
      // The hint text sits inside the focusable trigger, so its context
      // resolves the Focus node that owns the key handling.
      final triggerContext = tester.element(find.text('Select a branch'));
      Focus.of(triggerContext).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(value, 'South');

      // Re-open, jump to the first option with Home, then close with Escape.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Main'), findsNothing);

      // ArrowUp from the first option wraps to the last one.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(value, 'South');
    },
  );

  testWidgets(
    'controlled dropdown shows the hint again when the parent clears it',
    (WidgetTester tester) async {
      String? value = 'Main';
      late StateSetter update;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                update = setState;
                return LxDropdown<String>(
                  value: value,
                  label: 'Branch',
                  hint: 'Select a branch',
                  items: const <String>['Main', 'North'],
                  onChanged: (String? next) => setState(() => value = next),
                );
              },
            ),
          ),
        ),
      );
      expect(find.text('Main'), findsOneWidget);

      // Parent resets its own state to null: the field must follow the
      // controlled value instead of keeping the previous selection.
      update(() => value = null);
      await tester.pumpAndSettle();
      expect(find.text('Select a branch'), findsOneWidget);
      expect(find.text('Main'), findsNothing);

      // Picking again still works and reports the new value.
      await tester.tap(find.text('Select a branch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('North'));
      await tester.pumpAndSettle();
      expect(value, 'North');
      expect(find.text('North'), findsOneWidget);
    },
  );

  testWidgets('dropdown internal value survives unrelated parent rebuilds', (
    WidgetTester tester,
  ) async {
    String? value;
    late StateSetter rebuild;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              rebuild = setState;
              return LxDropdown<String>(
                value: value,
                hint: 'Select a branch',
                items: const <String>['Main', 'North'],
                onChanged: (String? next) => value = next,
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Select a branch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('North'));
    await tester.pumpAndSettle();
    expect(value, 'North');
    expect(find.text('North'), findsOneWidget);

    // A rebuild that does not change the parent's value must not reset the
    // uncontrolled selection back to the hint.
    rebuild(() {});
    await tester.pumpAndSettle();
    expect(find.text('North'), findsOneWidget);
    expect(find.text('Select a branch'), findsNothing);
  });

  testWidgets(
    'clearable controlled dropdown emits null and falls back to the hint',
    (WidgetTester tester) async {
      String? value = 'Main';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return LxDropdown<String>(
                  value: value,
                  hint: 'Pick',
                  items: const <String>['Main', 'North'],
                  clearable: true,
                  onChanged: (String? next) => setState(() => value = next),
                );
              },
            ),
          ),
        ),
      );
      expect(find.text('Main'), findsOneWidget);

      // Tapping the inline clear button reports null to the parent and the
      // field goes back to its hint instead of keeping the old selection.
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(value, isNull);
      expect(find.text('Pick'), findsOneWidget);
      expect(find.text('Main'), findsNothing);
    },
  );

  testWidgets('controlled dropdown follows an external swap to another value', (
    WidgetTester tester,
  ) async {
    String? value = 'Main';
    late StateSetter update;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              update = setState;
              return LxDropdown<String>(
                value: value,
                hint: 'Pick',
                items: const <String>['Main', 'North'],
                onChanged: (String? next) => setState(() => value = next),
              );
            },
          ),
        ),
      ),
    );

    // The parent swaps the selection from the outside (no user interaction):
    // the field must show the new value immediately.
    update(() => value = 'North');
    await tester.pumpAndSettle();
    expect(find.text('North'), findsOneWidget);
    expect(find.text('Main'), findsNothing);
  });
}
