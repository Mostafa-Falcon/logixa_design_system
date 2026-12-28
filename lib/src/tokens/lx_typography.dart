import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Curated Google Font presets suited for Arabic RTL and multilingual Logixa
/// desktop & mobile apps.
enum LxFontPreset {
  cairo('Cairo'),
  tajawal('Tajawal'),
  almarai('Almarai'),
  ibmPlexSansArabic('IBM Plex Sans Arabic'),
  changa('Changa'),
  notoSansArabic('Noto Sans Arabic'),
  alexandria('Alexandria'),
  inter('Inter'),
  poppins('Poppins'),
  plusJakartaSans('Plus Jakarta Sans'),
  roboto('Roboto');

  const LxFontPreset(this.familyName);

  /// Exact Google Fonts family name.
  final String familyName;
}

/// Safe Google Fonts resolver with automatic fallback to local/system fonts
/// when custom font names are supplied or offline font fetching is disabled.
abstract final class LxFonts {
  static final Map<int, TextStyle> _resolvedCache = <int, TextStyle>{};

  /// Controls whether `google_fonts` may download fonts over HTTP at runtime.
  ///
  /// Set to `false` in offline-only terminals when fonts are bundled in
  /// `assets/` or in isolated unit tests.
  static void configure({bool? allowRuntimeFetching}) {
    if (allowRuntimeFetching != null) {
      GoogleFonts.config.allowRuntimeFetching = allowRuntimeFetching;
    }
  }

  /// Clears the font resolution cache (useful during testing or font resets).
  static void clearCache() => _resolvedCache.clear();

  /// Resolves [base] with Google Fonts when [useGoogleFonts] is `true`.
  /// Safe fallback to `base.copyWith(fontFamily: effectiveFamily)` if the
  /// requested family is custom/unregistered in Google Fonts.
  static TextStyle resolve(
    TextStyle base, {
    String? fontFamily,
    bool useGoogleFonts = true,
  }) {
    final effectiveFamily = fontFamily ?? base.fontFamily;
    if (effectiveFamily == null || effectiveFamily.isEmpty) {
      return base;
    }
    final key = Object.hash(base, effectiveFamily, useGoogleFonts);
    final cached = _resolvedCache[key];
    if (cached != null) return cached;

    TextStyle resolved;
    if (!useGoogleFonts) {
      resolved = base.copyWith(fontFamily: effectiveFamily);
    } else {
      try {
        resolved = GoogleFonts.getFont(effectiveFamily, textStyle: base);
      } on Exception {
        resolved = base.copyWith(fontFamily: effectiveFamily);
      }
    }
    _resolvedCache[key] = resolved;
    return resolved;
  }

  /// Builds a Material [TextTheme] using Google Fonts when enabled, with
  /// safe fallback to local font families.
  static TextTheme buildTextTheme(
    TextTheme base, {
    required String fontFamily,
    bool useGoogleFonts = true,
  }) {
    if (fontFamily.isEmpty) return base;
    if (!useGoogleFonts) {
      return base.apply(fontFamily: fontFamily);
    }

    TextStyle? slot(TextStyle? style) {
      if (style == null) return null;
      return resolve(style, fontFamily: fontFamily);
    }

    return TextTheme(
      displayLarge: slot(base.displayLarge),
      displayMedium: slot(base.displayMedium),
      displaySmall: slot(base.displaySmall),
      headlineLarge: slot(base.headlineLarge),
      headlineMedium: slot(base.headlineMedium),
      headlineSmall: slot(base.headlineSmall),
      titleLarge: slot(base.titleLarge),
      titleMedium: slot(base.titleMedium),
      titleSmall: slot(base.titleSmall),
      bodyLarge: slot(base.bodyLarge),
      bodyMedium: slot(base.bodyMedium),
      bodySmall: slot(base.bodySmall),
      labelLarge: slot(base.labelLarge),
      labelMedium: slot(base.labelMedium),
      labelSmall: slot(base.labelSmall),
    );
  }
}
