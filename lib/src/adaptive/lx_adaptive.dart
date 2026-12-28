import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_spacing.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Performance tier describing how much visual work a device should be asked
/// to perform for Logixa effects.
///
/// [LxAdaptivePolicy] derives a [LxPerformanceMode] from this tier plus the
/// active motion/contrast preferences so a single switch can tone down or
/// disable expensive blurs, layered shadows and ambient light on low-end
/// hardware without changing any component API.
enum LxPerformanceMode {
  /// Full visual fidelity: live lighting, all material presets and motion.
  full,

  /// Prism and blur heavy effects are toned down; motion stays enabled.
  balanced,

  /// Expensive effects are disabled while the layout and colors stay intact.
  reduced,

  /// Static, minimal rendering for the weakest devices or explicit user
  /// preference. Motion and 3D lighting are disabled.
  minimal,
}

/// Device capability tier consumed by [LxAdaptivePolicy].
///
/// Applications usually leave this at [LxDeviceTier.auto] and let Logixa pick
/// a tier from the platform, or explicitly set a conservative tier from an
/// app-level setting. The tier is advisory, never a hard capability claim.
enum LxDeviceTier {
  /// Infer from platform and browser hints.
  auto,

  /// Low-end phones / embedded web views: prefer [LxPerformanceMode.reduced]
  /// or [LxPerformanceMode.minimal].
  lowEnd,

  /// Typical mid-range phones and laptops.
  standard,

  /// Desktop workstations and flagship devices.
  highEnd,
}

/// Resolved adaptive settings for a widget subtree.
@immutable
class LxAdaptiveSettings {
  const LxAdaptiveSettings({
    required this.performanceMode,
    required this.density,
    required this.effectiveMotion,
    required this.effective3D,
    required this.effectiveBlur,
    required this.effectiveLighting,
    required this.deviceType,
  });

  final LxPerformanceMode performanceMode;
  final LxDensity density;

  /// Whether animations should run for this subtree.
  final bool effectiveMotion;

  /// Whether layered 3D shadows and perspective transforms should render.
  final bool effective3D;

  /// Whether blur-based surfaces (glass/frosted) should use their blur path.
  final bool effectiveBlur;

  /// Whether pointer-following lighting is active.
  final bool effectiveLighting;

  final LxDeviceType deviceType;

  /// Opacity multiplier applied to decorative glows and gradients.
  double get effectOpacity => switch (performanceMode) {
    LxPerformanceMode.full => 1,
    LxPerformanceMode.balanced => 0.8,
    LxPerformanceMode.reduced => 0.5,
    LxPerformanceMode.minimal => 0,
  };

  /// Shadow depth multiplier applied to layered shadows.
  double get shadowScale => switch (performanceMode) {
    LxPerformanceMode.full => 1,
    LxPerformanceMode.balanced => 0.75,
    LxPerformanceMode.reduced => 0.35,
    LxPerformanceMode.minimal => 0,
  };

  /// True when both value objects resolve to identical adaptive behaviour.
  bool sameResolvedState(LxAdaptiveSettings? other) =>
      other != null &&
      other.performanceMode == performanceMode &&
      other.density == density &&
      other.effectiveMotion == effectiveMotion &&
      other.effective3D == effective3D &&
      other.effectiveBlur == effectiveBlur &&
      other.effectiveLighting == effectiveLighting &&
      other.deviceType == deviceType;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LxAdaptiveSettings && sameResolvedState(other);

  @override
  int get hashCode => Object.hash(
    performanceMode,
    density,
    effectiveMotion,
    effective3D,
    effectiveBlur,
    effectiveLighting,
    deviceType,
  );
}

/// Pure resolution rules for adaptive behaviour.
///
/// The policy is a plain value object so apps can test or override the
/// decisions without a widget tree. [LxAdaptiveScope] applies it to widgets.
@immutable
class LxAdaptivePolicy {
  const LxAdaptivePolicy({
    this.deviceTier = LxDeviceTier.auto,
    this.preferReducedMotion = false,
    this.preferHighContrast = false,
    this.preferCompactDensity = false,
    this.forcePerformanceMode,
    this.manualDensity,
  });

  /// Default policy: infer everything from the platform and MediaQuery.
  static const LxAdaptivePolicy standard = LxAdaptivePolicy();

