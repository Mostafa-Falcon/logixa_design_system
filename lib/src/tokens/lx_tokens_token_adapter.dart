import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_foundation_tokens.dart';
import 'package:logixa_design_system/src/tokens/lx_palette_token_adapter.dart';
import 'package:logixa_design_system/src/tokens/lx_spacing.dart';
import 'package:logixa_design_system/src/tokens/lx_token_document.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Portable JSON adapter for the complete runtime [LxTokens] configuration.
///
/// Curves are serialized by stable names rather than implementation details.
/// Custom curves are rejected so an export can never silently lose behavior.
extension LxTokensTokenExport on LxTokens {
  LxTokenDocument toUniversalTokenDocument({String name = 'Logixa Theme'}) {
    final curve = _curveName(motionCurve);
    final paletteDocument = palette.toTokenDocument(name: name);
    final tokens = <String, Object?>{
      ...paletteDocument.tokens,
      'theme': <String, Object?>{
        'fontFamily': fontFamily,
        'useGoogleFonts': useGoogleFonts,
        'radius': radius,
        'cardPadding': cardPadding,
        'motionDurationMs': motionDuration.inMilliseconds,
        'motionCurve': curve,
        'enable3D': enable3D,
        'enableMotion': enableMotion,
        'enableHaptics': enableHaptics,
        'enableHighlight': enableHighlight,
        'highContrast': highContrast,
        'depth3D': depth3D,
        'surfaceStyle': surfaceStyle.name,
        'textDirection': textDirection.name,
        'density': density.name,
        'designPreset': designPreset.name,
      },
      'foundation': _foundationToJson(foundation),
    };
    return LxTokenDocument(name: name, tokens: tokens);
  }
}

/// Reconstructs all portable runtime tokens from a universal token document.
extension LxTokensTokenImport on LxTokenDocument {
  LxTokens toLxTokens() {
    final theme = _object(tokens, 'theme');
    final foundation = _object(tokens, 'foundation');
    final palette = toLxPalette();
    return LxTokens(
      palette: palette,
      fontFamily: _string(theme, 'fontFamily'),
      useGoogleFonts: _bool(theme, 'useGoogleFonts'),
      radius: _double(theme, 'radius'),
      cardPadding: _double(theme, 'cardPadding'),
      motionDuration: Duration(milliseconds: _int(theme, 'motionDurationMs')),
      motionCurve: _parseCurve(_string(theme, 'motionCurve')),
      enable3D: _bool(theme, 'enable3D'),
      enableMotion: _bool(theme, 'enableMotion'),
      enableHaptics: _bool(theme, 'enableHaptics'),
      enableHighlight: _bool(theme, 'enableHighlight'),
      highContrast: _bool(theme, 'highContrast'),
      depth3D: _double(theme, 'depth3D'),
      surfaceStyle: _enumValue(
        LxSurfaceStyle.values,
        _string(theme, 'surfaceStyle'),
        'theme.surfaceStyle',
      ),
      textDirection: switch (_string(theme, 'textDirection')) {
        'rtl' => TextDirection.rtl,
        'ltr' => TextDirection.ltr,
        final value => throw FormatException(
          'Unsupported text direction "$value".',
        ),
      },
      density: _enumValue(
        LxDensity.values,
        _string(theme, 'density'),
        'theme.density',
      ),
      designPreset: theme['designPreset'] == null
          ? LxDesignPreset.corporate
          : _enumValue(
              LxDesignPreset.values,
              _string(theme, 'designPreset'),
              'theme.designPreset',
            ),
      foundation: _foundationFromJson(foundation),
    );
  }
}

Map<String, Object?> _foundationToJson(LxFoundationTokens value) => {
  'radius': {
    'xs': value.radius.xs,
    'sm': value.radius.sm,
    'md': value.radius.md,
    'lg': value.radius.lg,
    'xl': value.radius.xl,
    'xxl': value.radius.xxl,
    'pill': value.radius.pill,
  },
  'border': {
    'hairline': value.border.hairline,
    'thin': value.border.thin,
    'medium': value.border.medium,
    'strong': value.border.strong,
  },
  'elevation': {
    'none': value.elevation.none,
    'low': value.elevation.low,
    'medium': value.elevation.medium,
    'high': value.elevation.high,
    'floating': value.elevation.floating,
  },
  'focus': {
    'width': value.focus.width,
    'gap': value.focus.gap,
    'opacity': value.focus.opacity,
    'minimumTargetSize': value.focus.minimumTargetSize,
  },
  'motion': {
    'instantMs': value.motion.instant.inMilliseconds,
    'fastMs': value.motion.fast.inMilliseconds,
    'normalMs': value.motion.normal.inMilliseconds,
    'slowMs': value.motion.slow.inMilliseconds,
    'emphasisMs': value.motion.emphasis.inMilliseconds,
    'standardCurve': _curveName(value.motion.standardCurve),
    'emphasizedCurve': _curveName(value.motion.emphasizedCurve),
  },
  'layers': {
    'base': value.layers.base,
    'raised': value.layers.raised,
    'sticky': value.layers.sticky,
    'dropdown': value.layers.dropdown,
    'overlay': value.layers.overlay,
    'modal': value.layers.modal,
    'toast': value.layers.toast,
    'tooltip': value.layers.tooltip,
  },
  'controls': {
    'small': value.controls.small,
    'medium': value.controls.medium,
    'large': value.controls.large,
    'touch': value.controls.touch,
  },
};

