import 'package:flutter/material.dart';

/// Brand-specific color palette supplied by the consuming application.
///
/// The package never hardcodes a client's brand colors; each app defines its
/// own [LxPalette] from its logo or existing theme tokens, or starts from
/// [LxPalette.standard] / [LxPalette.dark].
@immutable
class LxPalette {
  const LxPalette({
    required this.primary,
    required this.primaryDark,
    required this.accent,
    required this.background,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.success,
    required this.warning,
    required this.danger,
    this.onPrimary = Colors.white,
    this.onDanger = Colors.white,
    this.brightness = Brightness.light,
    this.sidebarStart,
    this.sidebarEnd,
    this.surfaceElevated,
    this.surfaceSubtle,
    this.shadowColor,
    this.highlightColor,
    this.info,
    this.successSoft,
    this.warningSoft,
    this.dangerSoft,
    this.infoSoft,
  });

  /// Crisp light preset ready for business, ERP and mobile apps.
  const LxPalette.standard()
    : primary = const Color(0xFF2563EB),
      primaryDark = const Color(0xFF1D4ED8),
      accent = const Color(0xFF06B6D4),
      background = const Color(0xFFF4F7FB),
      surface = Colors.white,
      border = const Color(0xFFE2E8F0),
      textPrimary = const Color(0xFF0F172A),
      textSecondary = const Color(0xFF475569),
      // #64748B keeps muted captions at 4.76:1 on white (WCAG AA).
      // The former #94A3B8 measured 2.56:1 and failed AA for small text.
      textMuted = const Color(0xFF64748B),
      success = const Color(0xFF10B981),
      warning = const Color(0xFFF59E0B),
      danger = const Color(0xFFEF4444),
      onPrimary = Colors.white,
      onDanger = Colors.white,
      brightness = Brightness.light,
      sidebarStart = const Color(0xFF0B132B),
      sidebarEnd = const Color(0xFF1E3A8A),
      surfaceElevated = Colors.white,
      surfaceSubtle = const Color(0xFFF8FAFC),
      shadowColor = const Color(0xFF0F172A),
      highlightColor = Colors.white,
      info = const Color(0xFF0284C7),
      successSoft = const Color(0xFFE4F7EF),
      warningSoft = const Color(0xFFFFF3E0),
      dangerSoft = const Color(0xFFFFE9EC),
      infoSoft = const Color(0xFFEFF6FF);

  /// Deep dark 3D preset for low-light desktop terminals and modern mobile UIs.
  const LxPalette.dark()
    : primary = const Color(0xFF3B82F6),
      primaryDark = const Color(0xFF1E40AF),
      accent = const Color(0xFF22D3EE),
      background = const Color(0xFF0B1120),
      surface = const Color(0xFF131C31),
      border = const Color(0xFF23324D),
      textPrimary = const Color(0xFFF1F5F9),
      textSecondary = const Color(0xFFCBD5E1),
      // #94A3B8 keeps muted captions at 6.61:1 on the #131C31 surface.
      textMuted = const Color(0xFF94A3B8),
      success = const Color(0xFF34D399),
      warning = const Color(0xFFFBBF24),
      danger = const Color(0xFFF87171),
      // Dark ink on the #3B82F6 primary reaches 4.85:1; white only 3.68:1.
      onPrimary = const Color(0xFF0F172A),
      onDanger = Colors.white,
      brightness = Brightness.dark,
      sidebarStart = const Color(0xFF070B16),
      sidebarEnd = const Color(0xFF111C35),
      surfaceElevated = const Color(0xFF1A2540),
      surfaceSubtle = const Color(0xFF0F172A),
      shadowColor = Colors.black,
      highlightColor = const Color(0x28FFFFFF),
      info = const Color(0xFF38BDF8),
      successSoft = const Color(0x1F10B981),
      warningSoft = const Color(0x1FF59E0B),
      dangerSoft = const Color(0x1FEF4444),
      infoSoft = const Color(0x1F38BDF8);