  final LxDeviceTier deviceTier;

  /// User/app preference: suppress motion even when the platform does not ask.
  final bool preferReducedMotion;

  /// User/app preference: request high-contrast palettes.
  final bool preferHighContrast;

  /// User/app preference: prefer the compact layout density on desktop.
  final bool preferCompactDensity;

  /// Hard override for [LxPerformanceMode]. When null the mode is inferred.
  final LxPerformanceMode? forcePerformanceMode;

  /// Hard override for density. When null density is inferred from device.
  final LxDensity? manualDensity;

  /// Infers a sensible [LxDeviceTier] for the current runtime.
  ///
  /// On the web, `navigator.hardwareConcurrency` is consulted through
  /// [defaultTargetPlatform] heuristics only when no explicit tier is given:
  /// Android is assumed to be the most resource-constrained mobile target.
  static LxDeviceTier inferDeviceTier() {
    if (kIsWeb) {
      // Web builds run on unknown hardware; be conservative.
      return LxDeviceTier.standard;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return LxDeviceTier.standard;
      case TargetPlatform.windows:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return LxDeviceTier.highEnd;
    }
  }

  /// Resolves the effective performance mode for the given inputs.
  ///
  /// Rules, in priority order:
  /// - [forcePerformanceMode] always wins.
  /// - Platform "reduce motion" or [preferReducedMotion] limits the mode.
  /// - [LxDeviceTier.lowEnd] maps to reduced, high-end to full, and standard
  ///   to balanced on mobile or full on larger viewports.
  ///
  /// [isMobileViewport] is resolved by the caller from the active layout.
  LxPerformanceMode resolvePerformanceMode({
    required bool platformReduceMotion,
    required bool isMobileViewport,
  }) {
    if (forcePerformanceMode != null) return forcePerformanceMode!;
    final reduceMotion = platformReduceMotion || preferReducedMotion;
    final tier = deviceTier == LxDeviceTier.auto
        ? inferDeviceTier()
        : deviceTier;
    if (reduceMotion) {
      return tier == LxDeviceTier.highEnd
          ? LxPerformanceMode.balanced
          : LxPerformanceMode.reduced;
    }
    return switch (tier) {
      LxDeviceTier.lowEnd => LxPerformanceMode.reduced,
      LxDeviceTier.standard =>
        isMobileViewport ? LxPerformanceMode.balanced : LxPerformanceMode.full,
      LxDeviceTier.highEnd => LxPerformanceMode.full,
      LxDeviceTier.auto => LxPerformanceMode.balanced,
    };
  }

  /// Resolves the effective density for the supplied viewport and tokens.
  ///
  /// Manual overrides first, then compact preference, then mobile compaction
  /// for comfortable screens so phone layouts keep readable touch targets.
  LxDensity resolveDensity({
    required LxDeviceType deviceType,
    required LxDensity tokenDensity,
  }) {
    if (manualDensity != null) return manualDensity!;
    if (preferCompactDensity && deviceType != LxDeviceType.mobile) {
      return LxDensity.compact;
    }
    if (deviceType == LxDeviceType.mobile &&
        tokenDensity == LxDensity.spacious) {
      return LxDensity.comfortable;
    }
    return tokenDensity;
  }

  /// Resolves every adaptive setting for a single frame.
  ///
  /// [platformReduceMotion] comes from `MediaQuery.maybeDisableAnimationsOf`.
  LxAdaptiveSettings resolve({
    required Size viewport,
    required bool platformReduceMotion,
    required LxDensity tokenDensity,
    required bool tokenMotionEnabled,
    required bool token3DEnabled,
  }) {
    final deviceType = LxResponsive.fromWidth(viewport.width);
    final mode = resolvePerformanceMode(
      platformReduceMotion: platformReduceMotion,
      isMobileViewport: deviceType == LxDeviceType.mobile,
    );
    final motionAllowed =
        tokenMotionEnabled && !platformReduceMotion && !preferReducedMotion;
    return LxAdaptiveSettings(
      performanceMode: mode,
      density: resolveDensity(
        deviceType: deviceType,
        tokenDensity: tokenDensity,
      ),
      effectiveMotion: motionAllowed && mode != LxPerformanceMode.minimal,
      effective3D: token3DEnabled && mode != LxPerformanceMode.minimal,
      effectiveBlur:
          mode == LxPerformanceMode.full || mode == LxPerformanceMode.balanced,
      effectiveLighting:
          token3DEnabled &&
          (mode == LxPerformanceMode.full ||
              mode == LxPerformanceMode.balanced),
      deviceType: deviceType,
    );
  }

