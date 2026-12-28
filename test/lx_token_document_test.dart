import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  const tokenTree = <String, Object?>{
    'color': <String, Object?>{
      'brand': <String, Object?>{'primary': '#2563EB', 'accent': '#06B6D4'},
      'semantic': <String, Object?>{'success': '#10B981'},
    },
    'spacing': <String, Object?>{'sm': 8, 'md': 16, 'lg': 24},
    'radius': <String, Object?>{'card': 12, 'pill': 999},
    'motion': <String, Object?>{'enabled': true, 'durationFastMs': 120},
  };

  test('token document round-trips through compact and pretty JSON', () {
    final document = LxTokenDocument(name: 'Logixa Default', tokens: tokenTree);

    final compact = LxTokenDocument.decode(document.encode(pretty: false));
    final pretty = LxTokenDocument.decode(document.encode());

    expect(compact.name, 'Logixa Default');
    expect(compact.schemaVersion, LxTokenDocument.currentSchemaVersion);
    expect(compact.tokens['spacing'], tokenTree['spacing']);
    expect(pretty.tokens['color'], tokenTree['color']);
    expect(document.toJson()[r'$schema'], contains('design-tokens:1.0.0'));
  });

  test('standard palette round-trips through portable token document', () {
    const palette = LxPalette.standard();
    final document = palette.toTokenDocument(name: 'Logixa Brand');
    final restored = LxTokenDocument.decode(document.encode()).toLxPalette();

    expect(restored.primary, palette.primary);
    expect(restored.primaryDark, palette.primaryDark);
    expect(restored.accent, palette.accent);
    expect(restored.background, palette.background);
    expect(restored.surface, palette.surface);
    expect(restored.border, palette.border);
    expect(restored.textPrimary, palette.textPrimary);
    expect(restored.textSecondary, palette.textSecondary);
    expect(restored.textMuted, palette.textMuted);
    expect(restored.success, palette.success);
    expect(restored.warning, palette.warning);
    expect(restored.danger, palette.danger);
    expect(restored.onPrimary, palette.onPrimary);
    expect(restored.onDanger, palette.onDanger);
    expect(restored.brightness, palette.brightness);
    expect(restored.sidebarStart, palette.sidebarStart);
    expect(restored.sidebarEnd, palette.sidebarEnd);
    expect(restored.surfaceElevated, palette.surfaceElevated);
    expect(restored.surfaceSubtle, palette.surfaceSubtle);
    expect(restored.shadowColor, palette.shadowColor);
    expect(restored.highlightColor, palette.highlightColor);
    expect(restored.info, palette.info);
    expect(restored.successSoft, palette.successSoft);
    expect(restored.warningSoft, palette.warningSoft);
    expect(restored.dangerSoft, palette.dangerSoft);
    expect(restored.infoSoft, palette.infoSoft);
  });

  test('token document rejects an unknown schema identifier', () {
    expect(
      () => LxTokenDocument.fromJson({
        r'$schema': 'urn:logixa:design-tokens:0.9.0',
        'schemaVersion': '1.0.0',
        'name': 'Invalid',
        'tokens': {
          'color': {'primary': '#FF000000'},
        },
      }),
      throwsFormatException,
    );
  });

  test('token document rejects unknown top-level properties', () {
    expect(
      () => LxTokenDocument.fromJson({
        r'$schema': LxTokenDocument.schemaId,
        'schemaVersion': LxTokenDocument.currentSchemaVersion,
        'name': 'Unexpected field',
        'tokens': {
          'color': {'primary': '#FF000000'},
        },
        'unexpected': true,
      }),
      throwsFormatException,
    );
  });

  test('palette adapter rejects malformed color values', () {
    final invalid = LxTokenDocument(
      name: 'Invalid palette',
      tokens: const {
        'color': {'primary': '#123', 'brightness': 'light'},
      },
    );
    expect(invalid.toLxPalette, throwsFormatException);
  });

  test('token document rejects unsupported schema versions', () {
    expect(
      () => LxTokenDocument(
        name: 'Legacy',
        schemaVersion: '0.9.0',
        tokens: tokenTree,
      ),
      throwsFormatException,
    );
  });

  test('token document rejects empty token branches and invalid leaves', () {
    expect(
      () => LxTokenDocument(name: 'Empty', tokens: const {'color': {}}),
      throwsFormatException,
    );
    expect(
      () => LxTokenDocument(
        name: 'Invalid',
        tokens: const {
          'spacing': {'md': Object()},
        },
      ),
      throwsFormatException,
    );
  });

  test('token references resolve while preserving primitive types', () {
    final document = LxTokenDocument(
      name: 'Aliases',
      tokens: const {
        'color': {
          'brand': {'primary': '#2563EB'},
          'action': {'primary': '{color.brand.primary}'},
        },
        'spacing': {'base': 8, 'compact': '{spacing.base}'},
        'motion': {'enabled': true, 'active': '{motion.enabled}'},
      },
    );

    final resolved = document.resolveReferences();
    expect(resolved.tokens['color'], {
      'brand': {'primary': '#2563EB'},
      'action': {'primary': '#2563EB'},
    });
    expect((resolved.tokens['spacing']! as Map)['compact'], 8);
    expect((resolved.tokens['motion']! as Map)['active'], isTrue);
    expect((document.tokens['color']! as Map)['action'], {
      'primary': '{color.brand.primary}',
    });
  });

  test('token references reject missing paths and object targets', () {
    final missing = LxTokenDocument(
      name: 'Missing',
      tokens: const {
        'color': {'alias': '{color.unknown}'},
      },
    );
    final branch = LxTokenDocument(
      name: 'Branch',
      tokens: const {
        'color': {
          'brand': {'primary': '#2563EB'},
          'alias': '{color.brand}',
        },
      },
    );
    expect(missing.resolveReferences, throwsFormatException);
    expect(branch.resolveReferences, throwsFormatException);
  });

  test('token references reject direct and indirect cycles', () {
    final direct = LxTokenDocument(
      name: 'Direct cycle',
      tokens: const {
        'color': {'primary': '{color.primary}'},
      },
    );
    final indirect = LxTokenDocument(
      name: 'Indirect cycle',
      tokens: const {
        'color': {'first': '{color.second}', 'second': '{color.first}'},
      },
    );
    expect(direct.resolveReferences, throwsFormatException);
    expect(indirect.resolveReferences, throwsFormatException);
  });

  test(
    'canonical shared fixture is accepted and retains cross-platform values',
    () {
      final fixture = File('doc/tokens/logixa-default.tokens.json');
      expect(fixture.existsSync(), isTrue);
      final document = LxTokenDocument.decode(fixture.readAsStringSync());
      final colors = document.tokens['color']! as Map;
      final brand = colors['brand'] as Map;
      final spacing = document.tokens['spacing']! as Map;
      final motion = document.tokens['motion']! as Map;

      expect(document.name, 'Logixa Default');
      expect(brand['primary'], '#2563EB');
      expect(spacing['md'], 16);
      expect(motion['enabled'], isTrue);
      final resolved = document.resolveReferences();
      final resolvedColors = resolved.tokens['color']! as Map;
      final action = resolvedColors['action'] as Map;
      final resolvedSpacing = resolved.tokens['spacing']! as Map;
      expect(action['primary'], brand['primary']);
      expect(resolvedSpacing['compact'], spacing['sm']);
      expect((jsonDecode(document.encode()) as Map)['schemaVersion'], '1.0.0');
    },
  );

  test('reference resolution supports aliases that point to aliases', () {
    final document = LxTokenDocument(
      name: 'Alias chain',
      tokens: const {
        'color': {
          'base': '#123456',
          'semantic': '{color.base}',
          'action': '{color.semantic}',
        },
      },
    );

    final resolved = document.resolveReferences();
    final colors = resolved.tokens['color']! as Map;
    expect(colors['action'], '#123456');
    expect(colors['semantic'], '#123456');
  });

  test(
    'complete LxTokens configuration round-trips through universal tokens',
    () {
      const source = LxTokens(
        palette: LxPalette.dark(),
        fontFamily: 'Inter',
        useGoogleFonts: false,
        radius: 18,
        cardPadding: 24,
        motionDuration: Duration(milliseconds: 180),
        motionCurve: Curves.easeInOut,
        enable3D: false,
        enableMotion: false,
        enableHaptics: false,
        enableHighlight: false,
        highContrast: true,
        depth3D: 1.4,
        surfaceStyle: LxSurfaceStyle.glass,
        textDirection: TextDirection.ltr,
        density: LxDensity.compact,
        foundation: LxFoundationTokens(
          radius: LxRadiusTokens(
            xs: 3,
            sm: 7,
            md: 11,
            lg: 15,
            xl: 19,
            xxl: 27,
            pill: 500,
          ),
          border: LxBorderTokens(
            hairline: 0.25,
            thin: 1,
            medium: 1.75,
            strong: 2.5,
          ),
          elevation: LxElevationTokens(
            none: 0,
            low: 2,
            medium: 4,
            high: 9,
            floating: 18,
          ),
          focus: LxFocusTokens(
            width: 3,
            gap: 4,
            opacity: 0.3,
            minimumTargetSize: 48,
          ),
          motion: LxMotionTokens(
            fast: Duration(milliseconds: 90),
            normal: Duration(milliseconds: 190),
            slow: Duration(milliseconds: 290),
            emphasis: Duration(milliseconds: 450),
            standardCurve: Curves.easeIn,
            emphasizedCurve: Curves.easeOut,
          ),
          layers: LxLayerTokens(
            base: 1,
            raised: 11,
            sticky: 21,
            dropdown: 101,
            overlay: 201,
            modal: 301,
            toast: 401,
            tooltip: 501,
          ),
          controls: LxControlSizeTokens(
            small: 30,
            medium: 42,
            large: 50,
            touch: 56,
          ),
        ),
      );

      final encoded = source.toUniversalTokenDocument().encode();
      final restored = LxTokenDocument.decode(encoded).toLxTokens();

      expect(restored.palette.primary, source.palette.primary);
      expect(restored.palette.brightness, source.palette.brightness);
      expect(restored.fontFamily, source.fontFamily);
      expect(restored.useGoogleFonts, source.useGoogleFonts);
      expect(restored.radius, source.radius);
      expect(restored.cardPadding, source.cardPadding);
      expect(restored.motionDuration, source.motionDuration);
      expect(restored.motionCurve, same(Curves.easeInOut));
      expect(restored.enable3D, source.enable3D);
      expect(restored.enableMotion, source.enableMotion);
      expect(restored.enableHaptics, source.enableHaptics);
      expect(restored.enableHighlight, source.enableHighlight);
      expect(restored.highContrast, source.highContrast);
      expect(restored.depth3D, source.depth3D);
      expect(restored.surfaceStyle, source.surfaceStyle);
      expect(restored.textDirection, source.textDirection);
      expect(restored.density, source.density);
      expect(restored.foundation.radius.pill, 500);
      expect(restored.foundation.border.hairline, 0.25);
      expect(restored.foundation.elevation.floating, 18);
      expect(restored.foundation.focus.minimumTargetSize, 48);
      expect(restored.foundation.motion.fast, const Duration(milliseconds: 90));
      expect(restored.foundation.motion.standardCurve, same(Curves.easeIn));
      expect(restored.foundation.layers.tooltip, 501);
      expect(restored.foundation.controls.touch, 56);
    },
  );

  test('full theme fixture imports nested colors through whole-value aliases', () {
    final fixture = File('doc/tokens/logixa-full.tokens.json');
    expect(fixture.existsSync(), isTrue);
    final document = LxTokenDocument.decode(fixture.readAsStringSync());

    // The generic document keeps the raw nested layout and alias sources.
    final rawColors = document.tokens['color']! as Map;
    expect((rawColors['action']! as Map)['primary'], '{color.brand.primary}');
    expect((document.tokens['spacing']! as Map)['compact'], '{spacing.sm}');

    // Reference resolution works across sections (color, spacing, radius).
    final resolved = document.resolveReferences().tokens;
    final resolvedColors = resolved['color']! as Map;
    expect((resolvedColors['action']! as Map)['primary'], '#2563EB');
    expect((resolved['spacing']! as Map)['compact'], 8);

    // The palette adapter understands the nested colors.* groups and aliases.
    final palette = document.toLxPalette();
    expect(palette.primary, const Color(0xFF2563EB));
    expect(palette.primaryDark, const Color(0xFF1D4ED8));
    expect(palette.accent, const Color(0xFF06B6D4));
    expect(palette.background, const Color(0xFFF4F7FB));
    expect(palette.surface, const Color(0xFFFFFFFF));
    expect(palette.border, const Color(0xFFE2E8F0));
    expect(palette.textPrimary, const Color(0xFF0F172A));
    expect(palette.textSecondary, const Color(0xFF475569));
    expect(palette.textMuted, const Color(0xFF94A3B8));
    expect(palette.success, const Color(0xFF10B981));
    expect(palette.warning, const Color(0xFFF59E0B));
    expect(palette.danger, const Color(0xFFEF4444));
    expect(palette.onPrimary, const Color(0xFFFFFFFF));
    expect(palette.onDanger, const Color(0xFFFFFFFF));
    expect(palette.brightness, Brightness.light);
    // Extended roles are resolved through extended.* including nested aliases.
    expect(palette.sidebarStart, const Color(0xFF0F172A));
    expect(palette.sidebarEnd, const Color(0xFF1E293B));
    expect(palette.surfaceElevated, const Color(0xFFFFFFFF));
    expect(palette.surfaceSubtle, const Color(0xFFEEF2F7));
    expect(palette.shadowColor, const Color(0xFF0F172A));
    expect(palette.highlightColor, const Color(0xFFFFFFFF));
    expect(palette.info, const Color(0xFF3B82F6));
    expect(palette.successSoft, const Color(0xFFD1FAE5));
    expect(palette.warningSoft, const Color(0xFFFEF3C7));
    expect(palette.dangerSoft, const Color(0xFFFEE2E2));
    expect(palette.infoSoft, const Color(0xFFDBEAFE));
  });

  test(
    'palette adapter keeps #AARRGGBB exports lossless alongside #RRGGBB',
    () {
      const palette = LxPalette.standard();
      final exported = palette.toTokenDocument(name: 'Lossless').encode();
      final restored = LxTokenDocument.decode(exported).toLxPalette();
      expect(
        restored.toTokenDocument().tokens,
        palette.toTokenDocument().tokens,
      );
      // Web-style #RRGGBB values that share a role name with nested groups
      // must never be shadowed by those groups.
      final compact = LxTokenDocument(
        name: 'Compact',
        tokens: const {
          'color': {
            'primary': '#2563EB',
            'primaryDark': '#1D4ED8',
            'accent': '#06B6D4',
            'background': '#F4F7FB',
            'surface': '#FFFFFF',
            'border': '#E2E8F0',
            'textPrimary': '#0F172A',
            'textSecondary': '#475569',
            'textMuted': '#94A3B8',
            'success': '#10B981',
            'warning': '#F59E0B',
            'danger': '#EF4444',
            'onPrimary': '#FFFFFF',
            'onDanger': '#FFFFFF',
            'brightness': 'light',
          },
        },
      ).toLxPalette();
      expect(compact.primary, const Color(0xFF2563EB));
      expect(compact.background, const Color(0xFFF4F7FB));
    },
  );

  test('palette adapter rejects circular aliases in nested color groups', () {
    final circular = LxTokenDocument(
      name: 'Circular nested',
      tokens: const {
        'color': {
          'brand': {'primary': '{color.brand.secondary}'},
          'secondary': '{color.brand.primary}',
          'surface': {
            'background': '#FFFFFFFF',
            'default': '#FFFFFFFF',
            'border': '#FF000000',
          },
          'text': {
            'primary': '#FF000000',
            'secondary': '#FF000000',
            'muted': '#FF000000',
          },
          'semantic': {
            'success': '#FF00FF00',
            'warning': '#FFFFFF00',
            'danger': '#FFFF0000',
          },
          'on': {'primary': '#FFFFFFFF', 'danger': '#FFFFFFFF'},
          'background': '#FFFFFFFF',
        },
      },
    );
    expect(circular.toLxPalette, throwsFormatException);
  });

  test('universal token export rejects non-portable custom curves', () {
    const custom = LxTokens(
      palette: LxPalette.standard(),
      motionCurve: Cubic(0.1, 0.2, 0.3, 0.4),
    );
    expect(custom.toUniversalTokenDocument, throwsFormatException);
  });

  test('token document rejects non-object JSON roots', () {
    expect(() => LxTokenDocument.decode('[]'), throwsFormatException);
  });

  test('schema migrations apply explicit steps and preserve the source', () {
    final legacy = <String, Object?>{
      r'$schema': 'urn:logixa:design-tokens:0.9.0',
      'schemaVersion': '0.9.0',
      'name': 'Legacy',
      'tokens': <String, Object?>{'brand': '#123456'},
    };
    final migrated = LxTokenDocument.migrateJson(
      legacy,
      migrations: <String, LxTokenMigration>{
        '0.9.0': (document) => <String, Object?>{
          r'$schema': 'urn:logixa:design-tokens:1.0.0',
          'schemaVersion': '1.0.0',
          'name': document['name'],
          'tokens': <String, Object?>{
            'color': <String, Object?>{
              'brand': <String, Object?>{
                'primary': (document['tokens']! as Map)['brand'],
              },
            },
          },
        },
      },
    );
    expect(migrated.schemaVersion, '1.0.0');
    expect(
      ((migrated.tokens['color']! as Map)['brand']! as Map)['primary'],
      '#123456',
    );
    expect(legacy['schemaVersion'], '0.9.0');
  });

  test('schema migrations reject missing steps, cycles and invalid output', () {
    final legacy = <String, Object?>{
      r'$schema': 'urn:logixa:design-tokens:0.8.0',
      'schemaVersion': '0.8.0',
      'name': 'Old',
      'tokens': <String, Object?>{'value': 1},
    };
    expect(
      () => LxTokenDocument.migrateJson(legacy, migrations: const {}),
      throwsFormatException,
    );
    expect(
      () => LxTokenDocument.migrateJson(
        legacy,
        migrations: <String, LxTokenMigration>{
          '0.8.0': (document) => <String, Object?>{
            ...document,
            'schemaVersion': '0.8.0',
          },
        },
      ),
      throwsFormatException,
    );
    expect(
      () => LxTokenDocument.migrateJson(
        legacy,
        migrations: <String, LxTokenMigration>{
          '0.8.0': (document) => <String, Object?>{
            ...document,
            r'$schema': 'urn:logixa:design-tokens:0.8.0',
            'schemaVersion': '1.0.0',
          },
        },
      ),
      throwsFormatException,
    );
    expect(
      () => LxTokenDocument.migrateJson(
        legacy,
        migrations: <String, LxTokenMigration>{
          '0.8.0': (document) => <String, Object?>{
            ...document,
            'schemaVersion': '0.9.0',
          },
          '0.9.0': (document) => <String, Object?>{
            ...document,
            'schemaVersion': '0.8.0',
          },
        },
      ),
      throwsFormatException,
    );
  });
}
