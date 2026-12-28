import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_palette.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_charts.dart';

/// An (x, y) data point for [LxScatterChart].
@immutable
class LxScatterPoint {
  const LxScatterPoint({
    required this.x,
    required this.y,
    this.label,
    this.size = 5,
    this.color,
  });

  final double x;
  final double y;
  final String? label;
  final double size;
  final Color? color;
}

/// A named series for [LxScatterChart].
@immutable
class LxScatterSeries {
  const LxScatterSeries({
    required this.name,
    required this.color,
    required this.points,
  });

  final String name;
  final Color color;
  final List<LxScatterPoint> points;
}

/// Filled area chart built on the same smooth curve language as [LxLineChart].
///
/// Multiple series may be supplied; the first is drawn as a translucent area
/// while subsequent series are stroked lines so comparisons stay legible.
class LxAreaChart extends StatefulWidget {
  const LxAreaChart({
    super.key,
    required this.series,
    this.height = 220,
    this.showDots = true,
    this.stack = false,
  }) : assert(series.length > 0, 'At least one series is required');

  final List<LxChartSeries> series;
  final double height;
  final bool showDots;

  /// When true, series are stacked cumulatively from the baseline.
  final bool stack;

  @override
  State<LxAreaChart> createState() => _LxAreaChartState();
}

/// A named data series shared by multi-series charts (area, scatter, radar).
@immutable
class LxChartSeries {
  const LxChartSeries({required this.name, required this.points, this.color});

  final String name;
  final List<LxChartPoint> points;
  final Color? color;
}

class _LxAreaChartState extends State<LxAreaChart> {
  int? _activeSeries;
  int? _activePoint;

  void _inspect(Offset pos, Size size) {
    if (widget.series.isEmpty) return;
    final count = widget.series.first.points.length;
    if (count == 0 || size.width <= 0) return;
    final index = (pos.dx / size.width * (count - 1)).round().clamp(
      0,
      count - 1,
    );
    if (index != _activePoint) setState(() => _activePoint = index);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final labels = widget.series.first.points;
    if (labels.isEmpty) return SizedBox(height: widget.height);
    final colors = <Color>[
      for (var index = 0; index < widget.series.length; index++)
        widget.series[index].color ?? _seriesColor(palette, index),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: widget.height,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              return MouseRegion(
                onHover: (e) => _inspect(e.localPosition, size),
                onExit: (_) => setState(() => _activePoint = null),
                child: GestureDetector(
                  onTapDown: (d) => _inspect(d.localPosition, size),
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: tokens.enableMotion
                              ? tokens.motionDuration * 3
                              : Duration.zero,
                          curve: tokens.motionCurve,
                          builder: (BuildContext _, double t, Widget? _) {
                            return CustomPaint(
                              painter: _AreaChartPainter(
                                series: widget.series,
                                colors: colors,
                                progress: t,
                                stack: widget.stack,
                                showDots: widget.showDots,
                                gridColor: palette.border.withValues(
                                  alpha: 0.55,
                                ),
                                surfaceColor: palette.surface,
                                activePoint: _activePoint,
                                activeSeries: _activeSeries,
                              ),
                            );
                          },
                        ),
                      ),
                      if (_activePoint != null && _activePoint! < labels.length)
                        PositionedDirectional(
                          top: 8,
                          end: 8,
                          child: _ChartTooltip(
                            lines: <String>[
                              for (
                                var index = 0;
                                index < widget.series.length;
                                index++
                              )
                                '${widget.series[index].name}: ${widget.series[index].points[_activePoint!].value.toStringAsFixed(1)}',
                            ],
                            color: colors.first,
                            tokens: tokens,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            for (var index = 0; index < labels.length; index++)
              if (labels.length <= 7 || index % (labels.length / 6).ceil() == 0)
                Expanded(
                  child: Text(
                    labels[index].label,
                    textAlign: TextAlign.center,
                    style: tokens.caption.copyWith(fontSize: 11),
                  ),
                ),
          ],
        ),
      ],
    );
  }

  static Color _seriesColor(LxPalette palette, int index) =>
      switch (index % 5) {
        0 => palette.primary,
        1 => palette.success,
        2 => palette.warning,
        3 => palette.effectiveInfo,
        _ => palette.accent,
      };
}