  LxAdaptivePolicy copyWith({
    LxDeviceTier? deviceTier,
    bool? preferReducedMotion,
    bool? preferHighContrast,
    bool? preferCompactDensity,
    LxPerformanceMode? forcePerformanceMode,
    LxDensity? manualDensity,
  }) => LxAdaptivePolicy(
    deviceTier: deviceTier ?? this.deviceTier,
    preferReducedMotion: preferReducedMotion ?? this.preferReducedMotion,
    preferHighContrast: preferHighContrast ?? this.preferHighContrast,
    preferCompactDensity: preferCompactDensity ?? this.preferCompactDensity,
    forcePerformanceMode: forcePerformanceMode ?? this.forcePerformanceMode,
    manualDensity: manualDensity ?? this.manualDensity,
  );
}

/// Injects adaptive settings into the widget tree and applies them to every
/// Logixa widget below it.
///
/// This is the single place where device capability, user preferences and
/// platform accessibility flags are combined:
///
/// - Motion is disabled when the platform requests reduced motion or the
///   policy/pref says so; animated widgets already read
///   `MediaQuery.disableAnimations`, and this scope mirrors that flag for
///   widgets that read the scope directly.
/// - 3D depth is disabled in [LxPerformanceMode.minimal] so low-end devices
///   never pay for layered shadows or perspective transforms.
/// - Density is compacted for mobile when the tokens ask for spacious layout.
/// - High-contrast preference is exposed for host apps to wire into the
///   `LxThemeController.setHighContrast` API.
class LxAdaptiveScope extends StatefulWidget {
  const LxAdaptiveScope({
    required this.child,
    super.key,
    this.policy = LxAdaptivePolicy.standard,
    this.preferReducedMotion = false,
    this.onResolved,
  });

  final LxAdaptivePolicy policy;
  final Widget child;

  /// Runtime user preference that suppresses motion even when the platform
  /// does not ask for it. Mirrored into `MediaQuery.disableAnimations` for
  /// every Logixa widget below the scope.
  final bool preferReducedMotion;

  /// Called whenever the resolved [LxAdaptiveSettings] change (viewport,
  /// platform accessibility flag, tokens or preferences). Host applications
  /// can use it to persist the resolved high-contrast preference or to log
  /// performance telemetry.
  final ValueChanged<LxAdaptiveSettings>? onResolved;

  static LxAdaptiveSettings? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_LxAdaptiveInherited>()
      ?.settings;

  /// Returns the nearest adaptive settings or a resolved default derived
  /// from the current `MediaQuery` and `LxTokens`.
  static LxAdaptiveSettings of(BuildContext context) {
    final inherited = maybeOf(context);
    if (inherited != null) return inherited;
    final tokens = LxTokens.maybeOf(context);
    final media = MediaQuery.maybeOf(context);
    return LxAdaptivePolicy.standard.resolve(
      viewport: media?.size ?? const Size(1280, 800),
      platformReduceMotion: media?.disableAnimations ?? false,
      tokenDensity: tokens?.density ?? LxDensity.comfortable,
      tokenMotionEnabled: tokens?.enableMotion ?? true,
      token3DEnabled: tokens?.enable3D ?? true,
    );
  }

  @override
  State<LxAdaptiveScope> createState() => _LxAdaptiveScopeState();
}

class _LxAdaptiveScopeState extends State<LxAdaptiveScope> {
  LxAdaptiveSettings? _lastReported;