LxFoundationTokens _foundationFromJson(Map<String, Object?> json) {
  final radius = _object(json, 'radius');
  final border = _object(json, 'border');
  final elevation = _object(json, 'elevation');
  final focus = _object(json, 'focus');
  final motion = _object(json, 'motion');
  final layers = _object(json, 'layers');
  final controls = _object(json, 'controls');

  return LxFoundationTokens(
    radius: LxRadiusTokens(
      xs: _double(radius, 'xs'),
      sm: _double(radius, 'sm'),
      md: _double(radius, 'md'),
      lg: _double(radius, 'lg'),
      xl: _double(radius, 'xl'),
      xxl: _double(radius, 'xxl'),
      pill: _double(radius, 'pill'),
    ),
    border: LxBorderTokens(
      hairline: _double(border, 'hairline'),
      thin: _double(border, 'thin'),
      medium: _double(border, 'medium'),
      strong: _double(border, 'strong'),
    ),
    elevation: LxElevationTokens(
      none: _double(elevation, 'none'),
      low: _double(elevation, 'low'),
      medium: _double(elevation, 'medium'),
      high: _double(elevation, 'high'),
      floating: _double(elevation, 'floating'),
    ),
    focus: LxFocusTokens(
      width: _double(focus, 'width'),
      gap: _double(focus, 'gap'),
      opacity: _double(focus, 'opacity'),
      minimumTargetSize: _double(focus, 'minimumTargetSize'),
    ),
    motion: LxMotionTokens(
      instant: Duration(milliseconds: _int(motion, 'instantMs')),
      fast: Duration(milliseconds: _int(motion, 'fastMs')),
      normal: Duration(milliseconds: _int(motion, 'normalMs')),
      slow: Duration(milliseconds: _int(motion, 'slowMs')),
      emphasis: Duration(milliseconds: _int(motion, 'emphasisMs')),
      standardCurve: _parseCurve(_string(motion, 'standardCurve')),
      emphasizedCurve: _parseCurve(_string(motion, 'emphasizedCurve')),
    ),
    layers: LxLayerTokens(
      base: _int(layers, 'base'),
      raised: _int(layers, 'raised'),
      sticky: _int(layers, 'sticky'),
      dropdown: _int(layers, 'dropdown'),
      overlay: _int(layers, 'overlay'),
      modal: _int(layers, 'modal'),
      toast: _int(layers, 'toast'),
      tooltip: _int(layers, 'tooltip'),
    ),
    controls: LxControlSizeTokens(
      small: _double(controls, 'small'),
      medium: _double(controls, 'medium'),
      large: _double(controls, 'large'),
      touch: _double(controls, 'touch'),
    ),
  );
}

String _curveName(Curve curve) {
  if (curve == Curves.linear) return 'linear';
  if (curve == Curves.easeIn) return 'easeIn';
  if (curve == Curves.easeOut) return 'easeOut';
  if (curve == Curves.easeInOut) return 'easeInOut';
  if (curve == Curves.easeOutCubic) return 'easeOutCubic';
  if (curve == Curves.easeInOutCubic) return 'easeInOutCubic';
  throw const FormatException(
    'Custom animation curves cannot be exported as portable tokens.',
  );
}

Curve _parseCurve(String value) => switch (value) {
  'linear' => Curves.linear,
  'easeIn' => Curves.easeIn,
  'easeOut' => Curves.easeOut,
  'easeInOut' => Curves.easeInOut,
  'easeOutCubic' => Curves.easeOutCubic,
  'easeInOutCubic' => Curves.easeInOutCubic,
  _ => throw FormatException('Unsupported animation curve "$value".'),
};

Map<String, Object?> _object(Map<String, Object?> source, String key) {
  final value = source[key];
  if (value is! Map) throw FormatException('tokens.$key must be an object.');
  return Map<String, Object?>.from(value);
}

String _string(Map<String, Object?> source, String key) {
  final value = source[key];
  if (value is! String) throw FormatException('Token "$key" must be a string.');
  return value;
}

bool _bool(Map<String, Object?> source, String key) {
  final value = source[key];
  if (value is! bool) throw FormatException('Token "$key" must be a boolean.');
  return value;
}

double _double(Map<String, Object?> source, String key) {
  final value = source[key];
  if (value is! num || !value.isFinite) {
    throw FormatException('Token "$key" must be a finite number.');
  }
  return value.toDouble();
}

int _int(Map<String, Object?> source, String key) {
  final value = source[key];
  if (value is! int) throw FormatException('Token "$key" must be an integer.');
  return value;
}

T _enumValue<T extends Enum>(List<T> values, String name, String path) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  throw FormatException('Unsupported value "$name" for $path.');
}
