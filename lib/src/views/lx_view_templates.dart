import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_auth_layout.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';
import 'package:logixa_design_system/src/widgets/lx_charts.dart';
import 'package:logixa_design_system/src/widgets/lx_enterprise_table.dart';
import 'package:logixa_design_system/src/widgets/lx_filter_bar.dart';
import 'package:logixa_design_system/src/widgets/lx_input.dart';
import 'package:logixa_design_system/src/widgets/lx_page_header.dart';
import 'package:logixa_design_system/src/widgets/lx_stat_card.dart';
import 'package:logixa_design_system/src/widgets/lx_timeline.dart';

// ---------------------------------------------------------------------------
// Composable page templates.
//
// Each template is a thin composition over the design-system primitives. The
// important part is that the pieces are *exposed*: a consumer who needs a
// slightly different page can take `LxDashboardPage.kpiRow([...])` or
// `LxAuthPage.emailField(...)` and drop it into their own layout instead of
// rebuilding the whole page.
// ---------------------------------------------------------------------------

/// One KPI tile fed into [LxDashboardPage].
@immutable
class LxDashboardKpi {
  const LxDashboardKpi({
    required this.title,
    required this.value,
    required this.icon,
    this.trend,
    this.trendPositive = true,
    this.accent,
    this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final String? trend;
  final bool trendPositive;
  final Color? accent;
  final VoidCallback? onTap;
}

/// Reusable layout parts for [LxDashboardPage].
///
/// Consumers can reuse the grid or a single card without instantiating the
/// full page, which keeps the dashboard and custom dashboards visually
/// identical.
abstract final class LxDashboardParts {
  /// Wraps [kpis] in an [LxAdaptiveGrid] of [LxStatCard]s.
  static Widget kpiRow(List<LxDashboardKpi> kpis) {
    return LxAdaptiveGrid(
      minItemWidth: 220,
      children: <Widget>[
        for (final kpi in kpis)
          LxStatCard(
            title: kpi.title,
            value: kpi.value,
            icon: kpi.icon,
            trend: kpi.trend,
            trendPositive: kpi.trendPositive,
            accent: kpi.accent,
            onTap: kpi.onTap,
            accentEdge: true,
          ),
      ],
    );
  }
}

/// Composable dashboard page: a page header, a KPI row, a revenue chart and an
/// activity feed.
///
/// Every section can be omitted by passing `null`; the layout reflows to fill
/// the remaining space. Use [LxDashboardParts.kpiRow] to reuse the KPI strip on
/// its own.
class LxDashboardPage extends StatelessWidget {
  const LxDashboardPage({
    super.key,
    this.title = 'Dashboard',
    this.subtitle,
    this.kpis = const <LxDashboardKpi>[],
    this.revenuePoints = const <LxChartPoint>[],
    this.revenueTitle = 'Revenue',
    this.activity = const <LxActivityItem>[],
    this.activityTitle = 'Recent activity',
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.all(24),
  });

  final String title;
  final String? subtitle;
  final List<LxDashboardKpi> kpis;
  final List<LxChartPoint> revenuePoints;
  final String revenueTitle;
  final List<LxActivityItem> activity;
  final String activityTitle;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final hasKpis = kpis.isNotEmpty;
    final hasChart = revenuePoints.isNotEmpty;
    final hasActivity = activity.isNotEmpty;

    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LxPageHeader(title: title, subtitle: subtitle, actions: actions),
          const SizedBox(height: 20),
          if (hasKpis) ...<Widget>[
            LxDashboardParts.kpiRow(kpis),
            const SizedBox(height: 20),
          ],
          if (hasChart || hasActivity)
            LxAdaptiveGrid(
              minItemWidth: 340,
              children: <Widget>[
                if (hasChart)
                  _DashboardPanel(
                    title: revenueTitle,
                    child: LxLineChart(points: revenuePoints, height: 220),
                  ),
                if (hasActivity)
                  _DashboardPanel(
                    title: activityTitle,
                    child: LxActivityFeed(items: activity, maxHeight: 320),
                  ),
              ],
            ),
          if (!hasKpis && !hasChart && !hasActivity)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: Text(
                'No dashboard data yet.',
                textAlign: TextAlign.center,
                style: tokens.caption,
              ),
            ),
        ],
      ),
    );
  }
}

/// Small titled card used internally by [LxDashboardPage] panels.
class _DashboardPanel extends StatelessWidget {
  const _DashboardPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return LxCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: tokens.body.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// Which form [LxAuthPage] renders.
enum LxAuthFormMode { login, register, reset }

/// Composable authentication page built on [LxAuthLayout].
///
/// The form mode switches the field set and the submit label. The page exposes
/// [LxAuthPage.emailField] and [LxAuthPage.passwordField] so a consumer can
/// build a custom login form without losing the design-system field styling.
class LxAuthPage extends StatefulWidget {
  const LxAuthPage({
    super.key,
    this.mode = LxAuthFormMode.login,
    this.brandTitle = 'Logixa',
    this.brandSubtitle = 'Sign in to continue',
    this.submitLabel,
    this.onSubmit,
    this.onModeChanged,
    this.highlights = const <LxAuthHighlight>[],
    this.footer,
  });

