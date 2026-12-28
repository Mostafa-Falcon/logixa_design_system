import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Material recipes supported by [LxMaterialSurface].
///
/// These are lightweight Flutter paint effects, not a real-time 3D renderer.
enum LxMaterialPreset {
  flat,
  elevated,
  neumorphic,
  glass,
  frosted,
  metallic,
  holographic,
  neon,
}

/// Reusable lighting configuration for Logixa surfaces.
@immutable
class LxLighting {
  const LxLighting({
    this.enabled = true,
    this.color,
    this.intensity = 0.16,
    this.radius = 1.25,
    this.alignment = Alignment.topLeft,
    this.followPointer = true,
  }) : assert(
         intensity >= 0 && intensity <= 1,
         'intensity must be between 0 and 1',
       ),
       assert(radius > 0, 'radius must be greater than 0');

  final bool enabled;
  final Color? color;
  final double intensity;
  final double radius;
  final Alignment alignment;
  final bool followPointer;
}

/// Named shadow recipes to keep elevation consistent across applications.
abstract final class LxShadowPresets {
  static List<BoxShadow> none() => const [];

  static List<BoxShadow> subtle(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.07),
      blurRadius: 10,
      offset: const Offset(0, 3),
    ),
  ];

  static List<BoxShadow> floating(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.12),
      blurRadius: 28,
      spreadRadius: -4,
      offset: const Offset(0, 14),
    ),
    BoxShadow(
      color: color.withValues(alpha: 0.05),
      blurRadius: 5,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> dramatic(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.20),
      blurRadius: 42,
      spreadRadius: -8,
      offset: const Offset(0, 22),
    ),
    BoxShadow(
      color: color.withValues(alpha: 0.08),
      blurRadius: 12,
      offset: const Offset(0, 5),
    ),
  ];

  static List<BoxShadow> neumorphic(Color shadow, Color highlight) => [
    BoxShadow(
      color: shadow.withValues(alpha: 0.16),
      blurRadius: 18,
      offset: const Offset(7, 7),
    ),
    BoxShadow(
      color: highlight.withValues(alpha: 0.72),
      blurRadius: 18,
      offset: const Offset(-7, -7),
    ),
  ];
}

/// A configurable surface with optional material, lighting and depth effects.
///
/// Keep [preset] at [LxMaterialPreset.flat] for dense enterprise screens.
/// Blur and pointer lighting are opt-in because they can be expensive on
/// lower-end devices and large scrolling lists.
class LxMaterialSurface extends StatefulWidget {
  const LxMaterialSurface({
    super.key,
    required this.child,
    this.preset = LxMaterialPreset.elevated,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.color,
    this.accentColor,
    this.borderColor,
    this.shadowColor,
    this.lighting = const LxLighting(),
    this.blur = 14,
    this.elevation = 1,
    this.clipBehavior = Clip.antiAlias,
    this.useDepthTheme = true,
  }) : assert(blur >= 0, 'blur must be non-negative'),
       assert(elevation >= 0, 'elevation must be non-negative');

  final Widget child;
  final LxMaterialPreset preset;

  /// When true, lighting defaults can be inherited from an ancestor
  /// [LxDepthTheme]; explicit [lighting] values always win.
  final bool useDepthTheme;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Color? color;
  final Color? accentColor;
  final Color? borderColor;
  final Color? shadowColor;
  final LxLighting lighting;
  final double blur;
  final double elevation;
  final Clip clipBehavior;

  @override
  State<LxMaterialSurface> createState() => _LxMaterialSurfaceState();
}

class _LxMaterialSurfaceState extends State<LxMaterialSurface> {
  Alignment _lightPosition = Alignment.topLeft;

  void _updateLight(Offset localPosition, Size size) {
    if (!widget.lighting.followPointer ||
        size.isEmpty ||
        !size.width.isFinite ||
        !size.height.isFinite) {
      return;
    }
    final x = ((localPosition.dx / size.width) * 2 - 1).clamp(-1.0, 1.0);
    final y = ((localPosition.dy / size.height) * 2 - 1).clamp(-1.0, 1.0);
    final next = Alignment(x, y);
    if ((_lightPosition.x - next.x).abs() < 0.015 &&
        (_lightPosition.y - next.y).abs() < 0.015) {
      return;
    }
    setState(() => _lightPosition = next);
  }

