import 'dart:async';

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Slide origin for [LxEntrance].
enum LxEntranceDirection { bottom, top, start, end, none }

/// Subtle fade, slide, and optional scale entrance animation that honors
/// [LxTokens.enableMotion] and platform reduced-motion settings.
class LxEntrance extends StatefulWidget {
  const LxEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 14,
    this.duration,
    this.direction = LxEntranceDirection.bottom,
    this.scaleBegin = 0.98,
  });

  final Widget child;
  final Duration delay;
  final double offset;
  final Duration? duration;
  final LxEntranceDirection direction;
  final double scaleBegin;

  @override
  State<LxEntrance> createState() => _LxEntranceState();
}

class _LxEntranceState extends State<LxEntrance> with TickerProviderStateMixin {
  AnimationController? _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  late Animation<double> _scale;
  Timer? _delayTimer;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final tokens = LxTokens.of(context);
    final disableAnimations =
        !tokens.enableMotion ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    final duration = disableAnimations
        ? Duration.zero
        : (widget.duration ?? tokens.motionDuration * 2);

    _controller?.dispose();
    _controller = AnimationController(vsync: this, duration: duration);
    _fade = CurvedAnimation(parent: _controller!, curve: tokens.motionCurve);

    final delta = widget.offset / 100;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final startSign = isRtl ? 1.0 : -1.0;

    final beginOffset = switch (widget.direction) {
      LxEntranceDirection.bottom => Offset(0, delta),
      LxEntranceDirection.top => Offset(0, -delta),
      LxEntranceDirection.start => Offset(startSign * delta, 0),
      LxEntranceDirection.end => Offset(-startSign * delta, 0),
      LxEntranceDirection.none => Offset.zero,
    };

    _slide = Tween<Offset>(begin: beginOffset, end: Offset.zero).animate(_fade);

    _scale = Tween<double>(
      begin: disableAnimations ? 1 : widget.scaleBegin,
      end: 1,
    ).animate(_fade);

    if (disableAnimations) {
      _controller!.value = 1.0;
    } else if (widget.delay == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_controller?.forward());
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _delayTimer = Timer(widget.delay, () {
          if (mounted) unawaited(_controller?.forward());
        });
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null) return widget.child;

    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: SlideTransition(position: _slide, child: widget.child),
      ),
    );
  }
}

/// Smoothly animates numeric KPI values or counters when rendered or updated.
class LxAnimatedCounter extends StatelessWidget {
  const LxAnimatedCounter({
    super.key,
    required this.value,
    this.fractionDigits = 0,
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.duration,
  });

  final double value;
  final int fractionDigits;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final effectiveDuration = tokens.enableMotion
        ? (duration ?? const Duration(milliseconds: 650))
        : Duration.zero;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: effectiveDuration,
      curve: tokens.motionCurve,
      builder: (BuildContext context, double animated, Widget? _) {
        final formatted = animated.toStringAsFixed(fractionDigits);
        return Text('$prefix$formatted$suffix', style: style ?? tokens.number);
      },
    );
  }
}
