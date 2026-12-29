import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Tactile 3D Checkbox widget matching Logixa design system tokens.
class LxCheckbox extends StatefulWidget {
  const LxCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.activeColor,
    this.checkColor,
    this.size = 20,
    this.borderRadius = 6,
    this.enabled = true,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final bool tristate;
  final Color? activeColor;
  final Color? checkColor;
  final double size;
  final double borderRadius;
  final bool enabled;

  @override
  State<LxCheckbox> createState() => _LxCheckboxState();
}

class _LxCheckboxState extends State<LxCheckbox> {
  bool _hovered = false;

  void _handleTap() {
    if (!widget.enabled || widget.onChanged == null) return;
    final tokens = LxTokens.of(context);
    if (tokens.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    if (widget.tristate) {
      if (widget.value == null) {
        widget.onChanged!(false);
      } else if (widget.value ?? false) {
        widget.onChanged!(null);
      } else {
        widget.onChanged!(true);
      }
    } else {
      widget.onChanged!(!(widget.value ?? false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    final isChecked = widget.value ?? false;
    final isIndeterminate = widget.tristate && widget.value == null;
    final active = isChecked || isIndeterminate;

    final effectiveActiveColor = widget.activeColor ?? palette.primary;
    final effectiveCheckColor = widget.checkColor ?? Colors.white;

    final isEnabled = widget.enabled && widget.onChanged != null;

    return Semantics(
      checked: isChecked,
      mixed: isIndeterminate,
      enabled: isEnabled,
      onTap: isEnabled ? _handleTap : null,
      child: MouseRegion(
        cursor: isEnabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: _handleTap,
          child: AnimatedContainer(
            duration: context.lxMotionDuration(tokens.motionDuration),
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: active
                  ? (widget.enabled
                        ? effectiveActiveColor
                        : effectiveActiveColor.withValues(alpha: 0.5))
                  : (_hovered
                        ? palette.primary.withValues(alpha: 0.08)
                        : palette.surface),
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: Border.all(
                color: active
                    ? effectiveActiveColor
                    : (_hovered ? palette.primary : palette.border),
                width: active ? 1.8 : 1.5,
              ),
              boxShadow: active && tokens.enable3D
                  ? <BoxShadow>[
                      BoxShadow(
                        color: effectiveActiveColor.withValues(alpha: 0.35),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: Center(
              child: isIndeterminate
                  ? Container(
                      width: widget.size * 0.45,
                      height: 2.5,
                      decoration: BoxDecoration(
                        color: effectiveCheckColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    )
                  : (isChecked
                        ? Icon(
                            Icons.check_rounded,
                            size: widget.size * 0.75,
                            color: effectiveCheckColor,
                          )
                        : const SizedBox.shrink()),
            ),
          ),
        ),
      ),
    );
  }
}

/// Styled Checkbox Tile pairing [LxCheckbox] with title, subtitle, and icon.
class LxCheckboxListTile extends StatelessWidget {
  const LxCheckboxListTile({
    super.key,
    required this.value,
    required this.onChanged,
    required this.title,
    this.subtitle,
    this.secondary,
    this.tristate = false,
    this.activeColor,
    this.dense = false,
    this.enabled = true,
    this.padding,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final Widget title;
  final Widget? subtitle;
  final Widget? secondary;
  final bool tristate;
  final Color? activeColor;
  final bool dense;
  final bool enabled;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return InkWell(
      onTap: enabled && onChanged != null
          ? () {
              if (tristate) {
                if (value == null) {
                  onChanged!(false);
                } else if (value ?? false) {
                  onChanged!(null);
                } else {
                  onChanged!(true);
                }
              } else {
                onChanged!(!(value ?? false));
              }
            }
          : null,
      borderRadius: BorderRadius.circular(tokens.radius),
      child: Padding(
        padding:
            padding ??
            EdgeInsets.symmetric(horizontal: 12, vertical: dense ? 6 : 10),
        child: Row(
          children: <Widget>[
            LxCheckbox(
              value: value,
              onChanged: onChanged,
              tristate: tristate,
              activeColor: activeColor,
              enabled: enabled,
            ),
            const SizedBox(width: 12),
            if (secondary != null) ...<Widget>[
              secondary!,
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  DefaultTextStyle(
                    style: tokens.body.copyWith(
                      color: enabled ? palette.textPrimary : palette.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                    child: title,
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 2),
                    DefaultTextStyle(
                      style: tokens.caption.copyWith(color: palette.textMuted),
                      child: subtitle!,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
