import 'dart:async';

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Semantic tone for [showLxToast] and [LxToast].
enum LxToastTone { info, success, warning, danger, loading }

/// Responsive screen placement for [showLxToast] and [LxToast].
enum LxToastPosition {
  /// Places toasts at [topEnd] on desktop/tablet and [bottomCenter] on mobile.
  auto,
  topStart,
  topCenter,
  topEnd,
  bottomStart,
  bottomCenter,
  bottomEnd,
}

/// Handle returned by [showLxToast] and [LxToast] helpers to update a toast's
/// state (e.g. from `loading` to `success`) or dismiss it programmatically.
class LxToastHandle {
  LxToastHandle._(this.id);

  final int id;
  bool _dismissed = false;

  bool get isDismissed => _dismissed;

  /// Updates an active toast's message, title, tone, duration, or action.
  void update({
    String? message,
    String? title,
    LxToastTone? tone,
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
    bool? dismissible,
    bool? showProgress,
  }) {
    if (_dismissed) return;
    _LxToastManager.update(
      id: id,
      message: message,
      title: title,
      tone: tone,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
      dismissible: dismissible,
      showProgress: showProgress,
    );
  }

  /// Dismisses this toast immediately.
  void dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    _LxToastManager.dismiss(id);
  }
}

/// Convenience static facade for triggering [showLxToast] across all states.
abstract final class LxToast {
  static LxToastHandle show({
    required BuildContext context,
    required String message,
    String? title,
    LxToastTone tone = LxToastTone.info,
    LxToastPosition position = LxToastPosition.auto,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
    bool dismissible = true,
    bool showProgress = true,
  }) {
    return showLxToast(
      context: context,
      message: message,
      title: title,
      tone: tone,
      position: position,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
      dismissible: dismissible,
      showProgress: showProgress,
    );
  }

