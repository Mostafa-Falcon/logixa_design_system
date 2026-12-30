import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_palette.dart';
import 'package:logixa_design_system/src/tokens/lx_spacing.dart';
import 'package:logixa_design_system/src/tokens/lx_theme.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/tokens/lx_typography.dart';

enum _PersistSlot { mode, direction, density }

/// Lightweight interface for persisting and restoring theme preferences
/// (e.g. via SharedPreferences, Hive, or HydratedBloc) without adding direct
/// third-party dependencies to logixa_design_system.
abstract interface class LxThemeStorageAdapter {
  /// Save current dark mode selection.
  Future<void> saveThemeMode(bool isDark);

  /// Load dark mode selection. Returns null if no preference is stored.
  Future<bool?> loadThemeMode();

  /// Save current text direction.
  Future<void> saveTextDirection(TextDirection direction);

  /// Load text direction. Returns null if no preference is stored.
  Future<TextDirection?> loadTextDirection();

  /// Save current density preference.
  Future<void> saveDensity(LxDensity density);

  /// Load density preference. Returns null if no preference is stored.
  Future<LxDensity?> loadDensity();
}

/// Optional extension for adapters that can persist a complete named theme
/// profile. Implement this alongside [LxThemeStorageAdapter] to enable full
/// Theme Studio save/restore without adding a storage dependency.
abstract interface class LxThemeProfileStorageAdapter {
  /// Persist a serialized profile produced by [LxThemeController.exportThemeJson].
  Future<void> saveThemeProfile(String json);

  /// Return a previously saved serialized profile, or null when absent.
  Future<String?> loadThemeProfile();
}

/// Optional key-value contract for persisting multiple named theme profiles.
///
/// Implement this alongside [LxThemeStorageAdapter] to let an application keep
/// any number of named profiles (for example "brand-light", "night-ops",
/// "presentation") without adding a storage dependency to the package.
abstract interface class LxThemeProfileStoreAdapter {
  /// Persist [json] under a caller-chosen profile [name].
  Future<void> saveNamedProfile(String name, String json);

  /// List every stored profile name.
  Future<List<String>> listNamedProfiles();

  /// Return a stored profile or null when it no longer exists.
  Future<String?> loadNamedProfile(String name);

  /// Remove a stored profile; removing an unknown name is a no-op.
  Future<void> deleteNamedProfile(String name);
}

/// Runtime controller for dynamically switching light/dark mode, brand
/// palettes, 3D depth/surface style, motion, and RTL/LTR direction across any
/// application.
class LxThemeController extends ChangeNotifier {
  LxThemeController({
    this.storageAdapter,
    this.onStorageError,
    LxPalette lightPalette = const LxPalette.standard(),
    LxPalette darkPalette = const LxPalette.dark(),
    bool isDark = false,
    bool enable3D = true,
    bool enableMotion = true,
    bool enableHaptics = true,
    bool enableHighlight = true,
    bool highContrast = false,
    double depth3D = 1.0,
    LxSurfaceStyle surfaceStyle = LxSurfaceStyle.elevated3D,
    TextDirection textDirection = TextDirection.rtl,
    LxDensity density = LxDensity.comfortable,
    String fontFamily = 'Cairo',
    bool useGoogleFonts = true,
    double radius = 16,
    LxDesignPreset designPreset = LxDesignPreset.corporate,
  }) : _lightPalette = lightPalette,
       _darkPalette = darkPalette,
       _isDark = isDark,
       _enable3D = enable3D,
       _enableMotion = enableMotion,
       _enableHaptics = enableHaptics,
       _enableHighlight = enableHighlight,
       _highContrast = highContrast,
       _depth3D = depth3D.clamp(LxTokens.minDepth3D, LxTokens.maxDepth3D),
       _surfaceStyle = surfaceStyle,
       _textDirection = textDirection,
       _density = density,
       _fontFamily = fontFamily,
       _useGoogleFonts = useGoogleFonts,
       _radius = radius,
       _designPreset = designPreset;

  final LxThemeStorageAdapter? storageAdapter;