  void _resetLight() {
    if (_lightPosition == widget.lighting.alignment) return;
    setState(() => _lightPosition = widget.lighting.alignment);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = widget.color ?? theme.colorScheme.surface;
    final accent = widget.accentColor ?? theme.colorScheme.primary;
    final border = widget.borderColor ?? theme.colorScheme.outlineVariant;
    final shadow = widget.shadowColor ?? theme.shadowColor;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    // Surfaces inherit scene lighting when the caller left the default
    // configuration; explicit lighting on the widget still takes priority.
    final depthTheme = widget.useDepthTheme
        ? LxDepthTheme.maybeOf(context)
        : null;
    final tokens = widget.useDepthTheme ? LxTokens.maybeOf(context) : null;
    final LxLighting lighting;
    if (widget.lighting != const LxLighting()) {
      lighting = widget.lighting;
    } else if (depthTheme != null) {
      lighting = depthTheme.toLighting();
    } else if (tokens != null &&
        tokens.designPreset != LxDesignPreset.corporate) {
      // Non-default design presets drive scene lighting automatically so a
      // single token value is enough to retheme the surface language.
      final mapped = LxDesignPresetMapping.depthFor(tokens.designPreset);
      lighting = LxLighting(
        enabled: tokens.enable3D,
        intensity: LxDepthPresets.lightingFor(mapped).intensity,
        radius: LxDepthPresets.lightingFor(mapped).radius,
        alignment: LxDepthPresets.lightingFor(mapped).alignment,
        followPointer: LxDepthPresets.lightingFor(mapped).followPointer,
      );
    } else {
      lighting = widget.lighting;
    }
    final lightAlignment = lighting.followPointer && !reduceMotion
        ? _lightPosition
        : lighting.alignment;

    final surfaceColor = switch (widget.preset) {
      LxMaterialPreset.glass => base.withValues(alpha: 0.72),
      LxMaterialPreset.frosted => base.withValues(alpha: 0.86),
      _ => base,
    };

    final shadows = switch (widget.preset) {
      LxMaterialPreset.flat ||
      LxMaterialPreset.glass ||
      LxMaterialPreset.frosted => LxShadowPresets.none(),
      LxMaterialPreset.neumorphic => LxShadowPresets.neumorphic(
        shadow,
        theme.colorScheme.surface,
      ),
      LxMaterialPreset.metallic ||
      LxMaterialPreset.holographic ||
      LxMaterialPreset.neon => LxShadowPresets.dramatic(accent),
      LxMaterialPreset.elevated =>
        widget.elevation == 0
            ? LxShadowPresets.none()
            : LxShadowPresets.floating(shadow),
    };

    final gradient = switch (widget.preset) {
      LxMaterialPreset.flat => null,
      LxMaterialPreset.neumorphic => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(base, Colors.white, 0.08)!,
          base,
          Color.lerp(base, shadow, 0.08)!,
        ],
      ),
      LxMaterialPreset.metallic => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(base, Colors.white, 0.30)!,
          base,
          Color.lerp(base, Colors.black, 0.18)!,
        ],
        stops: const [0, 0.48, 1],
      ),
      LxMaterialPreset.holographic => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          accent.withValues(alpha: 0.22),
          base,
          theme.colorScheme.tertiary.withValues(alpha: 0.18),
        ],
      ),
      LxMaterialPreset.neon => LinearGradient(
        colors: [Color.lerp(base, accent, 0.10)!, base],
      ),
      _ => null,
    };

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        gradient: gradient,
        borderRadius: widget.borderRadius,
        border: Border.all(
          color: widget.preset == LxMaterialPreset.neon
              ? accent.withValues(alpha: 0.65)
              : border.withValues(alpha: 0.65),
        ),
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        clipBehavior: widget.clipBehavior,
        child: Stack(
          children: [
            if (lighting.enabled && lighting.intensity > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedContainer(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: lightAlignment,
                        radius: lighting.radius,
                        colors: [
                          (lighting.color ?? accent).withValues(
                            alpha: lighting.intensity,
                          ),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.preset == LxMaterialPreset.metallic ||
                widget.preset == LxMaterialPreset.holographic)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: widget.borderRadius,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.20),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.06),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Padding(padding: widget.padding, child: widget.child),
          ],
        ),
      ),
    );

    if (widget.preset == LxMaterialPreset.glass ||
        widget.preset == LxMaterialPreset.frosted) {
      surface = ClipRRect(
        borderRadius: widget.borderRadius,
        clipBehavior: widget.clipBehavior,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: widget.preset == LxMaterialPreset.glass
                ? widget.blur * 0.55
                : widget.blur,
            sigmaY: widget.preset == LxMaterialPreset.glass
                ? widget.blur * 0.55
                : widget.blur,
          ),
          child: surface,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return MouseRegion(
          onHover: (event) => _updateLight(event.localPosition, size),
          onExit: (_) => _resetLight(),
          child: Listener(
            onPointerMove: (event) {
              if (event.kind == PointerDeviceKind.touch) {
                _updateLight(event.localPosition, size);
              }
            },
            onPointerUp: (_) => _resetLight(),
            onPointerCancel: (_) => _resetLight(),
            child: surface,
          ),
        );
      },
    );
  }
}

