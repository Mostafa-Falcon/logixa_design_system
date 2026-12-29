// Contract tests for the portable token document schema.
//
// These tests pin the wire format of `LxTokenDocument` — the JSON shape that
// external tools, theme files, and the JavaScript/React token packages depend
// on. Any accidental schema change fails here before it ships.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Shape of the canonical token document, mirroring the published schema.
const Map<String, Object?> _canonicalTokens = <String, Object?>{
  'color': <String, Object?>{
    'brand': <String, Object?>{'primary': '#2563EB', 'accent': '#06B6D4'},
    'semantic': <String, Object?>{'success': '#10B981', 'danger': '#EF4444'},
  },
  'spacing': <String, Object?>{'sm': 8, 'md': 16, 'lg': 24},
  'radius': <String, Object?>{'card': 12, 'pill': 999},
  'motion': <String, Object?>{'enabled': true, 'durationFastMs': 120},
};

void main() {
  group('LxTokenDocument wire contract', () {
    test('schema identity is stable', () {
      expect(LxTokenDocument.schemaId, 'urn:logixa:design-tokens:1.0.0');
      expect(LxTokenDocument.currentSchemaVersion, '1.0.0');
    });

    test('toJson emits exactly the four documented top-level keys', () {
      final document = LxTokenDocument(
        name: 'Logixa Default',
        tokens: _canonicalTokens,
      );

      final json = document.toJson();

      expect(
        json.keys.toSet(),
        equals(<String>{r'$schema', 'schemaVersion', 'name', 'tokens'}),
      );
      expect(json[r'$schema'], LxTokenDocument.schemaId);
      expect(json['schemaVersion'], LxTokenDocument.currentSchemaVersion);
      expect(json['name'], 'Logixa Default');
      expect(json['tokens'], isA<Map<String, Object?>>());
    });

    test('token values survive a JSON round trip without type loss', () {
      final document = LxTokenDocument(
        name: 'Logixa Default',
        tokens: _canonicalTokens,
      );

      final encoded = document.encode(pretty: false);
      final decoded = jsonDecode(encoded) as Map<String, Object?>;
      final restored = LxTokenDocument.fromJson(decoded);

      expect(restored.tokens['spacing'], _canonicalTokens['spacing']);
      expect(restored.tokens['motion'], _canonicalTokens['motion']);
      expect(
        (restored.tokens['color']! as Map<String, Object?>)['brand'],
        <String, Object?>{'primary': '#2563EB', 'accent': '#06B6D4'},
      );
    });

    test('pretty and compact encodings decode to the same document', () {
      final document = LxTokenDocument(
        name: 'Logixa Default',
        tokens: _canonicalTokens,
      );

      final pretty = LxTokenDocument.decode(document.encode());
      final compact = LxTokenDocument.decode(document.encode(pretty: false));

      expect(pretty.toJson(), compact.toJson());
    });

    test('unknown top-level keys are rejected', () {
      expect(
        () => LxTokenDocument.fromJson(<String, Object?>{
          r'$schema': LxTokenDocument.schemaId,
          'schemaVersion': LxTokenDocument.currentSchemaVersion,
          'name': 'Invalid',
          'tokens': _canonicalTokens,
          'extra': true,
        }),
        throwsFormatException,
      );
    });

    test('a wrong schema id is rejected before parsing tokens', () {
      expect(
        () => LxTokenDocument.fromJson(<String, Object?>{
          r'$schema': 'urn:logixa:design-tokens:9.9.9',
          'schemaVersion': LxTokenDocument.currentSchemaVersion,
          'name': 'Invalid',
          'tokens': _canonicalTokens,
        }),
        throwsFormatException,
      );
    });

    test('a non-object JSON root is rejected', () {
      expect(() => LxTokenDocument.decode('[]'), throwsFormatException);
      expect(() => LxTokenDocument.decode('"text"'), throwsFormatException);
      expect(() => LxTokenDocument.decode('42'), throwsFormatException);
    });

    test('schemaVersion mismatch is rejected', () {
      expect(
        () => LxTokenDocument(
          name: 'Invalid',
          tokens: _canonicalTokens,
          schemaVersion: '2.0.0',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('migration from a legacy version produces a valid document', () {
      final migrated = LxTokenDocument.migrateJson(
        <String, Object?>{
          r'$schema': 'urn:logixa:design-tokens:0.9.0',
          'schemaVersion': '0.9.0',
          'name': 'Legacy',
          'tokens': _canonicalTokens,
        },
        migrations: <String, LxTokenMigration>{
          '0.9.0': (document) => <String, Object?>{
            ...document,
            r'$schema': LxTokenDocument.schemaId,
            'schemaVersion': LxTokenDocument.currentSchemaVersion,
          },
        },
      );

      expect(migrated.schemaVersion, LxTokenDocument.currentSchemaVersion);
      expect(migrated.name, 'Legacy');
    });

    test('a cycle in migration steps is rejected', () {
      expect(
        () => LxTokenDocument.migrateJson(
          <String, Object?>{
            r'$schema': 'urn:logixa:design-tokens:0.9.0',
            'schemaVersion': '0.9.0',
            'name': 'Legacy',
            'tokens': _canonicalTokens,
          },
          migrations: <String, LxTokenMigration>{
            '0.9.0': (document) => <String, Object?>{
              ...document,
              'schemaVersion': '0.9.0',
            },
          },
        ),
        throwsFormatException,
      );
    });
  });

  group('standard palette contract', () {
    test('standard palette round-trips through the portable document', () {
      const palette = LxPalette.standard();
      final document = palette.toTokenDocument(name: 'Logixa Brand');
      final restored = LxTokenDocument.decode(document.encode()).toLxPalette();

      expect(restored.primary, palette.primary);
      expect(restored.background, palette.background);
      expect(restored.textPrimary, palette.textPrimary);
      expect(restored.brightness, palette.brightness);
    });
  });
}
