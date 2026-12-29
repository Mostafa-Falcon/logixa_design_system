import 'dart:convert';

import 'package:logixa_design_system/src/tokens/token_trace.dart';

/// A pure JSON migration from one token schema version to the next.
typedef LxTokenMigration = Map<String, Object?> Function(
  Map<String, Object?> document,
);

/// Framework-neutral, versioned design-token document.
///
/// The model deliberately uses only JSON primitives and nested objects so the
/// same token payload can be consumed by Flutter, React, web tooling, or build
/// pipelines without importing Flutter types.
class LxTokenDocument {
  LxTokenDocument({
    required String name,
    required Map<String, Object?> tokens,
    this.schemaVersion = currentSchemaVersion,
  }) : name = name.trim(),
       tokens = _freezeMap(tokens, 'tokens') {
    _validateName(this.name);
    _validateSchemaVersion(schemaVersion);
    _validateTokenTree(this.tokens, 'tokens');
  }

  /// Decodes and validates a JSON token document.
  factory LxTokenDocument.decode(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map) {
      throw const FormatException('A token document must be a JSON object.');
    }
    return LxTokenDocument.fromJson(Map<String, Object?>.from(decoded));
  }

  /// Parses a decoded JSON object and validates its schema before construction.
  factory LxTokenDocument.fromJson(Map<String, Object?> json) => lxTrace(
    'LxTokenDocument.fromJson',
    () => _parseJson(json),
    args: <String, Object?>{
      'schemaVersion': json['schemaVersion'],
      'name': json['name'],
    },
  );

  /// Body of [LxTokenDocument.fromJson] kept separate so the timeline span
  /// wraps the whole validation path, including every `throw`.
  // ignore: prefer_constructors_over_static_methods
  static LxTokenDocument _parseJson(Map<String, Object?> json) {
    const allowedKeys = <String>{r'$schema', 'schemaVersion', 'name', 'tokens'};
    final unknownKeys = json.keys.where((key) => !allowedKeys.contains(key));
    if (unknownKeys.isNotEmpty) {
      throw FormatException(
        'Unknown token document fields: ${unknownKeys.join(', ')}',
      );
    }
    final schema = json[r'$schema'];
    if (schema != schemaId) {
      throw FormatException('Unsupported token schema identifier: $schema');
    }
    final version = json['schemaVersion'];
    final name = json['name'];
    final tokens = json['tokens'];
    if (version is! String) {
      throw const FormatException('schemaVersion must be a string.');
    }
    if (name is! String) {
      throw const FormatException('name must be a string.');
    }
    if (tokens is! Map) {
      throw const FormatException('tokens must be a JSON object.');
    }
    return LxTokenDocument(
      name: name,
      schemaVersion: version,
      tokens: Map<String, Object?>.from(tokens),
    );
  }

  /// Current stable document schema version (independent of package version).
  static const String currentSchemaVersion = '1.0.0';
  static const String schemaId = 'urn:logixa:design-tokens:1.0.0';

  /// Human-readable theme or product name.
  final String name;

  /// Schema version for migration and compatibility decisions.
  final String schemaVersion;

  /// Immutable nested token values containing JSON-compatible primitives.
  final Map<String, Object?> tokens;

  /// Migrates a decoded legacy token document using explicit version steps.
  ///
  /// [migrations] is keyed by the source `schemaVersion`. Every step must
  /// return a new document with an advanced version and matching `$schema`.
  /// The final result is validated by [LxTokenDocument.fromJson]. No implicit mappings exist.
  static LxTokenDocument migrateJson(
    Map<String, Object?> input, {
    required Map<String, LxTokenMigration> migrations,
    int maxSteps = 20,
  }) {
    if (maxSteps < 1) {
      throw ArgumentError.value(maxSteps, 'maxSteps', 'Must be positive.');
    }
    var current = Map<String, Object?>.from(
      jsonDecode(jsonEncode(input)) as Map,
    );
    final visited = <String>{};
    for (var step = 0; step < maxSteps; step++) {
      final version = current['schemaVersion'];
      if (version == currentSchemaVersion) {
        return LxTokenDocument.fromJson(current);
      }
      if (version is! String || version.isEmpty) {
        throw const FormatException('Migration input needs schemaVersion.');
      }
      if (!visited.add(version)) {
        throw FormatException('Schema migration cycle detected at $version.');
      }
      final migration = migrations[version];
      if (migration == null) {
        throw FormatException(
          'No migration registered from schema version $version.',
        );
      }
      final next = migration(Map<String, Object?>.from(current));
      final nextVersion = next['schemaVersion'];
      if (nextVersion is! String ||
          nextVersion.isEmpty ||
          nextVersion == version) {
        throw FormatException(
          'Migration from $version must return a document with a new schemaVersion.',
        );
      }
      current = Map<String, Object?>.from(jsonDecode(jsonEncode(next)) as Map);
    }
    throw FormatException(
      'Schema migration exceeded the $maxSteps-step safety limit.',
    );
  }

  /// Returns a JSON-serializable representation of this document.
  Map<String, Object?> toJson() => <String, Object?>{
    r'$schema': schemaId,
    'schemaVersion': schemaVersion,
    'name': name,
    'tokens': _thawMap(tokens),
  };

  /// Encodes the document as JSON for storage or cross-platform transport.
  String encode({bool pretty = true}) => lxTrace(
    'LxTokenDocument.encode',
    () => pretty
        ? const JsonEncoder.withIndent('  ').convert(toJson())
        : jsonEncode(toJson()),
    args: <String, Object?>{'name': name, 'pretty': pretty},
  );

  /// Returns a new document with whole-value token references resolved.
  ///
  /// References use the form `{color.brand.primary}`. Partial string
  /// interpolation is intentionally unsupported so every platform applies
  /// the same predictable type-preserving rules.
  LxTokenDocument resolveReferences() {
    final resolved = <String, Object?>{};
    final active = <String>{};

    Object? lookup(String path) {
      Object? value = tokens;
      for (final part in path.split('.')) {
        if (value is! Map || !value.containsKey(part)) {
          throw FormatException('Unknown token reference: {$path}.');
        }
        value = value[part];
      }
      if (value is Map) {
        throw FormatException(
          'Token reference {$path} must target a primitive value.',
        );
      }
      return value;
    }

    Object? resolveValue(Object? value) {
      if (value is! String) return value;
      final match = RegExp(r'^\{([A-Za-z0-9_.-]+)\}$').firstMatch(value);
      if (match == null) return value;
      final reference = match.group(1)!;
      if (active.contains(reference)) {
        throw FormatException(
          'Circular token reference detected at {$reference}.',
        );
      }
      if (resolved.containsKey(reference)) return resolved[reference];
      active.add(reference);
      final result = resolveValue(lookup(reference));
      active.remove(reference);
      resolved[reference] = result;
      return result;
    }

    Map<String, Object?> walk(Map<String, Object?> tree) => <String, Object?>{
      for (final entry in tree.entries)
        entry.key: entry.value is Map
            ? walk(Map<String, Object?>.from(entry.value! as Map))
            : resolveValue(entry.value),
    };

    return LxTokenDocument(name: name, tokens: walk(tokens));
  }

  static void _validateName(String value) {
    if (value.isEmpty) {
      throw const FormatException('name must not be empty.');
    }
  }

  static void _validateSchemaVersion(String value) {
    if (value != currentSchemaVersion) {
      throw FormatException(
        'Unsupported token schema version "$value". '
        'Expected "$currentSchemaVersion".',
      );
    }
  }

  static Map<String, Object?> _freezeMap(
    Map<String, Object?> source,
    String path,
  ) {
    return Map<String, Object?>.unmodifiable(<String, Object?>{
      for (final entry in source.entries)
        entry.key: entry.value is Map
            ? _freezeMap(
                Map<String, Object?>.from(entry.value! as Map),
                '$path.${entry.key}',
              )
            : entry.value,
    });
  }

  static Map<String, Object?> _thawMap(Map<String, Object?> source) =>
      <String, Object?>{
        for (final entry in source.entries)
          entry.key: entry.value is Map
              ? _thawMap(Map<String, Object?>.from(entry.value! as Map))
              : entry.value,
      };

  static void _validateTokenTree(Map<String, Object?> values, String path) {
    if (values.isEmpty) {
      throw FormatException('$path must contain at least one token.');
    }
    for (final entry in values.entries) {
      final key = entry.key.trim();
      if (key.isEmpty) {
        throw FormatException('$path contains an empty token key.');
      }
      final value = entry.value;
      final valuePath = '$path.$key';
      if (value is Map) {
        _validateTokenTree(Map<String, Object?>.from(value), valuePath);
      } else if (value is String) {
        if (value.trim().isEmpty) {
          throw FormatException('$valuePath must not be an empty string.');
        }
      } else if (value is num) {
        if (!value.isFinite) {
          throw FormatException('$valuePath must be a finite number.');
        }
      } else if (value is! bool) {
        throw FormatException(
          '$valuePath must be an object, string, number, or boolean.',
        );
      }
    }
  }
}
