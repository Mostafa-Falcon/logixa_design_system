import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads real font faces into the test binding's font collection.
///
/// `flutter test` forces the "Ahem" placeholder font, which draws every
/// character as a solid filled rectangle. That is ideal for layout assertions
/// but useless for golden images, because the baselines would capture boxes
/// instead of text and would say nothing about the real typography.
///
/// This helper registers the bundled Roboto faces and the Material Icons font
/// so golden baselines contain legible, deterministic glyphs. Loading is
/// idempotent: repeated calls reuse the already registered families.
abstract final class LxGoldenFonts {
  static bool _loaded = false;

  /// Font families registered by [load].
  static const String robotoFamily = 'Roboto';

  /// Arabic-capable family registered by [load].
  ///
  /// Roboto has no Arabic coverage, so RTL baselines need a separate face or
  /// every Arabic string renders as an empty box.
  static const String arabicFamily = 'NotoSansArabic';

  /// The Material Icons family registered by [load].
  static const String iconFamily = 'MaterialIcons';

  /// Files bundled under `test/fonts` and registered by [load].
  static const Map<String, List<String>> _faces = <String, List<String>>{
    robotoFamily: <String>[
      'roboto-light.ttf',
      'roboto-regular.ttf',
      'roboto-medium.ttf',
      'roboto-bold.ttf',
      'roboto-black.ttf',
    ],
    arabicFamily: <String>[
      'NotoSansArabic-Regular.ttf',
      'NotoSansArabic-Bold.ttf',
    ],
    iconFamily: <String>['materialicons-regular.otf'],
  };

  /// Registers every bundled font face exactly once.
  ///
  /// Call this before pumping the widget under test so the first rasterized
  /// frame already uses the real faces.
  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;

    for (final entry in _faces.entries) {
      final loader = FontLoader(entry.key);
      for (final fileName in entry.value) {
        loader.addFont(_readFontBytes(fileName));
      }
      await loader.load();
    }
  }

  /// Reads a bundled font file from disk.
  ///
  /// The file is resolved relative to the package root so the helper works
  /// regardless of the directory the test runner was started from.
  static Future<ByteData> _readFontBytes(String fileName) async {
    final file = File('test/fonts/$fileName');
    final bytes = await file.readAsBytes();
    return ByteData.view(Uint8List.fromList(bytes).buffer);
  }
}
