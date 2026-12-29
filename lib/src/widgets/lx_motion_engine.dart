import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_visual_effects.dart';

/// Motion helpers that share Logixa's motion presets and accessibility rules.
///
/// All widgets respect both the active [LxTokens] motion setting and the
/// platform's reduced-animation preference. They are intentionally opt-in.
abstract final class LxMotionEngine {
  /// Returns the selected preset with its durations scaled by [scale].
  static LxMotionSpec spec(LxMotionPreset preset, {double scale = 1}) {
    assert(scale >= 0, 'scale must be non-negative');
    final base = LxMotionSpec.fromPreset(preset);
    return LxMotionSpec(
      fast: _scale(base.fast, scale),
      normal: _scale(base.normal, scale),
      slow: _scale(base.slow, scale),
      curve: base.curve,
      emphasizedCurve: base.emphasizedCurve,
    );
  }

  /// Whether motion should run in the current widget context.
  ///
  /// Delegates to [LxMotionContext.lxMotionEnabled] so the token switch, the
  /// platform accessibility flag and the adaptive policy share one rule.
  static bool isEnabled(BuildContext context) => context.lxMotionEnabled;

  static Duration _scale(Duration duration, double scale) =>
      Duration(milliseconds: (duration.inMilliseconds * scale).round());
}

/// A fade/slide/scale entrance with deterministic index-based staggering.
///
/// Use inside a list or grid and pass each child's index. The delay is capped
/// to avoid long waits in large collections.
class LxStaggeredEntrance extends StatefulWidget {
  const LxStaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.preset = LxMotionPreset.elegant,
    this.duration,
    this.stagger = const Duration(milliseconds: 45),
    this.maxDelay = const Duration(milliseconds: 360),
    this.offset = const Offset(0, 0.08),
    this.scaleBegin = 0.98,
    this.curve,
  }) : assert(index >= 0, 'index must be non-negative'),
       assert(
         scaleBegin > 0 && scaleBegin <= 1,
         'scaleBegin must be between 0 and 1',
       );

  final Widget child;
  final int index;
  final LxMotionPreset preset;
  final Duration? duration;
  final Duration stagger;
  final Duration maxDelay;
  final Offset offset;
  final double scaleBegin;
  final Curve? curve;

  @override
  State<LxStaggeredEntrance> createState() => _LxStaggeredEntranceState();
}

class _LxStaggeredEntranceState extends State<LxStaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _position;
  late Animation<double> _scale;
  bool _motionEnabled = true;
  Timer? _startTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _configureAndStart();
  }

  @override
  void didUpdateWidget(covariant LxStaggeredEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index ||
        oldWidget.preset != widget.preset ||
        oldWidget.duration != widget.duration ||
        oldWidget.offset != widget.offset ||
        oldWidget.scaleBegin != widget.scaleBegin ||
        oldWidget.stagger != widget.stagger ||
        oldWidget.maxDelay != widget.maxDelay ||
        oldWidget.curve != widget.curve) {
      _configureAndStart();
    }
  }

  void _configureAndStart() {
    _startTimer?.cancel();
    _motionEnabled = LxMotionEngine.isEnabled(context);
    final spec = LxMotionEngine.spec(widget.preset);
    final duration = widget.duration ?? spec.normal;
    _controller.duration = _motionEnabled ? duration : Duration.zero;
    final curved = CurvedAnimation(
      parent: _controller,
      curve: widget.curve ?? spec.curve,
    );
    _opacity = curved;
    _position = Tween<Offset>(
      begin: widget.offset,
      end: Offset.zero,
    ).animate(curved);
    _scale = Tween<double>(begin: widget.scaleBegin, end: 1).animate(curved);

    if (!_motionEnabled) {
      _controller.value = 1;
      return;
    }
    _controller.value = 0;
    final delayMs = (widget.stagger.inMilliseconds * widget.index).clamp(
      0,
      widget.maxDelay.inMilliseconds,
    );
    _startTimer = Timer(Duration(milliseconds: delayMs), () {
      if (mounted && _motionEnabled) _controller.forward();
    });
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_motionEnabled) return widget.child;
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _position,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
  }
}

