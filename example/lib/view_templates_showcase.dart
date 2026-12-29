import 'package:flutter/material.dart';

import 'package:logixa_design_system/logixa_design_system.dart';

// ---------------------------------------------------------------------------
// Composable template showcase.
//
// Demonstrates the three page templates (`LxDashboardPage`, `LxAuthPage`,
// `LxEnterpriseTablePage`) and how their *parts* — `LxDashboardParts.kpiRow`,
// `LxAuthPage.emailField`, `LxAuthPage.passwordField` — can be lifted out and
// dropped into a bespoke layout.
// ---------------------------------------------------------------------------

/// Wraps [child] in an [Expanded] only when the parent supplies a bounded
/// height. This keeps the showcase usable both as a routed full-height page
/// and when embedded inside a [SingleChildScrollView] in tests.
class _ExpandIfBounded extends StatelessWidget {
  const _ExpandIfBounded({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) =>
          constraints.hasBoundedHeight ? Expanded(child: child) : child,
    );
  }
}

/// One invoice row rendered inside the enterprise-table page template.
class _ShowcaseInvoice {
  const _ShowcaseInvoice(
    this.id,
    this.customer,
    this.amount,
    this.status, {
    required this.isPaid,
  });

  final String id;
  final String customer;
  final int amount;
  final String status;
  final bool isPaid;
}

class ViewTemplatesShowcase extends StatefulWidget {
  const ViewTemplatesShowcase({super.key});

  @override
  State<ViewTemplatesShowcase> createState() => _ViewTemplatesShowcaseState();
}

class _ViewTemplatesShowcaseState extends State<ViewTemplatesShowcase> {
  static const List<_ShowcaseInvoice> _invoices = <_ShowcaseInvoice>[
    _ShowcaseInvoice('#1042', 'Cairo Logistics', 12400, 'Paid', isPaid: true),
    _ShowcaseInvoice(
      '#1043',
      'Alexandria Retail',
      8600,
      'Pending',
      isPaid: false,
    ),
    _ShowcaseInvoice('#1044', 'Delta Trading', 2450, 'Paid', isPaid: true),
    _ShowcaseInvoice('#1045', 'Giza Motors', 15900, 'Overdue', isPaid: false),
  ];

  static const List<LxDashboardKpi> _kpis = <LxDashboardKpi>[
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
    LxDashboardKpi(
      title: 'Active customers',
      value: '1,284',
      icon: Icons.groups_2_outlined,
      trend: '+8%',
    ),
  ];

  static const List<LxChartPoint> _revenue = <LxChartPoint>[
    LxChartPoint(label: 'Jan', value: 42),
    LxChartPoint(label: 'Feb', value: 55),
    LxChartPoint(label: 'Mar', value: 48),
    LxChartPoint(label: 'Apr', value: 63),
    LxChartPoint(label: 'May', value: 71),
    LxChartPoint(label: 'Jun', value: 82),
  ];

  late final List<LxActivityItem> _activity = <LxActivityItem>[
    LxActivityItem(
      id: 'a1',
      actor: 'Mona Salah',
      action: 'approved invoice',
      target: '#1042',
      timestamp: DateTime(2026, 12, 28, 10, 30),
    ),
    LxActivityItem(
      id: 'a2',
      actor: 'Omar Adel',
      action: 'added a new customer',
      target: 'Delta Trading',
      timestamp: DateTime(2026, 12, 28, 9, 5),
    ),
    LxActivityItem(
      id: 'a3',
      actor: 'System',
      action: 'closed the monthly inventory count',
      timestamp: DateTime(2026, 12, 27, 18),
    ),
  ];

