import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_palette.dart';
import 'package:logixa_design_system/src/tokens/lx_token_document.dart';

/// Converts a runtime [LxPalette] into the portable Universal Tokens format.
extension LxPaletteTokenExport on LxPalette {
  /// Exports every required and optional palette color without losing alpha.
  LxTokenDocument toTokenDocument({String name = 'Logixa Palette'}) {
    final colors = <String, Object?>{
      'primary': _encodeColor(primary),
      'primaryDark': _encodeColor(primaryDark),
      'accent': _encodeColor(accent),
      'background': _encodeColor(background),
      'surface': _encodeColor(surface),
      'border': _encodeColor(border),
      'textPrimary': _encodeColor(textPrimary),
      'textSecondary': _encodeColor(textSecondary),
      'textMuted': _encodeColor(textMuted),
      'success': _encodeColor(success),
      'warning': _encodeColor(warning),
      'danger': _encodeColor(danger),
      'onPrimary': _encodeColor(onPrimary),
      'onDanger': _encodeColor(onDanger),
      'brightness': isDark ? 'dark' : 'light',
    };

    final optionalColors = <String, Color?>{
      'sidebarStart': sidebarStart,
      'sidebarEnd': sidebarEnd,
      'surfaceElevated': surfaceElevated,
      'surfaceSubtle': surfaceSubtle,
      'shadowColor': shadowColor,
      'highlightColor': highlightColor,
      'info': info,
      'successSoft': successSoft,
      'warningSoft': warningSoft,
      'dangerSoft': dangerSoft,
      'infoSoft': infoSoft,
    };
    for (final entry in optionalColors.entries) {
      final color = entry.value;
      if (color != null) colors[entry.key] = _encodeColor(color);
    }

    return LxTokenDocument(
      name: name,
      tokens: <String, Object?>{'color': colors},
    );
  }
}

