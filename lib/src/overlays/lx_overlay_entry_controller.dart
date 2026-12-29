import 'package:flutter/widgets.dart';

/// Owns one [OverlayEntry] and centralizes its lifecycle.
///
/// This helper keeps overlay insertion, rebuild, removal and focus
/// restoration consistent across floating package components. Repeated
/// remove/dispose calls are safe.
///
/// Focus policy: when [show] is called with `restoreFocusOnRemove` true,
/// the controller remembers which [FocusNode] was primary. On [remove] it
/// returns focus to that node only if focus is still inside the overlay (or
/// nowhere), so a deliberate focus move elsewhere made while the overlay was
/// open is never undone.
class LxOverlayEntryController {
  OverlayEntry? _entry;
  FocusNode? _previousFocus;

  bool get isMounted => _entry?.mounted ?? false;

  /// The focus node that was active before the overlay was shown.
  FocusNode? get previousFocus => _previousFocus;

  /// Inserts [builder] into the nearest overlay or the root overlay.
  ///
  /// When [restoreFocusOnRemove] is true the currently focused node is
  /// remembered so [remove] can hand focus back. A re-anchor ([show] called
  /// again while the overlay is already open) keeps the originally remembered
  /// node instead of overwriting it with focus that now lives inside the
  /// overlay itself.
  ///
  /// Returns false when the requested overlay is unavailable.
  bool show(
    BuildContext context, {
    required WidgetBuilder builder,
    bool rootOverlay = true,
    bool restoreFocusOnRemove = true,
  }) {
    final wasMounted = _entry?.mounted ?? false;
    remove(restoreFocus: false);
    final overlay = Overlay.maybeOf(context, rootOverlay: rootOverlay);
    if (overlay == null || !overlay.mounted) return false;

    if (restoreFocusOnRemove && !wasMounted) {
      _previousFocus = FocusManager.instance.primaryFocus;
    }
    final entry = OverlayEntry(builder: builder);
    _entry = entry;
    overlay.insert(entry);
    return true;
  }

  /// Scope node owned by the caller that represents the overlay's focus
  /// subtree, used to decide whether focus should be restored on removal.
  FocusScopeNode? ownedFocusScope;

  /// Rebuilds the entry only while it remains mounted.
  void markNeedsBuild() {
    final entry = _entry;
    if (entry != null && entry.mounted) entry.markNeedsBuild();
  }

  /// Removes the entry and clears the reference.
  ///
  /// When [restoreFocus] is true and focus is still inside the overlay (or
  /// lost), focus returns to the node that was primary before [show].
  void remove({bool restoreFocus = true}) {
    final entry = _entry;
    _entry = null;
    final focusToRestore = _previousFocus;
    _previousFocus = null;
    final scope = ownedFocusScope;
    ownedFocusScope = null;

    final focusAtDismissal = FocusManager.instance.primaryFocus;
    final shouldRestore =
        restoreFocus &&
        focusToRestore != null &&
        (focusAtDismissal == null ||
            identical(focusAtDismissal, focusToRestore) ||
            _isWithin(focusAtDismissal, scope));

    if (entry != null && entry.mounted) entry.remove();

    if (shouldRestore) {
      // Restore after the frame so the overlay subtree is fully detached and
      // the original focus scope is the current one again.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (focusToRestore.context != null && focusToRestore.canRequestFocus) {
          focusToRestore.requestFocus();
        }
      });
    }
  }

  /// Releases all resources owned by this controller.
  void dispose() => remove();

  static bool _isWithin(FocusNode? node, FocusScopeNode? scope) {
    if (scope == null) return false;
    var current = node;
    while (current != null) {
      if (identical(current, scope)) return true;
      current = current.parent;
    }
    return false;
  }
}
