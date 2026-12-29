import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';

/// Semantic tone for [LxAlertBanner].
enum LxAlertTone { info, success, warning, danger }

/// Inline 3D status/notification banner for forms, dashboards, sync warnings,
/// and mobile checkout screens.
class LxAlertBanner extends StatelessWidget {
  const LxAlertBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = LxAlertTone.info,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });

  final String? title;
  final String message;
  final LxAlertTone tone;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    final (Color accent, Color softBg, IconData defaultIcon) = switch (tone) {
      LxAlertTone.success => (
        palette.success,
        palette.successSoft ?? palette.success.withValues(alpha: 0.1),
        Icons.check_circle_outline_rounded,
      ),
      LxAlertTone.warning => (
        palette.warning,
        palette.warningSoft ?? palette.warning.withValues(alpha: 0.1),
        Icons.warning_amber_rounded,
      ),
      LxAlertTone.danger => (
        palette.danger,
        palette.dangerSoft ?? palette.danger.withValues(alpha: 0.1),
        Icons.error_outline_rounded,
      ),
      LxAlertTone.info => (
        palette.primary,
        palette.infoSoft ?? palette.primary.withValues(alpha: 0.1),
        Icons.info_outline_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: softBg,
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
        boxShadow: tokens.enable3D
            ? tokens.pressedShadows
            : const <BoxShadow>[],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon ?? defaultIcon, size: 19, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (title != null) ...<Widget>[
                  Text(
                    title!,
                    style: tokens.label.copyWith(color: palette.textPrimary),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: tokens.body.copyWith(
                    color: palette.textPrimary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(width: 10),
            LxButton(
              label: actionLabel!,
              size: LxButtonSize.small,
              variant: LxButtonVariant.secondary,
              onPressed: onAction,
            ),
          ],
          if (onDismiss != null) ...<Widget>[
            const SizedBox(width: 4),
            IconButton(
              onPressed: onDismiss,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: palette.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 3D frosted loading veil placed over forms, tables, or full pages while
/// saving or syncing data.
class LxLoadingOverlay extends StatelessWidget {
  const LxLoadingOverlay({
    super.key,
    required this.loading,
    required this.child,
    this.label,
  });

  final bool loading;
  final Widget child;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Stack(
      children: <Widget>[
        child,
        if (loading)
          Positioned.fill(
            child: AbsorbPointer(
              child: AnimatedOpacity(
                opacity: 1,
                duration: context.lxMotionDuration(tokens.motionDuration),
                child: ColoredBox(
                  color: palette.background.withValues(alpha: 0.65),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        gradient: palette.surface3DGradient,
                        borderRadius: BorderRadius.circular(tokens.radius),
                        border: Border.all(color: palette.border),
                        boxShadow: tokens.floatingShadows,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.6,
                              color: palette.primary,
                            ),
                          ),
                          if (label != null) ...<Widget>[
                            const SizedBox(width: 12),
                            Text(label!, style: tokens.label),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Click-to-copy badge for order codes, tracking numbers, IBANs, and SKUs
/// with animated check confirmation.
class LxCopyBadge extends StatefulWidget {
  const LxCopyBadge({
    super.key,
    required this.value,
    this.label,
    this.onCopied,
  });

  final String value;
  final String? label;
  final VoidCallback? onCopied;

  @override
  State<LxCopyBadge> createState() => _LxCopyBadgeState();
}

class _LxCopyBadgeState extends State<LxCopyBadge> {
  bool _copied = false;
  Timer? _resetTimer;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.value));
    if (!mounted) return;
    setState(() => _copied = true);
    widget.onCopied?.call();
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final displayText = widget.label ?? widget.value;

    return Tooltip(
      message: _copied ? 'تم النسخ' : 'نسخ',
      child: InkWell(
        onTap: _copy,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: context.lxMotionDuration(tokens.motionDuration),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: _copied
                ? (palette.successSoft ??
                      palette.success.withValues(alpha: 0.14))
                : palette.effectiveSurfaceSubtle,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: _copied
                  ? palette.success.withValues(alpha: 0.45)
                  : palette.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                displayText,
                textDirection: TextDirection.ltr,
                style: tokens.caption.copyWith(
                  color: _copied ? palette.success : palette.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                _copied ? Icons.check_rounded : Icons.copy_rounded,
                size: 14,
                color: _copied ? palette.success : palette.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