/// Restores an [LxPalette] from the `color` token section.
extension LxPaletteTokenImport on LxTokenDocument {
  /// Imports all palette roles and preserves absent optional roles as null.
  ///
  /// Two layouts are accepted so tooling authors can either serialise the
  /// flat `color.<role>` form produced by [LxPaletteTokenExport] or the nested
  /// cross-framework layout (`color.brand.primary`, `color.surface.default`,
  /// `color.text.primary`, ...) described in `doc/UNIVERSAL_TOKENS.md`.
  /// Nested values may be whole-value aliases such as
  /// `"{color.brand.primary}"`; aliases inside the palettes are resolved
  /// locally and fail fast on cycles or missing targets.
  LxPalette toLxPalette() {
    final section = tokens['color'];
    if (section is! Map) {
      throw const FormatException('tokens.color must be an object.');
    }
    final flat = Map<String, Object?>.from(section);

    // Flatten nested groups to dotted paths while preserving flat keys.
    final aliases = <String, String>{};
    void collect(Map<Object?, Object?> map, String prefix) {
      for (final entry in map.entries) {
        final key = '${prefix.isEmpty ? '' : '$prefix.'}${entry.key}';
        final value = entry.value;
        if (value is Map) {
          collect(value, key);
        } else if (value is String && _aliasPattern.hasMatch(value)) {
          aliases[key] = _aliasPattern.firstMatch(value)!.group(1)!;
        }
      }
    }

    collect(section, '');

    String resolveAlias(String path, [Set<String>? active]) {
      final seen = active ?? <String>{};
      if (!seen.add(path)) {
        throw FormatException('Circular palette alias at {${aliases[path]}}.');
      }
      final target = aliases[path]!;
      final resolved = aliases.containsKey(target)
          ? resolveAlias(target, seen)
          : target;
      if (resolved == path) {
        throw FormatException('Circular palette alias at {$path}.');
      }
      return resolved;
    }

    String? rawAt(String flatKey, String nestedPath) {
      // Nested groups are unambiguous: the nested path is probed first and,
      // when present, is authoritative. A flat role that happens to share a
      // group name (for example flat `color.primary` next to the
      // `color.primaryDark` leaf) therefore never shadows a nested color.
      // NOTE: `containsKey` is used instead of a null check so maps that store
      // the actual JSON `null` value are still treated as present.
      final hasNested = _hasPath(section, nestedPath);
      final nestedValue = hasNested ? _valueAtPath(section, nestedPath) : null;
      if (hasNested) {
        if (nestedValue is! String) {
          throw FormatException(
            'tokens.color.$nestedPath must be a color string.',
          );
        }
        return aliases.containsKey(nestedPath)
            ? resolveAlias(nestedPath)
            : nestedValue;
      }
      // Fall back to the flat layout produced by [LxPaletteTokenExport].
      final value = flat[flatKey];
      if (value == null) return null;
      if (value is! String) {
        throw FormatException('tokens.color.$flatKey must be a color string.');
      }
      return value;
    }

    Color requiredColor(String key, String nestedPath) {
      final value = rawAt(key, nestedPath);
      if (value is! String) {
        throw FormatException(
          'tokens.color.$key must be a color string (got ${value.runtimeType}).',
        );
      }
      return _decodeColor(value, 'tokens.color.$key');
    }

    Color? optionalColor(String key, String nestedPath) {
      final value = rawAt(key, nestedPath);
      if (value == null) return null;
      return _decodeColor(value, 'tokens.color.$key');
    }

    // Brightness lives at `color.brightness` in flat documents and at
    // `color.mode.brightness` in nested documents. Some nested files also carry
    // a `color.extended.brightness` hint; use it only when no explicit
    // brightness value exists so the explicit setting always wins.
    final brightnessValue =
        rawAt('brightness', 'mode.brightness') ??
        _valueAtPath(section, 'extended.brightness');
    final brightness = switch (brightnessValue) {
      'light' => Brightness.light,
      'dark' => Brightness.dark,
      _ => throw const FormatException(
        'tokens.color.brightness must be "light" or "dark".',
      ),
    };

    // Extended roles are optional on input. A document that cannot provide
    // them (including an empty/null value) keeps the role null instead of
    // failing the whole palette import.
    Color? extended(String flatKey, String nestedPath) {
      try {
        return optionalColor(flatKey, 'extended.$flatKey') ??
            optionalColor(flatKey, nestedPath);
      } on FormatException {
        return null;
      }
    }

    return LxPalette(
      primary: requiredColor('primary', 'brand.primary'),
      primaryDark: requiredColor('primaryDark', 'brand.primaryDark'),
      accent: requiredColor('accent', 'brand.accent'),
      background: requiredColor('background', 'surface.background'),
      surface: requiredColor('surface', 'surface.default'),
      border: requiredColor('border', 'surface.border'),
      textPrimary: requiredColor('textPrimary', 'text.primary'),
      textSecondary: requiredColor('textSecondary', 'text.secondary'),
      textMuted: requiredColor('textMuted', 'text.muted'),
      success: requiredColor('success', 'semantic.success'),
      warning: requiredColor('warning', 'semantic.warning'),
      danger: requiredColor('danger', 'semantic.danger'),
      onPrimary: requiredColor('onPrimary', 'on.primary'),
      onDanger: requiredColor('onDanger', 'on.danger'),
      brightness: brightness,
      sidebarStart: extended('sidebarStart', 'extended.sidebarStart'),
      sidebarEnd: extended('sidebarEnd', 'extended.sidebarEnd'),
      surfaceElevated: extended('surfaceElevated', 'extended.surfaceElevated'),
      surfaceSubtle: extended('surfaceSubtle', 'extended.surfaceSubtle'),
      shadowColor: extended('shadowColor', 'extended.shadowColor'),
      highlightColor: extended('highlightColor', 'extended.highlightColor'),
      info: extended('info', 'extended.info'),
      successSoft: extended('successSoft', 'extended.successSoft'),
      warningSoft: extended('warningSoft', 'extended.warningSoft'),
      dangerSoft: extended('dangerSoft', 'extended.dangerSoft'),
      infoSoft: extended('infoSoft', 'extended.infoSoft'),
    );
  }
}

final RegExp _aliasPattern = RegExp(r'^\{([A-Za-z0-9_.-]+)\}$');

/// Returns the value at a dotted [path] inside a decoded token map, or null.
Object? _valueAtPath(Map<dynamic, dynamic> root, String path) {
  Object? current = root;
  for (final part in path.split('.')) {
    if (current is! Map || !current.containsKey(part)) return null;
    current = current[part];
  }
  return current;
}

/// Returns true when every segment of the dotted [path] exists in [root].
bool _hasPath(Map<dynamic, dynamic> root, String path) {
  Object? current = root;
  for (final part in path.split('.')) {
    if (current is! Map || !current.containsKey(part)) return false;
    current = current[part];
  }
  return true;
}

String _encodeColor(Color color) =>
    '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

/// Decodes portable CSS hex colors (`#RRGGBB` or `#RRGGBBAA`) and Flutter's
/// lossless `#AARRGGBB` form into an opaque or translucent [Color].
///
/// Six-digit values are treated as opaque so shared web tokens
/// (`#2563EB`) can be imported without manual conversion.
Color _decodeColor(String source, String path) {
  final value = source.trim();
  if (RegExp(r'^#[0-9A-Fa-f]{8}$').hasMatch(value)) {
    return Color(int.parse(value.substring(1), radix: 16));
  }
  if (RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(value)) {
    return Color(0xFF000000 | int.parse(value.substring(1), radix: 16));
  }
  throw FormatException('$path must use #AARRGGBB or #RRGGBB hex format.');
}
