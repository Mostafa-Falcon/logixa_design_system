import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_foundation_tokens.dart';
import 'package:logixa_design_system/src/tokens/lx_palette.dart';
import 'package:logixa_design_system/src/tokens/lx_spacing.dart';
import 'package:logixa_design_system/src/tokens/lx_typography.dart';

/// Visual rendering mode for surfaces across the design system.
enum LxSurfaceStyle {
  /// Tactile 3D surfaces with directional light rim + layered ambient shadows.
  elevated3D,

  /// Soft flat surfaces with subtle tint and gentle border.
  soft,

  /// Minimal crisp bordered surfaces with zero drop shadows.
  outlined,

  /// Translucent frosted surface with specular rim border.
  glass,
}

/// Theme extension holding every design token of the shared system.
///
/// Add a single [LxTokens] instance to `ThemeData.extensions` in each app to
/// activate all `Lx*` widgets with that application's brand palette, 3D lighting,
/// motion settings, and typography.
/// Cross-cutting surface and motion personality for `LxTokens`.
///
/// The preset names map to coherent `LxMaterialSurface` and `LxMotionPreset`
/// defaults so applications can switch their whole visual language with one
/// token value while still overriding individual settings.
enum LxDesignPreset {
  /// Crisp enterprise baseline with soft elevation and subtle motion.
  corporate,

  /// High-contrast premium finish with long, slow easing curves.
  luxury,

  /// Dense, flat data-first treatment with minimal motion.
  minimal,

  /// Soft, friendly surfaces with bouncy, playful motion.
  playful,

  /// Cinematic depth with extended reveals for hero surfaces.
  cinematic,
}

/// Core design tokens consumed by every Logixa widget through
/// [LxTokens.of] and installed on the theme via `LxTheme.build`.
@immutable
class LxTokens extends ThemeExtension<LxTokens> {
  const LxTokens({
    required this.palette,
    this.fontFamily = 'Cairo',
    this.useGoogleFonts = true,
    this.radius = 16,
    this.cardPadding = 20,
    this.motionDuration = const Duration(milliseconds: 220),
    this.motionCurve = Curves.easeOutCubic,
    this.enable3D = true,
    this.enableMotion = true,
    this.enableHaptics = true,
    this.enableHighlight = true,
    this.highContrast = false,
    this.depth3D = 1.0,
    this.surfaceStyle = LxSurfaceStyle.elevated3D,
    this.textDirection = TextDirection.rtl,
    this.density = LxDensity.comfortable,
    this.foundation = LxFoundationTokens.standard,
    this.designPreset = LxDesignPreset.corporate,
  });

  /// Neutral light fallback used when a screen is rendered without [LxTokens].
  static const LxTokens fallback = LxTokens(palette: LxPalette.standard());

  /// Neutral dark fallback for dark-mode terminals and mobile screens.
  static const LxTokens darkFallback = LxTokens(palette: LxPalette.dark());

  final LxPalette palette;
  final String fontFamily;
  final bool useGoogleFonts;
  final double radius;
  final double cardPadding;
  final Duration motionDuration;
  final Curve motionCurve;
  final bool enable3D;
  final bool enableMotion;

  /// Controls tactile haptic feedback on touch & press events.
  final bool enableHaptics;

  /// Controls luminous accent glow and top rim highlight lines on cards and headers.
  final bool enableHighlight;

  /// Increases semantic state separation for users who need stronger contrast.
  final bool highContrast;

  /// Minimum accepted [depth3D] intensity.
  static const double minDepth3D = 0;

  /// Maximum accepted [depth3D] intensity.
  ///
  /// This is the single source of truth for the depth range: the controller
  /// clamps to it, JSON import validates against it, and the shadow getter
  /// clamps to it, so a value set anywhere renders identically.
  static const double maxDepth3D = 1.5;

  /// 3D intensity in `[minDepth3D]..[maxDepth3D]`.
  final double depth3D;
  final LxSurfaceStyle surfaceStyle;
  final TextDirection textDirection;
  final LxDensity density;

  /// Shared radius, border, elevation, focus, motion, layer, and control scales.
  final LxFoundationTokens foundation;

