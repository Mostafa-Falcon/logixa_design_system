import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Storage adapter whose reads can be released manually so tests can simulate
/// a slow disk while the user keeps changing the theme.
class _ControllableAdapter
    implements LxThemeStorageAdapter, LxThemeProfileStorageAdapter {
  _ControllableAdapter({
    this.dark = false,
    this.direction = TextDirection.rtl,
    this.density = LxDensity.comfortable,
    this.profile,
  });

  final bool dark;
  final TextDirection direction;
  final LxDensity density;
  final String? profile;

  final Completer<bool?> _darkCompleter = Completer<bool?>();
  final Completer<TextDirection?> _dirCompleter = Completer<TextDirection?>();
  final Completer<LxDensity?> _densityCompleter = Completer<LxDensity?>();
  final Completer<String?> _profileCompleter = Completer<String?>();

  int saveCalls = 0;

  void releaseReads() {
    if (!_darkCompleter.isCompleted) _darkCompleter.complete(dark);
    if (!_dirCompleter.isCompleted) _dirCompleter.complete(direction);
    if (!_densityCompleter.isCompleted) _densityCompleter.complete(density);
    if (!_profileCompleter.isCompleted) _profileCompleter.complete(profile);
  }

  @override
  Future<bool?> loadThemeMode() => _darkCompleter.future;

  @override
  Future<TextDirection?> loadTextDirection() => _dirCompleter.future;

  @override
  Future<LxDensity?> loadDensity() => _densityCompleter.future;

  @override
  Future<void> saveThemeMode(bool isDark) async => saveCalls++;

  @override
  Future<void> saveTextDirection(TextDirection direction) async => saveCalls++;

  @override
  Future<void> saveDensity(LxDensity density) async => saveCalls++;

  @override
  Future<String?> loadThemeProfile() => _profileCompleter.future;

  @override
  Future<void> saveThemeProfile(String json) async => saveCalls++;
}

Map<String, dynamic> _profileMap([Map<String, dynamic>? overrides]) {
  final base = LxThemeController().exportThemeJson();
  final map = jsonDecode(base) as Map<String, dynamic>;
  if (overrides != null) map.addAll(overrides);
  return map;
}

