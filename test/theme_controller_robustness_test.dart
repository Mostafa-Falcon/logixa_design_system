import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Storage adapter whose writes always fail, to prove a broken persistence
/// layer never surfaces as an unhandled async error.
class _FailingStorageAdapter implements LxThemeStorageAdapter {
  @override
  Future<void> saveThemeMode(bool isDark) =>
      Future<void>.error(StateError('disk full'));

  @override
  Future<bool?> loadThemeMode() async => null;

  @override
  Future<void> saveTextDirection(TextDirection direction) =>
      Future<void>.error(StateError('disk full'));

  @override
  Future<TextDirection?> loadTextDirection() async => null;

  @override
  Future<void> saveDensity(LxDensity density) =>
      Future<void>.error(StateError('disk full'));

  @override
  Future<LxDensity?> loadDensity() async => null;
}

void main() {
  testWidgets('setDark reports a failing storage write instead of crashing', (
    WidgetTester tester,
  ) async {
    final errors = <Object>[];
    final controller = LxThemeController(
      storageAdapter: _FailingStorageAdapter(),
      onStorageError: (Object error, StackTrace _) => errors.add(error),
    );
    addTearDown(controller.dispose);

    controller.setDark(true);
    await tester.pump();

    // The UI state still changes immediately even though the write failed.
    expect(controller.isDark, isTrue);
    expect(errors, hasLength(1));
  });

  test('depth3D is clamped to one shared range everywhere', () {
    final controller = LxThemeController();
    addTearDown(controller.dispose);

    controller.setDepth3D(9);
    expect(controller.depth3D, LxTokens.maxDepth3D);
    expect(controller.depth3D, 1.5);

    controller.setDepth3D(-4);
    expect(controller.depth3D, LxTokens.minDepth3D);

    // The constructor and JSON import apply the same bounds.
    final seeded = LxThemeController(depth3D: 99);
    addTearDown(seeded.dispose);
    expect(seeded.depth3D, LxTokens.maxDepth3D);

    final imported = LxThemeController();
    addTearDown(imported.dispose);
    // Export a valid profile, then push an out-of-range depth through import.
    final profile = imported
        .exportThemeJson(pretty: false)
        .replaceFirst('"depth3D":1.0', '"depth3D":8.0');
    expect(profile, contains('"depth3D":8.0'));
    // Import validates against the same shared range instead of silently
    // accepting a depth the rest of the system would clamp away.
    expect(
      () => imported.importThemeJson(profile),
      throwsA(isA<FormatException>()),
    );
    expect(imported.depth3D, 1.0);
  });

  testWidgets('token and MediaQuery reduced motion both suppress animation', (
    WidgetTester tester,
  ) async {
    bool? enabled;

    Future<void> pump({required bool tokensEnable, required bool mediaReduce}) {
      return tester.pumpWidget(
        MaterialApp(
          builder: (BuildContext context, Widget? child) {
            return MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(disableAnimations: mediaReduce),
              child: child!,
            );
          },
          home: Theme(
            data: LxTheme.build(
              LxTokens(
                palette: const LxPalette.standard(),
                enableMotion: tokensEnable,
              ),
            ),
            child: Builder(
              builder: (BuildContext context) {
                enabled = context.lxMotionEnabled;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
    }

    await pump(tokensEnable: true, mediaReduce: false);
    expect(enabled, isTrue);

    await pump(tokensEnable: false, mediaReduce: false);
    expect(enabled, isFalse);

    await pump(tokensEnable: true, mediaReduce: true);
    expect(enabled, isFalse);
  });
}