  /// Cross-cutting visual and motion personality applied by this token set.
  final LxDesignPreset designPreset;

  /// Unified responsive spacing scale derived from [density].
  LxSpacing get spacing => LxSpacing.fromDensity(density);

  /// Semantic feedback and interaction colors derived from the active palette.
  /// Existing palette fields remain the source of truth for backward
  /// compatibility; this getter provides normalized semantic roles.
  LxSemanticColorTokens get semanticColors =>
      LxSemanticColorTokens.fromPalette(palette, highContrast: highContrast);

  /// Reads the active tokens from [Theme.of], falling back to [fallback]
  /// (or [darkFallback] when the active theme brightness is dark).
  static LxTokens of(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<LxTokens>();
    if (ext != null) return ext;
    return theme.brightness == Brightness.dark ? darkFallback : fallback;
  }

  /// Returns the theme extension when installed, or `null` when the subtree is
  /// running with plain Material theming. Widgets use this to detect whether
  /// an explicit design preset is active.
  static LxTokens? maybeOf(BuildContext context) =>
      Theme.of(context).extension<LxTokens>();

  /// Effective animation duration honoring [enableMotion].
  Duration get effectiveMotionDuration =>
      effectiveMotionEnabled ? motionDuration : Duration.zero;

  /// True when animations should be suppressed for reduced-motion settings.
  ///
  /// This reflects only the token-level switch. Widgets that have a
  /// [BuildContext] must use [LxMotionContext.lxMotionEnabled] so the platform
  /// `MediaQuery.disableAnimations` flag and the adaptive policy are folded in
  /// through one place.
  bool get reduceMotion => !enableMotion;

  bool get effectiveMotionEnabled =>
      enableMotion && motionDuration > Duration.zero;

  double get _effectiveDepth =>
      (!enable3D || surfaceStyle == LxSurfaceStyle.outlined)
      ? 0
      : depth3D.clamp(minDepth3D, maxDepth3D);

  /// Layered ambient + directional light shadows for default 3D cards.
  List<BoxShadow> get cardShadows {
    final d = _effectiveDepth;
    if (d == 0) return const <BoxShadow>[];
    final shadowBase = palette.effectiveShadow;
    final darkFactor = palette.isDark ? 2.4 : 1.0;
    return <BoxShadow>[
      BoxShadow(
        color: shadowBase.withValues(alpha: (0.07 * darkFactor).clamp(0, 0.45)),
        blurRadius: 18 * d,
        spreadRadius: -2,
        offset: Offset(0, 8 * d),
      ),
      BoxShadow(
        color: palette.primary.withValues(
          alpha: (0.05 * (palette.isDark ? 1.4 : 1.0)).clamp(0, 0.25),
        ),
        blurRadius: 5 * d,
        offset: Offset(0, 2 * d),
      ),
    ];
  }

  /// Elevated 3D shadows when hovering or focusing an interactive surface.
  List<BoxShadow> get cardHoverShadows {
    final d = _effectiveDepth;
    if (d == 0) return const <BoxShadow>[];
    final shadowBase = palette.effectiveShadow;
    final darkFactor = palette.isDark ? 2.2 : 1.0;
    return <BoxShadow>[
      BoxShadow(
        color: shadowBase.withValues(alpha: (0.12 * darkFactor).clamp(0, 0.55)),
        blurRadius: 28 * d,
        spreadRadius: -3,
        offset: Offset(0, 14 * d),
      ),
      BoxShadow(
        color: palette.accent.withValues(alpha: 0.16),
        blurRadius: 10 * d,
        offset: Offset(0, 3 * d),
      ),
    ];
  }

  /// Tactile 3D shadows for raised primary buttons and CTAs.
  List<BoxShadow> get elevatedShadows {
    final d = _effectiveDepth;
    if (d == 0) return const <BoxShadow>[];
    return <BoxShadow>[
      BoxShadow(
        color: palette.primary.withValues(alpha: palette.isDark ? 0.36 : 0.28),
        blurRadius: 16 * d,
        spreadRadius: -2,
        offset: Offset(0, 8 * d),
      ),
      BoxShadow(
        color: palette.effectiveShadow.withValues(alpha: 0.1),
        blurRadius: 4 * d,
        offset: Offset(0, 2 * d),
      ),
    ];
  }