  static LxToastHandle info(
    BuildContext context,
    String message, {
    String? title,
    LxToastPosition position = LxToastPosition.auto,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) => showLxToast(
    context: context,
    message: message,
    title: title,
    position: position,
    duration: duration,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static LxToastHandle success(
    BuildContext context,
    String message, {
    String? title,
    LxToastPosition position = LxToastPosition.auto,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) => showLxToast(
    context: context,
    message: message,
    title: title,
    tone: LxToastTone.success,
    position: position,
    duration: duration,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static LxToastHandle warning(
    BuildContext context,
    String message, {
    String? title,
    LxToastPosition position = LxToastPosition.auto,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) => showLxToast(
    context: context,
    message: message,
    title: title,
    tone: LxToastTone.warning,
    position: position,
    duration: duration,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static LxToastHandle error(
    BuildContext context,
    String message, {
    String? title,
    LxToastPosition position = LxToastPosition.auto,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) => showLxToast(
    context: context,
    message: message,
    title: title,
    tone: LxToastTone.danger,
    position: position,
    duration: duration,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static LxToastHandle loading(
    BuildContext context,
    String message, {
    String? title,
    LxToastPosition position = LxToastPosition.auto,
  }) => showLxToast(
    context: context,
    message: message,
    title: title,
    tone: LxToastTone.loading,
    position: position,
    duration: Duration.zero,
    dismissible: false,
    showProgress: false,
  );

  static void dismissAll() => _LxToastManager.dismissAll();
}

/// Shows a floating, stacked, animated 3D toast notification aligned with
/// [LxTokens] that works seamlessly on both desktop and mobile screens.
///
/// Defaults to [LxToastPosition.auto] (top-end on desktop/tablet, bottom-center
/// on mobile). Pass [duration] as `Duration.zero` (or use [LxToastTone.loading])
/// for persistent toasts until updated or dismissed via the returned
/// [LxToastHandle].
LxToastHandle showLxToast({
  required BuildContext context,
  required String message,
  String? title,
  LxToastTone tone = LxToastTone.info,
  LxToastPosition position = LxToastPosition.auto,
  Duration duration = const Duration(seconds: 3),
  String? actionLabel,
  VoidCallback? onAction,
  bool dismissible = true,
  bool showProgress = true,
}) {
  final resolvedPosition = position == LxToastPosition.auto
      ? (LxResponsive.isMobile(context)
            ? LxToastPosition.bottomCenter
            : LxToastPosition.topEnd)
      : position;

  return _LxToastManager.show(
    context: context,
    message: message,
    title: title,
    tone: tone,
    position: resolvedPosition,
    duration: duration,
    actionLabel: actionLabel,
    onAction: onAction,
    dismissible: dismissible,
    showProgress: showProgress,
  );
}

class _ToastEntryData {
  _ToastEntryData({
    required this.id,
    required this.handle,
    required this.tokens,
    required this.message,
    required this.tone,
    required this.position,
    required this.duration,
    required this.dismissible,
    required this.showProgress,
    this.title,
    this.actionLabel,
    this.onAction,
  });

  final int id;
  final LxToastHandle handle;
  final LxTokens tokens;
  String message;
  String? title;
  LxToastTone tone;
  final LxToastPosition position;
  Duration duration;
  String? actionLabel;
  VoidCallback? onAction;
  bool dismissible;
  bool showProgress;
}

abstract final class _LxToastManager {
  static int _nextId = 1;
  static OverlayEntry? _hostEntry;
  static OverlayState? _hostOverlay;
  static final List<_ToastEntryData> _items = <_ToastEntryData>[];
  static const int _maxVisiblePerSlot = 4;
  static final ValueNotifier<int> _revision = ValueNotifier<int>(0);

  static LxToastHandle show({
    required BuildContext context,
    required String message,
    required LxToastTone tone,
    required LxToastPosition position,
    required Duration duration,
    required bool dismissible,
    required bool showProgress,
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final tokens = LxTokens.of(context);
    final id = _nextId++;
    final handle = LxToastHandle._(id);

    if (overlay == null) {
      return handle;
    }

    final needsNewHost =
        _hostEntry == null ||
        _hostOverlay == null ||
        !_hostOverlay!.mounted ||
        _hostOverlay != overlay;
    if (needsNewHost) {
      if (_hostEntry != null && _hostEntry!.mounted) {
        _hostEntry!.remove();
      }
      _hostEntry = null;
      _hostOverlay = null;
      for (final item in _items) {
        item.handle._dismissed = true;
      }
      _items.clear();
    }

    final slotItems = _items
        .where((_ToastEntryData item) => item.position == position)
        .toList();
    if (slotItems.length >= _maxVisiblePerSlot) {
      final oldest = slotItems.first;
      oldest.handle._dismissed = true;
      _items.remove(oldest);
    }

    _items.add(
      _ToastEntryData(
        id: id,
        handle: handle,
        tokens: tokens,
        message: message,
        title: title,
        tone: tone,
        position: position,
        duration: duration,
        actionLabel: actionLabel,
        onAction: onAction,
        dismissible: dismissible,
        showProgress: showProgress,
      ),
    );

    _revision.value++;

    if (_hostEntry == null) {
      _hostOverlay = overlay;
      _hostEntry = OverlayEntry(
        builder: (BuildContext _) => ValueListenableBuilder<int>(
          valueListenable: _revision,
          builder: (BuildContext _, int rev, Widget? _) =>
              _LxToastOverlayHost(key: ValueKey<int>(rev)),
        ),
      );
      overlay.insert(_hostEntry!);
    } else {
      _hostEntry!.markNeedsBuild();
    }

    return handle;
  }

  static void update({
    required int id,
    String? message,
    String? title,
    LxToastTone? tone,
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
    bool? dismissible,
    bool? showProgress,
  }) {
    final idx = _items.indexWhere((_ToastEntryData e) => e.id == id);
    if (idx == -1) return;
    final wasLoading = _items[idx].tone == LxToastTone.loading;
    if (message != null) _items[idx].message = message;
    if (title != null) _items[idx].title = title;
    if (tone != null) _items[idx].tone = tone;
    if (duration != null) _items[idx].duration = duration;
    if (actionLabel != null) _items[idx].actionLabel = actionLabel;
    if (onAction != null) _items[idx].onAction = onAction;
    if (dismissible != null) {
      _items[idx].dismissible = dismissible;
    } else if (wasLoading && _items[idx].tone != LxToastTone.loading) {
      _items[idx].dismissible = true;
    }
    if (showProgress != null) {
      _items[idx].showProgress = showProgress;
    } else if (wasLoading &&
        _items[idx].tone != LxToastTone.loading &&
        _items[idx].duration > Duration.zero) {
      _items[idx].showProgress = true;
    }
    _revision.value++;
    if (_hostEntry != null && _hostEntry!.mounted) {
      _hostEntry!.markNeedsBuild();
    }
  }

  static void dismiss(int id) {
    _items.removeWhere((_ToastEntryData e) => e.id == id);
    _revision.value++;
    if (_items.isEmpty) {
      if (_hostEntry != null && _hostEntry!.mounted) {
        _hostEntry!.remove();
      }
      _hostEntry = null;
      _hostOverlay = null;
    } else if (_hostEntry != null && _hostEntry!.mounted) {
      _hostEntry!.markNeedsBuild();
    }
  }

  static void dismissAll() {
    for (final item in _items) {
      item.handle._dismissed = true;
    }
    _items.clear();
    _revision.value++;
    if (_hostEntry != null && _hostEntry!.mounted) {
      _hostEntry!.remove();
    }
    _hostEntry = null;
    _hostOverlay = null;
  }
}

class _LxToastOverlayHost extends StatelessWidget {
  const _LxToastOverlayHost({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final topPad = media.padding.top + 16;
    final bottomPad = media.padding.bottom + media.viewInsets.bottom + 18;

    return Stack(
      children: <Widget>[
        for (final pos in LxToastPosition.values)
          if (pos != LxToastPosition.auto)
            _buildPositionStack(
              position: pos,
              topPad: topPad,
              bottomPad: bottomPad,
            ),
      ],
    );
  }

  Widget _buildPositionStack({
    required LxToastPosition position,
    required double topPad,
    required double bottomPad,
  }) {
    final slotItems = _LxToastManager._items
        .where((_ToastEntryData e) => e.position == position)
        .toList();
    if (slotItems.isEmpty) return const SizedBox.shrink();

    final isTop =
        position == LxToastPosition.topStart ||
        position == LxToastPosition.topCenter ||
        position == LxToastPosition.topEnd;

    final alignment = switch (position) {
      LxToastPosition.topStart => AlignmentDirectional.topStart,
      LxToastPosition.topCenter => AlignmentDirectional.topCenter,
      LxToastPosition.topEnd => AlignmentDirectional.topEnd,
      LxToastPosition.bottomStart => AlignmentDirectional.bottomStart,
      LxToastPosition.bottomCenter => AlignmentDirectional.bottomCenter,
      LxToastPosition.bottomEnd => AlignmentDirectional.bottomEnd,
      LxToastPosition.auto => AlignmentDirectional.topEnd,
    };

    final ordered = isTop ? slotItems.reversed.toList() : slotItems;

    return Positioned(
      top: isTop ? topPad : null,
      bottom: isTop ? null : bottomPad,
      left: 16,
      right: 16,
      child: Align(
        alignment: alignment,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final item in ordered)
              Align(
                alignment: alignment,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _AnimatedToastCard(
                    key: ValueKey<int>(item.id),
                    data: item,
                    isTop: isTop,
                    onDismiss: item.handle.dismiss,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedToastCard extends StatefulWidget {
  const _AnimatedToastCard({
    super.key,
    required this.data,
    required this.isTop,
    required this.onDismiss,
  });

  final _ToastEntryData data;
  final bool isTop;
  final VoidCallback onDismiss;

  @override
  State<_AnimatedToastCard> createState() => _AnimatedToastCardState();
}

class _AnimatedToastCardState extends State<_AnimatedToastCard>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  AnimationController? _progressController;
  bool _hovered = false;
  bool _closing = false;
  Duration? _configuredDuration;
  LxToastTone? _configuredTone;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(vsync: this);
    _configureProgressTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Resolve the entry duration from the active motion context so both the
    // token switch and platform/adaptive reduced-motion are honored.
    _entryController.duration = context.lxMotionDuration(
      const Duration(milliseconds: 240),
    );
    if (!_entryController.isAnimating && !_entryController.isCompleted) {
      _entryController.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _AnimatedToastCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Keep the toast State stable while its content changes. Reconfigure the
    // timeout only when the public duration/tone contract actually changes.
    if (_configuredDuration != widget.data.duration ||
        _configuredTone != widget.data.tone) {
      _progressController?.dispose();
      _progressController = null;
      _closing = false;
      _configureProgressTimer();
    }
  }

  void _configureProgressTimer() {
    _configuredDuration = widget.data.duration;
    _configuredTone = widget.data.tone;

    final duration = widget.data.duration;
    if (duration <= Duration.zero || widget.data.tone == LxToastTone.loading) {
      return;
    }

    _progressController = AnimationController(vsync: this, duration: duration)
      ..addStatusListener((AnimationStatus status) {
        if (status == AnimationStatus.completed && mounted) {
          unawaited(_closeWithAnimation());
        }
      });
    if (!_hovered) unawaited(_progressController!.forward());
  }

  Future<void> _closeWithAnimation() async {
    if (_closing) return;
    _closing = true;
    _progressController?.stop();
    if (mounted && context.lxMotionEnabled) {
      await _entryController.reverse();
    }
    widget.onDismiss();
  }

  void _setHover(bool hovered) {
    if (_hovered == hovered) return;
    _hovered = hovered;
    if (_progressController == null || _closing) return;
    if (hovered) {
      _progressController!.stop();
    } else {
      unawaited(_progressController!.forward());
    }
  }

  @override
  void dispose() {
    _progressController?.dispose();
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final tokens = data.tokens;
    final palette = tokens.palette;

    final (Color accent, IconData icon) = switch (data.tone) {
      LxToastTone.success => (palette.success, Icons.check_circle_rounded),
      LxToastTone.warning => (palette.warning, Icons.warning_amber_rounded),
      LxToastTone.danger => (palette.danger, Icons.error_outline_rounded),
      LxToastTone.loading => (palette.primary, Icons.sync_rounded),
      LxToastTone.info => (palette.primary, Icons.info_outline_rounded),
    };

    final curve = CurvedAnimation(
      parent: _entryController,
      curve: tokens.motionCurve,
    );

    final card = MouseRegion(
      onEnter: (_) => _setHover(true),
      onExit: (_) => _setHover(false),
      child: Directionality(
        textDirection: tokens.textDirection,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 260, maxWidth: 440),
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              decoration: BoxDecoration(
                gradient: palette.surface3DGradient,
                borderRadius: BorderRadius.circular(tokens.radius),
                border: Border.all(color: accent.withValues(alpha: 0.45)),
                boxShadow: tokens.floatingShadows,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      14,
                      12,
                      12,
                      data.showProgress && _progressController != null
                          ? 14
                          : 12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: data.tone == LxToastTone.loading
                              ? Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.3,
                                    color: accent,
                                  ),
                                )
                              : Icon(icon, color: accent, size: 19),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              if (data.title != null)
                                Text(
                                  data.title!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tokens.label.copyWith(fontSize: 13),
                                ),
                              Text(
                                data.message,
                                style: tokens.body.copyWith(
                                  color: palette.textPrimary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (data.actionLabel != null &&
                            data.onAction != null) ...<Widget>[
                          const SizedBox(width: 6),
                          TextButton(
                            onPressed: () {
                              data.onAction!();
                              unawaited(_closeWithAnimation());
                            },
                            child: Text(
                              data.actionLabel!,
                              style: tokens.label.copyWith(color: accent),
                            ),
                          ),
                        ],
                        if (data.dismissible)
                          IconButton(
                            onPressed: () => unawaited(_closeWithAnimation()),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            icon: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: palette.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (data.showProgress && _progressController != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: AnimatedBuilder(
                        animation: _progressController!,
                        builder: (BuildContext _, Widget? _) {
                          final remaining = 1.0 - _progressController!.value;
                          return Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: FractionallySizedBox(
                              widthFactor: remaining.clamp(0.0, 1.0),
                              child: Container(
                                height: 3,
                                color: accent.withValues(alpha: 0.78),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final animated = FadeTransition(
      opacity: curve,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.95, end: 1).animate(curve),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset(0, widget.isTop ? -0.18 : 0.18),
            end: Offset.zero,
          ).animate(curve),
          child: card,
        ),
      ),
    );

    // Keep the same widget-tree shape across loading -> result transitions.
    // Switching between a bare animation and Dismissible used to replace the
    // animated subtree exactly when a loading toast became dismissible.
    return Dismissible(
      key: ValueKey<String>('dismiss_toast_${data.id}'),
      direction: data.dismissible
          ? DismissDirection.horizontal
          : DismissDirection.none,
      onDismissed: (_) {
        _progressController?.stop();
        widget.onDismiss();
      },
      child: animated,
    );
  }
}
