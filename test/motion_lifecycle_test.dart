import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Lifecycle and reduced-motion guarantees for every motion primitive.
///
/// These tests assert that the motion engine:
/// - never leaves a live ticker or pending timer behind after disposal
///   (`flutter_test` reports leaked timers as test failures);
/// - never keeps animating when reduced motion is requested through the
///   theme (`enableMotion: false`), the platform (`disableAnimations`) or the
///   adaptive engine (`LxAdaptiveScope` with [LxPerformanceMode.minimal]);
/// - resolves a single deterministic frame when motion is disabled.
void main() {
  /// Mounts [child] in a real app shell with a controller configured for the
  /// requested motion state. [LxThemeScope] sits above `MaterialApp`, so the
  /// theme data is rebuilt whenever the controller changes.
  Widget host({
    required Widget child,
    bool enableMotion = true,
    bool platformReduceMotion = false,
    LxAdaptivePolicy? adaptivePolicy,
  }) {
    final controller = LxThemeController(enableMotion: enableMotion);
    addTearDown(controller.dispose);
    final shell = AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: controller.themeData,
        builder: (BuildContext context, Widget? appChild) {
          // Platform accessibility flags come from a stable source that does
          // not shadow the adaptive scope's own MediaQuery override.
          var child = appChild ?? const SizedBox.shrink();
          if (platformReduceMotion) {
            child = MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(size: const Size(800, 600), disableAnimations: true),
              child: child,
            );
          }
          if (adaptivePolicy == null) return child;
          return LxAdaptiveScope(policy: adaptivePolicy, child: child);
        },
        home: Scaffold(body: Center(child: child)),
      ),
    );
    return LxThemeScope(controller: controller, child: shell);
  }

  /// Pumps a single frame and verifies that no animation keeps scheduling a
  /// new frame afterwards (i.e. the tree has settled).
  Future<void> expectSettled(WidgetTester tester, {String? label}) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    // If a controller is still animating, another frame would be scheduled.
    expect(
      tester.binding.hasScheduledFrame,
      isFalse,
      reason: '${label ?? 'widget'} should not keep animating',
    );
  }

  group('Motion primitives settle when motion is disabled', () {
    testWidgets('LxEntrance disposes cleanly and settles with reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          enableMotion: false,
          child: const LxEntrance(child: Text('Entrance content')),
        ),
      );
      expect(find.text('Entrance content'), findsOneWidget);
      await expectSettled(tester, label: 'LxEntrance');
    });

    testWidgets('LxEntrance with delayed start leaves no pending timer', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          child: const LxEntrance(
            delay: Duration(milliseconds: 120),
            child: Text('Delayed content'),
          ),
        ),
      );
      // Unmount before the delay expires: the widget must cancel its timer.
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      // A leaked Timer would be reported when the test finishes.
      await expectSettled(tester, label: 'LxEntrance delayed');
    });

    testWidgets('LxStaggeredEntrance settles with reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          platformReduceMotion: true,
          child: const LxStaggeredEntrance(index: 2, child: Text('Row')),
        ),
      );
      expect(find.text('Row'), findsOneWidget);
      await expectSettled(tester, label: 'LxStaggeredEntrance');
    });

    testWidgets('LxStaggeredEntrance cancels its start timer on dispose', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(child: const LxStaggeredEntrance(index: 5, child: Text('Row'))),
      );
      await tester.pump(const Duration(milliseconds: 30));
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await expectSettled(tester, label: 'LxStaggeredEntrance disposed');
    });

    testWidgets('LxStaggeredSequence settles with reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          enableMotion: false,
          child: const LxStaggeredSequence(
            children: <Widget>[Text('One'), Text('Two'), Text('Three')],
          ),
        ),
      );
      expect(find.text('One'), findsOneWidget);
      expect(find.text('Three'), findsOneWidget);
      await expectSettled(tester, label: 'LxStaggeredSequence');
    });

    testWidgets('LxPulse settles with reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(enableMotion: false, child: const LxPulse(child: Text('Pulse'))),
      );
      expect(find.text('Pulse'), findsOneWidget);
      await expectSettled(tester, label: 'LxPulse');
    });

    testWidgets('LxShimmer settles with reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          enableMotion: false,
          child: const LxShimmer(child: Text('Shimmer')),
        ),
      );
      expect(find.text('Shimmer'), findsOneWidget);
      await expectSettled(tester, label: 'LxShimmer');
    });

    testWidgets('LxAnimatedGradient settles with reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          enableMotion: false,
          child: const LxAnimatedGradient(
            colors: <Color>[Color(0xFF2563EB), Color(0xFF06B6D4)],
            child: Text('Gradient'),
          ),
        ),
      );
      expect(find.text('Gradient'), findsOneWidget);
      await expectSettled(tester, label: 'LxAnimatedGradient');
    });

    testWidgets('LxScrollReveal settles with reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          enableMotion: false,
          child: const SingleChildScrollView(
            child: LxScrollReveal(child: Text('Reveal')),
          ),
        ),
      );
      expect(find.text('Reveal'), findsOneWidget);
      await expectSettled(tester, label: 'LxScrollReveal');
    });

    testWidgets('LxMorph settles with reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(enableMotion: false, child: const LxMorph(child: Text('Morph'))),
      );
      expect(find.text('Morph'), findsOneWidget);
      await expectSettled(tester, label: 'LxMorph');
    });
  });

  group('Motion primitives dispose toggled while animating', () {
    testWidgets('LxPulse stops and restarts without leaking tickers', (
      WidgetTester tester,
    ) async {
      Widget build(bool enabled) => host(
        child: LxPulse(enabled: enabled, child: const Text('Pulse')),
      );
      await tester.pumpWidget(build(true));
      await tester.pump(const Duration(milliseconds: 200));
      // Disabling mid-animation must stop the controller.
      await tester.pumpWidget(build(false));
      await expectSettled(tester, label: 'LxPulse(disabled)');
      // Re-enabling and then removing the subtree must dispose the ticker.
      await tester.pumpWidget(build(true));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await expectSettled(tester, label: 'LxPulse disposed');
    });

    testWidgets('LxShimmer stops when disabled mid-animation', (
      WidgetTester tester,
    ) async {
      Widget build(bool enabled) => host(
        child: LxShimmer(enabled: enabled, child: const Text('Shimmer')),
      );
      await tester.pumpWidget(build(true));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(build(false));
      await expectSettled(tester, label: 'LxShimmer(disabled)');
    });

    testWidgets('LxStaggeredEntrance theme toggle stops the entrance', (
      WidgetTester tester,
    ) async {
      final controller = LxThemeController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        LxThemeScope(
          controller: controller,
          child: AnimatedBuilder(
            animation: controller,
            builder: (BuildContext context, Widget? _) => MaterialApp(
              theme: controller.themeData,
              home: const Scaffold(
                body: LxStaggeredEntrance(child: Text('Entrance')),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 40));
      // Switching the theme flag off mid-flight must settle the widget.
      controller.setMotion(false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Entrance'), findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('Platform reduced motion stops continuous animations', () {
    // These widgets used to read only `tokens.enableMotion`, so a platform
    // `MediaQuery.disableAnimations` request left their tickers running.
    testWidgets('LxSkeleton settles with platform reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          platformReduceMotion: true,
          child: const LxSkeleton(width: 120, height: 16),
        ),
      );
      await expectSettled(tester, label: 'LxSkeleton');
    });

    testWidgets('LxLoader settles with platform reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          platformReduceMotion: true,
          child: const LxLoader(variant: LxLoaderVariant.pulseDots),
        ),
      );
      await expectSettled(tester, label: 'LxLoader');
    });

    testWidgets('LxTypingIndicator settles with platform reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          platformReduceMotion: true,
          child: const LxTypingIndicator(label: 'Typing'),
        ),
      );
      expect(find.text('Typing'), findsOneWidget);
      await expectSettled(tester, label: 'LxTypingIndicator');
    });

    testWidgets('LxBrandMark sweep settles with platform reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          platformReduceMotion: true,
          child: const LxBrandMark(animatedSweep: true),
        ),
      );
      await expectSettled(tester, label: 'LxBrandMark');
    });

    testWidgets('LxBiometricPrompt scanning settles with platform motion off', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          platformReduceMotion: true,
          child: LxBiometricPrompt(
            status: LxBiometricStatus.scanning,
            onRetry: () {},
          ),
        ),
      );
      expect(find.text('Biometric sign-in'), findsOneWidget);
      await expectSettled(tester, label: 'LxBiometricPrompt');
    });
  });

  group('Adaptive engine and page transitions honour reduced motion', () {
    testWidgets('minimal performance mode disables motion for children', (
      WidgetTester tester,
    ) async {
      const policy = LxAdaptivePolicy(
        forcePerformanceMode: LxPerformanceMode.minimal,
      );
      LxAdaptiveSettings? resolved;
      await tester.pumpWidget(
        host(
          adaptivePolicy: policy,
          child: Builder(
            builder: (BuildContext context) {
              resolved = context.lxAdaptive;
              return const LxPulse(child: Text('Adaptive pulse'));
            },
          ),
        ),
      );
      await tester.pump();
      expect(resolved?.effectiveMotion, isFalse);
      expect(resolved?.performanceMode, LxPerformanceMode.minimal);
      expect(find.text('Adaptive pulse'), findsOneWidget);
      await expectSettled(tester, label: 'Adaptive LxPulse');
    });

    testWidgets('adaptive scope mirrors reduced motion into MediaQuery', (
      WidgetTester tester,
    ) async {
      const policy = LxAdaptivePolicy(
        forcePerformanceMode: LxPerformanceMode.minimal,
      );
      // MaterialApp installs its own MediaQuery below the builder, so the
      // probe lives inside that subtree to verify the mirrored flag.
      late BuildContext probeContext;
      await tester.pumpWidget(
        LxAdaptiveScope(
          policy: policy,
          child: MaterialApp(
            home: Builder(
              builder: (BuildContext context) {
                probeContext = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(MediaQuery.disableAnimationsOf(probeContext), isTrue);
      expect(probeContext.lxReduceMotion, isTrue);
    });

    testWidgets('LxPageRoute disables its transition when motion is off', (
      WidgetTester tester,
    ) async {
      final controller = LxThemeController(enableMotion: false);
      addTearDown(controller.dispose);
      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        LxThemeScope(
          controller: controller,
          child: MaterialApp(
            navigatorKey: navigatorKey,
            home: const Scaffold(body: Text('Home')),
          ),
        ),
      );
      navigatorKey.currentState!.push(
        LxPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Destination')),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      // With motion disabled the destination appears without a long
      // transition; the settled tree must not keep scheduling frames.
      expect(find.text('Destination'), findsOneWidget);
      await expectSettled(tester, label: 'LxPageRoute');
    });
  });
}