  /// Compressed shadow used when a 3D button or card is actively pressed.
  List<BoxShadow> get pressedShadows {
    final d = _effectiveDepth;
    if (d == 0) return const <BoxShadow>[];
    return <BoxShadow>[
      BoxShadow(
        color: palette.effectiveShadow.withValues(alpha: 0.08),
        blurRadius: 4 * d,
        offset: Offset(0, 1 * d),
      ),
    ];
  }

  /// High-elevation shadows for floating dialogs, sheets, toasts, and nav bars.
  List<BoxShadow> get floatingShadows {
    final d = _effectiveDepth;
    if (d == 0) return const <BoxShadow>[];
    return <BoxShadow>[
      BoxShadow(
        color: palette.effectiveShadow.withValues(
          alpha: palette.isDark ? 0.5 : 0.16,
        ),
        blurRadius: 34 * d,
        spreadRadius: -4,
        offset: Offset(0, 16 * d),
      ),
      BoxShadow(
        color: palette.primary.withValues(alpha: 0.08),
        blurRadius: 10 * d,
        offset: Offset(0, 4 * d),
      ),
    ];
  }

  /// Subtle edge shadow for desktop sidebars and window bars.
  List<BoxShadow> get windowShadows {
    final d = _effectiveDepth;
    if (d == 0) return const <BoxShadow>[];
    return <BoxShadow>[
      BoxShadow(
        color: palette.effectiveShadow.withValues(
          alpha: palette.isDark ? 0.42 : 0.08,
        ),
        blurRadius: 20 * d,
        offset: Offset(0, 4 * d),
      ),
    ];
  }

  /// Luminous glow behind active navigation pills.
  List<BoxShadow> get navGlowShadows {
    if (!enableHighlight) return const <BoxShadow>[];
    final d = _effectiveDepth;
    if (d == 0) return const <BoxShadow>[];
    return <BoxShadow>[
      BoxShadow(
        color: palette.accent.withValues(alpha: 0.35),
        blurRadius: 14 * d,
        offset: Offset(0, 4 * d),
      ),
    ];
  }

  /// Resolves a [TextStyle] with [fontFamily] and [useGoogleFonts].
  TextStyle resolveTextStyle(
    TextStyle base, {
    String? fontFamilyOverride,
    bool? useGoogleFontsOverride,
  }) {
    return LxFonts.resolve(
      base,
      fontFamily: fontFamilyOverride ?? fontFamily,
      useGoogleFonts: useGoogleFontsOverride ?? useGoogleFonts,
    );
  }

  TextStyle get display => resolveTextStyle(
    TextStyle(
      fontFamily: fontFamily,
      fontSize: 30,
      fontWeight: FontWeight.w800,
      color: palette.textPrimary,
      height: 1.25,
    ),
  );

  TextStyle get heading => resolveTextStyle(
    TextStyle(
      fontFamily: fontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: palette.textPrimary,
      height: 1.3,
    ),
  );

