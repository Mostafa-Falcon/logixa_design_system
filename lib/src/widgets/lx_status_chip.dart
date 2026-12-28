import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Semantic tone of an [LxStatusChip].
enum LxStatusTone { info, success, warning, danger, neutral }

/// Compact pill for statuses, tags, and counts with optional icon or pulse dot.
class LxStatusChip extends StatelessWidget {
  const LxStatusChip({
    super.key,
    required this.label,
    this.tone = LxStatusTone.info,
    this.icon,
    this.showDot = false,
  });

  final String label;
  final LxStatusTone tone;
  final IconData? icon;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final semantic = tokens.semanticColors;
    final (Color foreground, Color background) = switch (tone) {
      LxStatusTone.success => (
        semantic.onSuccessContainer,
        semantic.successContainer,
      ),
      LxStatusTone.warning => (
        semantic.onWarningContainer,
        semantic.warningContainer,
      ),
      LxStatusTone.danger => (
        semantic.onDangerContainer,
        semantic.dangerContainer,
      ),
      LxStatusTone.neutral => (
        palette.textSecondary,
        palette.effectiveSurfaceSubtle,
      ),
      LxStatusTone.info => (semantic.onInfoContainer, semantic.infoContainer),
    };

    final borderColor = switch (tone) {
      LxStatusTone.success => semantic.success,
      LxStatusTone.warning => semantic.warning,
      LxStatusTone.danger => semantic.danger,
      LxStatusTone.info => semantic.info,
      LxStatusTone.neutral => palette.border,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: borderColor.withValues(
            alpha: tokens.highContrast ? 0.8 : 0.28,
          ),
          width: tokens.highContrast ? 1.5 : 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (showDot) ...<Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: tokens.caption.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
