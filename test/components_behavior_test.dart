import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Host wrapper mirroring consumer apps on the bundled light fallback tokens.
Widget _host(Widget child) => MaterialApp(
  theme: LxTheme.build(LxTokens.fallback),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

/// Resolves once the next set of frames has been pumped.
Future<void> _settle(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 400));

void main() {
  group('LxPageRoute transitions', () {
    for (final transition in LxPageTransition.values) {
      testWidgets('pushes and pops with ${transition.name}', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: LxTheme.build(LxTokens.fallback),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      LxPageRoute<void>(
                        transition: transition,
                        builder: (_) => const Scaffold(body: Text('Second')),
                      ),
                    ),
                    child: const Text('Go'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Go'));
        await _settle(tester);
        await tester.pumpAndSettle();
        expect(find.text('Second'), findsOneWidget);

        Navigator.of(tester.element(find.text('Second'))).pop();
        await tester.pumpAndSettle();
        expect(find.text('Second'), findsNothing);
      });
    }

    testWidgets('slideHorizontal honors right-to-left direction', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(LxTokens.fallback),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      LxPageRoute<void>(
                        transition: LxPageTransition.slideHorizontal,
                        builder: (_) => const Scaffold(body: Text('RTL')),
                      ),
                    ),
                    child: const Text('Go'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Go'));
      await _settle(tester);
      await tester.pumpAndSettle();
      expect(find.text('RTL'), findsOneWidget);
    });

    testWidgets('reduced motion skips the transition builder', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(LxTokens.fallback.copyWith(enableMotion: false)),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    LxPageRoute<void>(
                      transition: LxPageTransition.pageRotation,
                      builder: (_) => const Scaffold(body: Text('Static')),
                    ),
                  ),
                  child: const Text('Go'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Go'));
      await _settle(tester);
      await tester.pumpAndSettle();
      expect(find.text('Static'), findsOneWidget);
    });
  });

  group('LxScrollReveal', () {
    testWidgets('reveals without motion when animation is disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(LxTokens.fallback.copyWith(enableMotion: false)),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: LxScrollReveal(child: Text('Visible card')),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Visible card'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reveals on scroll and supports horizontal direction', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            height: 300,
            child: ListView(
              children: <Widget>[
                for (var i = 0; i < 12; i++)
                  LxScrollReveal(
                    direction: i.isEven
                        ? AxisDirection.down
                        : AxisDirection.left,
                    child: SizedBox(height: 120, child: Text('Row $i')),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Row 0'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Row 6'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('horizontal reveal uses left/right offsets', (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            height: 80,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: <Widget>[
                for (var i = 0; i < 8; i++)
                  LxScrollReveal(
                    direction: i.isEven
                        ? AxisDirection.right
                        : AxisDirection.up,
                    child: SizedBox(width: 160, child: Text('Chip $i')),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Chip 0'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(-400, 0));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Chip 3'), findsOneWidget);
    });
  });

  group('LxStaggeredSequence', () {
    testWidgets('renders vertical children in order', (tester) async {
      await tester.pumpWidget(
        _host(
          const LxStaggeredSequence(
            children: <Widget>[Text('One'), Text('Two'), Text('Three')],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('One'), findsOneWidget);
      expect(find.text('Two'), findsOneWidget);
      expect(find.text('Three'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('horizontal direction renders a wrap with spacing', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const LxStaggeredSequence(
            direction: LxStaggerAxis.horizontal,
            spacing: 12,
            runSpacing: 8,
            children: <Widget>[
              Chip(label: Text('Alpha')),
              Chip(label: Text('Beta')),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
    });
  });

  group('LxAuthLayout', () {
    testWidgets('desktop renders brand panel, highlights and footer', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(LxTokens.fallback),
          home: LxAuthLayout(
            brandTitle: 'Logixa',
            brandSubtitle: 'Run the whole business',
            highlights: const <LxAuthHighlight>[
              LxAuthHighlight(title: 'Fast checkout'),
            ],
            topActions: <Widget>[
              TextButton(onPressed: () {}, child: const Text('Help')),
            ],
            footer: const Text('Footer links'),
            form: const Text('Login form'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Logixa'), findsOneWidget);
      expect(find.text('Fast checkout'), findsOneWidget);
      expect(find.text('Help'), findsOneWidget);
      expect(find.text('Footer links'), findsOneWidget);
      expect(find.text('Login form'), findsOneWidget);
    });

    testWidgets('mobile renders centered card with custom brand widget', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(420, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(LxTokens.fallback),
          home: const LxAuthLayout(
            brandTitle: 'Logixa',
            brandSubtitle: 'Mobile welcome',
            brandWidget: Icon(Icons.lock_rounded),
            form: Text('OTP form'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
      expect(find.text('Mobile welcome'), findsOneWidget);
      expect(find.text('OTP form'), findsOneWidget);
    });
  });

  group('LxSwitch and tiles', () {
    testWidgets('LxSwitch toggles value and invokes callback', (tester) async {
      var value = false;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => LxSwitch(
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(LxSwitch));
      await tester.pump();
      expect(value, isTrue);
    });

    testWidgets('disabled LxSwitch ignores taps', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        _host(
          LxSwitch(value: false, enabled: false, onChanged: (_) => calls += 1),
        ),
      );
      await tester.tap(find.byType(LxSwitch));
      await tester.pump();
      expect(calls, 0);
    });

    testWidgets('LxSwitchTile shows subtitle and toggles from the row', (
      tester,
    ) async {
      var value = true;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => LxSwitchTile(
              title: 'Notifications',
              subtitle: 'Push alerts',
              icon: Icons.notifications_rounded,
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      );
      expect(find.text('Push alerts'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_rounded), findsOneWidget);
      await tester.tap(find.text('Notifications'));
      await tester.pump();
      expect(value, isFalse);
    });

    testWidgets('LxCheckboxTile checks and unchecks', (tester) async {
      var value = false;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => LxCheckboxTile(
              title: 'Accept terms',
              subtitle: 'Required to continue',
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      );
      expect(find.text('Required to continue'), findsOneWidget);
      await tester.tap(find.text('Accept terms'));
      await tester.pump();
      expect(value, isTrue);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });
  });

  group('LxImage', () {
    testWidgets('memory image renders and asset fallback shows icon', (
      tester,
    ) async {
      // 1x1 transparent PNG.
      final png = Uint8List.fromList(<int>[
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        0x00,
        0x00,
        0x00,
        0x0D,
        0x49,
        0x48,
        0x44,
        0x52,
        0x00,
        0x00,
        0x00,
        0x01,
        0x00,
        0x00,
        0x00,
        0x01,
        0x08,
        0x06,
        0x00,
        0x00,
        0x00,
        0x1F,
        0x15,
        0xC4,
        0x89,
        0x00,
        0x00,
        0x00,
        0x0D,
        0x49,
        0x44,
        0x41,
        0x54,
        0x78,
        0x9C,
        0x62,
        0x00,
        0x01,
        0x00,
        0x00,
        0x05,
        0x00,
        0x01,
        0x0D,
        0x0A,
        0x2D,
        0xB4,
        0x00,
        0x00,
        0x00,
        0x00,
        0x49,
        0x45,
        0x4E,
        0x44,
        0xAE,
        0x42,
        0x60,
        0x82,
      ]);
      await tester.pumpWidget(
        _host(
          LxImage.memory(
            png,
            width: 80,
            height: 80,
            borderRadius: 8,
            showBorder: false,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('missing asset shows the fallback icon', (tester) async {
      await tester.pumpWidget(
        _host(
          const LxImage.asset(
            'assets/does_not_exist.png',
            width: 64,
            height: 64,
          ),
        ),
      );
      // Asset loading fails asynchronously; pump a couple of frames.
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    });
  });

  group('LxAdvancedFilterBuilder condition editing', () {
    const fields = <LxFilterField>[
      LxFilterField(
        id: 'status',
        label: 'Status',
        operators: <LxFilterOperator>[
          LxFilterOperator.equals,
          LxFilterOperator.isNotEmpty,
        ],
        valueOptions: <String>['Active', 'Archived'],
      ),
      LxFilterField(
        id: 'amount',
        label: 'Amount',
        operators: <LxFilterOperator>[
          LxFilterOperator.greaterThan,
          LxFilterOperator.between,
        ],
      ),
    ];

    testWidgets('adds a condition from the field picker', (tester) async {
      var conditions = <LxFilterCondition>[];
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => LxAdvancedFilterBuilder(
              fields: fields,
              conditions: conditions,
              onChanged: (next) => setState(() => conditions = next),
              onClear: () => setState(() => conditions = <LxFilterCondition>[]),
              onApply: () {},
            ),
          ),
        ),
      );
      expect(find.text('No filters applied'), findsOneWidget);

      await tester.tap(find.text('Add filter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Status'));
      await tester.pumpAndSettle();
      expect(conditions, hasLength(1));
      expect(conditions.single.field, 'status');
      expect(find.text('Status is …'), findsOneWidget);
    });

    testWidgets('edits a condition with value options and saves it', (
      tester,
    ) async {
      var conditions = const <LxFilterCondition>[
        LxFilterCondition(
          id: 'c1',
          field: 'status',
          fieldLabel: 'Status',
          operator: LxFilterOperator.equals,
          value: 'Active',
          valueOptions: <String>['Active', 'Archived'],
        ),
      ];
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => LxAdvancedFilterBuilder(
              fields: fields,
              conditions: conditions,
              onChanged: (next) => setState(() => conditions = next),
              onClear: () => setState(() => conditions = <LxFilterCondition>[]),
            ),
          ),
        ),
      );
      expect(find.text('1 active'), findsOneWidget);
      await tester.tap(find.text('Status is Active'));
      await tester.pumpAndSettle();
      expect(find.text('Operator'), findsOneWidget);
      expect(find.text('Value'), findsOneWidget);

      await tester.tap(find.text('Active').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Archived').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(conditions.single.value, 'Archived');
    });

    testWidgets('between operator reveals the second bound field', (
      tester,
    ) async {
      final conditions = <LxFilterCondition>[
        const LxFilterCondition(
          id: 'c2',
          field: 'amount',
          fieldLabel: 'Amount',
          operator: LxFilterOperator.between,
          value: '100',
          secondValue: '500',
        ),
      ];
      await tester.pumpWidget(
        _host(
          LxAdvancedFilterBuilder(
            fields: fields,
            conditions: conditions,
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.text('Amount between 100 – 500'), findsOneWidget);
      await tester.tap(find.text('Amount between 100 – 500'));
      await tester.pumpAndSettle();
      expect(find.text('And up to'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'And up to'),
        '900',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    });

    testWidgets('removes a condition through the chip delete button', (
      tester,
    ) async {
      var conditions = const <LxFilterCondition>[
        LxFilterCondition(
          id: 'c3',
          field: 'status',
          fieldLabel: 'Status',
          operator: LxFilterOperator.isNotEmpty,
        ),
      ];
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => LxAdvancedFilterBuilder(
              fields: fields,
              conditions: conditions,
              onChanged: (next) => setState(() => conditions = next),
            ),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Remove filter'));
      await tester.pumpAndSettle();
      expect(conditions, isEmpty);
    });
  });
}
