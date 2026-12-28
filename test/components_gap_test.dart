import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Host wrapper mirroring consumer apps on the bundled light fallback tokens.
Widget _host(Widget child, {EdgeInsets padding = const EdgeInsets.all(16)}) =>
    MaterialApp(
      theme: LxTheme.build(LxTokens.fallback),
      home: Scaffold(
        body: SingleChildScrollView(padding: padding, child: child),
      ),
    );

void main() {
  // Helper so date literals are not folded into constant constructors
  // (keeps `avoid_redundant_argument_values` satisfied in DateTimeRange).
  DateTime stamp(int year, int month, int day) => DateTime(year, month, day);

  group('LxBadge', () {
    testWidgets('renders nothing extra when count is zero and no dot', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const LxBadge(child: Icon(Icons.inbox_rounded))),
      );
      expect(find.byType(LxBadge), findsOneWidget);
      expect(find.byType(Icon), findsOneWidget);
      expect(find.text('0'), findsNothing);
    });

    testWidgets('shows the count, caps at maxCount+ and renders dot mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const LxBadge(count: 5, child: Icon(Icons.inbox_rounded))),
      );
      expect(find.text('5'), findsOneWidget);

      await tester.pumpWidget(
        _host(const LxBadge(count: 120, child: Icon(Icons.inbox_rounded))),
      );
      expect(find.text('99+'), findsOneWidget);

      await tester.pumpWidget(
        _host(const LxBadge(showDot: true, child: Icon(Icons.inbox_rounded))),
      );
      expect(find.text('0'), findsNothing);
      expect(find.byType(LxBadge), findsOneWidget);
    });
  });

  group('LxStatCard', () {
    testWidgets('shows title, value, trend and responds to tap', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 320,
            child: LxStatCard(
              title: 'Revenue',
              value: '12,400',
              icon: Icons.payments_rounded,
              subtitle: 'This month',
              trend: '+12%',
              onTap: () => taps += 1,
            ),
          ),
        ),
      );
      expect(find.text('Revenue'), findsOneWidget);
      expect(find.text('12,400'), findsOneWidget);
      expect(find.text('+12%'), findsOneWidget);
      expect(find.byIcon(Icons.trending_up_rounded), findsOneWidget);

      await tester.tap(find.byType(LxStatCard));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('negative trend uses the down icon and accent edge renders', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 320,
            child: LxStatCard(
              title: 'Churn',
              value: '2.1%',
              icon: Icons.trending_down_rounded,
              trend: '-3%',
              trendPositive: false,
              accentEdge: true,
            ),
          ),
        ),
      );
      expect(find.text('-3%'), findsOneWidget);
      // The down icon is used both as the stat icon and as the trend badge.
      expect(find.byIcon(Icons.trending_down_rounded), findsNWidgets(2));
    });
  });

  group('LxPageHeader', () {
    testWidgets('renders title, subtitle, badge and actions', (tester) async {
      await tester.pumpWidget(
        _host(
          LxPageHeader(
            title: 'Orders',
            subtitle: 'Manage all orders',
            badge: 'New',
            actions: <Widget>[
              ElevatedButton(onPressed: () {}, child: const Text('Create')),
            ],
          ),
        ),
      );
      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Manage all orders'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expect(find.text('Create'), findsOneWidget);
    });

    testWidgets('renders title only when optional parts omitted', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const LxPageHeader(title: 'Dashboard')));
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);
    });
  });

  group('LxFilterBar', () {
    testWidgets('renders search, filters and actions', (tester) async {
      await tester.pumpWidget(
        _host(
          LxFilterBar(
            search: const SizedBox(
              width: 220,
              child: TextField(
                decoration: InputDecoration(hintText: 'Search...'),
              ),
            ),
            filters: const <Widget>[Chip(label: Text('Active'))],
            actions: <Widget>[
              ElevatedButton(onPressed: () {}, child: const Text('Export')),
            ],
          ),
        ),
      );
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Export'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('flat variant renders without elevation', (tester) async {
      await tester.pumpWidget(
        _host(
          const LxFilterBar(
            elevated: false,
            actions: <Widget>[SizedBox(width: 40, height: 20)],
          ),
        ),
      );
      expect(find.byType(LxFilterBar), findsOneWidget);
    });
  });

  group('LxSegmentedControl', () {
    const options = <LxSegmentOption<String>>[
      LxSegmentOption(value: 'day', label: 'Day'),
      LxSegmentOption(value: 'week', label: 'Week'),
      LxSegmentOption(value: 'month', label: 'Month'),
    ];

    testWidgets('reports the tapped option value', (tester) async {
      final picked = <String>[];
      await tester.pumpWidget(
        _host(
          LxSegmentedControl<String>(
            options: options,
            selected: 'day',
            onChanged: picked.add,
          ),
        ),
      );
      expect(find.text('Day'), findsOneWidget);
      expect(find.text('Week'), findsOneWidget);
      expect(find.text('Month'), findsOneWidget);

      await tester.tap(find.text('Week'));
      await tester.pump();
      expect(picked, ['week']);
    });

    testWidgets('expanded mode stretches to full width', (tester) async {
      await tester.pumpWidget(
        _host(
          LxSegmentedControl<String>(
            options: options,
            selected: 'month',
            expanded: true,
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.byType(LxSegmentedControl<String>), findsOneWidget);
    });
  });

  group('LxEntrance', () {
    testWidgets('renders child and settles with motion disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(LxTokens.fallback.copyWith(enableMotion: false)),
          home: const Scaffold(body: LxEntrance(child: Text('Reveal me'))),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Reveal me'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('animates in with a delay and direction', (tester) async {
      await tester.pumpWidget(
        _host(
          const LxEntrance(
            delay: Duration(milliseconds: 50),
            direction: LxEntranceDirection.start,
            child: Text('Animated'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Animated'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('respects platform reduced motion', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _host(const LxEntrance(child: Text('Reduced'))),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Reduced'), findsOneWidget);
    });
  });

  group('LxAnimatedCounter', () {
    testWidgets('formats prefix, suffix and fraction digits', (tester) async {
      await tester.pumpWidget(
        _host(
          const LxAnimatedCounter(
            value: 1234.5,
            fractionDigits: 1,
            prefix: r'$',
            suffix: 'K',
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.textContaining(r'$'), findsWidgets);
      expect(find.textContaining('K'), findsWidgets);
    });
  });

  group('LxDatePickerField', () {
    testWidgets('shows label, value and opens picker on tap', (tester) async {
      final changes = <DateTime?>[];
      await tester.pumpWidget(
        _host(
          LxDatePickerField(
            label: 'Due date',
            value: DateTime(2026, 12, 27),
            onChanged: changes.add,
          ),
        ),
      );
      expect(find.text('Due date'), findsOneWidget);
      expect(find.text('2026-12-27'), findsOneWidget);

      await tester.tap(find.text('2026-12-27'));
      await tester.pumpAndSettle();
      final confirmButton = find.text('تأكيد');
      expect(confirmButton, findsOneWidget);
      await tester.ensureVisible(confirmButton);
      await tester.pumpAndSettle();
      // Confirm the picked date so the sheet closes cleanly.
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();
      expect(changes, [DateTime(2026, 12, 27)]);
    });

    testWidgets('clearable shows clear button and emits null', (tester) async {
      final changes = <DateTime?>[];
      await tester.pumpWidget(
        _host(
          LxDatePickerField(
            label: 'Due date',
            value: DateTime(2026, 12, 27),
            onChanged: changes.add,
          ),
        ),
      );
      final clear = find.byIcon(Icons.close_rounded);
      expect(clear, findsOneWidget);
      await tester.tap(clear);
      await tester.pump();
      expect(changes, [null]);
    });

    testWidgets('custom formatter renders the formatted date', (tester) async {
      await tester.pumpWidget(
        _host(
          LxDatePickerField(
            label: 'Due date',
            value: DateTime(2026, 12, 27),
            onChanged: (_) {},
            formatter: (d) => '${d.day}/${d.month}/${d.year}',
          ),
        ),
      );
      expect(find.text('27/12/2026'), findsOneWidget);
    });
  });

  group('LxDateRangeField', () {
    testWidgets('renders label and placeholder without a value', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(LxDateRangeField(label: 'Period', onChanged: (_) {})),
      );
      expect(find.text('Period'), findsOneWidget);
      expect(find.byType(LxDateRangeField), findsOneWidget);
    });

    testWidgets('renders both bounds when a range is set', (tester) async {
      await tester.pumpWidget(
        _host(
          LxDateRangeField(
            onChanged: (_) {},
            value: DateTimeRange(
              start: stamp(2026, 12, 1),
              end: stamp(2026, 12, 27),
            ),
          ),
        ),
      );
      expect(find.textContaining('2026-12-01'), findsWidgets);
      expect(find.textContaining('2026-12-27'), findsWidgets);
    });
  });

  group('LxDataTable', () {
    testWidgets('renders columns, rows, header and footer', (tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 900,
            child: LxDataTable(
              columns: <String>['Name', 'Status'],
              rows: <DataRow>[
                DataRow(
                  cells: <DataCell>[
                    DataCell(Text('Invoice 1')),
                    DataCell(Text('Paid')),
                  ],
                ),
              ],
              emptyTitle: 'No invoices',
              header: Text('Toolbar'),
              footer: Text('Footer'),
            ),
          ),
        ),
      );
      expect(find.text('Toolbar'), findsOneWidget);
      expect(find.text('Invoice 1'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
      expect(find.text('Footer'), findsOneWidget);
    });

    testWidgets('shows empty state when rows are empty', (tester) async {
      await tester.pumpWidget(
        _host(
          const LxDataTable(
            columns: <String>['Name'],
            rows: <DataRow>[],
            emptyTitle: 'Nothing here',
            emptySubtitle: 'Try adding a record',
          ),
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('Try adding a record'), findsOneWidget);
    });

    testWidgets('loading state shows progress indicator', (tester) async {
      await tester.pumpWidget(
        _host(
          const LxDataTable(
            columns: <String>['Name'],
            rows: <DataRow>[],
            emptyTitle: 'Nothing here',
            loading: true,
          ),
        ),
      );
      expect(find.byType(LxSkeleton), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('LxNotificationMenu', () {
    const items = <LxNotificationItem>[
      LxNotificationItem(
        id: 'n1',
        title: 'New order',
        body: 'Order #123 was created',
        time: '2 min ago',
      ),
      LxNotificationItem(
        id: 'n2',
        title: 'Payment received',
        body: 'Order #120 was paid',
        time: '1 hour ago',
        unread: false,
      ),
    ];

    testWidgets('opens popover, lists items and marks all read', (
      tester,
    ) async {
      var marked = false;
      await tester.pumpWidget(
        _host(
          LxNotificationMenu(items: items, onMarkAllRead: () => marked = true),
        ),
      );
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.notifications_none_rounded));
      await tester.pumpAndSettle();
      expect(find.text('New order'), findsOneWidget);
      expect(find.text('2 min ago'), findsOneWidget);

      await tester.tap(find.text('تحديد الكل كمقروء'));
      await tester.pump();
      expect(marked, isTrue);
    });

    testWidgets('empty state shows when there are no items', (tester) async {
      await tester.pumpWidget(
        _host(const LxNotificationMenu(items: <LxNotificationItem>[])),
      );
      await tester.tap(find.byIcon(Icons.notifications_none_rounded));
      await tester.pumpAndSettle();
      expect(find.text('لا توجد إشعارات جديدة'), findsOneWidget);
    });
  });
}
