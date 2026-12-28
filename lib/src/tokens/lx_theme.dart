import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/tokens/lx_typography.dart';

/// Builds a full Material 3 [ThemeData] configured with [LxTokens] and Google
/// Fonts so both `Lx*` widgets and native Flutter widgets stay visually unified.
abstract final class LxTheme {
  static ThemeData build(LxTokens tokens) {
    final palette = tokens.palette;
    final semantic = tokens.semanticColors;
    final borderRadius = BorderRadius.circular(tokens.radius);
    final inputRadius = BorderRadius.circular(
      (tokens.radius - 4).clamp(8, 16).toDouble(),
    );

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      fontFamily: tokens.fontFamily,
      scaffoldBackgroundColor: palette.background,
      colorScheme: ColorScheme(
        brightness: palette.brightness,
        primary: palette.primary,
        onPrimary: palette.onPrimary,
        secondary: palette.accent,
        onSecondary: palette.onPrimary,
        error: palette.danger,
        onError: palette.onDanger,
        surface: palette.surface,
        onSurface: palette.textPrimary,
      ),
    );

    final textTheme = LxFonts.buildTextTheme(
      baseTheme.textTheme,
      fontFamily: tokens.fontFamily,
      useGoogleFonts: tokens.useGoogleFonts,
    );

    return baseTheme.copyWith(
      colorScheme: baseTheme.colorScheme.copyWith(
        tertiary: semantic.info,
        onTertiary: semantic.onInfo,
        error: semantic.danger,
        onError: semantic.onDanger,
        errorContainer: semantic.dangerContainer,
        onErrorContainer: semantic.onDangerContainer,
        outline: palette.border,
        outlineVariant: palette.border.withValues(alpha: 0.55),
        surfaceTint: palette.primary,
        scrim: semantic.scrim,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.surface,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: tokens.subheading,
      ),
      dividerTheme: DividerThemeData(
        color: palette.border.withValues(alpha: 0.75),
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        hintStyle: tokens.caption,
        labelStyle: tokens.label,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(
            color: semantic.focus,
            width: tokens.foundation.border.medium,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: semantic.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(
            color: semantic.danger,
            width: tokens.foundation.border.medium,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.isDark
              ? palette.effectiveSurfaceElevated
              : palette.primaryDark,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: palette.border.withValues(alpha: 0.3)),
        ),
        textStyle: tokens.caption.copyWith(color: Colors.white),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: WidgetStateProperty.all(true),
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(8),
        thumbColor: WidgetStateProperty.all(
          palette.textMuted.withValues(alpha: 0.35),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[tokens],
    );
  }
}
