import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Numeric or dot notification badge layered over any icon or button.
class LxBadge extends StatelessWidget {
  const LxBadge({
    super.key,
    required this.child,
    this.count = 0,
    this.showDot = false,
    this.color,
    this.maxCount = 99,
  });

  final Widget child;
  final int count;
  final bool showDot;
  final Color? color;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    final visible = showDot || count > 0;
    if (!visible) return child;

    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final badgeColor = color ?? tokens.semanticColors.danger;
    final text = count > maxCount ? '$maxCount+' : '$count';
    final isDotOnly = showDot && count <= 0;

    // Expose the badge to assistive technologies when it wraps a plain icon
    // (the inner child is hidden from semantics so it is announced only once).
    return Semantics(
      container: true,
      value: isDotOnly ? 'New notification' : '$text unread',
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          ExcludeSemantics(child: child),
          Positioned(
            top: -4,
            right: -4,
            child: IgnorePointer(
              child: AnimatedScale(
                duration: tokens.foundation.motion.resolve(
                  context.lxMotionDuration(tokens.motionDuration),
                  enabled: tokens.effectiveMotionEnabled,
                ),
                scale: 1,
                child: isDotOnly
                    ? Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: badgeColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: palette.surface,
                            width: 1.5,
                          ),
                        ),
                      )
                    : Container(
                        constraints: const BoxConstraints(minWidth: 18),
                        height: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: palette.surface,
                            width: 1.5,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: badgeColor.withValues(alpha: 0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ExcludeSemantics(
                          child: Text(
                            text,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