/// Animated gradient surface for hero areas, banners and empty states.
///
/// The animation is disabled automatically when reduced motion is requested.
class LxAnimatedGradient extends StatefulWidget {
  const LxAnimatedGradient({
    super.key,
    required this.child,
    required this.colors,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
    this.duration = const Duration(seconds: 5),
    this.borderRadius,
    this.padding,
    this.animate = true,
    this.reverse = true,
  });

  final Widget child;
  final List<Color> colors;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;
  final Duration duration;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool animate;
  final bool reverse;

  @override
  State<LxAnimatedGradient> createState() => _LxAnimatedGradientState();
}

class _LxAnimatedGradientState extends State<LxAnimatedGradient>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    if (widget.colors.length < 2) {
      throw ArgumentError.value(
        widget.colors,
        'colors',
        'At least two colors are required.',
      );
    }
    if (widget.duration <= Duration.zero) {
      throw ArgumentError.value(
        widget.duration,
        'duration',
        'Duration must be greater than zero.',
      );
    }
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant LxAnimatedGradient oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.animate != widget.animate ||
        oldWidget.colors != widget.colors ||
        oldWidget.duration != widget.duration) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.animate && LxMotionEngine.isEnabled(context)) {
      _controller.repeat(reverse: widget.reverse);
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canAnimate = widget.animate && LxMotionEngine.isEnabled(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final shift = canAnimate ? _controller.value : 0.0;
        final colors = <Color>[];
        for (var index = 0; index < widget.colors.length; index++) {
          final next = (index + 1) % widget.colors.length;
          colors.add(
            Color.lerp(
              widget.colors[index],
              widget.colors[next],
              shift * 0.28,
            )!,
          );
        }
        return Container(
          padding: widget.padding,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: widget.begin,
              end: widget.end,
              colors: colors,
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

/// A restrained breathing animation for status indicators and small accents.
class LxPulse extends StatefulWidget {
  const LxPulse({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1400),
    this.minScale = 0.96,
    this.maxScale = 1.04,
    this.minOpacity = 0.72,
    this.maxOpacity = 1,
    this.enabled = true,
  }) : assert(
         minScale > 0 && maxScale >= minScale,
         'minScale must be positive and <= maxScale',
       ),
       assert(
         minOpacity >= 0 && minOpacity <= 1,
         'minOpacity must be between 0 and 1',
       ),
       assert(
         maxOpacity >= minOpacity && maxOpacity <= 1,
         'maxOpacity must be between minOpacity and 1',
       );

  final Widget child;
  final Duration duration;
  final double minScale;
  final double maxScale;
  final double minOpacity;
  final double maxOpacity;
  final bool enabled;

  @override
  State<LxPulse> createState() => _LxPulseState();
}

class _LxPulseState extends State<LxPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    if (widget.duration <= Duration.zero) {
      throw ArgumentError.value(
        widget.duration,
        'duration',
        'Duration must be greater than zero.',
      );
    }
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant LxPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.duration != widget.duration) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.enabled && LxMotionEngine.isEnabled(context)) {
      _controller.repeat(reverse: true);
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && LxMotionEngine.isEnabled(context);
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = active ? _controller.value : 0.0;
        return Opacity(
          opacity:
              widget.minOpacity + (widget.maxOpacity - widget.minOpacity) * t,
          child: Transform.scale(
            scale: widget.minScale + (widget.maxScale - widget.minScale) * t,
            child: child,
          ),
        );
      },
    );
  }
}

/// Shared runtime guard for motion widgets whose `duration` must be positive.
///
/// The check lives outside the const constructor because `Duration` does not
/// support relational operators in constant expressions.
void _debugCheckDuration(Duration duration) {
  if (duration <= Duration.zero) {
    throw ArgumentError.value(
      duration,
      'duration',
      'duration must be greater than zero',
    );
  }
}

/// Sweeping light highlight used for loading states and premium surfaces.
///
/// The shimmer draws a soft diagonal light band across its child using a
/// `ShaderMask`, so any widget can be treated with the effect without changing
/// its layout. When motion is disabled the effect falls back to a static,
/// unmodified child.
class LxShimmer extends StatefulWidget {
  const LxShimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.duration = const Duration(milliseconds: 1400),
    this.angle = 0.35,
    this.enabled = true,
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration duration;

  /// Diagonal skew between the shimmer band and the horizontal axis (radians).
  final double angle;
  final bool enabled;

  @override
  State<LxShimmer> createState() => _LxShimmerState();
}

