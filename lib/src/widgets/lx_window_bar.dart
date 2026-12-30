import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Operating-system window control layout for [LxWindowBar].
enum LxWindowControlsStyle { auto, windows, macos }

/// Tone mode for [LxWindowBar].
enum LxWindowBarTone { surface, brandDark }

/// Custom desktop application window bar with drag region, branding,
/// optional center command/search slot, actions, and minimize/maximize/close
/// controls.
///
/// Zero external window plugin dependency: wire [onDragStart],
/// [onMinimize], [onMaximizeOrRestore], and [onClose] to `window_manager`,
/// `bitsdojo_window`, or any platform channel.
class LxWindowBar extends StatelessWidget {
  const LxWindowBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.center,
    this.actions = const <Widget>[],
    this.height = 44,
    this.isMaximized = false,
    this.controlsStyle = LxWindowControlsStyle.auto,
    this.tone = LxWindowBarTone.surface,
    this.onDragStart,
    this.onDoubleTapTitleBar,
    this.onMinimize,
    this.onMaximizeOrRestore,
    this.onClose,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? center;
  final List<Widget> actions;
  final double height;
  final bool isMaximized;
  final LxWindowControlsStyle controlsStyle;
  final LxWindowBarTone tone;
  final VoidCallback? onDragStart;
  final VoidCallback? onDoubleTapTitleBar;
  final VoidCallback? onMinimize;
  final VoidCallback? onMaximizeOrRestore;
  final VoidCallback? onClose;

  bool get _isMacLayout {
    if (controlsStyle == LxWindowControlsStyle.macos) return true;
    if (controlsStyle == LxWindowControlsStyle.windows) return false;
    return defaultTargetPlatform == TargetPlatform.macOS;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isBrandDark = tone == LxWindowBarTone.brandDark;
    final background = isBrandDark
        ? (palette.sidebarStart ?? palette.primaryDark)
        : palette.effectiveSurfaceElevated;
    final foreground = isBrandDark ? Colors.white : palette.textPrimary;
    final muted = isBrandDark ? Colors.white70 : palette.textMuted;

    final controls = _WindowControls(
      isMac: _isMacLayout,
      isMaximized: isMaximized,
      foreground: foreground,
      onMinimize: onMinimize,
      onMaximizeOrRestore: onMaximizeOrRestore,
      onClose: onClose,
    );

    final brandSection = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (leading != null) ...<Widget>[
          leading!,
          const SizedBox(width: 10),
        ] else ...<Widget>[
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              gradient: palette.primaryGradient,
              borderRadius: BorderRadius.circular(7),
              boxShadow: tokens.elevatedShadows,
            ),
            child: const Icon(
              Icons.layers_rounded,
              size: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.label.copyWith(color: foreground, fontSize: 13),
          ),
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isBrandDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : palette.effectiveSurfaceSubtle,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isBrandDark
                    ? Colors.white.withValues(alpha: 0.14)
                    : palette.border,
              ),
            ),
            child: Text(
              subtitle!,
              style: tokens.caption.copyWith(color: muted, fontSize: 11),
            ),
          ),
        ],
      ],
    );

    return Material(
      type: MaterialType.transparency,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: background,
          border: Border(
            bottom: BorderSide(
              color: isBrandDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : palette.border,
            ),
          ),
          boxShadow: tokens.enable3D
              ? tokens.windowShadows
              : const <BoxShadow>[],
        ),
        child: Row(
          children: <Widget>[
            if (_isMacLayout) ...<Widget>[controls, const SizedBox(width: 12)],
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onPanStart: onDragStart != null ? (_) => onDragStart!() : null,
                onDoubleTap: onDoubleTapTitleBar ?? onMaximizeOrRestore,
                child: Row(
                  children: <Widget>[
                    Flexible(child: brandSection),
                    if (center != null) ...<Widget>[
                      const SizedBox(width: 16),
                      Expanded(
                        child: Align(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: center,
                          ),
                        ),
                      ),
                    ] else
                      const Spacer(),
                  ],
                ),
              ),
            ),
            if (actions.isNotEmpty) ...<Widget>[
              Row(mainAxisSize: MainAxisSize.min, children: actions),
              const SizedBox(width: 8),
            ],
            if (!_isMacLayout) controls,
          ],
        ),
      ),
    );
  }
}

