import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Visual style of an [LxButton].
enum LxButtonVariant { primary, secondary, tonal, outline, ghost, danger }

/// Size preset for an [LxButton].
enum LxButtonSize { small, medium, large }

/// Tactile 3D brand button with top specular rim light, layered depth shadow,
/// hover lift, press-down animation, and built-in loading indicator.
class LxButton extends StatefulWidget {
  const LxButton({
    super.key,
    required this.label,
    this.icon,
    this.trailingIcon,
    this.onPressed,
    this.variant = LxButtonVariant.primary,
    this.size = LxButtonSize.medium,
    this.expanded = false,
    this.loading = false,
    this.height,
  });

  final String label;
  final IconData? icon;
  final IconData? trailingIcon;
  final VoidCallback? onPressed;
  final LxButtonVariant variant;
  final LxButtonSize size;
  final bool expanded;
  final bool loading;
  final double? height;

  @override
  State<LxButton> createState() => _LxButtonState();
}

class _LxButtonState extends State<LxButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final enabled = widget.onPressed != null && !widget.loading;

    final effectiveHeight =
        widget.height ??
        switch (widget.size) {
          LxButtonSize.small => 36.0,
          LxButtonSize.medium => 46.0,
          LxButtonSize.large => 52.0,
        };
    final horizontalPad = switch (widget.size) {
      LxButtonSize.small => 14.0,
      LxButtonSize.medium => 20.0,
      LxButtonSize.large => 24.0,
    };
    final iconSize = switch (widget.size) {
      LxButtonSize.small => 16.0,
      LxButtonSize.medium => 18.0,
      LxButtonSize.large => 20.0,
    };

    final isPrimary = widget.variant == LxButtonVariant.primary;
    final isDanger = widget.variant == LxButtonVariant.danger;
    final isTonal = widget.variant == LxButtonVariant.tonal;
    final isSecondary = widget.variant == LxButtonVariant.secondary;
    final isOutline = widget.variant == LxButtonVariant.outline;

    final foreground = switch (widget.variant) {
      LxButtonVariant.primary => palette.onPrimary,
      LxButtonVariant.danger => palette.onDanger,
      LxButtonVariant.tonal => palette.primary,
      LxButtonVariant.secondary => palette.textPrimary,
      LxButtonVariant.outline => palette.primary,
      LxButtonVariant.ghost => palette.primary,
    };

    final effectiveForeground = enabled
        ? foreground
        : foreground.withValues(alpha: 0.45);

    final shadows = !enabled || !tokens.enable3D
        ? const <BoxShadow>[]
        : _pressed
        ? tokens.pressedShadows
        : (isPrimary || isDanger)
        ? (_hovered ? tokens.cardHoverShadows : tokens.elevatedShadows)
        : (isSecondary && _hovered ? tokens.cardShadows : const <BoxShadow>[]);

    final transform = Matrix4.identity();
    if (enabled && tokens.enable3D) {
      if (_pressed) {
        transform
          ..translateByDouble(0, 1.5, 0, 1)
          ..scaleByDouble(0.975, 0.975, 1, 1);
      } else if (_hovered) {
        transform.translateByDouble(0, -1, 0, 1);
      }
    }

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() {
          _hovered = false;
          _pressed = false;
        }),
        child: GestureDetector(
          onTap: enabled
              ? () {
                  if (tokens.enableHaptics) {
                    HapticFeedback.lightImpact();
                  }
                  widget.onPressed?.call();
                }
              : null,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          child: AnimatedOpacity(
            duration: context.lxMotionDuration(tokens.motionDuration),
            opacity: enabled || widget.loading ? 1.0 : 0.55,
            child: AnimatedContainer(
              duration: context.lxMotionDuration(tokens.motionDuration),
              curve: tokens.motionCurve,
              height: effectiveHeight,
              width: widget.expanded ? double.infinity : null,
              transformAlignment: Alignment.center,
              transform: transform,
              decoration: BoxDecoration(
                gradient: isPrimary
                    ? palette.primaryGradient
                    : isDanger
                    ? palette.dangerGradient
                    : null,
                color: isTonal
                    ? palette.primary.withValues(alpha: _hovered ? 0.16 : 0.11)
                    : isSecondary
                    ? (_hovered
                          ? palette.effectiveSurfaceElevated
                          : palette.surface)
                    : widget.variant == LxButtonVariant.ghost && _hovered
                    ? palette.primary.withValues(alpha: 0.08)
                    : null,
                borderRadius: BorderRadius.circular(12),
                border: (isPrimary || isDanger) && tokens.enable3D
                    ? Border.all(color: Colors.white.withValues(alpha: 0.24))
                    : isSecondary
                    ? Border.all(
                        color: _hovered
                            ? palette.primary.withValues(alpha: 0.45)
                            : palette.border,
                      )
                    : isOutline
                    ? Border.all(color: palette.primary.withValues(alpha: 0.65))
                    : null,
                boxShadow: shadows,
              ),
              padding: EdgeInsets.symmetric(horizontal: horizontalPad),
              alignment: widget.expanded ? Alignment.center : null,
              child: widget.loading
                  ? SizedBox(
                      width: iconSize,
                      height: iconSize,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.3,
                        color: effectiveForeground,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        if (widget.icon != null) ...<Widget>[
                          Icon(
                            widget.icon,
                            color: effectiveForeground,
                            size: iconSize,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            widget.label,
                            overflow: TextOverflow.ellipsis,
                            style:
                                (isPrimary || isDanger
                                        ? tokens.button
                                        : tokens.label)
                                    .copyWith(
                                      color: effectiveForeground,
                                      fontSize:
                                          widget.size == LxButtonSize.small
                                          ? 12.5
                                          : 14,
                                    ),
                          ),
                        ),
                        if (widget.trailingIcon != null) ...<Widget>[
                          const SizedBox(width: 8),
                          Icon(
                            widget.trailingIcon,
                            color: effectiveForeground,
                            size: iconSize,
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact 3D icon button for toolbars, table rows, and mobile action bars.
class LxIconButton extends StatefulWidget {
  const LxIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.color,
    this.size = 40,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;
  final double size;
  final bool filled;

  @override
  State<LxIconButton> createState() => _LxIconButtonState();
}

class _LxIconButtonState extends State<LxIconButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final tint = widget.color ?? palette.primary;
    final enabled = widget.onPressed != null;

    final button = Semantics(
      button: true,
      enabled: enabled,
      label: widget.tooltip,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() {
          _hovered = false;
          _pressed = false;
        }),
        child: GestureDetector(
          onTap: enabled
              ? () {
                  if (tokens.enableHaptics) {
                    HapticFeedback.selectionClick();
                  }
                  widget.onPressed?.call();
                }
              : null,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          child: AnimatedContainer(
            duration: context.lxMotionDuration(tokens.motionDuration),
            width: widget.size,
            height: widget.size,
            transformAlignment: Alignment.center,
            transform: _pressed
                ? (Matrix4.identity()..scaleByDouble(0.93, 0.93, 1, 1))
                : Matrix4.identity(),
            decoration: BoxDecoration(
              gradient: widget.filled ? palette.cardGradient : null,
              color: widget.filled
                  ? null
                  : (_hovered
                        ? tint.withValues(alpha: 0.1)
                        : Colors.transparent),
              borderRadius: BorderRadius.circular(11),
              border: widget.filled || _hovered
                  ? Border.all(
                      color: _hovered
                          ? tint.withValues(alpha: 0.4)
                          : palette.border,
                    )
                  : null,
              boxShadow: widget.filled && tokens.enable3D
                  ? (_hovered ? tokens.cardShadows : tokens.pressedShadows)
                  : const <BoxShadow>[],
            ),
            child: Icon(
              widget.icon,
              size: widget.size * 0.48,
              color: enabled
                  ? (_hovered ? tint : palette.textSecondary)
                  : palette.textMuted,
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null && widget.tooltip!.isNotEmpty) {
      return Tooltip(message: widget.tooltip, child: button);
    }
    return button;
  }
}
