import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/overlays/lx_overlay_entry_controller.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Horizontal alignment of an [LxPopover] relative to its trigger.
enum LxPopoverAlignment {
  /// Aligns the directional start edges (left in LTR, right in RTL).
  start,

  /// Centers the popover over the trigger.
  center,

  /// Aligns the directional end edges (right in LTR, left in RTL).
  end,
}

/// Controller allowing programmatic open/close/refresh of an [LxPopover].
class LxPopoverController {
  VoidCallback? _open;
  VoidCallback? _close;
  VoidCallback? _toggle;
  VoidCallback? _markNeedsBuild;

  bool get isOpen => _isOpen;
  bool _isOpen = false;

  void open() => _open?.call();
  void close() => _close?.call();
  void toggle() => _toggle?.call();
  void refresh() => _markNeedsBuild?.call();
}

/// Reusable 3D floating popover anchored cleanly below (or above when space is
/// constrained) its trigger widget, with viewport clamping, outside-tap
/// dismissal, and Escape-key support.
class LxPopover extends StatefulWidget {
  const LxPopover({
    super.key,
    required this.triggerBuilder,
    required this.contentBuilder,
    this.controller,
    this.width,
    this.minWidth,
    this.maxWidth = 360,
    this.maxHeight = 320,
    this.gap = 6,
    this.matchTriggerWidth = false,
    this.alignment = LxPopoverAlignment.start,
    this.enabled = true,
    this.onOpenChanged,
  });

  final Widget Function(BuildContext context, bool isOpen, VoidCallback toggle)
  triggerBuilder;
  final Widget Function(BuildContext context, VoidCallback close)
  contentBuilder;
  final LxPopoverController? controller;
  final double? width;
  final double? minWidth;
  final double maxWidth;
  final double maxHeight;
  final double gap;
  final bool matchTriggerWidth;
  final LxPopoverAlignment alignment;
  final bool enabled;
  final ValueChanged<bool>? onOpenChanged;

  @override
  State<LxPopover> createState() => _LxPopoverState();
}

class _LxPopoverState extends State<LxPopover> with TickerProviderStateMixin {
  final Object _groupId = Object();
  final FocusScopeNode _overlayFocusScope = FocusScopeNode(
    debugLabel: 'LxPopover overlay focus scope',
  );
  final LxOverlayEntryController _overlayController =
      LxOverlayEntryController();