/// Batch of material recipes tuned for a whole application or product area.
///
/// Register a preset through [LxDepthTheme] to keep surfaces visually
/// coherent. Each preset only selects recipes; the actual paint work stays in
/// [LxMaterialSurface] and remains optional per widget.
@immutable
class LxMaterialPresetSet {
  const LxMaterialPresetSet({
    required this.card,
    required this.elevated,
    required this.overlay,
  });

  static const LxMaterialPresetSet defaultSet = LxMaterialPresetSet(
    card: LxMaterialPreset.elevated,
    elevated: LxMaterialPreset.elevated,
    overlay: LxMaterialPreset.frosted,
  );

  /// Recipe used for standard content cards and list rows.
  final LxMaterialPreset card;

  /// Recipe used for floating or highlighted surfaces.
  final LxMaterialPreset elevated;

  /// Recipe used for navigation bars, sheets and dialogs.
  final LxMaterialPreset overlay;
}

/// Ready-made visual personalities for [LxDepthTheme].
///
/// Each preset pairs a material set with lighting and ambient glow defaults so
/// an application can switch its entire surface language in one call.
enum LxDepthPreset {
  /// Flat, crisp surfaces for dense data-heavy screens and low-end devices.
  flat,

  /// The default Logixa soft elevation treatment.
  soft,

  /// Tactile embossed surfaces with paired light and shadow shadows.
  neumorphic,

  /// Translucent frosted panels over ambient color.
  glass,

  /// Layered depth with a soft accent halo.
  floating3D,

  /// Sheen-heavy metallic highlights for executive dashboards.
  metallic,

  /// Prismatic accent borders and dramatic glow.
  holographic,

  /// High-contrast neon outlines for dark-mode hero surfaces.
  neon,
}

/// Maps token-level [LxDesignPreset] values to depth and motion defaults.
///
/// Token files stay free of widget imports; this helper lives in the visual
/// engine and is used by `LxMaterialSurface` to derive a depth preset from
/// the active token theme.
abstract final class LxDesignPresetMapping {
  /// Depth preset paired with each design preset.
  static LxDepthPreset depthFor(LxDesignPreset preset) => switch (preset) {
    LxDesignPreset.corporate => LxDepthPreset.soft,
    LxDesignPreset.luxury => LxDepthPreset.metallic,
    LxDesignPreset.minimal => LxDepthPreset.flat,
    LxDesignPreset.playful => LxDepthPreset.neumorphic,
    LxDesignPreset.cinematic => LxDepthPreset.floating3D,
  };
}

/// Resolved lighting settings for a [LxDepthPreset].
@immutable
class LxPresetLighting {
  const LxPresetLighting({
    required this.intensity,
    required this.radius,
    this.alignment = Alignment.topLeft,
    this.followPointer = true,
  });

  /// Neutral baseline matching the constructor defaults; used to detect
  /// whether the caller supplied an explicit lighting override.
  static const LxPresetLighting baseline = LxPresetLighting(
    intensity: 0.16,
    radius: 1.25,
  );

  final double intensity;
  final double radius;
  final Alignment alignment;
  final bool followPointer;
}

/// Resolved ambient glow settings for a [LxDepthTheme].
@immutable
class LxAmbientLighting {
  const LxAmbientLighting({
    this.enabled = true,
    this.alignment = Alignment.topLeft,
    this.intensity = 0.14,
    this.radius = 0.9,
    this.color,
  }) : assert(intensity >= 0 && intensity <= 1, 'intensity must be in [0, 1]'),
       assert(radius > 0, 'radius must be greater than zero');

