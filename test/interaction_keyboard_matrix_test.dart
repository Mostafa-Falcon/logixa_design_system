import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

Future<void> _pumpApp(WidgetTester tester, Widget child) {
  return tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
}

void main() {
  group('LxDropdown keyboard matrix', () {
    testWidgets('searchable menu keeps the search field focused, filters '
        'with typing, and Enter selects the highlighted match', (
      WidgetTester tester,
    ) async {
      String? value;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return LxDropdown<String>(
                  value: value,
                  hint: 'Pick city',
                  searchable: true,
                  items: const <String>['Cairo', 'Giza', 'Alexandria'],
                  onChanged: (String? next) => setState(() => value = next),
                );
              },
            ),
          ),
        ),
      );

      Focus.of(tester.element(find.text('Pick city'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      // The search field owns focus so typing filters the list.
      final search = tester.widget<TextField>(find.byType(TextField));
      expect(search.autofocus, isTrue);
      await tester.enterText(find.byType(TextField), 'Giz');
      await tester.pumpAndSettle();
      expect(find.text('Giza'), findsWidgets);
      expect(find.text('Alexandria'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(value, 'Giza');
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('search with no match does not select anything', (
      WidgetTester tester,
    ) async {
      var calls = 0;
      await _pumpApp(
        tester,
        LxDropdown<String>(
          value: null,
          hint: 'Pick city',
          searchable: true,
          emptyLabel: 'No matches',
          items: const <String>['Cairo', 'Giza'],
          onChanged: (_) => calls++,
        ),
      );

      Focus.of(tester.element(find.text('Pick city'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No matches'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(calls, 0);
    });

    testWidgets('Escape closes the overlay and restores trigger focus', (
      WidgetTester tester,
    ) async {
      String? value;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return LxDropdown<String>(
                  value: value,
                  hint: 'Pick city',
                  items: const <String>['Cairo', 'Giza'],
                  onChanged: (String? next) => setState(() => value = next),
                );
              },
            ),
          ),
        ),
      );
      final triggerNode = Focus.of(tester.element(find.text('Pick city')))
        ..requestFocus();
      await tester.pump();
      expect(triggerNode.hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Giza'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Giza'), findsNothing);
      expect(triggerNode.hasPrimaryFocus, isTrue);
    });

    testWidgets('disabled options are skipped by arrows and cannot be '
        'activated with Enter', (WidgetTester tester) async {
      String? value;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return LxDropdown<String>(
                  value: value,
                  hint: 'Pick plan',
                  items: const <String>['Free', 'Pro', 'Enterprise'],
                  disabledItems: (String item) => item == 'Pro',
                  onChanged: (String? next) => setState(() => value = next),
                );
              },
            ),
          ),
        ),
      );

      Focus.of(tester.element(find.text('Pick plan'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      // Starts on Free; ArrowDown skips Pro and lands on Enterprise.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(value, 'Enterprise');

      // Tapping a disabled option does nothing.
      await tester.tap(find.text('Enterprise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pro'));
      await tester.pumpAndSettle();
      expect(value, 'Enterprise');
      expect(find.text('Pro'), findsOneWidget);
    });

    testWidgets(
      'all-disabled menu keeps active index empty and ignores Enter',
      (WidgetTester tester) async {
        var calls = 0;
        await _pumpApp(
          tester,
          LxDropdown<String>(
            value: null,
            hint: 'Pick plan',
            items: const <String>['Free', 'Pro'],
            disabledItems: (_) => true,
            onChanged: (_) => calls++,
          ),
        );
        Focus.of(tester.element(find.text('Pick plan'))).requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(calls, 0);
      },
    );
  });

  group('LxMultiSelectDropdown keyboard', () {
    testWidgets('toggles items without closing and restores focus on Escape', (
      WidgetTester tester,
    ) async {
      var selected = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return LxMultiSelectDropdown<String>(
                  selectedValues: selected,
                  searchable: false,
                  items: const <String>['Sales', 'Inventory', 'Support'],
                  onChanged: (List<String> next) =>
                      setState(() => selected = next),
                );
              },
            ),
          ),
        ),
      );

      final trigger = Focus.of(
        tester.element(find.text('اختر عنصراً أو أكثر...')),
      )..requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      // Arrow down to Inventory and toggle it with Enter.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, <String>['Inventory']);

      // Menu stays open for multi selection.
      expect(find.text('Support'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Support'), findsNothing);
      expect(trigger.hasPrimaryFocus, isTrue);
    });
  });

  group('LxTabs keyboard', () {
    testWidgets('arrow keys move selection, Home/End jump, RTL mirrors', (
      WidgetTester tester,
    ) async {
      var index = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return LxTabs(
                    tabs: const <LxTabItem>[
                      LxTabItem(label: 'Overview'),
                      LxTabItem(label: 'Activity'),
                      LxTabItem(label: 'Settings'),
                    ],
                    currentIndex: index,
                    onChanged: (int next) => setState(() => index = next),
                  );
                },
              ),
            ),
          ),
        ),
      );

      Focus.of(tester.element(find.text('Overview'))).requestFocus();
      await tester.pump();

      // In RTL the visual "next" direction is ArrowLeft.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(index, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(index, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(index, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(index, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(index, 0);
    });
  });

  group('LxRadioGroup keyboard', () {
    testWidgets('arrows change selection and wrap around', (
      WidgetTester tester,
    ) async {
      var value = 'a';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return LxRadioGroup<String>(
                  value: value,
                  options: const <LxRadioOption<String>>[
                    LxRadioOption(value: 'a', title: 'Card'),
                    LxRadioOption(value: 'b', title: 'Cash'),
                    LxRadioOption(value: 'c', title: 'Wallet'),
                  ],
                  onChanged: (String next) => setState(() => value = next),
                );
              },
            ),
          ),
        ),
      );

      Focus.of(tester.element(find.text('Card'))).requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(value, 'b');

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(value, 'a');

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(value, 'c');

      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(value, 'a');

      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(value, 'c');
    });
  });
}
