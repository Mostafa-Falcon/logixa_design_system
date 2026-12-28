import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Typography hierarchy variants backed by [LxTokens].
enum LxTextVariant {
  display,
  heading,
  subheading,
  body,
  caption,
  label,
  button,
  number,
  onDark,
}

/// Optional semantic color override for [LxText].
enum LxTextTone {
  primary,
  secondary,
  muted,
  accent,
  success,
  warning,
  danger,
  onPrimary,
  onDark,
}

/// Unified, theme-aware text widget that reads [LxTokens.of] for Light/Dark
/// colors, Google Fonts resolution, RTL/LTR direction, tabular numbers,
/// selectable text, gradient fills, and rich inline spans.
class LxText extends StatelessWidget {
  const LxText(
    String this.data, {
    super.key,
    this.variant = LxTextVariant.body,
    this.tone,
    this.color,
    this.maxLines,
    this.textAlign,
    this.overflow,
    this.softWrap,
    this.fontWeight,
    this.fontSize,
    this.fontStyle,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontFamily,
    this.useGoogleFonts,
    this.textDirection,
    this.ltr = false,
    this.selectable = false,
    this.tabularFigures = false,
    this.gradient,
    this.semanticsLabel,
    this.style,
  }) : textSpan = null;

  const LxText.display(
    String this.data, {
    super.key,
    this.tone,
    this.color,
    this.maxLines,
    this.textAlign,
    this.overflow,
    this.softWrap,
    this.fontWeight,
    this.fontSize,
    this.fontStyle,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontFamily,
    this.useGoogleFonts,
    this.textDirection,
    this.ltr = false,
    this.selectable = false,
    this.tabularFigures = false,
    this.gradient,
    this.semanticsLabel,
    this.style,
  }) : variant = LxTextVariant.display,
       textSpan = null;

  const LxText.heading(
    String this.data, {
    super.key,
    this.tone,
    this.color,
    this.maxLines,
    this.textAlign,
    this.overflow,
    this.softWrap,
    this.fontWeight,
    this.fontSize,
    this.fontStyle,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontFamily,
    this.useGoogleFonts,
    this.textDirection,
    this.ltr = false,
    this.selectable = false,
    this.tabularFigures = false,
    this.gradient,
    this.semanticsLabel,
    this.style,
  }) : variant = LxTextVariant.heading,
       textSpan = null;

  const LxText.subheading(
    String this.data, {
    super.key,
    this.tone,
    this.color,
    this.maxLines,
    this.textAlign,
    this.overflow,
    this.softWrap,
    this.fontWeight,
    this.fontSize,
    this.fontStyle,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontFamily,
    this.useGoogleFonts,
    this.textDirection,
    this.ltr = false,
    this.selectable = false,
    this.tabularFigures = false,
    this.gradient,
    this.semanticsLabel,
    this.style,
  }) : variant = LxTextVariant.subheading,
       textSpan = null;

  const LxText.body(
    String this.data, {
    super.key,
    this.tone,
    this.color,
    this.maxLines,
    this.textAlign,
    this.overflow,
    this.softWrap,
    this.fontWeight,
    this.fontSize,
    this.fontStyle,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontFamily,
    this.useGoogleFonts,
    this.textDirection,
    this.ltr = false,
    this.selectable = false,
    this.tabularFigures = false,
    this.gradient,
    this.semanticsLabel,
    this.style,
  }) : variant = LxTextVariant.body,
       textSpan = null;

  const LxText.caption(
    String this.data, {
    super.key,
    this.tone,
    this.color,
    this.maxLines,
    this.textAlign,
    this.overflow,
    this.softWrap,
    this.fontWeight,
    this.fontSize,
    this.fontStyle,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontFamily,
    this.useGoogleFonts,
    this.textDirection,
    this.ltr = false,
    this.selectable = false,
    this.tabularFigures = false,
    this.gradient,
    this.semanticsLabel,
    this.style,
  }) : variant = LxTextVariant.caption,
       textSpan = null;

  const LxText.label(
    String this.data, {
    super.key,
    this.tone,
    this.color,
    this.maxLines,
    this.textAlign,
    this.overflow,
    this.softWrap,
    this.fontWeight,
    this.fontSize,
    this.fontStyle,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontFamily,
    this.useGoogleFonts,
    this.textDirection,
    this.ltr = false,
    this.selectable = false,
    this.tabularFigures = false,
    this.gradient,
    this.semanticsLabel,
    this.style,
  }) : variant = LxTextVariant.label,
       textSpan = null;

  const LxText.button(
    String this.data, {
    super.key,
    this.tone,
    this.color,
    this.maxLines,
    this.textAlign,
    this.overflow,
    this.softWrap,
    this.fontWeight,
    this.fontSize,
    this.fontStyle,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontFamily,
    this.useGoogleFonts,
    this.textDirection,
    this.ltr = false,
    this.selectable = false,
    this.tabularFigures = false,
    this.gradient,
    this.semanticsLabel,
    this.style,
  }) : variant = LxTextVariant.button,
       textSpan = null;

  const LxText.number(
    String this.data, {
    super.key,
    this.tone,
    this.color,
    this.maxLines,
    this.textAlign,
    this.overflow,
    this.softWrap,
    this.fontWeight,
    this.fontSize,
    this.fontStyle,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontFamily,
    this.useGoogleFonts,
    this.textDirection,
    this.ltr = true,
    this.selectable = false,
    this.tabularFigures = true,
    this.gradient,
    this.semanticsLabel,
    this.style,
  }) : variant = LxTextVariant.number,
       textSpan = null;