  /// Neutral baseline matching the constructor defaults.
  static const LxAmbientLighting baseline = LxAmbientLighting();

  final bool enabled;
  final Alignment alignment;
  final double intensity;
  final double radius;
  final Color? color;
}

/// Visual defaults shared by every Logixa surface in a widget subtree.
///
/// Use [preset] to pick a coherent look, or pass explicit materials, lighting
/// and ambient settings to override individual values. Read the nearest
/// configuration with [LxDepthTheme.of] (falls back to [defaultTheme]).
@immutable
class LxDepthTheme extends InheritedWidget {
  const LxDepthTheme({
    required super.child,
    super.key,
    this.preset = LxDepthPreset.soft,
    LxMaterialPresetSet? materials,
    LxPresetLighting? lighting,
    LxAmbientLighting? ambient,
    this.depth = 1,
  }) : materials = materials ?? LxMaterialPresetSet.defaultSet,
       lighting = lighting ?? LxPresetLighting.baseline,
       _explicitAmbient = ambient;

  static const LxDepthTheme defaultTheme = LxDepthTheme(
    child: SizedBox.shrink(),
  );

  final LxDepthPreset preset;
  final LxMaterialPresetSet materials;
  final LxPresetLighting lighting;
  final LxAmbientLighting? _explicitAmbient;
  final double depth;

  /// Ambient configuration derived from [preset] unless explicitly provided.
  LxAmbientLighting get ambient =>
      _explicitAmbient ?? LxDepthPresets.ambientFor(preset, materials.overlay);

  /// Material recipes associated with [preset], merged with explicit overrides.
  LxMaterialPresetSet get effectiveMaterials {
    final base = LxDepthPresets.materialsFor(preset);
    return materials == LxMaterialPresetSet.defaultSet ? base : materials;
  }

  /// Light configuration associated with [preset] unless explicitly provided.
  LxPresetLighting get effectiveLighting {
    if (lighting != LxPresetLighting.baseline) {
      return lighting;
    }
    return LxDepthPresets.lightingFor(preset);
  }

  /// Convenience builder returning a [LxLighting] for [LxMaterialSurface].
  LxLighting toLighting({Color? color, bool? enabled}) {
    final light = effectiveLighting;
    return LxLighting(
      enabled: enabled ?? light.intensity > 0,
      color: color,
      intensity: light.intensity,
      radius: light.radius,
      alignment: light.alignment,
      followPointer: light.followPointer,
    );
  }

  static LxDepthTheme? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LxDepthTheme>();

  static LxDepthTheme of(BuildContext context) =>
      maybeOf(context) ?? defaultTheme;

  @override
  bool updateShouldNotify(LxDepthTheme oldWidget) =>
      oldWidget.preset != preset ||
      oldWidget.materials != materials ||
      oldWidget.lighting != lighting ||
      oldWidget.ambient != ambient ||
      oldWidget.depth != depth;
}

/// Lookup helpers that map each [LxDepthPreset] to coherent visual defaults.
abstract final class LxDepthPresets {
  /// Material recipes for the supplied preset.
  static LxMaterialPresetSet materialsFor(LxDepthPreset preset) =>
      switch (preset) {
        LxDepthPreset.flat => const LxMaterialPresetSet(
          card: LxMaterialPreset.flat,
          elevated: LxMaterialPreset.flat,
          overlay: LxMaterialPreset.flat,
        ),
        LxDepthPreset.soft => LxMaterialPresetSet.defaultSet,
        LxDepthPreset.neumorphic => const LxMaterialPresetSet(
          card: LxMaterialPreset.neumorphic,
          elevated: LxMaterialPreset.neumorphic,
          overlay: LxMaterialPreset.elevated,
        ),
        LxDepthPreset.glass => const LxMaterialPresetSet(
          card: LxMaterialPreset.glass,
          elevated: LxMaterialPreset.frosted,
          overlay: LxMaterialPreset.glass,
        ),
        LxDepthPreset.floating3D => const LxMaterialPresetSet(
          card: LxMaterialPreset.elevated,
          elevated: LxMaterialPreset.elevated,
          overlay: LxMaterialPreset.glass,
        ),
        LxDepthPreset.metallic => const LxMaterialPresetSet(
          card: LxMaterialPreset.metallic,
          elevated: LxMaterialPreset.metallic,
          overlay: LxMaterialPreset.frosted,
        ),
        LxDepthPreset.holographic => const LxMaterialPresetSet(
          card: LxMaterialPreset.holographic,
          elevated: LxMaterialPreset.holographic,
          overlay: LxMaterialPreset.glass,
        ),
        LxDepthPreset.neon => const LxMaterialPresetSet(
          card: LxMaterialPreset.neon,
          elevated: LxMaterialPreset.neon,
          overlay: LxMaterialPreset.frosted,
        ),
      };