void main() {
  group('LxThemeController storage race conditions', () {
    test(
      'a user change made during loadFromStorage wins over stale read',
      () async {
        final adapter = _ControllableAdapter(
          dark: false,
          direction: TextDirection.ltr,
          density: LxDensity.compact,
        );
        final controller = LxThemeController(
          storageAdapter: adapter,
          isDark: true,
          textDirection: TextDirection.rtl,
          density: LxDensity.comfortable,
        );
        addTearDown(controller.dispose);

        final load = controller.loadFromStorage();
        // The user flips the theme while the adapter is still reading.
        controller
          ..setDark(false)
          ..setDirection(TextDirection.rtl);
        adapter.releaseReads();
        await load;

        // The newer choice is kept; the stale direction/density are discarded
        // because the user touched the theme after the load started.
        expect(controller.isDark, isFalse);
        expect(controller.textDirection, TextDirection.rtl);
        expect(controller.density, LxDensity.comfortable);
      },
    );

    test(
      'loadFromStorage applies stored values when nothing changed',
      () async {
        final adapter = _ControllableAdapter(
          dark: true,
          direction: TextDirection.ltr,
          density: LxDensity.spacious,
        );
        final controller = LxThemeController(storageAdapter: adapter);
        addTearDown(controller.dispose);

        final load = controller.loadFromStorage();
        adapter.releaseReads();
        await load;

        expect(controller.isDark, isTrue);
        expect(controller.textDirection, TextDirection.ltr);
        expect(controller.density, LxDensity.spacious);
      },
    );

    test('a newer loadFromStorage supersedes an older one', () async {
      final first = _ControllableAdapter(dark: true);
      final controller = LxThemeController(storageAdapter: first);
      addTearDown(controller.dispose);

      final load1 = controller.loadFromStorage();
      // Swap in a fresh adapter by constructing a second load on a second
      // controller is not needed: release the first, then start again.
      first.releaseReads();
      await load1;
      expect(controller.isDark, isTrue);

      controller.setDark(false);
      final load2 = controller.loadFromStorage();
      first.releaseReads();
      await load2;
      expect(controller.isDark, isTrue);
    });

    test('dispose during an in-flight load does not throw or notify', () async {
      final adapter = _ControllableAdapter(dark: true);
      final controller = LxThemeController(storageAdapter: adapter);
      var notified = 0;
      controller.addListener(() => notified++);

      final load = controller.loadFromStorage();
      controller.dispose();
      adapter.releaseReads();

      await expectLater(load, completes);
      expect(notified, 0);
    });

    test('loadProfile discards a stale profile after a user change', () async {
      final adapter = _ControllableAdapter(
        profile: jsonEncode(_profileMap(<String, dynamic>{'isDark': true})),
      );
      final controller = LxThemeController(storageAdapter: adapter);
      addTearDown(controller.dispose);

      final load = controller.loadProfile();
      // The user toggles light -> dark while the profile read is pending.
      controller.setDark(true);
      adapter.releaseReads();

      expect(await load, isFalse);
      expect(controller.isDark, isTrue);
    });

    test('loadProfile applies a valid stored profile', () async {
      final adapter = _ControllableAdapter(
        profile: jsonEncode(
          _profileMap(<String, dynamic>{'isDark': true, 'radius': 20.0}),
        ),
      );
      final controller = LxThemeController(storageAdapter: adapter);
      addTearDown(controller.dispose);

      final load = controller.loadProfile();
      adapter.releaseReads();

      expect(await load, isTrue);
      expect(controller.isDark, isTrue);
      expect(controller.radius, 20.0);
    });
  });

  group('LxThemeController importThemeJson validation', () {
    test('rejects unknown fields', () {
      final controller = LxThemeController();
      addTearDown(controller.dispose);
      final json = jsonEncode(
        _profileMap(<String, dynamic>{'enabled3D': true}),
      );
      expect(
        () => controller.importThemeJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects out-of-range radius, bad preset and bad font', () {
      final controller = LxThemeController();
      addTearDown(controller.dispose);
      expect(
        () => controller.importThemeJson(
          jsonEncode(_profileMap(<String, dynamic>{'radius': 99})),
        ),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => controller.importThemeJson(
          jsonEncode(_profileMap(<String, dynamic>{'designPreset': 'nope'})),
        ),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => controller.importThemeJson(
          jsonEncode(_profileMap(<String, dynamic>{'fontFamily': '   '})),
        ),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => controller.importThemeJson(
          jsonEncode(_profileMap(<String, dynamic>{'fontFamily': '1bad!'})),
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects a palette missing a required color', () {
      final controller = LxThemeController();
      addTearDown(controller.dispose);
      final map = _profileMap();
      final light = Map<String, dynamic>.from(
        map['lightPalette'] as Map<String, dynamic>,
      )..remove('primary');
      map['lightPalette'] = light;
      expect(
        () => controller.importThemeJson(jsonEncode(map)),
        throwsA(isA<FormatException>()),
      );
    });

    test('invalid import leaves controller state untouched', () {
      final controller = LxThemeController(radius: 16, isDark: false);
      addTearDown(controller.dispose);
      final map = _profileMap(<String, dynamic>{
        'radius': 24.0,
        'isDark': true,
        'designPreset': 'unknown',
      });
      expect(
        () => controller.importThemeJson(jsonEncode(map)),
        throwsA(isA<FormatException>()),
      );
      expect(controller.radius, 16);
      expect(controller.isDark, isFalse);
    });

    test('schema v1 profiles migrate to v2 with the corporate preset', () {
      final controller = LxThemeController(designPreset: LxDesignPreset.luxury);
      addTearDown(controller.dispose);
      final map = _profileMap(<String, dynamic>{'schemaVersion': 1})
        ..remove('designPreset');
      controller.importThemeJson(jsonEncode(map));
      expect(controller.designPreset, LxDesignPreset.corporate);
    });

    test(
      'rapid consecutive writes execute strictly in enqueue order',
      () async {
        final adapter = _OrderedWriteAdapter();
        final controller = LxThemeController(storageAdapter: adapter);
        addTearDown(controller.dispose);

        controller
          ..setDark(true)
          ..setDark(false);

        // Second write must wait behind the blocked first write instead of
        // overtaking it and getting overwritten by stale completion order.
        await Future<void>.delayed(Duration.zero);
        expect(adapter.recordedModes, isEmpty);
        expect(adapter.startedModes, <bool>[true]);

        adapter.firstWriteGate.complete();
        await controller.waitForPendingWrites();

        expect(adapter.recordedModes, <bool>[true, false]);
      },
    );
    test(
      'a throwing storage error callback does not poison later writes',
      () async {
        final adapter = _OrderedWriteAdapter(failFirstWrite: true);
        var callbackCalls = 0;
        final controller = LxThemeController(
          storageAdapter: adapter,
          onStorageError: (_, _) {
            callbackCalls++;
            throw StateError('error hook failed');
          },
        );
        addTearDown(controller.dispose);

        controller
          ..setDark(true)
          ..setDark(false);

        await Future<void>.delayed(Duration.zero);
        adapter.firstWriteGate.complete();
        await controller.waitForPendingWrites();

        expect(callbackCalls, 1);
        expect(adapter.recordedModes, <bool>[false]);
      },
    );

    test(
      'dispose lets the in-flight write settle but drops queued writes',
      () async {
        final adapter = _OrderedWriteAdapter();
        final controller = LxThemeController(storageAdapter: adapter);

        // The first write is blocked; the second is queued behind it.
        // ignore: cascade_invocations
        controller
          ..setDark(true)
          ..setDark(false);
        await Future<void>.delayed(Duration.zero);
        expect(adapter.startedModes, <bool>[true]);

        // Release the blocked write and dispose while the second is queued.
        adapter.firstWriteGate.complete();
        controller.dispose();
        await controller.waitForPendingWrites();

        // The in-flight write finishes, the queued one never starts.
        expect(adapter.recordedModes, <bool>[true]);
        expect(adapter.startedModes, <bool>[true]);
      },
    );

    test(
      'dispose prevents further writes and waitForPendingWrites settles',
      () async {
        final adapter = _OrderedWriteAdapter();
        final controller = LxThemeController(storageAdapter: adapter);

        // Keep the two toggles as one cascade; the explicit dispose below is
        // intentionally separate so the test can dispose mid-queue.
        // ignore: cascade_invocations
        controller
          ..setDark(true)
          ..setDark(false);
        await Future<void>.delayed(Duration.zero);

        adapter.firstWriteGate.complete();
        controller.dispose();
        await controller.waitForPendingWrites();

        // No new writes are accepted after dispose.
        controller
          ..setDark(true)
          ..setDark(false);
        await Future<void>.delayed(Duration.zero);
        expect(adapter.startedModes, <bool>[true]);
        expect(adapter.recordedModes, <bool>[true]);
      },
    );
  });
}

class _OrderedWriteAdapter implements LxThemeStorageAdapter {
  _OrderedWriteAdapter({this.failFirstWrite = false});

  final bool failFirstWrite;
  final Completer<void> firstWriteGate = Completer<void>();
  final List<bool> startedModes = <bool>[];
  final List<bool> recordedModes = <bool>[];

  @override
  Future<bool?> loadThemeMode() async => null;

  @override
  Future<TextDirection?> loadTextDirection() async => null;

  @override
  Future<LxDensity?> loadDensity() async => null;

  @override
  Future<void> saveThemeMode(bool isDark) async {
    startedModes.add(isDark);
    if (startedModes.length == 1) {
      await firstWriteGate.future;
    }
    if (startedModes.length == 1 && failFirstWrite) {
      throw StateError('storage failed');
    }
    recordedModes.add(isDark);
  }

  @override
  Future<void> saveTextDirection(TextDirection direction) async {}

  @override
  Future<void> saveDensity(LxDensity density) async {}
}
