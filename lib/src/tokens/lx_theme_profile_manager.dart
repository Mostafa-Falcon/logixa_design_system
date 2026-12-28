import 'package:flutter/foundation.dart';

import 'package:logixa_design_system/src/tokens/lx_theme_controller.dart';

/// One saved, named theme profile.
@immutable
class LxThemeProfileEntry {
  const LxThemeProfileEntry({
    required this.name,
    required this.json,
    required this.savedAt,
  });

  final String name;

  /// Serialized `LxThemeController.exportThemeJson()` payload.
  final String json;

  final DateTime savedAt;
}

/// Manages multiple named theme profiles on top of an
/// [LxThemeProfileStoreAdapter].
///
/// The controller is intentionally thin: the host decides where profiles are
/// stored (shared preferences, file, database). Every mutation keeps the
/// in-memory index and the store in sync, and invalid profile names or JSON are
/// rejected before touching either.
class LxThemeProfileManager {
  LxThemeProfileManager({required this.store, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final LxThemeProfileStoreAdapter store;
  final DateTime Function() _clock;

  static final RegExp _validName = RegExp(
    r'^[A-Za-z0-9][A-Za-z0-9 _.-]{0,47}$',
  );

  /// Returns true when [name] is acceptable for storage.
  static bool isValidName(String name) => _validName.hasMatch(name.trim());

  String _normalize(String name) {
    final trimmed = name.trim();
    if (!isValidName(trimmed)) {
      throw ArgumentError.value(
        name,
        'name',
        'Profile names must be 1-48 characters of letters, digits, spaces, '
            'dots, dashes or underscores and start with a letter or digit.',
      );
    }
    return trimmed;
  }

  /// Persist the controller's current theme under [name].
  Future<LxThemeProfileEntry> save(
    String name,
    LxThemeController controller,
  ) async {
    final key = _normalize(name);
    final json = controller.exportThemeJson(pretty: false);
    await store.saveNamedProfile(key, json);
    return LxThemeProfileEntry(name: key, json: json, savedAt: _clock());
  }

  /// All stored profile names sorted alphabetically.
  Future<List<String>> list() async {
    final names = await store.listNamedProfiles();
    return names.toList()..sort();
  }

  /// Load [name] into [controller] and return the loaded entry.
  ///
  /// Throws [StateError] when the profile does not exist and [FormatException]
  /// when the stored JSON no longer matches the schema. In both cases the
  /// controller is left untouched.
  Future<LxThemeProfileEntry> load(
    String name,
    LxThemeController controller,
  ) async {
    final key = _normalize(name);
    final json = await store.loadNamedProfile(key);
    if (json == null) {
      throw StateError('Theme profile "$key" was not found.');
    }
    controller.importThemeJson(json);
    return LxThemeProfileEntry(name: key, json: json, savedAt: _clock());
  }

  /// Delete [name] from the store.
  Future<void> delete(String name) =>
      store.deleteNamedProfile(_normalize(name));

  /// Returns whether a profile with [name] exists.
  Future<bool> exists(String name) async {
    final key = _normalize(name);
    return (await store.loadNamedProfile(key)) != null;
  }
}

/// Ready-made in-memory [LxThemeProfileStoreAdapter] for tests, previews and
/// session-scoped customisation. Not durable across app restarts.
class LxMemoryThemeProfileStore implements LxThemeProfileStoreAdapter {
  final Map<String, String> _profiles = <String, String>{};

  /// Names currently stored, unordered.
  Iterable<String> get keys => _profiles.keys;

  @override
  Future<void> saveNamedProfile(String name, String json) async {
    _profiles[name] = json;
  }

  @override
  Future<List<String>> listNamedProfiles() async => _profiles.keys.toList();

  @override
  Future<String?> loadNamedProfile(String name) async => _profiles[name];

  @override
  Future<void> deleteNamedProfile(String name) async {
    _profiles.remove(name);
  }
}