  /// Surface lighting defaults for the supplied preset.
  static LxPresetLighting lightingFor(LxDepthPreset preset) => switch (preset) {
    LxDepthPreset.flat => const LxPresetLighting(
      intensity: 0,
      radius: 1,
      followPointer: false,
    ),
    LxDepthPreset.soft => const LxPresetLighting(intensity: 0.14, radius: 1.2),
    LxDepthPreset.neumorphic => const LxPresetLighting(
      intensity: 0.12,
      radius: 1.1,
      followPointer: false,
    ),
    LxDepthPreset.glass => const LxPresetLighting(
      intensity: 0.18,
      radius: 1.25,
    ),
    LxDepthPreset.floating3D => const LxPresetLighting(
      intensity: 0.20,
      radius: 1.3,
    ),
    LxDepthPreset.metallic => const LxPresetLighting(
      intensity: 0.22,
      radius: 1.35,
    ),
    LxDepthPreset.holographic => const LxPresetLighting(
      intensity: 0.24,
      radius: 1.4,
    ),
    LxDepthPreset.neon => const LxPresetLighting(intensity: 0.28, radius: 1.45),
  };

  /// Scene-level ambient glow defaults for the supplied preset.
  static LxAmbientLighting ambientFor(
    LxDepthPreset preset,
    LxMaterialPreset fallbackOverlay,
  ) => switch (preset) {
    LxDepthPreset.flat => const LxAmbientLighting(enabled: false),
    LxDepthPreset.soft => LxAmbientLighting.baseline,
    LxDepthPreset.neumorphic => LxAmbientLighting.baseline,
    LxDepthPreset.glass => const LxAmbientLighting(intensity: 0.22, radius: 1),
    LxDepthPreset.floating3D => const LxAmbientLighting(
      intensity: 0.18,
      radius: 1,
    ),
    LxDepthPreset.metallic => const LxAmbientLighting(
      intensity: 0.16,
      radius: 0.85,
      alignment: Alignment.topRight,
    ),
    LxDepthPreset.holographic => const LxAmbientLighting(
      intensity: 0.26,
      radius: 1.05,
      alignment: Alignment.bottomRight,
    ),
    LxDepthPreset.neon => const LxAmbientLighting(
      intensity: 0.30,
      radius: 1.1,
      alignment: Alignment.bottomLeft,
    ),
  };
}

/// Full-bleed scene wrapper: an ambient colored glow behind [child] plus the
/// inherited [LxDepthTheme] that all Logixa surfaces can read.
///
/// Set [transparent] to `true` when the app already supplies its own backdrop.
/// When reduced motion or the theme's motion switch is off, the ambient glow
/// becomes a static gradient (no pointer tracking and no repainting).
class LxAmbientScene extends StatefulWidget {
  const LxAmbientScene({
    super.key,
    required this.child,
    this.preset = LxDepthPreset.soft,
    this.materials,
    this.lighting,
    this.ambient,
    this.depth = 1,
    this.enabled = true,
    this.transparent = false,
    this.padding,
  });

  final Widget child;
  final LxDepthPreset preset;
  final LxMaterialPresetSet? materials;
  final LxPresetLighting? lighting;
  final LxAmbientLighting? ambient;
  final double depth;
  final bool enabled;
  final bool transparent;
  final EdgeInsetsGeometry? padding;

  @override
  State<LxAmbientScene> createState() => _LxAmbientSceneState();
}

class _LxAmbientSceneState extends State<LxAmbientScene> {
  Alignment _pointer = Alignment.topLeft;

