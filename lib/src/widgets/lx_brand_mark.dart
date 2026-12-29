import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

class _LxHexPainter extends CustomPainter {
  const _LxHexPainter({required this.strokeColor, required this.fillColor});

  final Color strokeColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawPath(_hexPath(size), Paint()..color = fillColor)
      ..drawPath(
        _hexPath(size),
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(covariant _LxHexPainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.fillColor != fillColor;
}

class _LxHexClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => _hexPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

Path _hexPath(Size size) {
  final path = Path();
  final radius = size.width / 2;
  final center = Offset(size.width / 2, size.height / 2);
  for (var i = 0; i < 6; i++) {
    final angle = (math.pi / 3) * i - math.pi / 2;
    final point = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }
  path.close();
  return path;
}

/// Hexagonal logo presentation with 3D glow, optional asset or fallback icon,
/// and soft animated light sweep.
class LxBrandMark extends StatefulWidget {
  const LxBrandMark({
    super.key,
    this.assetName = '',
    this.fallbackIcon = Icons.layers_rounded,
    this.size = 72,
    this.withGlow = true,
    this.animatedSweep = false,
  });

  final String assetName;
  final IconData fallbackIcon;
  final double size;
  final bool withGlow;
  final bool animatedSweep;

  @override
  State<LxBrandMark> createState() => _LxBrandMarkState();
}

class _LxBrandMarkState extends State<LxBrandMark>
    with TickerProviderStateMixin {
  late final AnimationController _sweepController;

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sweepController.duration = context.lxMotionDuration(
      const Duration(milliseconds: 2200),
    );
    if (widget.animatedSweep && context.lxMotionEnabled) {
      if (!_sweepController.isAnimating) unawaited(_sweepController.repeat());
    } else {
      _sweepController.stop();
    }
  }

  @override
  void dispose() {
    _sweepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final accent = palette.accent;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _sweepController,
        builder: (BuildContext context, Widget? _) {
          final sweep = -1.5 + _sweepController.value * 3;
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              if (widget.withGlow)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: accent.withValues(alpha: 0.25),
                          blurRadius: widget.size * 0.35,
                          spreadRadius: widget.size * 0.06,
                        ),
                      ],
                    ),
                  ),
                ),
              CustomPaint(
                painter: _LxHexPainter(
                  strokeColor: accent,
                  fillColor: Colors.white,
                ),
                child: ClipPath(
                  clipper: _LxHexClipper(),
                  child: Padding(
                    padding: EdgeInsets.all(widget.size * 0.08),
                    child: widget.assetName.isNotEmpty
                        ? Image.asset(
                            widget.assetName,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              widget.fallbackIcon,
                              size: widget.size * 0.45,
                              color: palette.primary,
                            ),
                          )
                        : Center(
                            child: Icon(
                              widget.fallbackIcon,
                              size: widget.size * 0.44,
                              color: palette.primary,
                            ),
                          ),
                  ),
                ),
              ),
              if (widget.animatedSweep)
                Positioned.fill(
                  child: ClipPath(
                    clipper: _LxHexClipper(),
                    child: IgnorePointer(
                      child: Align(
                        alignment: Alignment(sweep, -0.35),
                        child: FractionallySizedBox(
                          widthFactor: 0.35,
                          heightFactor: 1.3,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: <Color>[
                                  Colors.white.withValues(alpha: 0),
                                  Colors.white.withValues(alpha: 0.42),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