  TextStyle get subheading => resolveTextStyle(
    TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: palette.textPrimary,
    ),
  );

  TextStyle get body => resolveTextStyle(
    TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: palette.textSecondary,
    ),
  );

  TextStyle get caption => resolveTextStyle(
    TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: palette.textMuted,
    ),
  );

  TextStyle get label => resolveTextStyle(
    TextStyle(
      fontFamily: fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: palette.textPrimary,
    ),
  );

  TextStyle get button => resolveTextStyle(
    TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: palette.onPrimary,
    ),
  );

  TextStyle get number => resolveTextStyle(
    TextStyle(
      fontFamily: fontFamily,
      fontSize: 26,
      fontWeight: FontWeight.w800,
      color: palette.isDark ? palette.textPrimary : palette.primaryDark,
    ),
  );

  TextStyle get onDark => resolveTextStyle(
    TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    ),
  );

  @override
  LxTokens copyWith({
    LxPalette? palette,
    String? fontFamily,
    bool? useGoogleFonts,
    double? radius,
    double? cardPadding,
    Duration? motionDuration,
    Curve? motionCurve,
    bool? enable3D,
    bool? enableMotion,
    bool? enableHaptics,
    bool? enableHighlight,
    bool? highContrast,
    double? depth3D,
    LxSurfaceStyle? surfaceStyle,
    TextDirection? textDirection,
    LxDensity? density,
    LxFoundationTokens? foundation,
    LxDesignPreset? designPreset,
  }) {
    return LxTokens(
      palette: palette ?? this.palette,
      fontFamily: fontFamily ?? this.fontFamily,
      useGoogleFonts: useGoogleFonts ?? this.useGoogleFonts,
      radius: radius ?? this.radius,
      cardPadding: cardPadding ?? this.cardPadding,
      motionDuration: motionDuration ?? this.motionDuration,
      motionCurve: motionCurve ?? this.motionCurve,
      enable3D: enable3D ?? this.enable3D,
      enableMotion: enableMotion ?? this.enableMotion,
      enableHaptics: enableHaptics ?? this.enableHaptics,
      enableHighlight: enableHighlight ?? this.enableHighlight,
      highContrast: highContrast ?? this.highContrast,
      depth3D: depth3D ?? this.depth3D,
      surfaceStyle: surfaceStyle ?? this.surfaceStyle,
      textDirection: textDirection ?? this.textDirection,
      density: density ?? this.density,
      foundation: foundation ?? this.foundation,
      designPreset: designPreset ?? this.designPreset,
    );
  }

  @override
  LxTokens lerp(covariant LxTokens? other, double t) {
    if (other == null) return this;
    return LxTokens(
      palette: t < 0.5 ? palette : other.palette,
      fontFamily: t < 0.5 ? fontFamily : other.fontFamily,
      useGoogleFonts: t < 0.5 ? useGoogleFonts : other.useGoogleFonts,
      radius: radius + (other.radius - radius) * t,
      cardPadding: cardPadding + (other.cardPadding - cardPadding) * t,
      motionDuration: t < 0.5 ? motionDuration : other.motionDuration,
      motionCurve: t < 0.5 ? motionCurve : other.motionCurve,
      enable3D: t < 0.5 ? enable3D : other.enable3D,
      enableMotion: t < 0.5 ? enableMotion : other.enableMotion,
      enableHaptics: t < 0.5 ? enableHaptics : other.enableHaptics,
      enableHighlight: t < 0.5 ? enableHighlight : other.enableHighlight,
      highContrast: t < 0.5 ? highContrast : other.highContrast,
      depth3D: depth3D + (other.depth3D - depth3D) * t,
      surfaceStyle: t < 0.5 ? surfaceStyle : other.surfaceStyle,
      textDirection: t < 0.5 ? textDirection : other.textDirection,
      density: t < 0.5 ? density : other.density,
      foundation: t < 0.5 ? foundation : other.foundation,
      designPreset: t < 0.5 ? designPreset : other.designPreset,
    );
  }
}

/// Single source of truth for whether motion should play in a subtree.
///
/// Motion is suppressed when any of these hold:
/// - the theme tokens turn motion off (`enableMotion == false`);
/// - the token motion duration is zero;
/// - the platform or an enclosing adaptive scope asks for reduced motion
///   through `MediaQuery.disableAnimations`.
///
/// Every animated Logixa widget resolves its durations through
/// [lxMotionEnabled] so a user preference, the platform accessibility flag and
/// the adaptive policy all behave identically.
extension LxMotionContext on BuildContext {
  /// Whether animations should run for this subtree.
  bool get lxMotionEnabled {
    final tokens = LxTokens.of(this);
    if (!tokens.effectiveMotionEnabled) return false;
    return !(MediaQuery.maybeDisableAnimationsOf(this) ?? false);
  }

  /// Motion duration that respects every reduced-motion source.
  ///
  /// Returns [Duration.zero] when [lxMotionEnabled] is false.
  Duration lxMotionDuration(Duration duration) =>
      lxMotionEnabled ? duration : Duration.zero;
}
