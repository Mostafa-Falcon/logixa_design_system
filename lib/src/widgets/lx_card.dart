import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Surface card with directional top light rim, layered 3D shadows, tactile
/// press depth, and optional subtle 3D perspective tilt on hover.
class LxCard extends StatefulWidget {
  const LxCard({
    super.key,
    required this.child,
    this.padding,
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.semanticLabel,
    this.accentColor,
    this.hoverElevation = true,
    this.tiltOnHover = false,
    this.style,
    this.borderRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;

  /// Accessible name announced for a tappable card. When omitted the card is
  /// still flagged as a button and its child text is read instead.
  final String? semanticLabel;
  final Color? accentColor;
  final bool hoverElevation;
  final bool tiltOnHover;
  final LxSurfaceStyle? style;
  final double? borderRadius;

  @override
  State<LxCard> createState() => _LxCardState();
}

class _LxCardState extends State<LxCard> {
  bool _hovered = false;
  bool _pressed = false;
  Offset _pointerNormalized = Offset.zero;

  void _updatePointer(PointerEvent event, Size size) {
    if (!widget.tiltOnHover || size.width <= 0 || size.height <= 0) return;
    final nx = ((event.localPosition.dx / size.width) - 0.5) * 2;
    final ny = ((event.localPosition.dy / size.height) - 0.5) * 2;
    setState(() {
      _pointerNormalized = Offset(nx.clamp(-1.0, 1.0), ny.clamp(-1.0, 1.0));
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final effectiveStyle = widget.style ?? tokens.surfaceStyle;
    final canHover = widget.onTap != null || widget.hoverElevation;
    final effectivePadding =
        widget.padding ?? EdgeInsets.all(tokens.cardPadding);
    final radius = widget.borderRadius ?? (tokens.radius + 2);

    final use3D =
        tokens.enable3D &&
        (effectiveStyle == LxSurfaceStyle.elevated3D ||
            effectiveStyle == LxSurfaceStyle.glass);

    final List<BoxShadow> shadows;
    if (!use3D) {
      shadows = const <BoxShadow>[];
    } else if (_pressed && widget.onTap != null) {
      shadows = tokens.pressedShadows;
    } else if (_hovered) {
      shadows = tokens.cardHoverShadows;
    } else {
      shadows = tokens.cardShadows;
    }

    final transform = Matrix4.identity();
    if (use3D) {
      if (_pressed && widget.onTap != null) {
        transform
          ..translateByDouble(0, 1, 0, 1)
          ..scaleByDouble(0.992, 0.992, 1, 1);
      } else if (_hovered) {
        transform.translateByDouble(0, -2.5, 0, 1);
        if (widget.tiltOnHover) {
          transform
            ..setEntry(3, 2, 0.0009)
            ..rotateX(-_pointerNormalized.dy * 0.035)
            ..rotateY(_pointerNormalized.dx * 0.035);
        }
      }
    }

    final decoration = switch (effectiveStyle) {
      LxSurfaceStyle.elevated3D => BoxDecoration(
        gradient: palette.surface3DGradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: _hovered
              ? palette.primary.withValues(alpha: 0.48)
              : palette.border,
        ),
        boxShadow: shadows,
      ),
      LxSurfaceStyle.soft => BoxDecoration(
        color: palette.effectiveSurfaceSubtle,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: _hovered
              ? palette.primary.withValues(alpha: 0.35)
              : palette.border.withValues(alpha: 0.7),
        ),
      ),
      LxSurfaceStyle.outlined => BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: _hovered ? palette.primary : palette.border),
      ),
      LxSurfaceStyle.glass => BoxDecoration(
        color: palette.glassColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: _hovered
              ? palette.accent.withValues(alpha: 0.55)
              : palette.rimLightColor,
        ),
        boxShadow: shadows,
      ),
    };

    final card = AnimatedContainer(
      duration: context.lxMotionDuration(tokens.motionDuration),
      curve: tokens.motionCurve,
      margin: widget.margin,
      decoration: decoration,
      transformAlignment: Alignment.center,
      transform: transform,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: <Widget>[
            if (use3D && tokens.enableHighlight)
              Positioned(
                top: 0,
                right: 0,
                left: 0,
                child: Container(
                  height: 1.5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        Colors.transparent,
                        (widget.accentColor ?? palette.effectiveHighlight)
                            .withValues(
                              alpha: widget.accentColor != null ? 0.78 : 0.9,
                            ),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            Padding(padding: effectivePadding, child: widget.child),
          ],
        ),
      ),
    );

    if (!canHover && !widget.tiltOnHover) return card;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final interactive = MouseRegion(
          cursor: widget.onTap != null
              ? SystemMouseCursors.click
              : MouseCursor.defer,
          onEnter: (_) => setState(() => _hovered = true),
          onHover: (event) => _updatePointer(event, context.size ?? Size.zero),
          onExit: (_) => setState(() {
            _hovered = false;
            _pointerNormalized = Offset.zero;
          }),
          child: GestureDetector(
            onTap: widget.onTap != null
                ? () {
                    if (tokens.enableHaptics) {
                      HapticFeedback.selectionClick();
                    }
                    widget.onTap?.call();
                  }
                : null,
            onTapDown: widget.onTap != null
                ? (_) => setState(() => _pressed = true)
                : null,
            onTapUp: widget.onTap != null
                ? (_) => setState(() => _pressed = false)
                : null,
            onTapCancel: widget.onTap != null
                ? () => setState(() => _pressed = false)
                : null,
            child: card,
          ),
        );

        // A tappable card is a button; its content keeps its own semantics
        // (text, badges, child buttons) so the container only advertises
        // itself as actionable without swallowing nested labels.
        if (widget.onTap == null) return interactive;
        return Semantics(
          button: true,
          label: widget.semanticLabel,
          child: interactive,
        );
      },
    );
  }
}
