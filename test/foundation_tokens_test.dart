import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  group('LxFoundationTokens', () {
    test('exposes consistent standard scales', () {
      const foundation = LxFoundationTokens.standard;

      expect(foundation.radius.xs, 4);
      expect(foundation.radius.md, 12);
      expect(foundation.radius.pill, 999);
      expect(foundation.border.thin, 1);
      expect(foundation.elevation.floating, 16);
      expect(foundation.focus.minimumTargetSize, 44);
      expect(foundation.motion.fast.inMilliseconds, 120);
      expect(foundation.layers.tooltip, greaterThan(foundation.layers.modal));
      expect(foundation.controls.touch, 52);
    });

    test(
      'derives semantic feedback and interaction roles from the palette',
      () {
        const palette = LxPalette.standard();
        final light = LxSemanticColorTokens.fromPalette(palette);
        final dark = LxSemanticColorTokens.fromPalette(const LxPalette.dark());

        expect(light.success, palette.success);
        expect(light.danger, palette.danger);
        expect(light.focus, palette.primary);
        expect(light.hover.a, lessThan(light.pressed.a));
        expect(light.successContainer, isNot(Colors.transparent));
        expect(dark.scrim.a, greaterThan(light.scrim.a));
      },
    );

    test('density presets expose predictable spacing scales', () {
      final compact = LxSpacing.fromDensity(LxDensity.compact);
      final comfortable = LxSpacing.fromDensity(LxDensity.comfortable);
      final spacious = LxSpacing.fromDensity(LxDensity.spacious);

      expect(compact.md, 12);
      expect(comfortable.md, 16);
      expect(spacious.md, 20);
      expect(compact.cardInsets.left, lessThan(comfortable.cardInsets.left));
      expect(comfortable.cardInsets.left, lessThan(spacious.cardInsets.left));
    });

    test('contrast helper follows WCAG ratio thresholds', () {
      expect(LxContrast.ratio(Colors.black, Colors.white), 21);
      expect(LxContrast.meetsAA(Colors.black, Colors.white), isTrue);
      expect(LxContrast.meetsAAA(Colors.black, Colors.white), isTrue);
      expect(LxContrast.meetsAA(Colors.grey, Colors.white), isFalse);
    });

    test('high contrast strengthens interaction and feedback surfaces', () {
      final standard = LxSemanticColorTokens.fromPalette(
        const LxPalette.standard(),
      );
      final highContrast = LxSemanticColorTokens.fromPalette(
        const LxPalette.standard(),
        highContrast: true,
      );

      expect(highContrast.hover.a, greaterThan(standard.hover.a));
      expect(highContrast.pressed.a, greaterThan(standard.pressed.a));
      expect(
        highContrast.disabledForeground.a,
        greaterThan(standard.disabledForeground.a),
      );
    });

    test('exposes semantic colors through LxTokens', () {
      const tokens = LxTokens.fallback;
      expect(tokens.semanticColors.info, tokens.palette.effectiveInfo);
      expect(tokens.semanticColors.danger, tokens.palette.danger);
    });

    test('disables motion without changing the declared duration', () {
      const motion = LxMotionTokens();

      expect(motion.resolve(motion.normal, enabled: false), Duration.zero);
      expect(
        motion.resolve(motion.normal, enabled: true),
        const Duration(milliseconds: 220),
      );
    });

    test('is available through LxTokens and survives copyWith', () {
      const custom = LxFoundationTokens(
        radius: LxRadiusTokens(md: 14),
        controls: LxControlSizeTokens(medium: 42),
      );
      final tokens = LxTokens.fallback.copyWith(foundation: custom);

      expect(tokens.foundation.radius.md, 14);
      expect(tokens.foundation.controls.medium, 42);
      expect(tokens.copyWith(highContrast: true).highContrast, isTrue);
      expect(
        LxTokens.fallback.copyWith().foundation,
        LxTokens.fallback.foundation,
      );
    });

    test('LxPalette.darkFrom derives custom brand dark palette', () {
      const customBrand = LxPalette(
        primary: Color(0xFF8B5CF6),
        primaryDark: Color(0xFF6D28D9),
        accent: Color(0xFFF43F5E),
        background: Colors.white,
        surface: Colors.white,
        border: Color(0xFFE5E7EB),
        textPrimary: Colors.black,
        textSecondary: Colors.black87,
        textMuted: Colors.black54,
        success: Color(0xFF10B981),
        warning: Color(0xFFF59E0B),
        danger: Color(0xFFEF4444),
      );

      final darkPalette = LxPalette.darkFrom(customBrand);
      expect(darkPalette.brightness, Brightness.dark);
      expect(darkPalette.isDark, isTrue);
      expect(darkPalette.accent, customBrand.accent);
      expect(darkPalette.background, const Color(0xFF0B1120));
    });

    test('uses the nearest foundation scale during theme interpolation', () {
      const first = LxTokens(
        palette: LxPalette.standard(),
        foundation: LxFoundationTokens(radius: LxRadiusTokens(md: 10)),
      );
      const second = LxTokens(
        palette: LxPalette.standard(),
        foundation: LxFoundationTokens(radius: LxRadiusTokens(md: 18)),
      );

      expect(first.lerp(second, 0.25).foundation.radius.md, 10);
      expect(first.lerp(second, 0.75).foundation.radius.md, 18);
    });
  });

  testWidgets('LxTheme exposes foundation tokens through ThemeExtension', (
    WidgetTester tester,
  ) async {
    const tokens = LxTokens.fallback;
    await tester.pumpWidget(
      MaterialApp(
        theme: LxTheme.build(tokens),
        home: Builder(
          builder: (context) {
            expect(
              Theme.of(context)
                  .extension<LxTokens>()
                  ?.foundation
                  .controls
                  .large,
              48,
            );
            return const SizedBox();
          },
        ),
      ),
    );
  });
}