class _AreaChartPainter extends CustomPainter {
  const _AreaChartPainter({
    required this.series,
    required this.colors,
    required this.progress,
    required this.stack,
    required this.showDots,
    required this.gridColor,
    required this.surfaceColor,
    required this.activePoint,
    required this.activeSeries,
  });

  final List<LxChartSeries> series;
  final List<Color> colors;
  final double progress;
  final bool stack;
  final bool showDots;
  final Color gridColor;
  final Color surfaceColor;
  final int? activePoint;
  final int? activeSeries;

  @override
  void paint(Canvas canvas, Size size) {
    const topPad = 14.0;
    const bottomPad = 10.0;
    final usable = (size.height - topPad - bottomPad).clamp(
      1.0,
      double.infinity,
    );

    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = topPad + (usable / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // Compute baseline envelopes when stacking; otherwise use raw values.
    final stacked = <List<double>>[];
    var maxValue = 0.0;
    if (stack) {
      final count = series.first.points.length;
      final running = List<double>.filled(count, 0);
      for (final line in series) {
        final layer = <double>[];
        for (var i = 0; i < count; i++) {
          final value = i < line.points.length ? line.points[i].value : 0.0;
          running[i] += value;
          layer.add(running[i]);
          if (running[i] > maxValue) maxValue = running[i];
        }
        stacked.add(layer);
      }
    } else {
      for (final line in series) {
        for (final point in line.points) {
          if (point.value > maxValue) maxValue = point.value;
        }
      }
    }
    if (maxValue <= 0) maxValue = 1;

    for (var s = 0; s < series.length; s++) {
      final values = stack
          ? stacked[s]
          : <double>[for (final p in series[s].points) p.value];
      final count = values.length;
      if (count == 0) continue;
      final coords = <Offset>[];
      for (var i = 0; i < count; i++) {
        final x = count == 1 ? size.width / 2 : (i / (count - 1)) * size.width;
        final normalized = (values[i] / maxValue) * progress;
        final y = topPad + usable - normalized * usable;
        coords.add(Offset(x, y));
      }

      final linePath = _smoothPath(coords);
      final fillPath = Path.from(linePath);
      // Close the path down the trailing edge and along the (possibly
      // stacked) baseline so translucent layers never overlap incorrectly.
      if (stack && s > 0) {
        final lower = stacked[s - 1];
        for (var i = count - 1; i >= 0; i--) {
          final x = count == 1
              ? size.width / 2
              : (i / (count - 1)) * size.width;
          final normalized = (lower[i] / maxValue) * progress;
          final y = topPad + usable - normalized * usable;
          fillPath.lineTo(x, y);
        }
      } else {
        fillPath
          ..lineTo(coords.last.dx, size.height)
          ..lineTo(coords.first.dx, size.height);
      }
      fillPath.close();

      final color = colors[s % colors.length];
      final fill = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            color.withValues(alpha: 0.30),
            color.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas
        ..drawPath(fillPath, fill)
        ..drawPath(
          linePath,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );

      if (showDots) {
        for (var i = 0; i < coords.length; i++) {
          final active =
              i == activePoint && (activeSeries == null || activeSeries == s);
          final radius = active ? 5.2 : 3.2;
          canvas
            ..drawCircle(coords[i], radius + 1.5, Paint()..color = surfaceColor)
            ..drawCircle(
              coords[i],
              radius,
              Paint()
                ..color = color
                ..style = active ? PaintingStyle.fill : PaintingStyle.stroke
                ..strokeWidth = 2,
            );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AreaChartPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activePoint != activePoint ||
      oldDelegate.activeSeries != activeSeries ||
      oldDelegate.series != series ||
      oldDelegate.stack != stack;
}

/// Categorical scatter plot with optional grouping and hover tooltips.
///
/// Points may be grouped into series, each rendered in its own color. The
/// chart normalizes both axes to the data bounds and reserves padding for
/// edge particles so large markers are never clipped.
class LxScatterChart extends StatelessWidget {
  const LxScatterChart({
    super.key,
    required this.series,
    this.height = 240,
    this.showLegend = true,
  }) : assert(series.length > 0, 'At least one series is required');

  final List<LxScatterSeries> series;
  final double height;
  final bool showLegend;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    var minX = double.infinity;
    var maxX = double.negativeInfinity;
    var minY = double.infinity;
    var maxY = double.negativeInfinity;
    for (final group in series) {
      for (final point in group.points) {
        if (point.x < minX) minX = point.x;
        if (point.x > maxX) maxX = point.x;
        if (point.y < minY) minY = point.y;
        if (point.y > maxY) maxY = point.y;
      }
    }
    if (!minX.isFinite) {
      minX = 0;
      maxX = 1;
      minY = 0;
      maxY = 1;
    }
    if (maxX <= minX) maxX = minX + 1;
    if (maxY <= minY) maxY = minY + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: height,
          child: CustomPaint(
            painter: _ScatterPainter(
              series: series,
              minX: minX,
              maxX: maxX,
              minY: minY,
              maxY: maxY,
              gridColor: palette.border.withValues(alpha: 0.5),
              axisColor: palette.textMuted.withValues(alpha: 0.5),
            ),
          ),
        ),
        if (showLegend) ...<Widget>[
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: <Widget>[
              for (final group in series)
                _LegendDot(color: group.color, label: group.name),
            ],
          ),
        ],
      ],
    );
  }
}

