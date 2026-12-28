import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_palette.dart';

/// Centralized geometric, interaction, and layering primitives.
///
/// These values are deliberately independent from widgets so applications can
/// consume the same scale in custom components without duplicating constants.
@immutable
class LxRadiusTokens {
  const LxRadiusTokens({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 20,
    this.xxl = 28,
    this.pill = 999,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double pill;
}

/// Border widths in logical pixels, from hairline dividers to strong outlines.
@immutable
class LxBorderTokens {
  const LxBorderTokens({
    this.hairline = 0.5,
    this.thin = 1,
    this.medium = 1.5,
    this.strong = 2,
  });

  final double hairline;
  final double thin;
  final double medium;
  final double strong;
}

/// Shadow elevation levels for cards, popovers, and floating surfaces.
@immutable
class LxElevationTokens {
  const LxElevationTokens({
    this.none = 0,
    this.low = 1,
    this.medium = 3,
    this.high = 8,
    this.floating = 16,
  });

  final double none;
  final double low;
  final double medium;
  final double high;
  final double floating;
}

/// Focus-ring metrics and the minimum accessible touch-target size.
@immutable
class LxFocusTokens {
  const LxFocusTokens({
    this.width = 2,
    this.gap = 2,
    this.opacity = 0.24,
    this.minimumTargetSize = 44,
  });

  final double width;
  final double gap;
  final double opacity;
  final double minimumTargetSize;
}

/// Motion durations and curves used across Logixa widgets.
///
/// [resolve] collapses any duration to zero when motion is disabled.
@immutable
class LxMotionTokens {
  const LxMotionTokens({
    this.instant = Duration.zero,
    this.fast = const Duration(milliseconds: 120),
    this.normal = const Duration(milliseconds: 220),
    this.slow = const Duration(milliseconds: 320),
    this.emphasis = const Duration(milliseconds: 480),
    this.standardCurve = Curves.easeOutCubic,
    this.emphasizedCurve = Curves.easeInOutCubic,
  });

  final Duration instant;
  final Duration fast;
  final Duration normal;
  final Duration slow;
  final Duration emphasis;
  final Curve standardCurve;
  final Curve emphasizedCurve;

  Duration resolve(Duration duration, {required bool enabled}) =>
      enabled ? duration : Duration.zero;
}

/// Z-index layering scale for base content, sticky chrome, overlays, and toasts.
@immutable
class LxLayerTokens {
  const LxLayerTokens({
    this.base = 0,
    this.raised = 10,
    this.sticky = 20,
    this.dropdown = 100,
    this.overlay = 200,
    this.modal = 300,
    this.toast = 400,
    this.tooltip = 500,
  });

  final int base;
  final int raised;
  final int sticky;
  final int dropdown;
  final int overlay;
  final int modal;
  final int toast;
  final int tooltip;
}

/// Standardized control heights for compact, comfortable, and touch-first UIs.
@immutable
class LxControlSizeTokens {
  const LxControlSizeTokens({
    this.small = 32,
    this.medium = 40,
    this.large = 48,
    this.touch = 52,
  });

  final double small;
  final double medium;
  final double large;
  final double touch;
}

/// Complete foundation scale exposed by `LxTokens`.
@immutable
class LxFoundationTokens {
  const LxFoundationTokens({
    this.radius = const LxRadiusTokens(),
    this.border = const LxBorderTokens(),
    this.elevation = const LxElevationTokens(),
    this.focus = const LxFocusTokens(),
    this.motion = const LxMotionTokens(),
    this.layers = const LxLayerTokens(),
    this.controls = const LxControlSizeTokens(),
  });

  static const LxFoundationTokens standard = LxFoundationTokens();

  final LxRadiusTokens radius;
  final LxBorderTokens border;
  final LxElevationTokens elevation;
  final LxFocusTokens focus;
  final LxMotionTokens motion;
  final LxLayerTokens layers;
  final LxControlSizeTokens controls;
}

/// Semantic color roles for feedback, interaction, and accessibility states.
///
/// The roles are derived from the legacy [LxPalette] by default, preserving
/// existing brand colors while giving widgets one predictable API.
@immutable
class LxSemanticColorTokens {
  const LxSemanticColorTokens({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.danger,
    required this.onDanger,
    required this.dangerContainer,
    required this.onDangerContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.hover,
    required this.pressed,
    required this.focus,
    required this.selection,
    required this.disabledForeground,
    required this.disabledSurface,
    required this.scrim,
  });

  factory LxSemanticColorTokens.fromPalette(
    LxPalette palette, {
    bool highContrast = false,
  }) {
    final dark = palette.isDark;
    final stateOpacity = highContrast
        ? (dark ? 0.30 : 0.18)
        : (dark ? 0.20 : 0.12);
    return LxSemanticColorTokens(
      success: palette.success,
      onSuccess: Colors.white,
      successContainer: highContrast
          ? palette.success.withValues(alpha: stateOpacity)
          : (palette.successSoft ??
                palette.success.withValues(alpha: stateOpacity)),
      onSuccessContainer: dark
          ? const Color(0xFFD1FAE5)
          : const Color(0xFF065F46),
      warning: palette.warning,
      onWarning: dark ? const Color(0xFF1F2937) : const Color(0xFF422006),
      warningContainer: highContrast
          ? palette.warning.withValues(alpha: 0.32)
          : (palette.warningSoft ??
                palette.warning.withValues(alpha: dark ? 0.20 : 0.14)),
      onWarningContainer: dark
          ? const Color(0xFFFEF3C7)
          : const Color(0xFF78350F),
      danger: palette.danger,
      onDanger: palette.onDanger,
      dangerContainer: highContrast
          ? palette.danger.withValues(alpha: stateOpacity)
          : (palette.dangerSoft ??
                palette.danger.withValues(alpha: stateOpacity)),
      onDangerContainer: dark
          ? const Color(0xFFFEE2E2)
          : const Color(0xFF991B1B),
      info: palette.effectiveInfo,
      onInfo: Colors.white,
      infoContainer: highContrast
          ? palette.effectiveInfo.withValues(alpha: stateOpacity)
          : (palette.infoSoft ??
                palette.effectiveInfo.withValues(alpha: stateOpacity)),
      onInfoContainer: dark ? const Color(0xFFE0F2FE) : const Color(0xFF075985),
      hover: palette.primary.withValues(
        alpha: highContrast ? 0.22 : (dark ? 0.16 : 0.07),
      ),
      pressed: palette.primary.withValues(
        alpha: highContrast ? 0.34 : (dark ? 0.24 : 0.12),
      ),
      focus: palette.primary,
      selection: palette.primary.withValues(
        alpha: highContrast ? 0.36 : (dark ? 0.28 : 0.16),
      ),
      disabledForeground: palette.textPrimary.withValues(
        alpha: highContrast ? 0.62 : (dark ? 0.38 : 0.42),
      ),
      disabledSurface: palette.textMuted.withValues(
        alpha: highContrast ? 0.20 : (dark ? 0.16 : 0.10),
      ),
      scrim: Colors.black.withValues(
        alpha: highContrast ? 0.72 : (dark ? 0.64 : 0.48),
      ),
    );
  }

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color danger;
  final Color onDanger;
  final Color dangerContainer;
  final Color onDangerContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;
  final Color hover;
  final Color pressed;
  final Color focus;
  final Color selection;
  final Color disabledForeground;
  final Color disabledSurface;
  final Color scrim;
}

/// WCAG relative-luminance contrast helpers for theme and component tests.
abstract final class LxContrast {
  /// Returns the WCAG contrast ratio between two colors (1.0–21.0).
  static double ratio(Color foreground, Color background) {
    final first = foreground.computeLuminance();
    final second = background.computeLuminance();
    final lighter = first > second ? first : second;
    final darker = first > second ? second : first;
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// WCAG AA threshold for normal-sized text.
  static bool meetsAA(Color foreground, Color background) =>
      ratio(foreground, background) >= 4.5;

  /// WCAG AAA threshold for normal-sized text.
  static bool meetsAAA(Color foreground, Color background) =>
      ratio(foreground, background) >= 7;

  /// WCAG AA threshold for large text and essential non-text indicators.
  static bool meetsAALarge(Color foreground, Color background) =>
      ratio(foreground, background) >= 3;
}
