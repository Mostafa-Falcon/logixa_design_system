import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  group('LxAdaptivePolicy', () {
    test('high-end device resolves to full performance', () {
      final settings = const LxAdaptivePolicy(deviceTier: LxDeviceTier.highEnd)
          .resolve(
            viewport: const Size(1440, 900),
            platformReduceMotion: false,
            tokenDensity: LxDensity.comfortable,
            tokenMotionEnabled: true,
            token3DEnabled: true,
          );
      expect(settings.performanceMode, LxPerformanceMode.full);
      expect(settings.effectiveMotion, isTrue);
      expect(settings.effective3D, isTrue);
      expect(settings.effectiveBlur, isTrue);
      expect(settings.effectiveLighting, isTrue);
      expect(settings.shadowScale, 1.0);
    });

    test('low-end device resolves to reduced without motion shortcuts', () {
      final settings = const LxAdaptivePolicy(deviceTier: LxDeviceTier.lowEnd)
          .resolve(
            viewport: const Size(1440, 900),
            platformReduceMotion: false,
            tokenDensity: LxDensity.comfortable,
            tokenMotionEnabled: true,
            token3DEnabled: true,
          );
      expect(settings.performanceMode, LxPerformanceMode.reduced);
      expect(settings.effectiveBlur, isFalse);
      expect(settings.effectiveLighting, isFalse);
      expect(settings.effectiveMotion, isTrue);
      expect(settings.shadowScale, 0.35);
    });

    test('platform reduced motion limits standard mobile to reduced', () {
      final settings = const LxAdaptivePolicy(deviceTier: LxDeviceTier.standard)
          .resolve(
            viewport: const Size(390, 844),
            platformReduceMotion: true,
            tokenDensity: LxDensity.comfortable,
            tokenMotionEnabled: true,
            token3DEnabled: true,
          );
      expect(settings.performanceMode, LxPerformanceMode.reduced);
      expect(settings.effectiveMotion, isFalse);
    });

    test('forcePerformanceMode always wins', () {
      const policy = LxAdaptivePolicy(
        deviceTier: LxDeviceTier.highEnd,
        forcePerformanceMode: LxPerformanceMode.minimal,
      );
      final settings = policy.resolve(
        viewport: const Size(1920, 1080),
        platformReduceMotion: false,
        tokenDensity: LxDensity.comfortable,
        tokenMotionEnabled: true,
        token3DEnabled: true,
      );
      expect(settings.performanceMode, LxPerformanceMode.minimal);
      expect(settings.effectiveMotion, isFalse);
      expect(settings.effective3D, isFalse);
      expect(settings.effectOpacity, 0);
      expect(settings.shadowScale, 0);
    });

    test('spacious density compacts on mobile only', () {
      const policy = LxAdaptivePolicy.standard;
      final mobile = policy.resolve(
        viewport: const Size(390, 844),
        platformReduceMotion: false,
        tokenDensity: LxDensity.spacious,
        tokenMotionEnabled: true,
        token3DEnabled: true,
      );
      final desktop = policy.resolve(
        viewport: const Size(1440, 900),
        platformReduceMotion: false,
        tokenDensity: LxDensity.spacious,
        tokenMotionEnabled: true,
        token3DEnabled: true,
      );
      expect(mobile.density, LxDensity.comfortable);
      expect(desktop.density, LxDensity.spacious);
    });

    test('manual density and compact preference override inference', () {
      const manual = LxAdaptivePolicy(manualDensity: LxDensity.compact);
      expect(
        manual
            .resolve(
              viewport: const Size(390, 844),
              platformReduceMotion: false,
              tokenDensity: LxDensity.spacious,
              tokenMotionEnabled: true,
              token3DEnabled: true,
            )
            .density,
        LxDensity.compact,
      );
      const compact = LxAdaptivePolicy(preferCompactDensity: true);
      expect(
        compact
            .resolve(
              viewport: const Size(1440, 900),
              platformReduceMotion: false,
              tokenDensity: LxDensity.comfortable,
              tokenMotionEnabled: true,
              token3DEnabled: true,
            )
            .density,
        LxDensity.compact,
      );
    });

    test('preferReducedMotion turns motion off even on high-end hardware', () {
      final settings =
          const LxAdaptivePolicy(
            deviceTier: LxDeviceTier.highEnd,
            preferReducedMotion: true,
          ).resolve(
            viewport: const Size(1920, 1080),
            platformReduceMotion: false,
            tokenDensity: LxDensity.comfortable,
            tokenMotionEnabled: true,
            token3DEnabled: true,
          );
      expect(settings.effectiveMotion, isFalse);
      // High-end hardware keeps the balanced performance tier.
      expect(settings.performanceMode, LxPerformanceMode.balanced);
    });

    test('copyWith keeps unspecified fields', () {
      const base = LxAdaptivePolicy(
        deviceTier: LxDeviceTier.lowEnd,
        preferCompactDensity: true,
      );
      final copy = base.copyWith(deviceTier: LxDeviceTier.highEnd);
      expect(copy.deviceTier, LxDeviceTier.highEnd);
      expect(copy.preferCompactDensity, isTrue);
      expect(base.deviceTier, LxDeviceTier.lowEnd);
    });
  });

  group('LxAdaptiveScope', () {
    testWidgets('publishes resolved settings to descendants', (tester) async {
      LxAdaptiveSettings? captured;
      await tester.pumpWidget(
        MaterialApp(
          home: LxAdaptiveScope(
            policy: const LxAdaptivePolicy(deviceTier: LxDeviceTier.lowEnd),
            child: Builder(
              builder: (context) {
                captured = context.lxAdaptive;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(captured, isNotNull);
      expect(captured!.performanceMode, LxPerformanceMode.reduced);
      expect(captured!.deviceType, isNot(LxDeviceType.mobile));
    });

    testWidgets('mirrors reduced motion into MediaQuery', (tester) async {
      bool? disableAnimations;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(800, 600)),
            child: LxAdaptiveScope(
              policy: const LxAdaptivePolicy(preferReducedMotion: true),
              child: Builder(
                builder: (context) {
                  disableAnimations = MediaQuery.of(context).disableAnimations;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
      expect(disableAnimations, isTrue);
    });

    testWidgets('of(context) falls back without a scope', (tester) async {
      LxAdaptiveSettings? fallback;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              fallback = LxAdaptiveScope.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(fallback, isNotNull);
      expect(fallback!.deviceType, isNotNull);
    });

    testWidgets('minimal mode marks bold text for high legibility', (
      tester,
    ) async {
      bool? bold;
      await tester.pumpWidget(
        MaterialApp(
          home: LxAdaptiveScope(
            policy: const LxAdaptivePolicy(
              forcePerformanceMode: LxPerformanceMode.minimal,
            ),
            child: Builder(
              builder: (context) {
                bold = MediaQuery.of(context).boldText;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(bold, isTrue);
    });
  });

  group('LxReducedMotionListener', () {
    testWidgets('reports MediaQuery reduced-motion flag', (tester) async {
      bool? reported;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: LxReducedMotionListener(
              builder: (context, reduced) {
                reported = reduced;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(reported, isTrue);
    });
  });

  group('LxPublicApi', () {
    test('declares the 1.0.0 API version and stable families', () {
      expect(LxPublicApi.apiVersion, '1.0.0');
      expect(LxPublicApi.surfaces, isNotEmpty);
      expect(
        LxPublicApi.stabilityOf('True 3D scene renderer'),
        LxApiStability.experimental,
      );
      expect(
        LxPublicApi.stabilityOf('LxTokens / LxPalette / LxFoundationTokens'),
        LxApiStability.stable,
      );
      expect(LxPublicApi.stabilityOf('Unknown'), isNull);
    });
  });
}
