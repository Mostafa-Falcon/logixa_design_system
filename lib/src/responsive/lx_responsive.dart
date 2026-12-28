import 'package:flutter/material.dart';

/// Standard viewport width breakpoints for mobile, tablet, and desktop layouts.
abstract final class LxBreakpoints {
  static const double mobile = 600;
  static const double tablet = 980;
  static const double desktop = 1280;
  static const double wide = 1480;
}

/// Device form-factor class derived from the viewport or constraint width.
enum LxDeviceType { mobile, tablet, desktop, wide }

/// Responsive utilities so screens adapt seamlessly across phones, tablets,
/// and desktop monitors.
abstract final class LxResponsive {
  static LxDeviceType fromWidth(double width) {
    if (width < LxBreakpoints.mobile) return LxDeviceType.mobile;
    if (width < LxBreakpoints.tablet) return LxDeviceType.tablet;
    if (width < LxBreakpoints.wide) return LxDeviceType.desktop;
    return LxDeviceType.wide;
  }

  static LxDeviceType of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  static bool isMobile(BuildContext context) =>
      of(context) == LxDeviceType.mobile;

  static bool isTablet(BuildContext context) =>
      of(context) == LxDeviceType.tablet;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < LxBreakpoints.tablet;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= LxBreakpoints.tablet;

  /// Picks a value matching the active device class with graceful fallback.
  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
    T? wide,
  }) {
    final device = of(context);
    return switch (device) {
      LxDeviceType.mobile => mobile,
      LxDeviceType.tablet => tablet ?? mobile,
      LxDeviceType.desktop => desktop ?? tablet ?? mobile,
      LxDeviceType.wide => wide ?? desktop ?? tablet ?? mobile,
    };
  }
}

/// Rebuilds with the current [LxDeviceType] and available constraint width.
class LxResponsiveBuilder extends StatelessWidget {
  const LxResponsiveBuilder({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    LxDeviceType device,
    BoxConstraints constraints,
  )
  builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        return builder(context, LxResponsive.fromWidth(width), constraints);
      },
    );
  }
}

/// Responsive multi-column grid that lays out items cleanly across mobile,
/// tablet, and desktop widths without `GridView` fixed-height overflows.
class LxAdaptiveGrid extends StatelessWidget {
  const LxAdaptiveGrid({
    super.key,
    required this.children,
    this.minItemWidth = 260,
    this.spacing = 16,
    this.runSpacing = 16,
    this.maxColumns = 4,
    this.mobileColumns = 1,
    this.equalHeightRows = false,
  });

  final List<Widget> children;
  final double minItemWidth;
  final double spacing;
  final double runSpacing;
  final int maxColumns;
  final int mobileColumns;
  final bool equalHeightRows;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;

        var columns = ((width + spacing) / (minItemWidth + spacing)).floor();
        if (width < LxBreakpoints.mobile) {
          columns = mobileColumns;
        }
        columns = columns.clamp(1, maxColumns);

        if (columns == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (var i = 0; i < children.length; i++) ...<Widget>[
                children[i],
                if (i < children.length - 1) SizedBox(height: runSpacing),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += columns) {
          final slice = children.sublist(
            i,
            (i + columns).clamp(0, children.length),
          );
          final rowWidget = Row(
            crossAxisAlignment: equalHeightRows
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.start,
            children: <Widget>[
              for (var j = 0; j < columns; j++) ...<Widget>[
                Expanded(
                  child: j < slice.length ? slice[j] : const SizedBox.shrink(),
                ),
                if (j < columns - 1) SizedBox(width: spacing),
              ],
            ],
          );

          rows.add(
            equalHeightRows ? IntrinsicHeight(child: rowWidget) : rowWidget,
          );
          if (i + columns < children.length) {
            rows.add(SizedBox(height: runSpacing));
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