  /// High-contrast light preset for maximum visual accessibility (WCAG AAA).
  const LxPalette.highContrastLight()
    : primary = const Color(0xFF0036A3),
      primaryDark = const Color(0xFF002266),
      accent = const Color(0xFF006B7D),
      background = Colors.white,
      surface = const Color(0xFFFAFAFA),
      border = const Color(0xFF000000),
      textPrimary = const Color(0xFF000000),
      textSecondary = const Color(0xFF1A1A1A),
      textMuted = const Color(0xFF333333),
      success = const Color(0xFF006400),
      warning = const Color(0xFF8B4500),
      danger = const Color(0xFF8B0000),
      onPrimary = Colors.white,
      onDanger = Colors.white,
      brightness = Brightness.light,
      sidebarStart = const Color(0xFF001233),
      sidebarEnd = const Color(0xFF002266),
      surfaceElevated = Colors.white,
      surfaceSubtle = const Color(0xFFF0F0F0),
      shadowColor = Colors.black,
      highlightColor = Colors.white,
      info = const Color(0xFF004488),
      successSoft = const Color(0xFFE0F2E9),
      warningSoft = const Color(0xFFFFF0DC),
      dangerSoft = const Color(0xFFFFE0E0),
      infoSoft = const Color(0xFFE0F0FF);

  /// High-contrast dark preset for low-vision low-light environments.
  const LxPalette.highContrastDark()
    : primary = const Color(0xFF60A5FA),
      primaryDark = const Color(0xFF1D4ED8),
      accent = const Color(0xFF22D3EE),
      background = Colors.black,
      surface = const Color(0xFF0A0A0A),
      border = Colors.white,
      textPrimary = Colors.white,
      textSecondary = const Color(0xFFF1F5F9),
      textMuted = const Color(0xFFE2E8F0),
      success = const Color(0xFF34D399),
      warning = const Color(0xFFFCD34D),
      danger = const Color(0xFFFCA5A5),
      onPrimary = Colors.black,
      onDanger = Colors.black,
      brightness = Brightness.dark,
      sidebarStart = Colors.black,
      sidebarEnd = const Color(0xFF050B14),
      surfaceElevated = const Color(0xFF141414),
      surfaceSubtle = const Color(0xFF050505),
      shadowColor = Colors.black,
      highlightColor = Colors.white,
      info = const Color(0xFF38BDF8),
      successSoft = const Color(0x3D10B981),
      warningSoft = const Color(0x3DF59E0B),
      dangerSoft = const Color(0x3DEF4444),
      infoSoft = const Color(0x3D38BDF8);

  /// Factory constructor to derive a brand-aware dark palette from an existing
  /// light [base] palette while preserving custom primary/accent brand tones.
  factory LxPalette.darkFrom(LxPalette base) {
    final derivedPrimary =
        Color.lerp(base.primary, Colors.white, 0.15) ?? base.primary;
    return LxPalette(
      primary: derivedPrimary,
      primaryDark:
          Color.lerp(base.primaryDark, Colors.black, 0.2) ?? base.primaryDark,
      accent: base.accent,
      background: const Color(0xFF0B1120),
      surface: const Color(0xFF131C31),
      border: const Color(0xFF23324D),
      textPrimary: const Color(0xFFF1F5F9),
      textSecondary: const Color(0xFFCBD5E1),
      textMuted: const Color(0xFF94A3B8),
      success: base.success,
      warning: base.warning,
      danger: base.danger,
      // Derived dark primaries are lightened brand tones, so pick whichever
      // ink (base.onPrimary or the dark text ink) reads better on the result.
      onPrimary: _readableOn(derivedPrimary, base.onPrimary),
      onDanger: base.onDanger,
      brightness: Brightness.dark,
      sidebarStart: const Color(0xFF070B16),
      sidebarEnd: const Color(0xFF111C35),
      surfaceElevated: const Color(0xFF1A2540),
      surfaceSubtle: const Color(0xFF0F172A),
      shadowColor: Colors.black,
      highlightColor: const Color(0x28FFFFFF),
      info: base.info ?? base.accent,
      successSoft: const Color(0x1F10B981),
      warningSoft: const Color(0x1FF59E0B),
      dangerSoft: const Color(0x1FEF4444),
      infoSoft: const Color(0x1F38BDF8),
    );
  }

