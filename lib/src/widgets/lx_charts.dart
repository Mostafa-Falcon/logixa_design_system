import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Data point for [LxLineChart] and [LxBarChart].
@immutable
class LxChartPoint {
  const LxChartPoint({required this.label, required this.value});

  final String label;
  final double value;
}

/// Segment descriptor for [LxDonutChart].
@immutable
class LxDonutSegment {
  const LxDonutSegment({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

/// Compact inline sparkline curve for KPI cards and table cells.
class LxSparkline extends StatelessWidget {
  const LxSparkline({
    super.key,
    required this.values,
    this.width = 96,
    this.height = 32,
    this.color,
  });

  final List<double> values;
  final double width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return SizedBox(width: width, height: height);
    final tokens = LxTokens.of(context);
    final lineColor = color ?? tokens.palette.primary;

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SparklinePainter(values: values, color: lineColor),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    var minVal = values.first;
    var maxVal = values.first;
    for (final v in values) {
      if (v < minVal) minVal = v;
      if (v > maxVal) maxVal = v;
    }
    final range = (maxVal - minVal) <= 0 ? 1.0 : (maxVal - minVal);
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final y = size.height - ((values[i] - minVal) / range) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}

/// Animated 3D donut chart with center total metric and interactive legend.
class LxDonutChart extends StatefulWidget {
  const LxDonutChart({
    super.key,
    required this.segments,
    this.size = 168,
    this.thickness = 24,
    this.centerTitle,
    this.centerValue,
  });

  final List<LxDonutSegment> segments;
  final double size;
  final double thickness;
  final String? centerTitle;
  final String? centerValue;

  @override
  State<LxDonutChart> createState() => _LxDonutChartState();
}

class _LxDonutChartState extends State<LxDonutChart> {
  int? _activeIndex;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final total = widget.segments.fold<double>(
      0,
      (double sum, LxDonutSegment s) => sum + s.value,
    );

    final activeSegment =
        _activeIndex != null && _activeIndex! < widget.segments.length
        ? widget.segments[_activeIndex!]
        : null;

    return Wrap(
      spacing: 20,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.center,
      children: <Widget>[
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: context.lxMotionDuration(
              const Duration(milliseconds: 700),
            ),
            curve: tokens.motionCurve,
            builder: (BuildContext _, double progress, Widget? _) {
              return Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _DonutPainter(
                        segments: widget.segments,
                        total: total,
                        thickness: widget.thickness,
                        progress: progress,
                        activeIndex: _activeIndex,
                        trackColor: palette.border.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        activeSegment?.label ??
                            widget.centerTitle ??
                            'الإجمالي',
                        style: tokens.caption,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        activeSegment != null
                            ? activeSegment.value.toStringAsFixed(0)
                            : (widget.centerValue ?? total.toStringAsFixed(0)),
                        style: tokens.heading,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (var i = 0; i < widget.segments.length; i++)
              MouseRegion(
                onEnter: (_) => setState(() => _activeIndex = i),
                onExit: (_) => setState(() => _activeIndex = null),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: widget.segments[i].color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.segments[i].label,
                        style: tokens.label.copyWith(fontSize: 13),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        total > 0
                            ? '${((widget.segments[i].value / total) * 100).toStringAsFixed(0)}%'
                            : '0%',
                        style: tokens.caption.copyWith(
                          color: palette.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.segments,
    required this.total,
    required this.thickness,
    required this.progress,
    required this.activeIndex,
    required this.trackColor,
  });

  final List<LxDonutSegment> segments;
  final double total;
  final double thickness;
  final double progress;
  final int? activeIndex;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - thickness) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness,
    );

    if (total <= 0) return;

    var startAngle = -math.pi / 2;
    for (var i = 0; i < segments.length; i++) {
      final sweep = (segments[i].value / total) * 2 * math.pi * progress;
      final isActive = i == activeIndex;
      canvas.drawArc(
        rect,
        startAngle,
        math.max(0, sweep - 0.03),
        false,
        Paint()
          ..color = segments[i].color
          ..style = PaintingStyle.stroke
          ..strokeWidth = isActive ? thickness + 4 : thickness
          ..strokeCap = StrokeCap.round,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeIndex != activeIndex ||
      oldDelegate.segments != segments;
}

/// Pure-Flutter smooth cubic Bezier area/line chart with animated entrance,
/// gradient fill, interactive point inspection, and zero external dependencies.
class LxLineChart extends StatefulWidget {
  const LxLineChart({
    super.key,
    required this.points,
    this.height = 220,
    this.lineColor,
    this.showDots = true,
  });

  final List<LxChartPoint> points;
  final double height;
  final Color? lineColor;
  final bool showDots;

  @override
  State<LxLineChart> createState() => _LxLineChartState();
}

class _LxLineChartState extends State<LxLineChart> {
  int? _activeIndex;

  void _inspect(Offset localPos, double width) {
    if (widget.points.isEmpty || width <= 0) return;
    final step = widget.points.length == 1
        ? width
        : width / (widget.points.length - 1);
    final idx = (localPos.dx / step).round().clamp(0, widget.points.length - 1);
    if (idx != _activeIndex) setState(() => _activeIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) return SizedBox(height: widget.height);

    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final color = widget.lineColor ?? palette.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: widget.height,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return MouseRegion(
                onHover: (e) => _inspect(e.localPosition, constraints.maxWidth),
                onExit: (_) => setState(() => _activeIndex = null),
                child: GestureDetector(
                  onTapDown: (d) =>
                      _inspect(d.localPosition, constraints.maxWidth),
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: context.lxMotionDuration(
                            const Duration(milliseconds: 650),
                          ),
                          curve: tokens.motionCurve,
                          builder: (BuildContext _, double t, Widget? _) {
                            return CustomPaint(
                              painter: _LineChartPainter(
                                points: widget.points,
                                progress: t,
                                lineColor: color,
                                gridColor: palette.border.withValues(
                                  alpha: 0.55,
                                ),
                                surfaceColor: palette.surface,
                                showDots: widget.showDots,
                                activeIndex: _activeIndex,
                              ),
                            );
                          },
                        ),
                      ),
                      if (_activeIndex != null)
                        PositionedDirectional(
                          top: 8,
                          end: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: palette.effectiveSurfaceElevated,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: color.withValues(alpha: 0.4),
                              ),
                              boxShadow: tokens.cardShadows,
                            ),
                            child: Text(
                              '${widget.points[_activeIndex!].label}: ${widget.points[_activeIndex!].value.toStringAsFixed(0)}',
                              style: tokens.caption.copyWith(
                                color: palette.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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
        // The label strip is wrapped so a narrow panel or a wide test font
        // never overflows horizontally; labels are clipped, never thrown.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              for (final p in _sampledLabels(widget.points))
                Text(
                  p.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.caption.copyWith(fontSize: 11),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<LxChartPoint> _sampledLabels(List<LxChartPoint> src) {
    if (src.length <= 6) return src;
    final step = (src.length / 5).ceil();
    final out = <LxChartPoint>[];
    for (var i = 0; i < src.length; i += step) {
      out.add(src[i]);
    }
    if (out.last != src.last) out.add(src.last);
    return out;
  }
}

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter({
    required this.points,
    required this.progress,
    required this.lineColor,
    required this.gridColor,
    required this.surfaceColor,
    required this.showDots,
    required this.activeIndex,
  });

  final List<LxChartPoint> points;
  final double progress;
  final Color lineColor;
  final Color gridColor;
  final Color surfaceColor;
  final bool showDots;
  final int? activeIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const topPad = 14.0;
    const bottomPad = 10.0;
    final usableHeight = (size.height - topPad - bottomPad).clamp(1.0, 9999.0);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = topPad + (usableHeight / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    var maxVal = points.first.value;
    var minVal = points.first.value;
    for (final p in points) {
      if (p.value > maxVal) maxVal = p.value;
      if (p.value < minVal) minVal = p.value;
    }
    final range = (maxVal - minVal) <= 0 ? 1.0 : (maxVal - minVal);

    final coords = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? size.width / 2
          : (i / (points.length - 1)) * size.width;
      final normalized = (points[i].value - minVal) / range;
      final y = topPad + usableHeight - (normalized * usableHeight * progress);
      coords.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (var i = 0; i < coords.length - 1; i++) {
      final p0 = coords[i];
      final p1 = coords[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(coords.last.dx, size.height)
      ..lineTo(coords.first.dx, size.height)
      ..close();

    canvas
      ..drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              lineColor.withValues(alpha: 0.28),
              lineColor.withValues(alpha: 0.01),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
      )
      ..drawPath(
        linePath,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round,
      );

    if (showDots) {
      for (var i = 0; i < coords.length; i++) {
        final isActive = i == activeIndex;
        final radius = isActive ? 5.5 : 3.6;
        canvas
          ..drawCircle(coords[i], radius + 1.5, Paint()..color = surfaceColor)
          ..drawCircle(
            coords[i],
            radius,
            Paint()
              ..color = lineColor
              ..style = isActive ? PaintingStyle.fill : PaintingStyle.stroke
              ..strokeWidth = 2.2,
          );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeIndex != activeIndex ||
      oldDelegate.points != points;
}

/// Animated 3D gradient vertical bar chart with hover/tap highlight.
class LxBarChart extends StatefulWidget {
  const LxBarChart({super.key, required this.points, this.height = 190});

  final List<LxChartPoint> points;
  final double height;

  @override
  State<LxBarChart> createState() => _LxBarChartState();
}

class _LxBarChartState extends State<LxBarChart> {
  int? _hovered;

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) return SizedBox(height: widget.height);
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    var maxVal = 1.0;
    for (final p in widget.points) {
      if (p.value > maxVal) maxVal = p.value;
    }

    return SizedBox(
      height: widget.height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (var i = 0; i < widget.points.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: MouseRegion(
                  onEnter: (_) => setState(() => _hovered = i),
                  onExit: (_) => setState(() => _hovered = null),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      AnimatedOpacity(
                        opacity: _hovered == i ? 1 : 0,
                        duration: context.lxMotionDuration(
                          const Duration(milliseconds: 140),
                        ),
                        child: Text(
                          widget.points[i].value.toStringAsFixed(0),
                          style: tokens.caption.copyWith(
                            color: palette.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                            begin: 0,
                            end: (widget.points[i].value / maxVal).clamp(
                              0.05,
                              1.0,
                            ),
                          ),
                          duration: context.lxMotionDuration(
                            const Duration(milliseconds: 520),
                          ),
                          curve: tokens.motionCurve,
                          builder: (BuildContext _, double factor, Widget? _) {
                            return CustomPaint(
                              size: Size.infinite,
                              painter: _BarPainter(
                                factor: factor,
                                gradient: palette.primaryGradient,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(9),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.points[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.factor,
    required this.gradient,
    required this.borderRadius,
  });

  final double factor;
  final LinearGradient gradient;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 0 || size.width <= 0) return;
    final barHeight = size.height * factor;
    final barWidth = size.width * 0.72;
    final rect = Rect.fromLTWH(
      (size.width - barWidth) / 2,
      size.height - barHeight,
      barWidth,
      barHeight,
    );
    final rrect = RRect.fromRectAndCorners(
      rect,
      topLeft: borderRadius.topLeft,
      topRight: borderRadius.topRight,
    );
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _BarPainter oldDelegate) =>
      oldDelegate.factor != factor || oldDelegate.gradient != gradient;
}
