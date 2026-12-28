import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Animated 3D gradient progress bar with optional label and percentage.
class LxProgressBar extends StatelessWidget {
  const LxProgressBar({
    super.key,
    required this.value,
    this.label,
    this.trailingText,
    this.color,
    this.height = 10,
    this.showPercentage = true,
  });

  /// Normalized progress in `0.0..1.0`.
  final double value;
  final String? label;
  final String? trailingText;
  final Color? color;
  final double height;
  final bool showPercentage;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final clamped = value.clamp(0.0, 1.0);
    final accent = color ?? palette.primary;
    final percentText = trailingText ?? '${(clamped * 100).round()}%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (label != null || showPercentage) ...<Widget>[
          Row(
            children: <Widget>[
              if (label != null)
                Expanded(child: Text(label!, style: tokens.label)),
              if (showPercentage)
                Text(
                  percentText,
                  style: tokens.caption.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        Container(
          height: height,
          decoration: BoxDecoration(
            color: palette.effectiveSurfaceSubtle,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.border.withValues(alpha: 0.7)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: clamped),
                duration: tokens.enableMotion
                    ? const Duration(milliseconds: 450)
                    : Duration.zero,
                curve: tokens.motionCurve,
                builder: (BuildContext context, double v, Widget? _) {
                  return FractionallySizedBox(
                    widthFactor: v,
                    heightFactor: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: color != null
                            ? LinearGradient(
                                colors: <Color>[
                                  accent,
                                  Color.lerp(accent, Colors.white, 0.25) ??
                                      accent,
                                ],
                              )
                            : palette.primaryGradient,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: tokens.enable3D
                            ? <BoxShadow>[
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