  /// Orientation the overlay was last laid out for. When the screen rotates
  /// or a desktop window is resized while open, the overlay is rebuilt and
  /// re-anchored to the trigger instead of staying at stale coordinates.
  Orientation? _layoutOrientation;
  late final AnimationController _animController;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    // Duration is assigned from the active motion tokens on open; 160ms is the
    // neutral default used before the first build reads the theme.
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _fade = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _scale = Tween<double>(begin: 0.96, end: 1).animate(_fade);
    _bindController(widget.controller);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isOpen) return;
    final orientation = MediaQuery.orientationOf(context);
    if (_layoutOrientation != null && orientation != _layoutOrientation) {
      _layoutOrientation = orientation;
      // Re-anchor after the frame so the new constraints are in effect.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isOpen) _showOverlay();
      });
    }
  }

  @override
  void didUpdateWidget(covariant LxPopover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _unbindController(oldWidget.controller);
      _bindController(widget.controller);
    }
    if (_overlayController.isMounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _overlayController.markNeedsBuild();
      });
    }
  }

  void _bindController(LxPopoverController? controller) {
    if (controller == null) return;
    controller
      .._open = _open
      .._close = _close
      .._toggle = _toggle
      .._markNeedsBuild = _refresh
      .._isOpen = _isOpen;
  }

  void _unbindController(LxPopoverController? controller) {
    if (controller == null) return;
    controller
      .._open = null
      .._close = null
      .._toggle = null
      .._markNeedsBuild = null
      .._isOpen = false;
  }

  void _refresh() {
    _overlayController.markNeedsBuild();
  }

  void _toggle() {
    if (!widget.enabled) return;
    if (_isOpen) {
      _close();
    } else {
      _open();
    }
  }

  void _open() {
    if (!widget.enabled || _isOpen) return;
    _showOverlay();
    if (mounted) setState(() {});
  }

  /// Inserts (or re-inserts) the overlay entry anchored to the trigger's
  /// current position. Safe to call again while open, e.g. after a resize.
  void _showOverlay() {
    if (!mounted) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final renderBox = context.findRenderObject() as RenderBox?;
    final overlayBox = overlay?.context.findRenderObject() as RenderBox?;
    if (overlay == null ||
        renderBox == null ||
        overlayBox == null ||
        !renderBox.hasSize ||
        !overlayBox.hasSize) {
      return;
    }

    _layoutOrientation = MediaQuery.orientationOf(context);
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final screen = overlayBox.size;
    final triggerGlobalOffset = renderBox.localToGlobal(Offset.zero);
    final triggerOffset = overlayBox.globalToLocal(triggerGlobalOffset);
    final triggerSize = renderBox.size;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;

    // A matched popover must preserve even compact trigger widths. Applying a
    // global minimum here caused small controls (e.g. table page-size pills)
    // to render menus wider than their triggers.
    final mediaPadding = MediaQuery.paddingOf(context);
    final horizontalInset =
        math.max(8, mediaPadding.left).toDouble() +
        math.max(8, mediaPadding.right).toDouble();
    final maxAvailableWidth = math.max(1, screen.width - horizontalInset);
    final desiredWidth =
        widget.width ??
        (widget.matchTriggerWidth
            ? triggerSize.width
            : (widget.minWidth ?? 220).clamp(140, widget.maxWidth));
    final effectiveWidth =
        (widget.matchTriggerWidth
                ? desiredWidth.clamp(1, maxAvailableWidth)
                : desiredWidth.clamp(
                    math.min(120, maxAvailableWidth),
                    maxAvailableWidth,
                  ))
            .toDouble();

    // Resolve logical alignment before viewport clamping. Center alignment is
    // direction-independent; start/end follow the active text direction.
    final startAlignedLeft = isRtl
        ? triggerOffset.dx + triggerSize.width - effectiveWidth
        : triggerOffset.dx;
    final endAlignedLeft = isRtl
        ? triggerOffset.dx
        : triggerOffset.dx + triggerSize.width - effectiveWidth;
    final rawLeft = switch (widget.alignment) {
      LxPopoverAlignment.start => startAlignedLeft,
      LxPopoverAlignment.center =>
        triggerOffset.dx + (triggerSize.width - effectiveWidth) / 2,
      LxPopoverAlignment.end => endAlignedLeft,
    };
    final leftInset = math.max(8, mediaPadding.left).toDouble();
    final rightInset = math.max(8, mediaPadding.right).toDouble();
    final maxLeft = math.max(
      leftInset,
      screen.width - effectiveWidth - rightInset,
    );
    final left = rawLeft.clamp(leftInset, maxLeft);

    final topInset = math.max(8, mediaPadding.top).toDouble();
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomInset = math
        .max(8, math.max(mediaPadding.bottom, keyboardInset))
        .toDouble();
    final spaceBelow = math
        .max(
          0,
          screen.height -
              bottomInset -
              (triggerOffset.dy + triggerSize.height) -
              widget.gap,
        )
        .toDouble();
    final spaceAbove = math
        .max(0, triggerOffset.dy - topInset - widget.gap)
        .toDouble();
    final preferredHeight = widget.maxHeight;
    final openUpward = spaceBelow < preferredHeight && spaceAbove > spaceBelow;
    // Never force a 120px minimum when neither side has that much room. The
    // old clamp could push menus beyond the viewport on short desktop windows.
    final availableHeight = math
        .min(preferredHeight, math.max(1, openUpward ? spaceAbove : spaceBelow))
        .toDouble();

    // Snapshot before flipping the flag: onOpenChanged and the open animation
    // must only fire on the real closed -> open transition, not when the
    // overlay is re-anchored after a resize or rotation.
    final wasOpen = _isOpen;
    _isOpen = true;
    widget.controller?._isOpen = true;
    if (!wasOpen) widget.onOpenChanged?.call(true);

    // The controller owns focus restoration for this overlay and uses the
    // scope below to recognise focus that is still inside the popover.
    _overlayController.ownedFocusScope = _overlayFocusScope;
    _overlayController.show(
      context,
      builder: (BuildContext overlayContext) {
        return Stack(
          children: <Widget>[
            Positioned(
              left: left,
              top: openUpward
                  ? null
                  : triggerOffset.dy + triggerSize.height + widget.gap,
              bottom: openUpward
                  ? screen.height - triggerOffset.dy + widget.gap
                  : null,
              width: effectiveWidth,
              child: TapRegion(
                groupId: _groupId,
                onTapOutside: (_) => _dismiss(restoreFocus: false),
                child: CallbackShortcuts(
                  bindings: <ShortcutActivator, VoidCallback>{
                    const SingleActivator(LogicalKeyboardKey.escape): _close,
                  },
                  child: FocusScope(
                    node: _overlayFocusScope,
                    child: Material(
                      color: Colors.transparent,
                      child: Directionality(
                        textDirection: tokens.textDirection,
                        child: FadeTransition(
                          opacity: _fade,
                          child: ScaleTransition(
                            scale: _scale,
                            alignment: openUpward
                                ? Alignment.bottomCenter
                                : Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: availableHeight,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: palette.surface3DGradient,
                                  borderRadius: BorderRadius.circular(
                                    tokens.radius,
                                  ),
                                  border: Border.all(color: palette.border),
                                  boxShadow: tokens.floatingShadows,
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: widget.contentBuilder(
                                  overlayContext,
                                  _close,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    // The open animation follows the theme's motion tokens and the unified
    // reduced-motion rule (token switch, platform flag and adaptive policy).
    final motionEnabled = context.lxMotionEnabled;
    _animController.duration = context.lxMotionDuration(tokens.motionDuration);
    if (motionEnabled) {
      // Re-anchoring an already open popover keeps its current opacity.
      if (!wasOpen) _animController.forward(from: 0);
    } else {
      _animController.value = 1;
    }
    // Move focus into the overlay as soon as its subtree is mounted.
    //
    // Without this the overlay scope is never the primary focus, so keyboard
    // events keep going to the page behind the popover and the menu inside it
    // can never be driven from the keyboard. The request runs after the frame
    // because the overlay entry is built during that frame. A widget inside the
    // content that asks for focus itself (e.g. an autofocus search field) takes
    // precedence: the scope only keeps focus when nothing inside claimed it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isOpen) return;
      if (_overlayFocusScope.hasFocus) return;
      _overlayFocusScope.requestFocus();
    });
    if (mounted) setState(() {});
  }

  void _close() => _dismiss();

  void _dismiss({bool restoreFocus = true}) {
    if (!_isOpen) return;
    _isOpen = false;
    widget.controller?._isOpen = false;
    // Focus restoration is delegated to the shared overlay controller so
    // every overlay-based component follows one policy.
    _overlayController.remove(restoreFocus: restoreFocus);
    widget.onOpenChanged?.call(false);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _unbindController(widget.controller);
    _overlayController.dispose();
    _overlayFocusScope.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      groupId: _groupId,
      child: widget.triggerBuilder(context, _isOpen, _toggle),
    );
  }
}
