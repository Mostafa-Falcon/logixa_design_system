import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Tactile 3D toggle switch aligned with [LxTokens].
class LxSwitch extends StatelessWidget {
  const LxSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final active = enabled && onChanged != null;

    return Semantics(
      toggled: value,
      enabled: active,
      onTap: active
          ? () {
              if (tokens.enableHaptics) {
                HapticFeedback.selectionClick();
              }
              onChanged!(!value);
            }
          : null,
      child: MouseRegion(
        cursor: active ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          onTap: active
              ? () {
                  if (tokens.enableHaptics) {
                    HapticFeedback.selectionClick();
                  }
                  onChanged!(!value);
                }
              : null,
          child: AnimatedOpacity(
            duration: context.lxMotionDuration(tokens.motionDuration),
            opacity: active ? 1 : 0.5,
            child: AnimatedContainer(
              duration: context.lxMotionDuration(tokens.motionDuration),
              curve: tokens.motionCurve,
              width: 50,
              height: 28,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                gradient: value ? palette.primaryGradient : null,
                color: value ? null : palette.effectiveSurfaceSubtle,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: value ? Colors.transparent : palette.border,
                ),
                boxShadow: value && tokens.enable3D
                    ? tokens.navGlowShadows
                    : const <BoxShadow>[],
              ),
              child: AnimatedAlign(
                duration: context.lxMotionDuration(tokens.motionDuration),
                curve: tokens.motionCurve,
                alignment: value
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 4,
                        offset: const Offset(0, 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Settings or permission row with icon, title, subtitle, and [LxSwitch].
class LxSwitchTile extends StatelessWidget {
  const LxSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return InkWell(
      onTap: enabled && onChanged != null ? () => onChanged!(!value) : null,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: palette.primary),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: tokens.label),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: tokens.caption),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            LxSwitch(value: value, onChanged: onChanged, enabled: enabled),
          ],
        ),
      ),
    );
  }
}

/// Branded 3D checkbox row for forms, checklists, and permission matrices.
class LxCheckboxTile extends StatelessWidget {
  const LxCheckboxTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return InkWell(
      onTap: onChanged != null ? () => onChanged!(!value) : null,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Row(
          children: <Widget>[
            AnimatedContainer(
              duration: context.lxMotionDuration(tokens.motionDuration),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                gradient: value ? palette.primaryGradient : null,
                color: value ? null : palette.surface,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: value ? Colors.transparent : palette.border,
                  width: 1.5,
                ),
                boxShadow: value ? tokens.navGlowShadows : null,
              ),
              child: value
                  ? const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: tokens.label),
                  if (subtitle != null) Text(subtitle!, style: tokens.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