class _WindowControls extends StatelessWidget {
  const _WindowControls({
    required this.isMac,
    required this.isMaximized,
    required this.foreground,
    this.onMinimize,
    this.onMaximizeOrRestore,
    this.onClose,
  });

  final bool isMac;
  final bool isMaximized;
  final Color foreground;
  final VoidCallback? onMinimize;
  final VoidCallback? onMaximizeOrRestore;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    if (isMac) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _MacDot(
            color: const Color(0xFFFF5F57),
            icon: Icons.close_rounded,
            tooltip: 'إغلاق',
            onTap: onClose,
          ),
          const SizedBox(width: 7),
          _MacDot(
            color: const Color(0xFFFEBC2E),
            icon: Icons.remove_rounded,
            tooltip: 'تصغير',
            onTap: onMinimize,
          ),
          const SizedBox(width: 7),
          _MacDot(
            color: const Color(0xFF28C840),
            icon: isMaximized
                ? Icons.close_fullscreen_rounded
                : Icons.open_in_full_rounded,
            tooltip: isMaximized ? 'استعادة' : 'تكبير',
            onTap: onMaximizeOrRestore,
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _WinButton(
          icon: Icons.remove_rounded,
          tooltip: 'تصغير',
          foreground: foreground,
          onTap: onMinimize,
        ),
        const SizedBox(width: 2),
        _WinButton(
          icon: isMaximized
              ? Icons.filter_none_rounded
              : Icons.crop_square_rounded,
          iconSize: isMaximized ? 13 : 15,
          tooltip: isMaximized ? 'استعادة' : 'تكبير',
          foreground: foreground,
          onTap: onMaximizeOrRestore,
        ),
        const SizedBox(width: 2),
        _WinButton(
          icon: Icons.close_rounded,
          tooltip: 'إغلاق',
          foreground: foreground,
          isDanger: true,
          onTap: onClose,
        ),
      ],
    );
  }
}

class _WinButton extends StatefulWidget {
  const _WinButton({
    required this.icon,
    required this.tooltip,
    required this.foreground,
    this.iconSize = 16,
    this.isDanger = false,
    this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color foreground;
  final double iconSize;
  final bool isDanger;
  final VoidCallback? onTap;

  @override
  State<_WinButton> createState() => _WinButtonState();
}

class _WinButtonState extends State<_WinButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final hoverBg = widget.isDanger
        ? palette.danger
        : palette.primary.withValues(alpha: 0.12);
    final iconColor = _hovered && widget.isDanger
        ? Colors.white
        : widget.foreground.withValues(alpha: _hovered ? 1 : 0.78);

    // Each adjacent window button needs its own semantics node: Flutter's
    // Tooltip uses OverlayPortal traversal grafting, and on Windows two
    // tooltips merging into one node can leave an orphan AXTree child
    // (flutter/flutter#182444, #197194).
    return Semantics(
      container: true,
      child: Tooltip(
        message: widget.tooltip,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: context.lxMotionDuration(
                const Duration(milliseconds: 140),
              ),
              width: 34,
              height: 28,
              decoration: BoxDecoration(
                color: _hovered ? hoverBg : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(widget.icon, size: widget.iconSize, color: iconColor),
            ),
          ),
        ),
      ),
    );
  }
}

class _MacDot extends StatefulWidget {
  const _MacDot({
    required this.color,
    required this.icon,
    required this.tooltip,
    this.onTap,
  });

  final Color color;
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  State<_MacDot> createState() => _MacDotState();
}

class _MacDotState extends State<_MacDot> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    // Isolate this tooltip's semantics node from its siblings (see _WinButton).
    return Semantics(
      container: true,
      child: Tooltip(
        message: widget.tooltip,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: _hovered
                  ? Icon(widget.icon, size: 9, color: Colors.black87)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