  final LxAuthFormMode mode;
  final String brandTitle;
  final String brandSubtitle;
  final String? submitLabel;
  final void Function(LxAuthFormMode mode, String email, String password)?
  onSubmit;
  final ValueChanged<LxAuthFormMode>? onModeChanged;
  final List<LxAuthHighlight> highlights;
  final Widget? footer;

  /// Default submit label for each [LxAuthFormMode].
  static String defaultSubmitLabel(LxAuthFormMode mode) => switch (mode) {
    LxAuthFormMode.login => 'Sign in',
    LxAuthFormMode.register => 'Create account',
    LxAuthFormMode.reset => 'Send reset link',
  };

  /// A styled email field that participates in [LxAuthPage]'s form.
  static Widget emailField({
    required TextEditingController controller,
    String label = 'Email',
    String? errorText,
  }) {
    return LxInput(
      label: label,
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      icon: Icons.alternate_email_rounded,
      ltrText: true,
      statusMessage: errorText,
      status: errorText == null ? LxInputStatus.normal : LxInputStatus.error,
    );
  }

  /// A styled password field that participates in [LxAuthPage]'s form.
  static Widget passwordField({
    required TextEditingController controller,
    String label = 'Password',
    bool obscure = true,
    String? errorText,
  }) {
    return LxInput(
      label: label,
      controller: controller,
      obscureText: obscure,
      icon: Icons.lock_outline_rounded,
      statusMessage: errorText,
      status: errorText == null ? LxInputStatus.normal : LxInputStatus.error,
    );
  }

  @override
  State<LxAuthPage> createState() => _LxAuthPageState();
}

class _LxAuthPageState extends State<LxAuthPage> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    // Minimal local validation so the template demonstrates a full flow
    // without pulling in a state-management or validation dependency.
    String? emailError;
    String? passwordError;
    if (_email.text.trim().isEmpty) {
      emailError = 'This field is required';
    } else if (!_email.text.contains('@')) {
      emailError = 'Invalid email';
    }
    if (widget.mode != LxAuthFormMode.reset && _password.text.isEmpty) {
      passwordError = 'This field is required';
    }
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (emailError != null || passwordError != null) return;
    widget.onSubmit?.call(widget.mode, _email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final isReset = widget.mode == LxAuthFormMode.reset;
    return LxAuthLayout(
      brandTitle: widget.brandTitle,
      brandSubtitle: widget.brandSubtitle,
      highlights: widget.highlights,
      footer: widget.footer,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(switch (widget.mode) {
            LxAuthFormMode.login => 'Welcome back',
            LxAuthFormMode.register => 'Create your account',
            LxAuthFormMode.reset => 'Reset your password',
          }, style: LxTokens.of(context).heading),
          const SizedBox(height: 16),
          LxAuthPage.emailField(controller: _email, errorText: _emailError),
          if (!isReset) ...<Widget>[
            const SizedBox(height: 12),
            LxAuthPage.passwordField(
              controller: _password,
              errorText: _passwordError,
            ),
          ],
          const SizedBox(height: 18),
          LxButton(
            label:
                widget.submitLabel ??
                LxAuthPage.defaultSubmitLabel(widget.mode),
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

/// Composable enterprise table page: a page header, an optional filter bar and
/// a full [LxEnterpriseTable].
///
/// Pass [filters] to render an [LxFilterBar] above the table; the table itself
/// keeps its built-in search, sorting, column visibility, export and
/// pagination. Consumers who only need the table can use
/// [LxEnterpriseTable] directly; this template simply wires the page chrome.
class LxEnterpriseTablePage<T> extends StatelessWidget {
  const LxEnterpriseTablePage({
    super.key,
    required this.title,
    required this.items,
    required this.columns,
    this.subtitle,
    this.actions = const <Widget>[],
    this.searchHint,
    this.filters,
    this.onRefresh,
    this.selectable = false,
    this.padding = const EdgeInsets.all(24),
  });

  final String title;
  final String? subtitle;
  final List<T> items;
  final List<LxTableColumn<T>> columns;
  final List<Widget> actions;
  final String? searchHint;
  final Widget? filters;
  final VoidCallback? onRefresh;
  final bool selectable;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final table = LxEnterpriseTable<T>(
      items: items,
      columns: columns,
      selectable: selectable,
      onRefresh: onRefresh,
      searchHint: searchHint ?? 'Search...',
    );

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LxPageHeader(title: title, subtitle: subtitle, actions: actions),
          if (filters != null) ...<Widget>[
            const SizedBox(height: 16),
            LxFilterBar(filters: <Widget>[filters!]),
          ],
          const SizedBox(height: 16),
          // The table needs a bounded height so its internal scroll view can
          // work. When the page sits inside a vertical scrollable (tests,
          // embedded panels) we give it a fixed viewport instead of `Expanded`.
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) =>
                constraints.hasBoundedHeight
                ? Expanded(child: table)
                : SizedBox(height: 560, child: table),
          ),
        ],
      ),
    );
  }
}
