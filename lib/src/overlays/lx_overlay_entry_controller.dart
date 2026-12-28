import 'package:flutter/widgets.dart';

/// Owns one [OverlayEntry] and centralizes its lifecycle.
///
/// This helper keeps overlay insertion, rebuild, and removal consistent across
/// floating package components. Repeated remove/dispose calls are safe.
class LxOverlayEntryController {
  OverlayEntry? _entry;

  bool get isMounted => _entry?.mounted ?? false;

  /// Inserts [builder] into the nearest overlay or the root overlay.
  ///
  /// Returns false when the requested overlay is unavailable.
  bool show(
    BuildContext context, {
    required WidgetBuilder builder,
    bool rootOverlay = true,
  }) {
    remove();
    final overlay = Overlay.maybeOf(context, rootOverlay: rootOverlay);
    if (overlay == null || !overlay.mounted) return false;

    final entry = OverlayEntry(builder: builder);
    _entry = entry;
    overlay.insert(entry);
    return true;
  }

  /// Rebuilds the entry only while it remains mounted.
  void markNeedsBuild() {
    final entry = _entry;
    if (entry != null && entry.mounted) entry.markNeedsBuild();
  }

  /// Removes the entry and clears the reference.
  void remove() {
    final entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) entry.remove();
  }

  /// Releases all resources owned by this controller.
  void dispose() => remove();
}
