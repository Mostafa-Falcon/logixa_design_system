import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Lightweight host mirrors a consumer app built on the bundled light tokens.
Widget _host(Widget child) => MaterialApp(
  theme: LxTheme.build(LxTokens.fallback.copyWith(useGoogleFonts: false)),
  home: Scaffold(body: child),
);

/// Row model used by the enterprise-table page widget tests.
class _InvoiceRow {
  const _InvoiceRow(this.id, this.customer, this.amount);

  final String id;
  final String customer;
  final int amount;
}

List<LxTableColumn<_InvoiceRow>> _invoiceColumns() =>
    <LxTableColumn<_InvoiceRow>>[
      LxTableColumn<_InvoiceRow>(
        key: 'id',
        label: 'Invoice',
        cellBuilder: (context, row) => Text(row.id),
      ),
      LxTableColumn<_InvoiceRow>(
        key: 'customer',
        label: 'Customer',
        cellBuilder: (context, row) => Text(row.customer),
      ),
      LxTableColumn<_InvoiceRow>(
        key: 'amount',
        label: 'Amount',
        numeric: true,
        cellBuilder: (context, row) => Text('\$${row.amount}'),
      ),
    ];

void main() {
  group('LxDashboardPage', () {
    testWidgets('renders header, KPIs, revenue chart and activity feed', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          LxDashboardPage(
            title: 'Operations',
            subtitle: 'Live snapshot',
            kpis: const <LxDashboardKpi>[
              LxDashboardKpi(
                title: 'Revenue',
                value: '82,400',
                icon: Icons.payments_rounded,
                trend: '+12%',
              ),
              LxDashboardKpi(
                title: 'Open orders',
                value: '148',
                icon: Icons.receipt_long_rounded,
                trend: '-3%',
                trendPositive: false,
              ),
            ],
            revenuePoints: const <LxChartPoint>[
              LxChartPoint(label: 'Mon', value: 12),
              LxChartPoint(label: 'Tue', value: 18),
              LxChartPoint(label: 'Wed', value: 15),
            ],
            activity: <LxActivityItem>[
              LxActivityItem(
                id: '1',
                actor: 'Mona',
                action: 'approved invoice',
                target: '#1042',
                timestamp: DateTime(2026, 12, 29, 10, 30),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Operations'), findsOneWidget);
      expect(find.text('Live snapshot'), findsOneWidget);
      expect(find.byType(LxStatCard), findsNWidgets(2));
      expect(find.text('82,400'), findsOneWidget);
      expect(find.byType(LxLineChart), findsOneWidget);
      expect(find.text('Revenue'), findsWidgets);
      expect(find.text('Recent activity'), findsOneWidget);
      expect(find.byType(LxActivityFeed), findsOneWidget);
    });

    testWidgets('shows the empty state when no data is supplied', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const LxDashboardPage()));

      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('No dashboard data yet.'), findsOneWidget);
      expect(find.byType(LxStatCard), findsNothing);
      expect(find.byType(LxLineChart), findsNothing);
    });

    testWidgets('omits sections that were not provided', (tester) async {
      await tester.pumpWidget(
        _host(
          const LxDashboardPage(
            kpis: <LxDashboardKpi>[
              LxDashboardKpi(
                title: 'Revenue',
                value: '1,200',
                icon: Icons.payments_rounded,
              ),
            ],
          ),
        ),
      );

      expect(find.byType(LxStatCard), findsOneWidget);
      expect(find.byType(LxLineChart), findsNothing);
      expect(find.byType(LxActivityFeed), findsNothing);
      expect(find.text('No dashboard data yet.'), findsNothing);
    });
  });

  group('LxDashboardParts.kpiRow', () {
    testWidgets('can be reused outside the full dashboard page', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          LxDashboardParts.kpiRow(const <LxDashboardKpi>[
            LxDashboardKpi(
              title: 'Orders',
              value: '42',
              icon: Icons.shopping_cart_rounded,
            ),
          ]),
        ),
      );

      expect(find.byType(LxDashboardPage), findsNothing);
      expect(find.byType(LxAdaptiveGrid), findsOneWidget);
      expect(find.byType(LxStatCard), findsOneWidget);
      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
    });
  });

  group('LxAuthPage', () {
    test('defaultSubmitLabel maps every form mode', () {
      expect(LxAuthPage.defaultSubmitLabel(LxAuthFormMode.login), 'Sign in');
      expect(
        LxAuthPage.defaultSubmitLabel(LxAuthFormMode.register),
        'Create account',
      );
      expect(
        LxAuthPage.defaultSubmitLabel(LxAuthFormMode.reset),
        'Send reset link',
      );
    });

    testWidgets('login renders email + password and forwards credentials', (
      tester,
    ) async {
      LxAuthFormMode? submittedMode;
      String? submittedEmail;
      String? submittedPassword;

      await tester.pumpWidget(
        _host(
          LxAuthPage(
            onSubmit: (mode, email, password) {
              submittedMode = mode;
              submittedEmail = email;
              submittedPassword = password;
            },
          ),
        ),
      );

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.byType(LxAuthPage), findsOneWidget);

      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(2));
      await tester.enterText(fields.at(0), 'demo@logixa.example');
      await tester.enterText(fields.at(1), 'demo1234');
      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(submittedMode, LxAuthFormMode.login);
      expect(submittedEmail, 'demo@logixa.example');
      expect(submittedPassword, 'demo1234');
    });

    testWidgets('register mode changes the heading, label and fields', (
      tester,
    ) async {
      LxAuthFormMode? submittedMode;

      await tester.pumpWidget(
        _host(
          LxAuthPage(
            mode: LxAuthFormMode.register,
            onSubmit: (mode, _, _) => submittedMode = mode,
          ),
        ),
      );

      expect(find.text('Create your account'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'new@logixa.example');
      await tester.enterText(fields.at(1), 'secret');
      await tester.tap(find.text('Create account'));
      await tester.pump();

      expect(submittedMode, LxAuthFormMode.register);
    });

    testWidgets('reset mode hides the password field', (tester) async {
      LxAuthFormMode? submittedMode;

      await tester.pumpWidget(
        _host(
          LxAuthPage(
            mode: LxAuthFormMode.reset,
            onSubmit: (mode, _, _) => submittedMode = mode,
          ),
        ),
      );

      expect(find.text('Reset your password'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'demo@logixa.example');
      await tester.tap(find.text('Send reset link'));
      await tester.pump();

      expect(submittedMode, LxAuthFormMode.reset);
    });

    testWidgets('empty and invalid email are blocked with inline errors', (
      tester,
    ) async {
      var calls = 0;

      await tester.pumpWidget(
        _host(LxAuthPage(onSubmit: (_, _, _) => calls++)),
      );

      await tester.tap(find.text('Sign in'));
      await tester.pump();
      expect(calls, 0);
      expect(find.text('This field is required'), findsNWidgets(2));

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'not-an-email');
      await tester.enterText(fields.at(1), 'secret');
      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(calls, 0);
      expect(find.text('Invalid email'), findsOneWidget);
    });

    testWidgets('emailField and passwordField are usable as standalone parts', (
      tester,
    ) async {
      final email = TextEditingController();
      final password = TextEditingController();
      addTearDown(email.dispose);
      addTearDown(password.dispose);

      await tester.pumpWidget(
        _host(
          Column(
            children: <Widget>[
              LxAuthPage.emailField(
                controller: email,
                label: 'Work email',
                errorText: 'Required',
              ),
              LxAuthPage.passwordField(controller: password),
            ],
          ),
        ),
      );

      expect(find.text('Work email'), findsOneWidget);
      expect(find.text('Required'), findsOneWidget);
      expect(find.byType(LxAuthPage), findsNothing);
      expect(find.byType(LxInput), findsNWidgets(2));
    });
  });

  group('LxEnterpriseTablePage', () {
    testWidgets('renders page chrome plus the enterprise table', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          LxEnterpriseTablePage<_InvoiceRow>(
            title: 'Invoices',
            subtitle: 'All open invoices',
            searchHint: 'Search invoices...',
            items: const <_InvoiceRow>[
              _InvoiceRow('#1001', 'Cairo Logistics', 2400),
              _InvoiceRow('#1002', 'Alexandria Retail', 1800),
            ],
            columns: _invoiceColumns(),
          ),
        ),
      );

      expect(find.text('Invoices'), findsOneWidget);
      expect(find.text('All open invoices'), findsOneWidget);
      expect(find.byType(LxEnterpriseTable<_InvoiceRow>), findsOneWidget);
      expect(find.text('#1001'), findsOneWidget);
      expect(find.text('Cairo Logistics'), findsOneWidget);
    });

    testWidgets('renders the filter bar when filters are provided', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          LxEnterpriseTablePage<_InvoiceRow>(
            title: 'Invoices',
            filters: const Text('Status filter slot'),
            items: const <_InvoiceRow>[
              _InvoiceRow('#1001', 'Cairo Logistics', 2400),
            ],
            columns: _invoiceColumns(),
          ),
        ),
      );

      expect(find.byType(LxFilterBar), findsOneWidget);
      expect(find.text('Status filter slot'), findsOneWidget);
      expect(find.byType(LxEnterpriseTable<_InvoiceRow>), findsOneWidget);
    });
  });
}
