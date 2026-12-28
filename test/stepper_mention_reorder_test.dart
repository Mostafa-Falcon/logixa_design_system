import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: LxTheme.build(LxTokens.fallback),
  home: Scaffold(body: child),
);

void main() {
  group('LxStepper', () {
    testWidgets('renders steps and marks the current one active', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const LxStepper(
            currentIndex: 1,
            steps: <LxStep>[
              LxStep(label: 'Account', subtitle: 'Step one'),
              LxStep(label: 'Address'),
              LxStep(label: 'Payment'),
            ],
          ),
        ),
      );

      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Address'), findsOneWidget);
      expect(find.text('Payment'), findsOneWidget);
      // Completed step shows a check glyph, active step shows its number.
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('tapping an enabled step reports its index', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        _wrap(
          LxStepper(
            onStepTapped: (index) => tapped = index,
            steps: const <LxStep>[
              LxStep(label: 'One'),
              LxStep(label: 'Two'),
              LxStep(label: 'Locked', enabled: false),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Two'));
      expect(tapped, 1);

      await tester.tap(find.text('Locked'));
      expect(tapped, 1);
    });

    testWidgets('renders error and skipped states with their icons', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const LxStepper(
            steps: <LxStep>[
              LxStep(label: 'A', state: LxStepState.error),
              LxStep(label: 'B', state: LxStepState.skipped),
              LxStep(label: 'C', state: LxStepState.completed),
            ],
          ),
        ),
      );

      expect(find.byIcon(Icons.priority_high_rounded), findsOneWidget);
      expect(find.byIcon(Icons.remove_rounded), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });

    testWidgets('vertical axis lays steps out in a column', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const LxStepper(
            axis: Axis.vertical,
            steps: <LxStep>[
              LxStep(label: 'Alpha'),
              LxStep(label: 'Beta'),
            ],
          ),
        ),
      );

      final alpha = tester.getTopLeft(find.text('Alpha'));
      final beta = tester.getTopLeft(find.text('Beta'));
      expect(beta.dy, greaterThan(alpha.dy));
    });

    testWidgets('empty step list collapses to nothing', (tester) async {
      await tester.pumpWidget(_wrap(const LxStepper(steps: <LxStep>[])));
      expect(find.byType(LxStepper), findsOneWidget);
      expect(tester.getSize(find.byType(LxStepper)).height, 0);
    });
  });

  group('LxMentionField', () {
    testWidgets('opens suggestions on @, filters and inserts on tap', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      LxMention? selected;

      await tester.pumpWidget(
        _wrap(
          LxMentionField(
            controller: controller,
            mentions: const <LxMention>[
              LxMention(id: 'u1', label: 'Mostafa', subtitle: 'Engineer'),
              LxMention(id: 'u2', label: 'Mona', subtitle: 'Designer'),
              LxMention(id: 'u3', label: 'Youssef'),
            ],
            onMentionSelected: (mention) => selected = mention,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Hi @mos');
      await tester.pumpAndSettle();

      expect(find.text('Mostafa'), findsOneWidget);
      expect(find.text('Mona'), findsNothing);

      await tester.tap(find.text('Mostafa'));
      await tester.pumpAndSettle();

      expect(controller.text, 'Hi @Mostafa ');
      expect(selected?.id, 'u1');
      // Popup closed after selection.
      expect(find.text('Youssef'), findsNothing);
    });

    testWidgets('keyboard navigation moves highlight and Enter selects', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      LxMention? selected;

      await tester.pumpWidget(
        _wrap(
          LxMentionField(
            controller: controller,
            mentions: const <LxMention>[
              LxMention(id: 'u1', label: 'Mostafa'),
              LxMention(id: 'u2', label: 'Mona'),
            ],
            onMentionSelected: (mention) => selected = mention,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), '@m');
      await tester.pumpAndSettle();
      expect(find.text('Mostafa'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(selected?.id, 'u2');
      expect(controller.text, '@Mona ');
    });

    testWidgets('Escape closes the popup without inserting', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(
          LxMentionField(
            controller: controller,
            mentions: const <LxMention>[LxMention(id: 'u1', label: 'Mona')],
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), '@mo');
      await tester.pumpAndSettle();
      expect(find.text('Mona'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Mona'), findsNothing);
      expect(controller.text, '@mo');
    });

    testWidgets('custom trigger character works', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(
          LxMentionField(
            controller: controller,
            mentions: const <LxMention>[LxMention(id: 't1', label: 'task-one')],
            triggerCharacters: const <String>['#'],
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'see #task');
      await tester.pumpAndSettle();
      expect(find.text('task-one'), findsOneWidget);
    });
  });

  group('LxReorderableList', () {
    testWidgets('renders items and handles keyboard move', (tester) async {
      final items = <String>['Alpha', 'Beta', 'Gamma'];
      var moved = 0;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => LxReorderableList<String>(
              shrinkWrap: true,
              items: items,
              onReorder: (oldIndex, newIndex) {
                moved++;
                final target = newIndex > oldIndex ? newIndex - 1 : newIndex;
                setState(() {
                  final item = items.removeAt(oldIndex);
                  items.insert(target, item);
                });
              },
              itemBuilder: (context, item, index) => Text(item),
            ),
          ),
        ),
      );

      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Gamma'), findsOneWidget);
      expect(find.byIcon(Icons.drag_indicator_rounded), findsNWidgets(3));

      // Focus the first row and move it down with Ctrl+ArrowDown.
      await tester.tap(find.text('Alpha'));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(moved, 1);
      expect(items.first, 'Beta');
      expect(items[1], 'Alpha');
    });

    testWidgets('shows placeholder when empty', (tester) async {
      await tester.pumpWidget(
        _wrap(
          LxReorderableList<String>(
            items: const <String>[],
            onReorder: (_, _) {},
            itemBuilder: (context, item, index) => Text(item),
            emptyPlaceholder: const Text('Nothing here yet'),
          ),
        ),
      );

      expect(find.text('Nothing here yet'), findsOneWidget);
    });

    testWidgets('onMoved receives adjusted target index', (tester) async {
      final items = <String>['One', 'Two', 'Three'];
      int? fromIndex;
      int? toIndex;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => LxReorderableList<String>(
              shrinkWrap: true,
              items: items,
              onReorder: (oldIndex, newIndex) {
                final target = newIndex > oldIndex ? newIndex - 1 : newIndex;
                setState(() {
                  final item = items.removeAt(oldIndex);
                  items.insert(target, item);
                });
              },
              onMoved: (item, from, to) {
                fromIndex = from;
                toIndex = to;
              },
              itemBuilder: (context, item, index) => Text(item),
            ),
          ),
        ),
      );

      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(fromIndex, 0);
      expect(toIndex, 1);
    });
  });
}
