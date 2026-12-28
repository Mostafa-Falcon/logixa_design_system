import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Named motion personalities for consistent animation across an application.
enum LxMotionPreset {
  minimal,
  elegant,
  smooth,
  bouncy,
  playful,
  cinematic,
  luxury,
}

/// Direction in which `LxStaggeredSequence` enters its children.
enum LxStaggerAxis { vertical, horizontal }

/// Reusable motion timings and curves for a selected visual personality.
@immutable
class LxMotionSpec {
  const LxMotionSpec({
    required this.fast,
    required this.normal,
    required this.slow,
    required this.curve,
    required this.emphasizedCurve,
  });

  factory LxMotionSpec.fromPreset(LxMotionPreset preset) => switch (preset) {
    LxMotionPreset.minimal => const LxMotionSpec(
      fast: Duration(milliseconds: 90),
      normal: Duration(milliseconds: 150),
      slow: Duration(milliseconds: 220),
      curve: Curves.easeOut,
      emphasizedCurve: Curves.easeInOut,
    ),
    LxMotionPreset.elegant => const LxMotionSpec(
      fast: Duration(milliseconds: 140),
      normal: Duration(milliseconds: 260),
      slow: Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      emphasizedCurve: Curves.easeInOutCubic,
    ),
    LxMotionPreset.smooth => const LxMotionSpec(
      fast: Duration(milliseconds: 120),
      normal: Duration(milliseconds: 220),
      slow: Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      emphasizedCurve: Curves.easeInOutCubic,
    ),
    LxMotionPreset.bouncy => const LxMotionSpec(
      fast: Duration(milliseconds: 180),
      normal: Duration(milliseconds: 360),
      slow: Duration(milliseconds: 520),
      curve: Curves.easeOutBack,
      emphasizedCurve: Curves.elasticOut,
    ),
    LxMotionPreset.playful => const LxMotionSpec(
      fast: Duration(milliseconds: 160),
      normal: Duration(milliseconds: 320),
      slow: Duration(milliseconds: 480),
      curve: Curves.easeOutBack,
      emphasizedCurve: Curves.elasticOut,
    ),
    LxMotionPreset.cinematic => const LxMotionSpec(
      fast: Duration(milliseconds: 200),
      normal: Duration(milliseconds: 420),
      slow: Duration(milliseconds: 680),
      curve: Curves.easeOutCubic,
      emphasizedCurve: Curves.easeInOutCubic,
    ),
    // Slow, long-fading curves for premium and high-end product surfaces.
    LxMotionPreset.luxury => const LxMotionSpec(
      fast: Duration(milliseconds: 220),
      normal: Duration(milliseconds: 520),
      slow: Duration(milliseconds: 900),
      curve: Curves.easeOutQuart,
      emphasizedCurve: Curves.easeInOutQuint,
    ),
  };

  /// Motion specs for every preset, ordered to match enum declaration.
  static Map<LxMotionPreset, LxMotionSpec> get presets =>
      <LxMotionPreset, LxMotionSpec>{
        for (final preset in LxMotionPreset.values)
          preset: LxMotionSpec.fromPreset(preset),
      };

  final Duration fast;
  final Duration normal;
  final Duration slow;
  final Curve curve;
  final Curve emphasizedCurve;
}

/// Animated child switcher that applies the selected Logixa motion personality.
/// Give changing children stable, distinct keys so outgoing and incoming states
/// can be animated independently.
class LxMotionSwitcher extends StatelessWidget {
  const LxMotionSwitcher({
    super.key,
    required this.child,
    this.preset = LxMotionPreset.elegant,
    this.duration,
    this.scaleBegin = 0.96,
  }) : assert(
         scaleBegin > 0 && scaleBegin <= 1,
         'scaleBegin must be between 0 and 1',
       );

  final Widget child;
  final LxMotionPreset preset;
  final Duration? duration;
  final double scaleBegin;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final spec = LxMotionSpec.fromPreset(preset);
    final reduceMotion =
        !tokens.effectiveMotionEnabled ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : (duration ?? spec.normal),
      switchInCurve: spec.curve,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final scale = Tween<double>(begin: scaleBegin, end: 1).animate(
          CurvedAnimation(parent: animation, curve: spec.emphasizedCurve),
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: scale, child: child),
        );
      },
      child: child,
    );
  }
}

/// Softly elevated surface with optional pointer-reactive perspective.
/// This is a UI transform effect, not a general-purpose 3D scene renderer.
class LxTiltSurface extends StatefulWidget {
  const LxTiltSurface({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.backgroundColor,
    this.highlightColor,
    this.shadowColor,
    this.maxTilt = 0.045,
    this.depth = 900,
    this.elevation = 18,
    this.enabled = true,
    this.duration = const Duration(milliseconds: 180),
    this.clipBehavior = Clip.antiAlias,
  }) : assert(
         maxTilt >= 0 && maxTilt <= 0.15,
         'maxTilt must be between 0 and 0.15',
       ),
       assert(depth > 0, 'depth must be greater than 0');

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Color? backgroundColor;
  final Color? highlightColor;
  final Color? shadowColor;
  final double maxTilt;
  final double depth;
  final double elevation;
  final bool enabled;
  final Duration duration;
  final Clip clipBehavior;

  @override
  State<LxTiltSurface> createState() => _LxTiltSurfaceState();
}