  /// Called when a background persistence write fails.
  ///
  /// Theme changes apply to the UI immediately; the write is fire-and-forget
  /// so a slow or failing storage adapter never blocks a rebuild. Failures are
  /// reported here instead of surfacing as an unhandled async error.
  final void Function(Object error, StackTrace stackTrace)? onStorageError;
  LxPalette _lightPalette;
  LxPalette _darkPalette;
  bool _isDark;
  bool _enable3D;
  bool _enableMotion;
  bool _enableHaptics;
  bool _enableHighlight;
  bool _highContrast;
  LxPalette? _preHighContrastLight;
  LxPalette? _preHighContrastDark;
  double _depth3D;
  LxSurfaceStyle _surfaceStyle;
  TextDirection _textDirection;
  LxDensity _density;
  String _fontFamily;
  bool _useGoogleFonts;
  double _radius;
  LxDesignPreset _designPreset;

  /// Monotonic counter used to invalidate in-flight storage reads.
  int _loadGeneration = 0;

  /// True after [dispose]; late async completions must not notify listeners.
  bool _disposed = false;

  /// Bumps the generation so any in-flight [loadFromStorage]/[loadProfile]
  /// result is discarded in favor of the change being made now.
  void _invalidatePendingLoads() => _loadGeneration++;

  LxPalette get lightPalette => _lightPalette;
  set lightPalette(LxPalette value) {
    if (_lightPalette == value) return;
    _lightPalette = value;
    _notify();
  }

  LxPalette get darkPalette => _darkPalette;
  set darkPalette(LxPalette value) {
    if (_darkPalette == value) return;
    _darkPalette = value;
    _notify();
  }

  bool get isDark => _isDark;
  bool get enable3D => _enable3D;
  bool get enableMotion => _enableMotion;
  bool get enableHaptics => _enableHaptics;
  bool get enableHighlight => _enableHighlight;
  bool get highContrast => _highContrast;
  double get depth3D => _depth3D;
  LxSurfaceStyle get surfaceStyle => _surfaceStyle;
  TextDirection get textDirection => _textDirection;
  LxDensity get density => _density;
  String get fontFamily => _fontFamily;
  bool get useGoogleFonts => _useGoogleFonts;
  double get radius => _radius;

  /// Cross-cutting surface and motion personality applied to the theme.
  LxDesignPreset get designPreset => _designPreset;

  LxPalette get activePalette => _isDark ? _darkPalette : _lightPalette;

  LxTokens get tokens => LxTokens(
    palette: activePalette,
    fontFamily: _fontFamily,
    useGoogleFonts: _useGoogleFonts,
    radius: _radius,
    enable3D: _enable3D,
    enableMotion: _enableMotion,
    enableHaptics: _enableHaptics,
    enableHighlight: _enableHighlight,
    highContrast: _highContrast,
    depth3D: _depth3D,
    surfaceStyle: _surfaceStyle,
    textDirection: _textDirection,
    density: _density,
    designPreset: _designPreset,
  );

  ThemeData get themeData => LxTheme.build(tokens);

  /// Auto-load saved theme preferences using [storageAdapter] if provided.
  ///
  /// The load is guarded by a generation counter: any synchronous theme change
  /// (or a newer load) made while the adapter is still reading bumps the
  /// generation, so the stale read is discarded instead of overwriting the
  /// user's newer choice. A disposed controller ignores late results entirely.
  Future<void> loadFromStorage() async {
    final adapter = storageAdapter;
    if (adapter == null || _disposed) return;

    final generation = ++_loadGeneration;
    final dark = await adapter.loadThemeMode();
    final dir = await adapter.loadTextDirection();
    final den = await adapter.loadDensity();

    // Discard results that lost the race to a newer change or a dispose.
    if (_disposed || generation != _loadGeneration) return;

    var changed = false;
    if (dark != null && dark != _isDark) {
      _isDark = dark;
      changed = true;
    }
    if (dir != null && dir != _textDirection) {
      _textDirection = dir;
      changed = true;
    }
    if (den != null && den != _density) {
      _density = den;
      changed = true;
    }
    if (changed) _notify();
  }

  /// Serialize the complete theme configuration as versioned JSON.
  /// The schema is intentionally independent of Flutter's ThemeData shape.
  String exportThemeJson({bool pretty = true}) {
    final data = <String, Object?>{
      'schemaVersion': 2,
      'isDark': _isDark,
      'lightPalette': _paletteToJson(_preHighContrastLight ?? _lightPalette),
      'darkPalette': _paletteToJson(_preHighContrastDark ?? _darkPalette),
      'enable3D': _enable3D,
      'enableMotion': _enableMotion,
      'enableHaptics': _enableHaptics,
      'enableHighlight': _enableHighlight,
      'highContrast': _highContrast,
      'depth3D': _depth3D,
      'surfaceStyle': _surfaceStyle.name,
      'textDirection': _textDirection.name,
      'density': _density.name,
      'fontFamily': _fontFamily,
      'useGoogleFonts': _useGoogleFonts,
      'radius': _radius,
      'designPreset': _designPreset.name,
    };
    return pretty
        ? const JsonEncoder.withIndent('  ').convert(data)
        : jsonEncode(data);
  }