class _LxShimmerState extends State<LxShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _debugCheckDuration(widget.duration);
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant LxShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _debugCheckDuration(widget.duration);
      _controller.duration = widget.duration;
    }
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.duration != widget.duration) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.enabled && LxMotionEngine.isEnabled(context)) {
      _controller.repeat();
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && LxMotionEngine.isEnabled(context);
    if (!active) return widget.child;
    final scheme = Theme.of(context).colorScheme;
    final base = widget.baseColor ?? scheme.onSurface;
    final highlight = widget.highlightColor ?? scheme.surface;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        // Sweep the highlight from fully off-screen left to off-screen right.
        final travel = _controller.value * 3 - 1.5;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final skew = widget.angle * bounds.height;
            final tileWidth = bounds.width + skew * 2;
            final offset = tileWidth * travel;
            // Three stretched tiles keep the highlight at the exact same
            // size relative to the child while the band crosses it.
            return LinearGradient(
              colors: <Color>[
                base,
                base,
                highlight.withValues(alpha: 0.35),
                base,
                base,
              ],
              stops: const <double>[0, 0.45, 0.5, 0.55, 1],
              tileMode: TileMode.repeated,
            ).createShader(
              Rect.fromLTWH(
                bounds.left - skew + offset,
                bounds.top,
                tileWidth,
                bounds.height,
              ),
            );
          },
          child: child,
        );
      },
    );
  }
}

/// Morphs its child between states when [progress] changes.
///
/// [progress] is a normalized value from `0` to `1` describing an
/// intermediate state (for example a collapsed/expanded switch, or a
/// bottom-sheet drag position). The child is interpolated by scale, opacity
/// and corner radius using [LxMotionEngine] curves and automatically turns
/// into a plain cross-fade when motion is disabled.
class LxMorph extends StatefulWidget {
  const LxMorph({
    super.key,
    required this.child,
    this.progress = 0,
    this.preset = LxMotionPreset.elegant,
    this.duration,
    this.beginScale = 0.92,
    this.beginRadius = 28,
    this.curve,
  }) : assert(
         progress >= 0 && progress <= 1,
         'progress must be between 0 and 1',
       ),
       assert(
         beginScale > 0 && beginScale <= 1,
         'beginScale must be in (0, 1]',
       );

  final Widget child;
  final double progress;
  final LxMotionPreset preset;
  final Duration? duration;
  final double beginScale;
  final double beginRadius;
  final Curve? curve;

  @override
  State<LxMorph> createState() => _LxMorphState();
}