  late final List<LxTableColumn<_ShowcaseInvoice>> _columns =
      <LxTableColumn<_ShowcaseInvoice>>[
        LxTableColumn<_ShowcaseInvoice>(
          key: 'id',
          label: 'Invoice',
          cellBuilder: (context, row) => Text(row.id),
        ),
        LxTableColumn<_ShowcaseInvoice>(
          key: 'customer',
          label: 'Customer',
          cellBuilder: (context, row) => Text(row.customer),
        ),
        LxTableColumn<_ShowcaseInvoice>(
          key: 'amount',
          label: 'Amount',
          numeric: true,
          sortValue: (row) => row.amount,
          cellBuilder: (context, row) => Text('\$${row.amount}'),
        ),
        LxTableColumn<_ShowcaseInvoice>(
          key: 'status',
          label: 'Status',
          cellBuilder: (context, row) => LxStatusChip(
            label: row.status,
            tone: row.isPaid ? LxStatusTone.success : LxStatusTone.warning,
          ),
        ),
      ];

  int _activeTab = 0;

  @override
  Widget build(BuildContext context) {
    const tabs = <LxTabItem>[
      LxTabItem(label: 'Dashboard', icon: Icons.dashboard_outlined),
      LxTabItem(label: 'Auth', icon: Icons.lock_outline_rounded),
      LxTabItem(label: 'Enterprise table', icon: Icons.table_rows_outlined),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: LxPageHeader(
            title: 'View templates',
            subtitle:
                'Composable pages built from the design-system primitives.',
            badge: '1.4.0',
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: LxTabs(
            tabs: tabs,
            currentIndex: _activeTab,
            onChanged: (index) => setState(() => _activeTab = index),
          ),
        ),
        const SizedBox(height: 8),
        // `Expanded` is only valid when the showcase is given a bounded height;
        // when it is embedded in a scrollable, the stack lays out naturally.
        _ExpandIfBounded(
          child: IndexedStack(
            index: _activeTab,
            children: <Widget>[
              LxDashboardPage(
                title: 'Operations dashboard',
                subtitle: 'A template composed of KPI row, chart and feed.',
                kpis: _kpis,
                revenuePoints: _revenue,
                activity: _activity,
              ),
              _buildAuthCase(),
              _buildTableCase(),
            ],
          ),
        ),
      ],
    );
  }

  /// Shows the auth template in every mode plus the standalone field parts.
  Widget _buildAuthCase() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'LxAuthPage supports login, register and reset modes. '
            'Switch modes below to see the field set change.',
            style: LxTokens.of(context).caption,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final mode in LxAuthFormMode.values)
                LxButton(
                  label: LxAuthPage.defaultSubmitLabel(mode),
                  variant: LxButtonVariant.secondary,
                  onPressed: () => _openAuthPreview(mode),
                ),
            ],
          ),
          const SizedBox(height: 18),
          LxCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Reusable parts, no page wrappers',
                  style: LxTokens.of(context).body
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                LxDashboardParts.kpiRow(const <LxDashboardKpi>[
                  LxDashboardKpi(
                    title: 'Custom layout KPIs',
                    value: '3',
                    icon: Icons.widgets_outlined,
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Opens the auth template in a dialog so the full layout can be inspected.
  void _openAuthPreview(LxAuthFormMode mode) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: 1100,
          height: 720,
          child: LxAuthPage(
            mode: mode,
            brandSubtitle:
                'The operations workspace behind 40+ distribution branches.',
            highlights: const <LxAuthHighlight>[
              LxAuthHighlight(title: 'Real-time inventory across branches'),
              LxAuthHighlight(title: 'Arabic-first ERP with RTL layouts'),
              LxAuthHighlight(title: 'Role-based access for every team'),
            ],
            onSubmit: (LxAuthFormMode mode, String email, String password) {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${LxAuthPage.defaultSubmitLabel(mode)} sent'),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Lays the table page template out inside a fixed-height viewport.
  Widget _buildTableCase() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: LxTokens.of(context).palette.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: LxEnterpriseTablePage<_ShowcaseInvoice>(
          title: 'Invoices',
          subtitle: 'Search, sort and filter inside the table toolbar.',
          searchHint: 'Search invoices...',
          padding: const EdgeInsets.all(18),
          filters: const Text('Status: all'),
          items: _invoices,
          columns: _columns,
          onRefresh: () {},
        ),
      ),
    );
  }
}