  final Color primary;
  final Color primaryDark;
  final Color accent;
  final Color background;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color success;
  final Color warning;
  final Color danger;
  final Color onPrimary;
  final Color onDanger;
  final Brightness brightness;
  final Color? sidebarStart;
  final Color? sidebarEnd;
  final Color? surfaceElevated;
  final Color? surfaceSubtle;
  final Color? shadowColor;
  final Color? highlightColor;
  final Color? info;
  final Color? successSoft;
  final Color? warningSoft;
  final Color? dangerSoft;
  final Color? infoSoft;

  bool get isDark => brightness == Brightness.dark;

  Color get effectiveSurfaceElevated => surfaceElevated ?? surface;

  Color get effectiveSurfaceSubtle => surfaceSubtle ?? background;

  Color get effectiveShadow =>
      shadowColor ?? (isDark ? Colors.black : primaryDark);

  Color get effectiveHighlight =>
      highlightColor ??
      (isDark
          ? Colors.white.withValues(alpha: 0.14)
          : Colors.white.withValues(alpha: 0.9));

  Color get effectiveInfo => info ?? accent;

  Color get rimLightColor => isDark
      ? Colors.white.withValues(alpha: 0.12)
      : Colors.white.withValues(alpha: 0.85);

  Color get glassColor => isDark
      ? surface.withValues(alpha: 0.78)
      : surface.withValues(alpha: 0.84);

  LinearGradient get primaryGradient => LinearGradient(
    colors: <Color>[primary, accent],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );

  LinearGradient get dangerGradient => LinearGradient(
    colors: <Color>[danger, Color.lerp(danger, Colors.black, 0.16) ?? danger],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  LinearGradient get cardGradient => LinearGradient(
    colors: <Color>[
      effectiveSurfaceElevated,
      Color.lerp(surface, effectiveSurfaceSubtle, isDark ? 0.3 : 0.45) ??
          surface,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  LinearGradient get surface3DGradient => LinearGradient(
    colors: <Color>[
      Color.lerp(effectiveSurfaceElevated, Colors.white, isDark ? 0.04 : 0.6) ??
          effectiveSurfaceElevated,
      surface,
      Color.lerp(surface, effectiveSurfaceSubtle, isDark ? 0.35 : 0.55) ??
          surface,
    ],
    stops: const <double>[0, 0.45, 1],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get sidebarGradient => LinearGradient(
    colors: <Color>[sidebarStart ?? primaryDark, sidebarEnd ?? primary],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  LxPalette copyWith({
    Color? primary,
    Color? primaryDark,
    Color? accent,
    Color? background,
    Color? surface,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onPrimary,
    Color? onDanger,
    Brightness? brightness,
    Color? sidebarStart,
    Color? sidebarEnd,
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? shadowColor,
    Color? highlightColor,
    Color? info,
    Color? successSoft,
    Color? warningSoft,
    Color? dangerSoft,
    Color? infoSoft,
  }) {
    return LxPalette(
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      accent: accent ?? this.accent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      onPrimary: onPrimary ?? this.onPrimary,
      onDanger: onDanger ?? this.onDanger,
      brightness: brightness ?? this.brightness,
      sidebarStart: sidebarStart ?? this.sidebarStart,
      sidebarEnd: sidebarEnd ?? this.sidebarEnd,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      shadowColor: shadowColor ?? this.shadowColor,
      highlightColor: highlightColor ?? this.highlightColor,
      info: info ?? this.info,
      successSoft: successSoft ?? this.successSoft,
      warningSoft: warningSoft ?? this.warningSoft,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      infoSoft: infoSoft ?? this.infoSoft,
    );
  }
}

/// Picks [preferred] ink unless the dark text ink reads with clearly higher
/// contrast on [background] (used for derived dark palettes).
Color _readableOn(Color background, Color preferred) {
  const darkInk = Color(0xFF0F172A);
  return _contrastRatio(background, darkInk) >
          _contrastRatio(background, preferred)
      ? darkInk
      : preferred;
}

/// WCAG 2.x contrast ratio between [a] and [b].
double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}