class _LxTiltSurfaceState extends State<LxTiltSurface> {
  final GlobalKey _surfaceKey = GlobalKey();
  Offset _tilt = Offset.zero;
  Alignment _lightAlignment = Alignment.topLeft;

  void _updateTilt(Offset position, Size fallbackSize) {
    if (!widget.enabled) return;
    // Read the laid-out size so cards inside scroll views also tilt correctly
    // when their incoming height constraint is unbounded.
    final renderObject = _surfaceKey.currentContext?.findRenderObject();
    final size = renderObject is RenderBox ? renderObject.size : fallbackSize;
    if (size.isEmpty) return;
    final dx = ((position.dx / size.width - 0.5) * 2).clamp(-1.0, 1.0);
    final dy = ((position.dy / size.height - 0.5) * 2).clamp(-1.0, 1.0);
    setState(() {
      _tilt = Offset(-dy * widget.maxTilt, dx * widget.maxTilt);
      _lightAlignment = Alignment(dx, dy);
    });
  }

  void _resetTilt() {
    if (_tilt == Offset.zero && _lightAlignment == Alignment.topLeft) return;
    setState(() {
      _tilt = Offset.zero;
      _lightAlignment = Alignment.topLeft;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final reduceMotion =
        !tokens.effectiveMotionEnabled ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final duration = reduceMotion ? Duration.zero : widget.duration;
    final theme = Theme.of(context);
    final background = widget.backgroundColor ?? theme.colorScheme.surface;
    final shadow = widget.shadowColor ?? theme.shadowColor;
    final highlight = widget.highlightColor ?? theme.colorScheme.primary;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final transform = Matrix4.identity()
          ..setEntry(3, 2, 1 / widget.depth)
          ..rotateX(_tilt.dx)
          ..rotateY(_tilt.dy);

        return MouseRegion(
          onHover: (event) => _updateTilt(event.localPosition, size),
          onExit: (_) => _resetTilt(),
          child: Listener(
            // Observe touch movement without winning the gesture arena, so
            // nested scroll views and controls remain fully interactive.
            onPointerMove: (event) {
              if (event.kind == PointerDeviceKind.touch) {
                _updateTilt(event.localPosition, size);
              }
            },
            onPointerUp: (event) {
              if (event.kind == PointerDeviceKind.touch) _resetTilt();
            },
            onPointerCancel: (_) => _resetTilt(),
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: widget.onTap,
              child: AnimatedContainer(
                key: _surfaceKey,
                duration: duration,
                curve: Curves.easeOutCubic,
                transform: transform,
                transformAlignment: Alignment.center,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: widget.borderRadius,
                  border: Border.all(
                    color: Color.lerp(background, highlight, 0.12)!,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(background, Colors.white, 0.035)!,
                      background,
                      Color.lerp(background, shadow, 0.035)!,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: shadow.withValues(alpha: 0.10),
                      blurRadius: widget.elevation * 1.8,
                      offset: Offset(0, widget.elevation * 0.55),
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.35),
                      blurRadius: 1,
                      offset: const Offset(-1, -1),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: widget.borderRadius,
                  clipBehavior: widget.clipBehavior,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedContainer(
                            duration: duration,
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: _lightAlignment,
                                radius: 1.15,
                                colors: [
                                  highlight.withValues(alpha: 0.10),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(padding: widget.padding, child: widget.child),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Frosted-glass panel with configurable blur and subtle edge highlight.
class LxGlassSurface extends StatelessWidget {
  const LxGlassSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.tintColor,
    this.tintOpacity = 0.72,
    this.blur = 14,
    this.borderColor,
    this.shadowColor,
    this.clipBehavior = Clip.antiAlias,
  }) : assert(
         tintOpacity >= 0 && tintOpacity <= 1,
         'tintOpacity must be between 0 and 1',
       ),
       assert(blur >= 0, 'blur must be non-negative');

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Color? tintColor;
  final double tintOpacity;
  final double blur;
  final Color? borderColor;
  final Color? shadowColor;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = tintColor ?? theme.colorScheme.surface;
    final edge = borderColor ?? theme.colorScheme.outlineVariant;
    final shadow = shadowColor ?? theme.shadowColor;
    return ClipRRect(
      borderRadius: borderRadius,
      clipBehavior: clipBehavior,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint.withValues(alpha: tintOpacity),
            borderRadius: borderRadius,
            border: Border.all(color: edge.withValues(alpha: 0.55)),
            boxShadow: [
              BoxShadow(
                color: shadow.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.12),
                Colors.transparent,
              ],
            ),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Adds a static luminous accent around a component.
class LxGlow extends StatelessWidget {
  const LxGlow({
    super.key,
    required this.child,
    this.color,
    this.blurRadius = 22,
    this.spreadRadius = 1,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.enabled = true,
  }) : assert(blurRadius >= 0, 'blurRadius must be non-negative'),
       assert(spreadRadius >= 0, 'spreadRadius must be non-negative');

  final Widget child;
  final Color? color;
  final double blurRadius;
  final double spreadRadius;
  final BorderRadius borderRadius;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final glowColor = color ?? Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: glowColor.withValues(alpha: 0.28),
                  blurRadius: blurRadius,
                  spreadRadius: spreadRadius,
                ),
              ]
            : const [],
      ),
      child: child,
    );
  }
}