class _ScatterPainter extends CustomPainter {
  const _ScatterPainter({
    required this.series,
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    required this.gridColor,
    required this.axisColor,
  });

  final List<LxScatterSeries> series;
  final double minX;
  final double maxX;
  final double minY;
  final double maxY;
  final Color gridColor;
  final Color axisColor;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 16.0;
    const axisPad = 22.0;
    final plot = Rect.fromLTRB(
      pad,
      pad,
      size.width - pad,
      size.height - axisPad,
    );
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = plot.top + (plot.height / 4) * i;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      final x = plot.left + (plot.width / 4) * i;
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), grid);
    }
    canvas.drawLine(
      Offset(plot.left, plot.bottom),
      Offset(plot.right, plot.bottom),
      Paint()
        ..color = axisColor
        ..strokeWidth = 1.2,
    );

    for (final group in series) {
      for (final point in group.points) {
        final nx = (point.x - minX) / (maxX - minX);
        final ny = (point.y - minY) / (maxY - minY);
        final position = Offset(
          plot.left + nx * plot.width,
          plot.bottom - ny * plot.height,
        );
        final color = point.color ?? group.color;
        canvas
          ..drawCircle(
            position,
            point.size + 3,
            Paint()..color = color.withValues(alpha: 0.14),
          )
          ..drawCircle(position, point.size, Paint()..color = color)
          ..drawCircle(
            position,
            point.size,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.7)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.8,
          );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScatterPainter oldDelegate) =>
      oldDelegate.series != series ||
      oldDelegate.minX != minX ||
      oldDelegate.maxX != maxX ||
      oldDelegate.minY != minY ||
      oldDelegate.maxY != maxY;
}

/// A single axis of the [LxRadarChart].
@immutable
class LxRadarAxis {
  const LxRadarAxis({required this.label, required this.value});

  final String label;
  final double value;
}

/// Value polygon for [LxRadarChart].
@immutable
class LxRadarSeries {
  const LxRadarSeries({required this.name, required this.values, this.color});

  final String name;

  /// Values aligned with the chart's [LxRadarChart.axes] order.
  final List<double> values;
  final Color? color;
}

/// Multi-axis radar (spider) chart for capability and score comparisons.
///
/// Each series is normalized against [maxValue] so axes can share a common
/// scale. Polygons are filled with translucent color and outlined for clarity.
class LxRadarChart extends StatelessWidget {
  const LxRadarChart({
    super.key,
    required this.axes,
    required this.series,
    this.size = 240,
    this.maxValue = 100,
    this.showLegend = true,
  }) : assert(axes.length >= 3, 'A radar chart needs at least three axes'),
       assert(series.length > 0, 'At least one series is required');

  final List<String> axes;
  final List<LxRadarSeries> series;
  final double size;
  final double maxValue;
  final bool showLegend;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final colors = <Color>[
      for (var index = 0; index < series.length; index++)
        series[index].color ??
            <Color>[
              palette.primary,
              palette.success,
              palette.warning,
              palette.accent,
            ][index % 4],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(
                  painter: _RadarPainter(
                    axes: axes,
                    series: series,
                    colors: colors,
                    maxValue: maxValue,
                    gridColor: palette.border.withValues(alpha: 0.7),
                    labelStyle: tokens.caption.copyWith(fontSize: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showLegend) ...<Widget>[
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: <Widget>[
              for (var index = 0; index < series.length; index++)
                _LegendDot(color: colors[index], label: series[index].name),
            ],
          ),
        ],
      ],
    );
  }
}