  void _update(Offset localPosition, Size size) {
    if (size.isEmpty) return;
    final x = ((localPosition.dx / size.width) * 2 - 1).clamp(-1.0, 1.0);
    final y = ((localPosition.dy / size.height) * 2 - 1).clamp(-1.0, 1.0);
    final next = Alignment(x, y);
    if ((_pointer.x - next.x).abs() < 0.02 &&
        (_pointer.y - next.y).abs() < 0.02) {
      return;
    }
    setState(() => _pointer = next);
  }

  void _reset(Alignment fallback) {
    if (_pointer == fallback) return;
    setState(() => _pointer = fallback);
  }

  @override
  Widget build(BuildContext context) {
    final theme = LxDepthTheme(
      preset: widget.preset,
      materials: widget.materials,
      lighting: widget.lighting,
      ambient: widget.ambient,
      depth: widget.depth,
      child: widget.child,
    );
    final ambient = theme.ambient;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final active = widget.enabled && ambient.enabled && !reduce;
    final scheme = Theme.of(context).colorScheme;
    final accent = ambient.color ?? scheme.primary;

    return LxDepthTheme(
      preset: widget.preset,
      materials: widget.materials,
      lighting: widget.lighting,
      ambient: widget.ambient,
      depth: widget.depth,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            onHover: active
                ? (event) => _update(event.localPosition, size)
                : null,
            onExit: (_) => _reset(ambient.alignment),
            child: Stack(
              fit: StackFit.passthrough,
              children: <Widget>[
                if (!widget.transparent && ambient.enabled)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedContainer(
                        duration: reduce
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: widget.padding,
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: active ? _pointer : ambient.alignment,
                            radius: ambient.radius,
                            colors: <Color>[
                              accent.withValues(alpha: ambient.intensity),
                              accent.withValues(alpha: ambient.intensity * 0.4),
                              Colors.transparent,
                            ],
                            stops: const <double>[0, 0.45, 1],
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: widget.padding ?? EdgeInsets.zero,
                  child: theme.child,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Adds subtle pointer-driven depth to a child without intercepting gestures.
///
/// [intensity] is deliberately capped to avoid extreme perspective distortion.
class LxParallax extends StatefulWidget {
  const LxParallax({
    super.key,
    required this.child,
    this.intensity = 8,
    this.depth = 1000,
    this.duration = const Duration(milliseconds: 160),
    this.enabled = true,
  }) : assert(
         intensity >= 0 && intensity <= 24,
         'intensity must be between 0 and 24',
       ),
       assert(depth > 0, 'depth must be greater than 0');

  final Widget child;
  final double intensity;
  final double depth;
  final Duration duration;
  final bool enabled;

  @override
  State<LxParallax> createState() => _LxParallaxState();
}

class _LxParallaxState extends State<LxParallax> {
  Offset _offset = Offset.zero;

  void _handlePointer(Offset position, Size size) {
    if (!widget.enabled ||
        size.isEmpty ||
        !size.width.isFinite ||
        !size.height.isFinite) {
      return;
    }
    final x = ((position.dx / size.width) * 2 - 1).clamp(-1.0, 1.0);
    final y = ((position.dy / size.height) * 2 - 1).clamp(-1.0, 1.0);
    setState(() => _offset = Offset(x, y));
  }

  void _reset() {
    if (_offset == Offset.zero) return;
    setState(() => _offset = Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final active = widget.enabled && !reduceMotion;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final transform = Matrix4.identity()
          ..setEntry(3, 2, 1 / widget.depth)
          ..translate(
            -_offset.dx * widget.intensity,
            -_offset.dy * widget.intensity,
          )
          ..rotateX(_offset.dy * widget.intensity / 180)
          ..rotateY(-_offset.dx * widget.intensity / 180);
        return MouseRegion(
          onHover: active
              ? (event) => _handlePointer(event.localPosition, size)
              : null,
          onExit: (_) => _reset(),
          child: Listener(
            onPointerMove: active
                ? (event) {
                    if (event.kind == PointerDeviceKind.touch) {
                      _handlePointer(event.localPosition, size);
                    }
                  }
                : null,
            onPointerUp: (_) => _reset(),
            onPointerCancel: (_) => _reset(),
            child: AnimatedContainer(
              duration: reduceMotion ? Duration.zero : widget.duration,
              curve: Curves.easeOutCubic,
              transform: active ? transform : Matrix4.identity(),
              transformAlignment: Alignment.center,
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}
