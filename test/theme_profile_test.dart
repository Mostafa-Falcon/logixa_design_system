import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  group('LxThemeController design preset and schema v2', () {
    test('design preset is exported, imported and applied to tokens', () {
      final controller = LxThemeController()
        ..setDesignPreset(LxDesignPreset.cinematic);
      expect(controller.designPreset, LxDesignPreset.cinematic);
      expect(controller.tokens.designPreset, LxDesignPreset.cinematic);

      final restored = LxThemeController()
        ..importThemeJson(controller.exportThemeJson());
      expect(restored.designPreset, LxDesignPreset.cinematic);
      expect(restored.tokens.designPreset, LxDesignPreset.cinematic);
      controller.dispose();
      restored.dispose();
    });

    test('exported profile uses schema version 2', () {
      final controller = LxThemeController();
      final decoded =
          jsonDecode(controller.exportThemeJson()) as Map<String, dynamic>;
      expect(decoded['schemaVersion'], 2);
      expect(decoded['designPreset'], LxDesignPreset.corporate.name);
      controller.dispose();
    });

    test('schema v1 profiles migrate with the corporate preset default', () {
      final legacy = <String, Object?>{
        'schemaVersion': 1,
        'isDark': true,
        'radius': 20,
        'enableMotion': false,
      };
      final controller = LxThemeController()
        ..importThemeJson(jsonEncode(legacy));
      expect(controller.isDark, isTrue);
      expect(controller.radius, 20);
      expect(controller.enableMotion, isFalse);
      expect(controller.designPreset, LxDesignPreset.corporate);
      controller.dispose();
    });

    test('unknown schema versions and design presets are rejected', () {
      final controller = LxThemeController();
      expect(
        () => controller.importThemeJson(
          jsonEncode(<String, Object?>{'schemaVersion': 99, 'isDark': true}),
        ),
        throwsFormatException,
      );
      expect(
        () => controller.importThemeJson(
          jsonEncode(<String, Object?>{
            'schemaVersion': 2,
            'designPreset': 'doesNotExist',
          }),
        ),
        throwsFormatException,
      );
      controller.dispose();
    });

    test('invalid design preset does not partially mutate the controller', () {
      final controller = LxThemeController();
      final before = controller.tokens.designPreset;
      expect(
        () => controller.importThemeJson(
          jsonEncode(<String, Object?>{
            'schemaVersion': 2,
            'isDark': true,
            'designPreset': 'invalid',
          }),
        ),
        throwsFormatException,
      );
      expect(controller.isDark, isFalse);
      expect(controller.tokens.designPreset, before);
      controller.dispose();
    });

    test('setDesignPreset is a no-op on identical presets', () {
      final controller = LxThemeController();
      var notifications = 0;
      controller
        ..addListener(() => notifications++)
        ..setDesignPreset(LxDesignPreset.corporate)
        ..setDesignPreset(LxDesignPreset.corporate)
        ..setDesignPreset(LxDesignPreset.playful);
      expect(notifications, 1);
      controller.dispose();
    });
  });

  group('LxThemeProfileManager', () {
    late LxThemeProfileManager manager;
    late LxMemoryThemeProfileStore store;

    setUp(() {
      store = LxMemoryThemeProfileStore();
      manager = LxThemeProfileManager(
        store: store,
        clock: () => DateTime.utc(2026, 1, 2, 3, 4, 5),
      );
    });

    test('validates profile names', () {
      expect(LxThemeProfileManager.isValidName('brand-light'), isTrue);
      expect(LxThemeProfileManager.isValidName('Night Ops 2'), isTrue);
      expect(LxThemeProfileManager.isValidName(''), isFalse);
      expect(LxThemeProfileManager.isValidName('bad/name'), isFalse);
      expect(LxThemeProfileManager.isValidName('-leading'), isFalse);
      expect(LxThemeProfileManager.isValidName('a' * 49), isFalse);
    });

    test('save, list and load round-trips a profile', () async {
      final source = LxThemeController()
        ..setDark(true)
        ..setDesignPreset(LxDesignPreset.luxury)
        ..setRadius(24);
      final entry = await manager.save('executive', source);
      expect(entry.name, 'executive');
      expect(entry.savedAt, DateTime.utc(2026, 1, 2, 3, 4, 5));
      expect(await manager.list(), <String>['executive']);
      expect(await manager.exists('executive'), isTrue);

      final target = LxThemeController();
      await manager.load('executive', target);
      expect(target.isDark, isTrue);
      expect(target.designPreset, LxDesignPreset.luxury);
      expect(target.radius, 24);
      source.dispose();
      target.dispose();
    });

    test('profiles are listed alphabetically and deletable', () async {
      final controller = LxThemeController();
      await manager.save('zulu', controller);
      await manager.save('alpha', controller);
      await manager.save('mike', controller);
      expect(await manager.list(), <String>['alpha', 'mike', 'zulu']);
      await manager.delete('mike');
      expect(await manager.list(), <String>['alpha', 'zulu']);
      expect(await manager.exists('mike'), isFalse);
      await manager.delete('never-saved');
      controller.dispose();
    });

    test('loading a missing profile throws StateError', () async {
      final controller = LxThemeController();
      expect(() => manager.load('missing', controller), throwsStateError);
      controller.dispose();
    });

    test(
      'corrupted stored JSON throws FormatException and keeps state',
      () async {
        await store.saveNamedProfile(
          'broken',
          '{"schemaVersion":1,"radius":999}',
        );
        final controller = LxThemeController();
        final radiusBefore = controller.radius;
        await expectLater(
          manager.load('broken', controller),
          throwsFormatException,
        );
        expect(controller.radius, radiusBefore);
        controller.dispose();
      },
    );

    test('rejects invalid names before touching the store', () async {
      final controller = LxThemeController();
      await expectLater(
        manager.save('nested/path', controller),
        throwsArgumentError,
      );
      expect(store.keys, isEmpty);
      controller.dispose();
    });
  });
}