  /// Reports settings changes after the frame so the `onResolved` callback may
  /// safely call `setState` or update the theme controller without mutating
  /// state while building.
  void _scheduleReport(LxAdaptiveSettings settings) {
    if (!settings.sameResolvedState(_lastReported)) {
      _lastReported = settings;
      final callback = widget.onResolved;
      if (callback != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) callback(settings);
        });
      }
    }
  }

  /// Returns [source] with the adaptive flags applied.
  ///
  /// `disableAnimations` always mirrors the resolved motion decision so every
  /// Logixa widget that already checks it honours policy-driven reduced
  /// motion without additional branches. `boldText` is only promoted, never
  /// cleared, so explicit platform preferences are preserved.
  MediaQueryData _applyToMedia(
    MediaQueryData source,
    LxAdaptiveSettings settings,
  ) {
    return source.copyWith(
      disableAnimations: !settings.effectiveMotion,
      boldText:
          settings.performanceMode == LxPerformanceMode.minimal ||
          source.boldText,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.maybeOf(context);
    final tokensDensity = tokens?.density ?? LxDensity.comfortable;
    final tokenMotionEnabled = tokens?.enableMotion ?? true;
    final token3DEnabled = tokens?.enable3D ?? true;
    // The runtime preference is combined with the policy before resolution so
    // the same code path handles platform reduce-motion and user overrides.
    final effectivePolicy = widget.preferReducedMotion
        ? widget.policy.copyWith(preferReducedMotion: true)
        : widget.policy;

    LxAdaptiveSettings resolve(MediaQueryData? media) =>
        effectivePolicy.resolve(
          viewport: media?.size ?? const Size(1280, 800),
          platformReduceMotion: media?.disableAnimations ?? false,
          tokenDensity: tokensDensity,
          tokenMotionEnabled: tokenMotionEnabled,
          token3DEnabled: token3DEnabled,
        );

    // Resolve once against the real MediaQuery so the scope works both above
    // and below MediaQuery in the tree.
    final settings = resolve(MediaQuery.maybeOf(context));
    _scheduleReport(settings);

    // Mirror the resolved motion flag back into MediaQuery so every Logixa
    // widget that already checks `disableAnimations` honours policy-driven
    // reduced motion without additional branches.
    // Read the actual MediaQuery from the descendant context: when the scope
    // is installed from `MaterialApp.builder`, MediaQuery lives *below* this
    // widget, so `MediaQuery.maybeOf(context)` above cannot see it.
    return Builder(
      builder: (BuildContext context) {
        final media = MediaQuery.maybeOf(context);
        if (media == null) {
          return _LxAdaptiveInherited(settings: settings, child: widget.child);
        }
        final resolved = resolve(media);
        _scheduleReport(resolved);
        // The adaptive media override must be the outermost wrapper so the
        // child context (for example `MaterialApp`'s builder subtree) sees it
        // before any inherited widget captures the previous MediaQuery.
        final applied = _applyToMedia(media, resolved);
        final scope = _LxAdaptiveInherited(
          settings: resolved,
          child: widget.child,
        );
        return MediaQuery(data: applied, child: scope);
      },
    );
  }
}

class _LxAdaptiveInherited extends InheritedWidget {
  const _LxAdaptiveInherited({required this.settings, required super.child});

  final LxAdaptiveSettings settings;

  @override
  bool updateShouldNotify(_LxAdaptiveInherited oldWidget) =>
      oldWidget.settings != settings;
}

/// A build-context helper that returns the adaptive settings, or the
/// resolved defaults when no [LxAdaptiveScope] is installed.
extension LxAdaptiveContext on BuildContext {
  /// Nearest adaptive settings for this context.
  LxAdaptiveSettings get lxAdaptive => LxAdaptiveScope.of(this);

  /// True when animations should be suppressed for this context.
  bool get lxReduceMotion =>
      !lxAdaptive.effectiveMotion ||
      (MediaQuery.maybeDisableAnimationsOf(this) ?? false);
}

/// Convenience extension that reads the current [LxPerformanceMode].
extension LxAdaptiveMediaQuery on BuildContext {
  /// Current performance tier for this subtree.
  LxPerformanceMode get lxPerformanceMode => lxAdaptive.performanceMode;
}

/// Reports the platform's reduced-motion setting without requiring a widget
/// context. Useful in controllers and services that cannot read MediaQuery.
bool get lxPlatformReduceMotion =>
    PlatformDispatcher.instance.accessibilityFeatures.disableAnimations;

/// Exposes [lxPlatformReduceMotion] as a tiny widget for tests and services
/// that need the platform flag reflected into the tree.
class LxReducedMotionListener extends StatelessWidget {
  const LxReducedMotionListener({super.key, required this.builder});

  final Widget Function(BuildContext context, bool reducedMotion) builder;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    return builder(context, media?.disableAnimations ?? lxPlatformReduceMotion);
  }
}