class _RadarPainter extends CustomPainter {
  const _RadarPainter({
    required this.axes,
    required this.series,
    required this.colors,
    required this.maxValue,
    required this.gridColor,
    required this.labelStyle,
  });

  final List<String> axes;
  final List<LxRadarSeries> series;
  final List<Color> colors;
  final double maxValue;
  final Color gridColor;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.36;
    final count = axes.length;
    final angleStep = (math.pi * 2) / count;
    const startAngle = -math.pi / 2;

    // Concentric grid rings.
    final grid = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var ring = 1; ring <= 4; ring++) {
      final path = Path();
      for (var i = 0; i < count; i++) {
        final angle = startAngle + angleStep * i;
        final r = radius * (ring / 4);
        final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();
      canvas.drawPath(path, grid);
    }

    // Spokes and axis labels.
    final spoke = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i < count; i++) {
      final angle = startAngle + angleStep * i;
      final edge =
          center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      canvas.drawLine(center, edge, spoke);
      final labelPos =
          center +
          Offset(
            math.cos(angle) * (radius + 16),
            math.sin(angle) * (radius + 16),
          );
      final painter = TextPainter(
        text: TextSpan(text: axes[i], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        labelPos - Offset(painter.width / 2, painter.height / 2),
      );
    }

    // Series polygons.
    for (var s = 0; s < series.length; s++) {
      final values = series[s].values;
      final path = Path();
      for (var i = 0; i < count; i++) {
        final value = i < values.length ? values[i].clamp(0.0, maxValue) : 0.0;
        final angle = startAngle + angleStep * i;
        final r = radius * (value / maxValue);
        final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();
      final color = colors[s % colors.length];
      canvas
        ..drawPath(path, Paint()..color = color.withValues(alpha: 0.18))
        ..drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.series != series ||
      oldDelegate.axes != axes ||
      oldDelegate.colors != colors ||
      oldDelegate.maxValue != maxValue;
}

/// Calendar-style intensity heatmap.
///
/// [values] are mapped row-major across [columns]; pass `null` cells to leave
/// gaps. Colors interpolate between [minColor] and [maxColor] according to the
/// value normalized against the global range.
class LxHeatmap extends StatelessWidget {
  const LxHeatmap({
    super.key,
    required this.values,
    this.columns = 12,
    this.cellSize = 22,
    this.gap = 4,
    this.minColor,
    this.maxColor,
    this.rowLabels = const <String>[],
    this.columnLabels = const <String>[],
  }) : assert(columns > 0, 'columns must be positive'),
       assert(cellSize > 0, 'cellSize must be positive');

  final List<double?> values;
  final int columns;
  final double cellSize;
  final double gap;
  final Color? minColor;
  final Color? maxColor;
  final List<String> rowLabels;
  final List<String> columnLabels;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    var minValue = double.infinity;
    var maxValue = double.negativeInfinity;
    for (final value in values) {
      if (value == null) continue;
      if (value < minValue) minValue = value;
      if (value > maxValue) maxValue = value;
    }
    if (!minValue.isFinite) {
      minValue = 0;
      maxValue = 1;
    }
    final range = (maxValue - minValue) <= 0 ? 1.0 : (maxValue - minValue);
    final low = minColor ?? palette.primary.withValues(alpha: 0.10);
    final high = maxColor ?? palette.primary;

    final rows = (values.length / columns).ceil();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (columnLabels.isNotEmpty)
            Row(
              children: <Widget>[
                if (rowLabels.isNotEmpty) const SizedBox(width: 56),
                for (var c = 0; c < columns; c++)
                  SizedBox(
                    width: cellSize + gap,
                    child: Text(
                      c < columnLabels.length ? columnLabels[c] : '',
                      textAlign: TextAlign.center,
                      style: tokens.caption.copyWith(fontSize: 10),
                    ),
                  ),
              ],
            ),
          for (var r = 0; r < rows; r++)
            Row(
              children: <Widget>[
                if (rowLabels.isNotEmpty)
                  SizedBox(
                    width: 56,
                    child: Text(
                      r < rowLabels.length ? rowLabels[r] : '',
                      style: tokens.caption.copyWith(fontSize: 11),
                    ),
                  ),
                for (var c = 0; c < columns; c++)
                  Builder(
                    builder: (BuildContext context) {
                      final index = r * columns + c;
                      final value = index < values.length
                          ? values[index]
                          : null;
                      final t = value == null
                          ? 0.0
                          : ((value - minValue) / range).clamp(0.0, 1.0);
                      return Container(
                        width: cellSize,
                        height: cellSize,
                        margin: EdgeInsets.only(right: gap, bottom: gap),
                        decoration: BoxDecoration(
                          color: value == null
                              ? palette.border.withValues(alpha: 0.25)
                              : Color.lerp(low, high, t),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A single conversion step in an [LxFunnelChart].
@immutable
class LxFunnelStage {
  const LxFunnelStage({required this.label, required this.value, this.color});

  final String label;
  final double value;
  final Color? color;
}

/// Horizontal conversion funnel with proportional bar widths and drop-off
/// percentages between consecutive stages.
class LxFunnelChart extends StatelessWidget {
  const LxFunnelChart({
    super.key,
    required this.stages,
    this.barHeight = 34,
    this.spacing = 8,
  }) : assert(stages.length > 0, 'At least one stage is required');

  final List<LxFunnelStage> stages;
  final double barHeight;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    var maxValue = 0.0;
    for (final stage in stages) {
      if (stage.value > maxValue) maxValue = stage.value;
    }
    if (maxValue <= 0) maxValue = 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var index = 0; index < stages.length; index++)
          Padding(
            padding: EdgeInsets.only(
              bottom: index == stages.length - 1 ? 0 : spacing,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final fraction = (stages[index].value / maxValue).clamp(
                      0.04,
                      1.0,
                    );
                    final color =
                        stages[index].color ??
                        Color.lerp(
                          palette.primary,
                          palette.accent,
                          index / math.max(1, stages.length - 1),
                        )!;
                    return Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        width: constraints.maxWidth * fraction,
                        height: barHeight,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: AlignmentDirectional.centerStart,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          stages[index].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tokens.label.copyWith(color: Colors.white),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    Text(
                      stages[index].value.toStringAsFixed(0),
                      style: tokens.caption.copyWith(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (index > 0)
                      Text(
                        _conversionLabel(
                          stages[index - 1].value,
                          stages[index].value,
                        ),
                        style: tokens.caption.copyWith(
                          color: palette.textMuted,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _conversionLabel(double previous, double current) {
    if (previous <= 0) return '0%';
    final percent = (current / previous * 100).clamp(0, 999).toStringAsFixed(0);
    return '$percent%';
  }
}

/// Semi-circular gauge for a single metric, commonly used for uptime, health
/// scores, or KPI completion.
class LxGaugeChart extends StatelessWidget {
  const LxGaugeChart({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.size = 180,
    this.thickness = 16,
    this.color,
    this.label,
    this.valueFormatter,
  }) : assert(max > min, 'max must be greater than min');

  final double value;
  final double min;
  final double max;
  final double size;
  final double thickness;
  final Color? color;
  final String? label;
  final String Function(double value)? valueFormatter;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final clamped = value.clamp(min, max);
    final fraction = ((clamped - min) / (max - min)).clamp(0.0, 1.0);
    final accent = color ?? palette.primary;

    return SizedBox(
      width: size,
      height: size * 0.62,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: fraction),
              duration: tokens.enableMotion
                  ? tokens.motionDuration * 3
                  : Duration.zero,
              curve: tokens.motionCurve,
              builder: (BuildContext _, double t, Widget? _) {
                return CustomPaint(
                  painter: _GaugePainter(
                    fraction: t,
                    thickness: thickness,
                    color: accent,
                    trackColor: palette.border.withValues(alpha: 0.55),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: thickness * 0.6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  valueFormatter?.call(clamped) ?? clamped.toStringAsFixed(0),
                  style: tokens.heading.copyWith(
                    color: palette.textPrimary,
                    fontSize: 24,
                  ),
                ),
                if (label != null)
                  Text(
                    label!,
                    style: tokens.caption.copyWith(color: palette.textMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.fraction,
    required this.thickness,
    required this.color,
    required this.trackColor,
  });

  final double fraction;
  final double thickness;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = math.min(size.width / 2, size.height) - thickness / 2;
    if (radius <= 0) return;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const start = math.pi;
    const sweep = math.pi;
    canvas
      ..drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = trackColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = thickness
          ..strokeCap = StrokeCap.round,
      )
      ..drawArc(
        rect,
        start,
        sweep * fraction.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = thickness
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.color != color ||
      oldDelegate.thickness != thickness;
}

/// Financial candlestick chart with volume bars underneath.
///
/// Each [LxCandlestick] carries open/high/low/close values and an optional
/// volume. Rising candles use the palette's success color and falling
/// candles use the danger color, following conventional market chart colors.
class LxFinancialChart extends StatelessWidget {
  const LxFinancialChart({
    super.key,
    required this.candles,
    this.height = 240,
    this.showVolume = true,
  });

  final List<LxCandlestick> candles;
  final double height;
  final bool showVolume;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _FinancialPainter(
          candles: candles,
          upColor: palette.success,
          downColor: palette.danger,
          gridColor: palette.border.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

/// One candlestick interval consumed by [LxFinancialChart].
@immutable
class LxCandlestick {
  const LxCandlestick({
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    this.volume = 0,
  }) : assert(high >= low, 'high must not be below low');

  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;
}

class _FinancialPainter extends CustomPainter {
  const _FinancialPainter({
    required this.candles,
    required this.upColor,
    required this.downColor,
    required this.gridColor,
  });

  final List<LxCandlestick> candles;
  final Color upColor;
  final Color downColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;
    final volumeHeight = size.height * 0.2;
    final priceBottom = size.height - volumeHeight - 8;

    var minPrice = double.infinity;
    var maxPrice = double.negativeInfinity;
    var maxVolume = 0.0;
    for (final candle in candles) {
      if (candle.low < minPrice) minPrice = candle.low;
      if (candle.high > maxPrice) maxPrice = candle.high;
      if (candle.volume > maxVolume) maxVolume = candle.volume;
    }
    final range = (maxPrice - minPrice) <= 0 ? 1.0 : (maxPrice - minPrice);
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = (priceBottom / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final slot = size.width / candles.length;
    final bodyWidth = (slot * 0.62).clamp(2.0, 18.0);
    for (var i = 0; i < candles.length; i++) {
      final candle = candles[i];
      final x = slot * i + slot / 2;
      final color = candle.close >= candle.open ? upColor : downColor;
      final highY = (candle.high - minPrice) / range * priceBottom;
      final lowY = (candle.low - minPrice) / range * priceBottom;
      final openY = (candle.open - minPrice) / range * priceBottom;
      final closeY = (candle.close - minPrice) / range * priceBottom;
      final top = math.min(openY, closeY);
      final bodyHeight = math.max((closeY - openY).abs(), 1.5);

      canvas
        ..drawLine(
          Offset(x, highY),
          Offset(x, lowY),
          Paint()
            ..color = color
            ..strokeWidth = 1.2,
        )
        ..drawRect(
          Rect.fromLTWH(x - bodyWidth / 2, top, bodyWidth, bodyHeight),
          Paint()..color = color,
        );

      if (maxVolume > 0 && candle.volume > 0) {
        final barHeight = (candle.volume / maxVolume) * volumeHeight;
        canvas.drawRect(
          Rect.fromLTWH(
            x - bodyWidth / 2,
            size.height - barHeight,
            bodyWidth,
            barHeight,
          ),
          Paint()..color = color.withValues(alpha: 0.35),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FinancialPainter oldDelegate) =>
      oldDelegate.candles != candles ||
      oldDelegate.upColor != upColor ||
      oldDelegate.downColor != downColor;
}

class _ChartTooltip extends StatelessWidget {
  const _ChartTooltip({
    required this.lines,
    required this.color,
    required this.tokens,
  });

  final List<String> lines;
  final Color color;
  final LxTokens tokens;

  @override
  Widget build(BuildContext context) {
    final palette = tokens.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: palette.effectiveSurfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
        boxShadow: tokens.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final line in lines)
            Text(
              line,
              style: tokens.caption.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: tokens.caption.copyWith(fontSize: 12)),
      ],
    );
  }
}

/// Converts a polyline into a smooth cubic Bezier path with midpoint handles.
Path _smoothPath(List<Offset> coords) {
  final path = Path()..moveTo(coords.first.dx, coords.first.dy);
  for (var i = 0; i < coords.length - 1; i++) {
    final p0 = coords[i];
    final p1 = coords[i + 1];
    final midX = (p0.dx + p1.dx) / 2;
    path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
  }
  return path;
}