class _LxMorphState extends State<LxMorph> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)
      ..value = widget.progress.clamp(0.0, 1.0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final spec = LxMotionEngine.spec(widget.preset);
    _controller.duration = widget.duration ?? spec.normal;
  }

  @override
  void didUpdateWidget(covariant LxMorph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.preset != widget.preset ||
        oldWidget.duration != widget.duration) {
      final spec = LxMotionEngine.spec(widget.preset);
      _controller.duration = widget.duration ?? spec.normal;
    }
    if (oldWidget.progress != widget.progress) {
      final target = widget.progress.clamp(0.0, 1.0);
      if (LxMotionEngine.isEnabled(context)) {
        _controller.animateTo(target);
      } else {
        _controller.value = target;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spec = LxMotionEngine.spec(widget.preset);
    final curve = widget.curve ?? spec.emphasizedCurve;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = curve.transform(_controller.value.clamp(0.0, 1.0));
        final scale = widget.beginScale + (1 - widget.beginScale) * t;
        final radius = widget.beginRadius * (1 - t);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Deterministic particle burst for success, milestone and celebration moments.
///
/// The widget renders a short-lived overlay of painted particles above its
/// [child]. Pass a user-writable [controller] to replay from code without a
/// key change, and dispose it from the parent state.
class LxConfetti extends StatefulWidget {
  const LxConfetti({
    super.key,
    required this.child,
    this.controller,
    this.duration = const Duration(milliseconds: 1400),
    this.particleCount = 42,
    this.colors,
    this.origin = const Alignment(0.5, 0.4),
    this.spread = 1.0,
    this.enabled = true,
  }) : assert(particleCount > 0, 'particleCount must be greater than zero'),
       assert(spread > 0 && spread <= 2, 'spread must be in (0, 2]');

  final Widget child;
  final LxConfettiController? controller;
  final Duration duration;
  final int particleCount;
  final List<Color>? colors;
  final Alignment origin;
  final double spread;
  final bool enabled;

  @override
  State<LxConfetti> createState() => _LxConfettiState();
}

/// Imperative controller for [LxConfetti] to trigger bursts on demand.
class LxConfettiController {
  _LxConfettiState? _state;

  /// Start (or restart) a confetti burst.
  void burst() => _state?.play();

  /// Stop an active burst immediately and clear particles.
  void stop() => _state?.clear();

  /// Internal registration is a plain assignment by design; exposing a public
  /// setter would let callers point the controller at an external state.
  // ignore: use_setters_to_change_properties
  void _attach(_LxConfettiState state) => _state = state;
  void _detach(_LxConfettiState state) {
    if (_state == state) _state = null;
  }
}

class _LxConfettiState extends State<LxConfetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _debugCheckDuration(widget.duration);
    _controller = AnimationController(vsync: this, duration: widget.duration);
    widget.controller?._attach(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.enabled && LxMotionEngine.isEnabled(context)) {
      _controller.forward(from: 0);
    } else {
      _controller.value = 0;
    }
  }

  @override
  void didUpdateWidget(covariant LxConfetti oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
    }
    if (oldWidget.duration != widget.duration) {
      _debugCheckDuration(widget.duration);
      _controller.duration = widget.duration;
    }
    if (oldWidget.enabled != widget.enabled) {
      if (widget.enabled && LxMotionEngine.isEnabled(context)) {
        _controller.forward(from: 0);
      } else {
        _controller.value = 0;
      }
    }
  }

  void play() {
    if (!mounted) return;
    if (!widget.enabled || !LxMotionEngine.isEnabled(context)) return;
    _controller.forward(from: 0);
  }

  void clear() {
    if (!mounted) return;
    _controller.value = 0;
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fallbackColors = Theme.of(context).colorScheme;
    final colors =
        widget.colors ??
        <Color>[
          fallbackColors.primary,
          fallbackColors.secondary,
          fallbackColors.tertiary,
          fallbackColors.error,
        ];
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        widget.child,
        if (widget.enabled)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  if (_controller.value <= 0 || _controller.value >= 1) {
                    return const SizedBox.shrink();
                  }
                  return CustomPaint(
                    painter: _ConfettiPainter(
                      progress: _controller.value,
                      count: widget.particleCount,
                      colors: colors,
                      origin: widget.origin,
                      spread: widget.spread,
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.progress,
    required this.count,
    required this.colors,
    required this.origin,
    required this.spread,
  });

  final double progress;
  final int count;
  final List<Color> colors;
  final Alignment origin;
  final double spread;

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final fade = 1 - Curves.easeInQuad.transform(progress.clamp(0.0, 1.0));
    final center = origin.alongSize(size);
    final reach = size.shortestSide * 0.55 * spread;

    for (var i = 0; i < count; i++) {
      // Vertical strips animate at slightly different seeds so particles
      // never travel as a rigid blob.
      final seed = _Lcg(i * 7919 + 104729);
      final angle = seed.nextDouble() * math.pi * 2;
      final speed = 0.35 + seed.nextDouble() * 0.65;
      final gravity = 0.35 + seed.nextDouble() * 0.65;
      final distance = reach * speed * eased;
      final dx = math.cos(angle) * distance;
      final dy =
          math.sin(angle) * distance * 0.75 +
          size.height * 0.28 * gravity * eased * eased;
      final position = Offset(center.dx + dx, center.dy + dy);
      final rotation = (seed.nextDouble() * math.pi * 4) * progress;
      final particleSize = 6 + seed.nextDouble() * 6;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: fade)
        ..style = PaintingStyle.fill;

      canvas
        ..save()
        ..translate(position.dx, position.dy)
        ..rotate(rotation)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: particleSize,
              height: particleSize * 0.55,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.count != count ||
      oldDelegate.colors != colors ||
      oldDelegate.origin != origin ||
      oldDelegate.spread != spread;
}

/// Small deterministic linear congruential generator for paint-time seeds.
class _Lcg {
  _Lcg(int seed) : _state = seed & 0x7fffffff;

  int _state;

  double nextDouble() {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return _state / 0x7fffffff;
  }
}