  const LxText.onDark(
    String this.data, {
    super.key,
    this.tone,
    this.color,
    this.maxLines,
    this.textAlign,
    this.overflow,
    this.softWrap,
    this.fontWeight,
    this.fontSize,
    this.fontStyle,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontFamily,
    this.useGoogleFonts,
    this.textDirection,
    this.ltr = false,
    this.selectable = false,
    this.tabularFigures = false,
    this.gradient,
    this.semanticsLabel,
    this.style,
  }) : variant = LxTextVariant.onDark,
       textSpan = null;

  /// Rich text constructor supporting mixed [InlineSpan] children and optional
  /// [selectable] support.
  const LxText.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.variant = LxTextVariant.body,
    this.tone,
    this.color,
    this.maxLines,
    this.textAlign,
    this.overflow,
    this.softWrap,
    this.fontWeight,
    this.fontSize,
    this.fontStyle,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontFamily,
    this.useGoogleFonts,
    this.textDirection,
    this.ltr = false,
    this.selectable = false,
    this.tabularFigures = false,
    this.gradient,
    this.semanticsLabel,
    this.style,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final LxTextVariant variant;
  final LxTextTone? tone;
  final Color? color;
  final int? maxLines;
  final TextAlign? textAlign;
  final TextOverflow? overflow;
  final bool? softWrap;
  final FontWeight? fontWeight;
  final double? fontSize;
  final FontStyle? fontStyle;
  final double? height;
  final double? letterSpacing;
  final TextDecoration? decoration;
  final String? fontFamily;
  final bool? useGoogleFonts;
  final TextDirection? textDirection;
  final bool ltr;
  final bool selectable;
  final bool tabularFigures;
  final Gradient? gradient;
  final String? semanticsLabel;
  final TextStyle? style;

  Color? _resolveToneColor(LxTokens tokens) {
    if (color != null) return color;
    if (tone == null) return null;
    final p = tokens.palette;
    return switch (tone!) {
      LxTextTone.primary => p.primary,
      LxTextTone.secondary => p.textSecondary,
      LxTextTone.muted => p.textMuted,
      LxTextTone.accent => p.accent,
      LxTextTone.success => p.success,
      LxTextTone.warning => p.warning,
      LxTextTone.danger => p.danger,
      LxTextTone.onPrimary => p.onPrimary,
      LxTextTone.onDark => Colors.white,
    };
  }

  TextStyle _resolveStyle(LxTokens tokens) {
    var base = switch (variant) {
      LxTextVariant.display => tokens.display,
      LxTextVariant.heading => tokens.heading,
      LxTextVariant.subheading => tokens.subheading,
      LxTextVariant.body => tokens.body,
      LxTextVariant.caption => tokens.caption,
      LxTextVariant.label => tokens.label,
      LxTextVariant.button => tokens.button,
      LxTextVariant.number => tokens.number,
      LxTextVariant.onDark => tokens.onDark,
    };

    final resolvedColor = _resolveToneColor(tokens);
    final features = <FontFeature>[
      ...?base.fontFeatures,
      if (tabularFigures) const FontFeature.tabularFigures(),
    ];

    base = base.copyWith(
      color: gradient != null ? Colors.white : resolvedColor,
      fontWeight: fontWeight,
      fontSize: fontSize,
      fontStyle: fontStyle,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration,
      fontFeatures: features.isEmpty ? null : features,
    );

    if (style != null) {
      base = base.merge(style);
    }

    if (fontFamily != null || useGoogleFonts != null) {
      base = tokens.resolveTextStyle(
        base,
        fontFamilyOverride: fontFamily,
        useGoogleFontsOverride: useGoogleFonts,
      );
    }

    return base;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final effectiveStyle = _resolveStyle(tokens);
    final effectiveDirection =
        textDirection ?? (ltr ? TextDirection.ltr : null);

    Widget result;
    if (selectable) {
      if (textSpan != null) {
        final span = textSpan is TextSpan
            ? textSpan! as TextSpan
            : TextSpan(children: <InlineSpan>[textSpan!]);
        result = SelectableText.rich(
          span,
          style: effectiveStyle,
          textAlign: textAlign,
          textDirection: effectiveDirection,
          maxLines: maxLines,
          semanticsLabel: semanticsLabel,
        );
      } else {
        result = SelectableText(
          data ?? '',
          style: effectiveStyle,
          textAlign: textAlign,
          textDirection: effectiveDirection,
          maxLines: maxLines,
          semanticsLabel: semanticsLabel,
        );
      }
    } else if (textSpan != null) {
      result = Text.rich(
        textSpan!,
        style: effectiveStyle,
        textAlign: textAlign,
        textDirection: effectiveDirection,
        softWrap: softWrap,
        overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
      );
    } else {
      result = Text(
        data ?? '',
        style: effectiveStyle,
        textAlign: textAlign,
        textDirection: effectiveDirection,
        softWrap: softWrap,
        overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
      );
    }

    if (gradient != null) {
      return ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (Rect bounds) => gradient!.createShader(bounds),
        child: result,
      );
    }

    return result;
  }
}
