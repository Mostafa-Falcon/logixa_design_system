import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_motion_engine.dart';
import 'package:logixa_design_system/src/widgets/lx_visual_effects.dart';

/// Transition styles supported by [LxPageRoute].
enum LxPageTransition {
  fade,
  slideUp,
  slideHorizontal,
  scale,
  fadeThrough,
  backdrop,
  pageRotation,
}

/// A reusable route with Logixa motion timings and reduced-motion support.
///
/// The route uses Flutter's standard navigation lifecycle and can be pushed
/// with `Navigator.of(context).push(LxPageRoute(builder: (_) => const Page()))`.
class LxPageRoute<T> extends PageRouteBuilder<T> {
  LxPageRoute({
    required WidgetBuilder builder,
    super.settings,
    LxPageTransition transition = LxPageTransition.fadeThrough,
    Duration duration = const Duration(milliseconds: 320),
    Duration reverseDuration = const Duration(milliseconds: 240),
    Curve curve = Curves.easeOutCubic,
    super.maintainState = true,
    super.fullscreenDialog = false,
  }) : super(
         transitionDuration: duration,
         reverseTransitionDuration: reverseDuration,
         pageBuilder: (context, animation, secondaryAnimation) =>
             builder(context),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           if (!LxMotionEngine.isEnabled(context)) return child;
           final curved = CurvedAnimation(parent: animation, curve: curve);
           switch (transition) {
             case LxPageTransition.fade:
               return FadeTransition(opacity: curved, child: child);
             case LxPageTransition.slideUp:
               return SlideTransition(
                 position: Tween(
                   begin: const Offset(0, .06),
                   end: Offset.zero,
                 ).animate(curved),
                 child: FadeTransition(opacity: curved, child: child),
               );
             case LxPageTransition.slideHorizontal:
               final rtl = Directionality.of(context) == TextDirection.rtl;
               return SlideTransition(
                 position: Tween(
                   begin: Offset(rtl ? -.08 : .08, 0),
                   end: Offset.zero,
                 ).animate(curved),
                 child: FadeTransition(opacity: curved, child: child),
               );
             case LxPageTransition.scale:
               return FadeTransition(
                 opacity: curved,
                 child: ScaleTransition(
                   scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
                   child: child,
                 ),
               );
             case LxPageTransition.fadeThrough:
               return FadeTransition(
                 opacity: curved,
                 child: SlideTransition(
                   position: Tween(
                     begin: const Offset(0, .025),
                     end: Offset.zero,
                   ).animate(curved),
                   child: child,
                 ),
               );
             case LxPageTransition.backdrop:
               // Dialog-style transition: the page scales in slightly while
               // an opaque scrim fades beneath it. The scrim is part of the
               // page surface, so it never blocks interaction after settling.
               return FadeTransition(
                 opacity: curved,
                 child: ScaleTransition(
                   scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
                   child: DecoratedBox(
                     decoration: BoxDecoration(
                       color: Theme.of(context).colorScheme.scrim
                           .withValues(alpha: 0.28),
                     ),
                     child: child,
                   ),
                 ),
               );
             case LxPageTransition.pageRotation:
               // Subtle 2.5D page turn with perspective around the leading edge.
               final turning = Tween<double>(
                 begin: 0.12,
                 end: 0,
               ).animate(curved);
               return FadeTransition(
                 opacity: curved,
                 child: AnimatedBuilder(
                   animation: turning,
                   child: child,
                   builder: (context, page) {
                     final rtl =
                         Directionality.of(context) == TextDirection.rtl;
                     final transform = Matrix4.identity()
                       ..setEntry(3, 2, 0.0012)
                       ..rotateY(rtl ? turning.value : -turning.value);
                     return Transform(
                       alignment: Alignment.center,
                       transform: transform,
                       child: page,
                     );
                   },
                 ),
               );
           }
         },
       );
}

/// Reveals its child once it enters the visible portion of the nearest
/// scrollable viewport. No external visibility package is required.
///
/// Place this widget inside a `ListView`, `SingleChildScrollView`, or another
/// scrollable. It becomes static when reduced motion is enabled.
class LxScrollReveal extends StatefulWidget {
  const LxScrollReveal({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 420),
    this.curve = Curves.easeOutCubic,
    this.direction = AxisDirection.down,
    this.offset = 22,
    this.threshold = .12,
    this.once = true,
  }) : assert(offset >= 0, 'offset must be non-negative'),
       assert(
         threshold >= 0 && threshold <= 1,
         'threshold must be between 0 and 1',
       );

  final Widget child;
  final Duration duration;
  final Curve curve;
  final AxisDirection direction;
  final double offset;
  final double threshold;
  final bool once;

  @override
  State<LxScrollReveal> createState() => _LxScrollRevealState();
}

