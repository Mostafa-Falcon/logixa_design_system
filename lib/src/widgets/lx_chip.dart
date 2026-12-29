import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// General-purpose interactive, selectable, and removable chip/tag component.
class LxChip extends StatelessWidget {
  /// Creates a standalone chip with optional selection, leading widget, and
  /// delete action.
  const LxChip({
    super.key,
    required this.label,
    this.selected = false,
    this.enabled = true,
    this.onTap,
    this.onDeleted,
    this.leading,
    this.icon,
    this.deleteTooltip = 'إزالة',
  });

  /// Visible chip text.
  final String label;

  /// Whether this chip is currently in the selected state.
  final bool selected;

  /// Whether tap and delete interactions are enabled.
  final bool enabled;

  /// Optional tap callback (for filter or selection chips).
  final VoidCallback? onTap;

  /// Optional close/remove callback; displays a remove button when non-null.
  final VoidCallback? onDeleted;

  /// Optional custom leading widget (for example a mini avatar).
  final Widget? leading;

  /// Optional leading icon used when [leading] is null.
  final IconData? icon;

  /// Accessible tooltip/label on the remove button.
  final String deleteTooltip;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final bg = selected
        ? palette.primary.withValues(alpha: palette.isDark ? 0.24 : 0.12)
        : palette.effectiveSurfaceSubtle;
    final fg = selected ? palette.primary : palette.textPrimary;
    final borderColor = selected ? palette.primary : palette.border;

    final chipBody = AnimatedContainer(
      duration: context.lxMotionDuration(tokens.motionDuration),
      curve: tokens.motionCurve,
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.sm + 2,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: borderColor,
          width: selected || tokens.highContrast ? 1.5 : 1,
        ),
      ),
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: 6),
            ] else if (icon != null) ...<Widget>[
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: tokens.caption.copyWith(
                color: fg,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            if (onDeleted != null) ...<Widget>[
              const SizedBox(width: 4),
              Semantics(
                button: true,
                enabled: enabled,
                label: '$deleteTooltip $label',
                child: InkWell(
                  onTap: enabled ? onDeleted : null,
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return Semantics(
      button: onTap != null,
      selected: selected,
      enabled: enabled,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(999),
          child: chipBody,
        ),
      ),
    );
  }
}
