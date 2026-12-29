import 'dart:async';

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Shimmering loading placeholder matching the active [LxTokens] palette.
class LxSkeleton extends StatefulWidget {
  const LxSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double? radius;
  final bool circle;

  @override
  State<LxSkeleton> createState() => _LxSkeletonState();
}

class _LxSkeletonState extends State<LxSkeleton> with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = context.lxMotionDuration(
      const Duration(milliseconds: 1400),
    );
    if (context.lxMotionEnabled) {
      if (!_controller.isAnimating) unawaited(_controller.repeat());
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final base = palette.isDark
        ? palette.effectiveSurfaceElevated
        : palette.border.withValues(alpha: 0.45);
    final highlight = palette.isDark
        ? palette.border
        : palette.surface.withValues(alpha: 0.9);
    final borderRadius = widget.circle
        ? null
        : BorderRadius.circular(widget.radius ?? 8);

    final motionEnabled = context.lxMotionEnabled;
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? _) {
        final shift = -1.2 + (_controller.value * 2.4);
        return Container(
          width: widget.circle ? widget.height : widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: borderRadius,
            gradient: motionEnabled
                ? LinearGradient(
                    begin: Alignment(shift - 0.6, -0.2),
                    end: Alignment(shift + 0.6, 0.2),
                    colors: <Color>[base, highlight, base],
                  )
                : null,
            color: motionEnabled ? null : base,
          ),
        );
      },
    );
  }
}

/// Pre-composed skeleton layout for KPI cards and list rows while loading.
class LxSkeletonCard extends StatelessWidget {
  const LxSkeletonCard({super.key, this.lines = 3});

  final int lines;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return Container(
      padding: EdgeInsets.all(tokens.cardPadding),
      decoration: BoxDecoration(
        color: tokens.palette.surface,
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(color: tokens.palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Row(
            children: <Widget>[
              LxSkeleton(height: 40, circle: true),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    LxSkeleton(width: 140, height: 14),
                    SizedBox(height: 8),
                    LxSkeleton(width: 90, height: 11),
                  ],
                ),
              ),
            ],
          ),
          if (lines > 0) ...<Widget>[
            const SizedBox(height: 16),
            for (var i = 0; i < lines; i++) ...<Widget>[
              LxSkeleton(
                width: i == lines - 1 ? 180 : double.infinity,
                height: 12,
              ),
              if (i < lines - 1) const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}
