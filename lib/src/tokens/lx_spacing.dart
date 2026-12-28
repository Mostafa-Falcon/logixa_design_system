import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Information density mode controlling padding, gaps, and control heights
/// across desktop ERP screens and mobile layouts.
enum LxDensity { compact, comfortable, spacious }

/// Unified spacing scale derived from the active [LxDensity].
@immutable
class LxSpacing {
  const LxSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
  });

  factory LxSpacing.fromDensity(LxDensity density) {
    return switch (density) {
      LxDensity.compact => const LxSpacing(
        xs: 4,
        sm: 6,
        md: 12,
        lg: 16,
        xl: 22,
        xxl: 28,
      ),
      LxDensity.comfortable => const LxSpacing(
        xs: 4,
        sm: 8,
        md: 16,
        lg: 20,
        xl: 28,
        xxl: 36,
      ),
      LxDensity.spacious => const LxSpacing(
        xs: 6,
        sm: 10,
        md: 20,
        lg: 26,
        xl: 34,
        xxl: 44,
      ),
    };
  }

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;

  EdgeInsets get cardInsets => EdgeInsets.all(lg);
  EdgeInsets get sectionInsets => EdgeInsets.symmetric(vertical: md);
}

enum _LxGapSize { xs, sm, md, lg, xl, xxl }

/// Theme-aware spacer widget that adapts automatically to [LxTokens.density].
class LxGap extends StatelessWidget {
  const LxGap.xs({super.key, this.axis = Axis.vertical})
    : _size = _LxGapSize.xs;
  const LxGap.sm({super.key, this.axis = Axis.vertical})
    : _size = _LxGapSize.sm;
  const LxGap.md({super.key, this.axis = Axis.vertical})
    : _size = _LxGapSize.md;
  const LxGap.lg({super.key, this.axis = Axis.vertical})
    : _size = _LxGapSize.lg;
  const LxGap.xl({super.key, this.axis = Axis.vertical})
    : _size = _LxGapSize.xl;
  const LxGap.xxl({super.key, this.axis = Axis.vertical})
    : _size = _LxGapSize.xxl;

  final _LxGapSize _size;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final spacing = LxTokens.of(context).spacing;
    final value = switch (_size) {
      _LxGapSize.xs => spacing.xs,
      _LxGapSize.sm => spacing.sm,
      _LxGapSize.md => spacing.md,
      _LxGapSize.lg => spacing.lg,
      _LxGapSize.xl => spacing.xl,
      _LxGapSize.xxl => spacing.xxl,
    };

    return axis == Axis.vertical
        ? SizedBox(height: value)
        : SizedBox(width: value);
  }
}