  /// Apply a versioned JSON theme profile. Invalid profiles throw
  /// [FormatException] and leave the current controller state unchanged.
  void importThemeJson(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException {
      rethrow;
    }
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Theme profile must be a JSON object.');
    }
    // Capture the validated map so nested parser closures retain its promotion.
    // Schema v1 profiles predate `designPreset`; they migrate to v2 by taking
    // the corporate default. Any other version is rejected explicitly.
    final profile = decoded;
    final schemaVersion = profile['schemaVersion'];
    if (schemaVersion == 1) {
      profile['designPreset'] = LxDesignPreset.corporate.name;
    } else if (schemaVersion != 2) {
      throw const FormatException('Unsupported theme profile schema version.');
    }
    // Reject keys the active schema does not know about. Silently ignoring a
    // typo (e.g. `enabled3D`) would hide a broken profile from its author.
    for (final key in profile.keys) {
      if (!_knownProfileKeys.contains(key)) {
        throw FormatException('Unknown theme profile field: $key');
      }
    }

    bool readBool(String key, bool fallback) {
      final value = profile[key];
      if (value == null) return fallback;
      if (value is! bool) throw FormatException('Invalid boolean: $key');
      return value;
    }

    double readDouble(String key, double fallback, double min, double max) {
      final value = profile[key];
      if (value == null) return fallback;
      if (value is! num || !value.isFinite) {
        throw FormatException('Invalid number: $key');
      }
      if (value < min || value > max) {
        throw FormatException('Out-of-range value: $key');
      }
      return value.toDouble();
    }

    T readEnum<T extends Enum>(String key, List<T> values, T fallback) {
      final value = profile[key];
      if (value == null) return fallback;
      if (value is! String) throw FormatException('Invalid enum: $key');
      return values.firstWhere(
        (item) => item.name == value,
        orElse: () => throw FormatException('Unknown $key: $value'),
      );
    }

    final light = profile['lightPalette'] == null
        ? (_preHighContrastLight ?? _lightPalette)
        : _paletteFromJson(profile['lightPalette'], Brightness.light);
    final dark = profile['darkPalette'] == null
        ? (_preHighContrastDark ?? _darkPalette)
        : _paletteFromJson(profile['darkPalette'], Brightness.dark);
    final directionName = profile['textDirection'];
    final direction = directionName == null
        ? _textDirection
        : directionName == 'rtl'
        ? TextDirection.rtl
        : directionName == 'ltr'
        ? TextDirection.ltr
        : throw const FormatException('Invalid textDirection.');
    final font = profile['fontFamily'] ?? _fontFamily;
    // Font family names are identifiers; reject empty or punctuation-only
    // names so the typography fallback chain never receives garbage.
    if (font is! String || !_fontFamilyPattern.hasMatch(font)) {
      throw const FormatException('Invalid fontFamily.');
    }

    // Parse and validate everything before mutating observable state.
    final nextDarkMode = readBool('isDark', _isDark);
    final next3D = readBool('enable3D', _enable3D);
    final nextMotion = readBool('enableMotion', _enableMotion);
    final nextHaptics = readBool('enableHaptics', _enableHaptics);
    final nextHighlight = readBool('enableHighlight', _enableHighlight);
    final nextHighContrast = readBool('highContrast', _highContrast);
    final nextDepth = readDouble(
      'depth3D',
      _depth3D,
      LxTokens.minDepth3D,
      LxTokens.maxDepth3D,
    );
    final nextRadius = readDouble('radius', _radius, 6, 28);
    final nextSurface = readEnum<LxSurfaceStyle>(
      'surfaceStyle',
      LxSurfaceStyle.values,
      _surfaceStyle,
    );
    final nextDensity = readEnum<LxDensity>(
      'density',
      LxDensity.values,
      _density,
    );
    final nextGoogleFonts = readBool('useGoogleFonts', _useGoogleFonts);
    final nextDesignPreset = readEnum<LxDesignPreset>(
      'designPreset',
      LxDesignPreset.values,
      _designPreset,
    );