class _LxScrollRevealState extends State<LxScrollReveal>
    with SingleTickerProviderStateMixin {
  final GlobalKey _childKey = GlobalKey();
  late final AnimationController _controller;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!LxMotionEngine.isEnabled(context)) {
      _revealed = true;
      _controller.value = 1;
    } else {
      _controller.duration = widget.duration;
    }
  }

  @override
  void didUpdateWidget(covariant LxScrollReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = context.lxMotionDuration(widget.duration);
    }
    if (oldWidget.once != widget.once) _checkVisibility();
  }

  void _checkVisibility() {
    if (!mounted || (_revealed && widget.once)) return;
    if (!LxMotionEngine.isEnabled(context)) {
      _reveal();
      return;
    }
    final childObject = _childKey.currentContext?.findRenderObject();
    final scrollable = Scrollable.maybeOf(context);
    final viewportObject = scrollable?.context.findRenderObject();
    if (childObject is! RenderBox ||
        viewportObject is! RenderBox ||
        !childObject.hasSize ||
        !viewportObject.hasSize) {
      return;
    }
    final childOrigin = childObject.localToGlobal(Offset.zero);
    final viewportOrigin = viewportObject.localToGlobal(Offset.zero);
    final horizontal =
        widget.direction == AxisDirection.left ||
        widget.direction == AxisDirection.right;
    final childStart = horizontal ? childOrigin.dx : childOrigin.dy;
    final childExtent = horizontal
        ? childObject.size.width
        : childObject.size.height;
    final viewportStart = horizontal ? viewportOrigin.dx : viewportOrigin.dy;
    final viewportExtent = horizontal
        ? viewportObject.size.width
        : viewportObject.size.height;
    final overlap =
        (childStart + childExtent < viewportStart + viewportExtent
            ? childStart + childExtent
            : viewportStart + viewportExtent) -
        (childStart > viewportStart ? childStart : viewportStart);
    final ratio = childExtent <= 0
        ? 0.0
        : (overlap / childExtent).clamp(0.0, 1.0);
    final visible = ratio >= widget.threshold;
    if (visible) {
      _reveal();
    } else if (!widget.once) {
      _controller.reverse();
      _revealed = false;
    }
  }

  void _reveal() {
    if (!mounted) return;
    _revealed = true;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth == 0) _checkVisibility();
        return false;
      },
      child: AnimatedBuilder(
        animation: _controller,
        child: KeyedSubtree(key: _childKey, child: widget.child),
        builder: (context, child) {
          final progress = widget.curve.transform(_controller.value);
          final distance = widget.offset * (1 - progress);
          final offset = switch (widget.direction) {
            AxisDirection.up => Offset(0, -distance),
            AxisDirection.down => Offset(0, distance),
            AxisDirection.left => Offset(-distance, 0),
            AxisDirection.right => Offset(distance, 0),
          };
          return Opacity(
            opacity: progress,
            child: Transform.translate(offset: offset, child: child),
          );
        },
      ),
    );
  }
}

/// Applies capped entrance staggering to a list of children.
class LxStaggeredSequence extends StatelessWidget {
  const LxStaggeredSequence({
    super.key,
    required this.children,
    this.stagger = const Duration(milliseconds: 55),
    this.maxDelay = const Duration(milliseconds: 440),
    this.preset = LxMotionPreset.elegant,
    this.duration,
    this.axis = Axis.vertical,
    this.direction = LxStaggerAxis.vertical,
    this.mainAxisSize = MainAxisSize.min,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.runSpacing = 0,
    this.spacing = 8,
  });

  final List<Widget> children;
  final Duration stagger;
  final Duration maxDelay;
  final LxMotionPreset preset;
  final Duration? duration;

  /// Legacy flex axis used when [direction] is [LxStaggerAxis.vertical].
  /// Kept for backward compatibility with earlier call sites.
  final Axis axis;
  final LxStaggerAxis direction;
  final MainAxisSize mainAxisSize;
  final CrossAxisAlignment crossAxisAlignment;

  /// Vertical gap between wrapped rows when [direction] is horizontal.
  final double runSpacing;

  /// Horizontal gap between items when [direction] is horizontal.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final animated = <Widget>[
      for (var index = 0; index < children.length; index++)
        LxStaggeredEntrance(
          key: ValueKey('lx-stagger-$index'),
          index: index,
          stagger: stagger,
          maxDelay: maxDelay,
          preset: preset,
          duration: duration,
          child: children[index],
        ),
    ];
    if (direction == LxStaggerAxis.horizontal) {
      // Wrap keeps cards and chips responsive when horizontal sequences
      // are placed inside constrained viewports.
      return Wrap(
        spacing: spacing,
        runSpacing: runSpacing,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: animated,
      );
    }
    return Flex(
      direction: axis,
      mainAxisSize: mainAxisSize,
      crossAxisAlignment: crossAxisAlignment,
      children: animated,
    );
  }
}
