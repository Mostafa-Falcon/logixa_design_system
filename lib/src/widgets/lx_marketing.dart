import 'dart:async';

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_info_row.dart';

/// 3D promotional hero banner for marketing campaigns, store offers, and
/// featured announcements.
class LxPromoBanner extends StatelessWidget {
  const LxPromoBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.badge,
    this.ctaLabel,
    this.onCtaTap,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final String? badge;
  final String? ctaLabel;
  final VoidCallback? onCtaTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: palette.primaryGradient,
        borderRadius: BorderRadius.circular(tokens.radius + 4),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        boxShadow: tokens.elevatedShadows,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -40,
            end: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (badge != null) ...<Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Text(
                      title,
                      style: tokens.heading.copyWith(
                        color: Colors.white,
                        fontSize: 21,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: tokens.body.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    if (ctaLabel != null && onCtaTap != null) ...<Widget>[
                      const SizedBox(height: 16),
                      LxButton(
                        label: ctaLabel!,
                        variant: LxButtonVariant.secondary,
                        size: LxButtonSize.small,
                        onPressed: onCtaTap,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: 16),
                trailing!,
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Discount / promo coupon card with dashed separator, code badge, and copy
/// callback.
class LxCouponCard extends StatelessWidget {
  const LxCouponCard({
    super.key,
    required this.code,
    required this.discountText,
    required this.title,
    this.expiryText,
    this.copyLabel = 'نسخ الكود',
    this.onCopy,
  });

  final String code;
  final String discountText;
  final String title;
  final String? expiryText;
  final String copyLabel;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: palette.surface3DGradient,
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(color: palette.primary.withValues(alpha: 0.35)),
        boxShadow: tokens.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: palette.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: tokens.navGlowShadows,
                ),
                child: Text(
                  discountText,
                  style: tokens.subheading.copyWith(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: tokens.label),
                    if (expiryText != null)
                      Text(expiryText!, style: tokens.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const LxDashedDivider(),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: palette.effectiveSurfaceSubtle,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: palette.border),
                ),
                child: Text(
                  code,
                  textDirection: TextDirection.ltr,
                  style: tokens.label.copyWith(
                    color: palette.primary,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              const Spacer(),
              if (onCopy != null)
                LxButton(
                  label: copyLabel,
                  icon: Icons.copy_rounded,
                  variant: LxButtonVariant.tonal,
                  size: LxButtonSize.small,
                  onPressed: onCopy,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Live countdown timer pill for flash sales, OTP resend cooldowns, or
/// delivery SLA countdowns.
class LxCountdownBadge extends StatefulWidget {
  const LxCountdownBadge({
    super.key,
    required this.duration,
    this.label,
    this.onFinished,
  });

  final Duration duration;
  final String? label;
  final VoidCallback? onFinished;

  @override
  State<LxCountdownBadge> createState() => _LxCountdownBadgeState();
}

class _LxCountdownBadgeState extends State<LxCountdownBadge> {
  late Duration _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remaining = widget.duration;
    _start();
  }

  @override
  void didUpdateWidget(covariant LxCountdownBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _timer?.cancel();
      _remaining = widget.duration;
      _start();
    }
  }

  void _start() {
    if (_remaining <= Duration.zero) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remaining <= const Duration(seconds: 1)) {
        timer.cancel();
        setState(() => _remaining = Duration.zero);
        widget.onFinished?.call();
      } else {
        setState(() => _remaining -= const Duration(seconds: 1));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final hours = _remaining.inHours.toString().padLeft(2, '0');
    final minutes = (_remaining.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_remaining.inSeconds % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: palette.dangerSoft ?? palette.danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.timer_outlined, size: 15, color: palette.danger),
          const SizedBox(width: 6),
          if (widget.label != null) ...<Widget>[
            Text(
              widget.label!,
              style: tokens.caption.copyWith(
                color: palette.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            '$hours:$minutes:$seconds',
            textDirection: TextDirection.ltr,
            style: tokens.label.copyWith(color: palette.danger, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