    if (nextHighContrast) {
      _preHighContrastLight = light;
      _preHighContrastDark = dark;
      _lightPalette = const LxPalette.highContrastLight();
      _darkPalette = const LxPalette.highContrastDark();
    } else {
      _preHighContrastLight = null;
      _preHighContrastDark = null;
      _lightPalette = light;
      _darkPalette = dark;
    }
    _isDark = nextDarkMode;
    _enable3D = next3D;
    _enableMotion = nextMotion;
    _enableHaptics = nextHaptics;
    _enableHighlight = nextHighlight;
    _highContrast = nextHighContrast;
    _depth3D = nextDepth;
    _radius = nextRadius;
    _surfaceStyle = nextSurface;
    _textDirection = direction;
    _density = nextDensity;
    _fontFamily = font;
    _useGoogleFonts = nextGoogleFonts;
    _designPreset = nextDesignPreset;
    _notify();
  }

  /// Save or restore a complete profile when the configured storage adapter
  /// also implements [LxThemeProfileStorageAdapter].
  Future<bool> saveProfile() async {
    // The profile adapter is optional and may be absent even when the basic
    // theme storage adapter is configured.
    final profileAdapter = switch (storageAdapter) {
      LxThemeProfileStorageAdapter adapter => adapter,
      _ => null,
    };
    if (profileAdapter == null) return false;

    await profileAdapter.saveThemeProfile(exportThemeJson(pretty: false));
    return true;
  }

  Future<bool> loadProfile() async {
    // Keep the optional capability nullable until it has been validated.
    final profileAdapter = switch (storageAdapter) {
      LxThemeProfileStorageAdapter adapter => adapter,
      _ => null,
    };
    if (profileAdapter == null || _disposed) return false;

    final generation = ++_loadGeneration;
    final saved = await profileAdapter.loadThemeProfile();
    // A newer user change, a newer load or a dispose wins over this read.
    if (_disposed || generation != _loadGeneration) return false;
    if (saved == null || saved.isEmpty) return false;
    importThemeJson(saved);
    return true;
  }

  /// Every key accepted by theme profile schema v2.
  static const Set<String> _knownProfileKeys = <String>{
    'schemaVersion',
    'isDark',
    'lightPalette',
    'darkPalette',
    'enable3D',
    'enableMotion',
    'enableHaptics',
    'enableHighlight',
    'highContrast',
    'depth3D',
    'surfaceStyle',
    'textDirection',
    'density',
    'fontFamily',
    'useGoogleFonts',
    'radius',
    'designPreset',
  };

  /// Letters, digits, spaces, `-` and `_`; must start with a letter.
  static final RegExp _fontFamilyPattern = RegExp(r'^[A-Za-z][\w \-]{0,63}$');

  static Map<String, Object?> _paletteToJson(LxPalette palette) => {
    'primary': palette.primary.toARGB32(),
    'primaryDark': palette.primaryDark.toARGB32(),
    'accent': palette.accent.toARGB32(),
    'background': palette.background.toARGB32(),
    'surface': palette.surface.toARGB32(),
    'border': palette.border.toARGB32(),
    'textPrimary': palette.textPrimary.toARGB32(),
    'textSecondary': palette.textSecondary.toARGB32(),
    'textMuted': palette.textMuted.toARGB32(),
    'success': palette.success.toARGB32(),
    'warning': palette.warning.toARGB32(),
    'danger': palette.danger.toARGB32(),
    'onPrimary': palette.onPrimary.toARGB32(),
    'onDanger': palette.onDanger.toARGB32(),
    'brightness': palette.brightness.name,
    'sidebarStart': palette.sidebarStart?.toARGB32(),
    'sidebarEnd': palette.sidebarEnd?.toARGB32(),
    'surfaceElevated': palette.surfaceElevated?.toARGB32(),
    'surfaceSubtle': palette.surfaceSubtle?.toARGB32(),
    'shadowColor': palette.shadowColor?.toARGB32(),
    'highlightColor': palette.highlightColor?.toARGB32(),
    'info': palette.info?.toARGB32(),
    'successSoft': palette.successSoft?.toARGB32(),
    'warningSoft': palette.warningSoft?.toARGB32(),
    'dangerSoft': palette.dangerSoft?.toARGB32(),
    'infoSoft': palette.infoSoft?.toARGB32(),
  };

  static LxPalette _paletteFromJson(Object? source, Brightness fallback) {
    if (source is! Map<String, dynamic>) {
      throw const FormatException('Palette must be a JSON object.');
    }
    Color requiredColor(String key) {
      final value = source[key];
      if (value is! int || value < 0 || value > 0xFFFFFFFF) {
        throw FormatException('Invalid palette color: $key');
      }
      return Color(value);
    }

    Color? optionalColor(String key) {
      final value = source[key];
      if (value == null) return null;
      if (value is! int || value < 0 || value > 0xFFFFFFFF) {
        throw FormatException('Invalid palette color: $key');
      }
      return Color(value);
    }

    final brightnessName = source['brightness'] ?? fallback.name;
    if (brightnessName is! String ||
        !{'light', 'dark'}.contains(brightnessName)) {
      throw const FormatException('Invalid palette brightness.');
    }
    return LxPalette(
      primary: requiredColor('primary'),
      primaryDark: requiredColor('primaryDark'),
      accent: requiredColor('accent'),
      background: requiredColor('background'),
      surface: requiredColor('surface'),
      border: requiredColor('border'),
      textPrimary: requiredColor('textPrimary'),
      textSecondary: requiredColor('textSecondary'),
      textMuted: requiredColor('textMuted'),
      success: requiredColor('success'),
      warning: requiredColor('warning'),
      danger: requiredColor('danger'),
      onPrimary: optionalColor('onPrimary') ?? Colors.white,
      onDanger: optionalColor('onDanger') ?? Colors.white,
      brightness: brightnessName == 'dark' ? Brightness.dark : Brightness.light,
      sidebarStart: optionalColor('sidebarStart'),
      sidebarEnd: optionalColor('sidebarEnd'),
      surfaceElevated: optionalColor('surfaceElevated'),
      surfaceSubtle: optionalColor('surfaceSubtle'),
      shadowColor: optionalColor('shadowColor'),
      highlightColor: optionalColor('highlightColor'),
      info: optionalColor('info'),
      successSoft: optionalColor('successSoft'),
      warningSoft: optionalColor('warningSoft'),
      dangerSoft: optionalColor('dangerSoft'),
      infoSoft: optionalColor('infoSoft'),
    );
  }

  /// Notifies listeners only while the controller is still alive.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _invalidatePendingLoads();
    super.dispose();
  }

  final Map<_PersistSlot, Future<void>> _persistQueues =
      <_PersistSlot, Future<void>>{};

  /// Enqueues storage writes sequentially per persistence slot so rapid user
  /// toggles (`dark -> light`) always complete in invocation order, while the
  /// first write to an idle slot begins immediately.
  ///
  /// Lifecycle: a write that is already in flight when [dispose] is called is
  /// allowed to settle, but every step still queued behind it is dropped by
  /// the `_disposed` guard in `runStep` so a disposed controller never starts
  /// a new write. Pending entries still drain from `_persistQueues`, so
  /// [waitForPendingWrites] completes instead of hanging.
  void _enqueuePersist(
    _PersistSlot slot,
    Future<void> Function(LxThemeStorageAdapter adapter) write,
  ) {
    final adapter = storageAdapter;
    if (adapter == null || _disposed) return;
    _invalidatePendingLoads();

    Future<void> runStep() async {
      if (_disposed) return;
      try {
        await write(adapter);
      } on Object catch (error, stackTrace) {
        // A broken storage adapter must not poison the queue. Isolate the
        // callback too: if it throws, later queued writes still run and the
        // fire-and-forget future remains settled.
        try {
          onStorageError?.call(error, stackTrace);
        } on Object {
          // Intentionally ignored: reporting failures cannot fail persistence.
        }
      }
    }

    final existing = _persistQueues[slot];
    late final Future<void> step;
    step = (existing == null ? runStep() : existing.then((_) => runStep()))
        .whenComplete(() {
          if (identical(_persistQueues[slot], step)) {
            _persistQueues.remove(slot);
          }
        });
    _persistQueues[slot] = step;
    unawaited(step);
  }

  /// Waits for any queued background persistence writes to settle.
  @visibleForTesting
  Future<void> waitForPendingWrites() async {
    while (_persistQueues.isNotEmpty) {
      await Future.wait<void>(List<Future<void>>.of(_persistQueues.values));
    }
  }

  /// Whether any background persistence write is still pending.
  @visibleForTesting
  bool get hasPendingWrites => _persistQueues.isNotEmpty;

  void toggleDark() {
    setDark(!_isDark);
  }

  void setDark(bool value) {
    if (_isDark == value) return;
    _isDark = value;
    _enqueuePersist(
      _PersistSlot.mode,
      (adapter) => adapter.saveThemeMode(value),
    );
    _notify();
  }

  void toggle3D() {
    _enable3D = !_enable3D;
    _notify();
  }

  void set3D(bool value) {
    if (_enable3D == value) return;
    _enable3D = value;
    _notify();
  }

  void setDepth3D(double value) {
    final clamped = value.clamp(LxTokens.minDepth3D, LxTokens.maxDepth3D);
    if (_depth3D == clamped) return;
    _depth3D = clamped;
    _notify();
  }

  void setSurfaceStyle(LxSurfaceStyle style) {
    if (_surfaceStyle == style) return;
    _surfaceStyle = style;
    _notify();
  }

  void toggleMotion() {
    setMotion(!_enableMotion);
  }

  /// Enables or disables motion globally without changing other theme tokens.
  void setMotion(bool value) {
    if (_enableMotion == value) return;
    _enableMotion = value;
    _notify();
  }

  void toggleHaptics() {
    _enableHaptics = !_enableHaptics;
    _notify();
  }

  void setHaptics(bool value) {
    if (_enableHaptics == value) return;
    _enableHaptics = value;
    _notify();
  }

  void toggleHighlight() {
    setHighlight(!_enableHighlight);
  }

  void setHighlight(bool value) {
    if (_enableHighlight == value) return;
    _enableHighlight = value;
    _notify();
  }

  void toggleHighContrast() {
    setHighContrast(!_highContrast);
  }

  void setHighContrast(bool value) {
    if (_highContrast == value) return;
    _highContrast = value;
    if (value) {
      // Preserve the application's brand palettes so users can leave the
      // accessibility mode without losing their custom theme.
      _preHighContrastLight = _lightPalette;
      _preHighContrastDark = _darkPalette;
      _lightPalette = const LxPalette.highContrastLight();
      _darkPalette = const LxPalette.highContrastDark();
    } else {
      _lightPalette = _preHighContrastLight ?? _lightPalette;
      _darkPalette = _preHighContrastDark ?? _darkPalette;
      _preHighContrastLight = null;
      _preHighContrastDark = null;
    }
    _notify();
  }

  void toggleDirection() {
    setDirection(
      _textDirection == TextDirection.rtl
          ? TextDirection.ltr
          : TextDirection.rtl,
    );
  }

  void setDirection(TextDirection dir) {
    if (_textDirection == dir) return;
    _textDirection = dir;
    _enqueuePersist(
      _PersistSlot.direction,
      (adapter) => adapter.saveTextDirection(dir),
    );
    _notify();
  }

  void setDensity(LxDensity value) {
    if (_density == value) return;
    _density = value;
    _enqueuePersist(
      _PersistSlot.density,
      (adapter) => adapter.saveDensity(value),
    );
    _notify();
  }

  void setPalettes({LxPalette? light, LxPalette? dark}) {
    var changed = false;
    if (light != null && _lightPalette != light) {
      _lightPalette = light;
      changed = true;
    }
    if (dark != null && _darkPalette != dark) {
      _darkPalette = dark;
      changed = true;
    }
    if (changed) _notify();
  }

  void setFontFamily(String family) {
    if (_fontFamily == family) return;
    _fontFamily = family;
    _notify();
  }

  void setFontPreset(LxFontPreset preset) => setFontFamily(preset.familyName);

  void setUseGoogleFonts(bool value) {
    if (_useGoogleFonts == value) return;
    _useGoogleFonts = value;
    _notify();
  }

  void setRadius(double value) {
    final clamped = value.clamp(6.0, 28.0);
    if (_radius == clamped) return;
    _radius = clamped;
    _notify();
  }

  /// Switch the whole visual/motion personality in one call.
  void setDesignPreset(LxDesignPreset preset) {
    if (_designPreset == preset) return;
    _designPreset = preset;
    _notify();
  }
}

/// Exposes an [LxThemeController] down the widget tree so any page or navbar
/// button can toggle theme, 3D depth, or direction cleanly.
class LxThemeScope extends InheritedNotifier<LxThemeController> {
  const LxThemeScope({
    required LxThemeController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static LxThemeController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LxThemeScope>()?.notifier;

  static LxThemeController of(BuildContext context) {
    final controller = maybeOf(context);
    assert(controller != null, 'No LxThemeScope found in context.');
    return controller!;
  }
}
