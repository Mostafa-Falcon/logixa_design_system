import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Token-aware tooltip supporting an optional keyboard shortcut badge and
/// reduced-motion timing.
class LxTooltip extends StatelessWidget {
  /// Wraps [child] with a styled tooltip displaying [message] and optional [shortcut].
  const LxTooltip({
    super.key,
    required this.message,
    required this.child,
    this.shortcut,
    this.waitDuration = const Duration(milliseconds: 450),
    this.preferBelow = true,
  });

  /// Primary tooltip description shown on hover or long-press.
  final String message;

  /// Optional keyboard shortcut hint (for example `'Ctrl+K'`).
  final String? shortcut;

  /// Delay before showing the tooltip on pointer hover.
  final Duration waitDuration;

  /// Whether to prefer positioning below [child] when space allows.
  final bool preferBelow;

  /// Target widget to annotate.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final bg = palette.isDark
        ? palette.effectiveSurfaceElevated
        : const Color(0xFF0F172A);
    final fg = palette.isDark ? palette.textPrimary : Colors.white;
    final hasShortcut = shortcut != null && shortcut!.trim().isNotEmpty;

    return Tooltip(
      waitDuration: waitDuration,
      preferBelow: preferBelow,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(tokens.foundation.radius.sm),
        border: Border.all(
          color: tokens.highContrast
              ? palette.primary
              : palette.border.withValues(alpha: 0.45),
        ),
        boxShadow: tokens.cardShadows,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      richMessage: TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: message,
            style: tokens.caption.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (hasShortcut)
            TextSpan(
              text: '  ($shortcut)',
              style: tokens.caption.copyWith(
                color: fg.withValues(alpha: 0.72),
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
      child: child,
    );
  }
}
