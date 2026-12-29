import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Descriptor for one tab inside [LxTabs].
@immutable
class LxTabItem {
  const LxTabItem({required this.label, this.icon, this.badge});

  final String label;
  final IconData? icon;
  final String? badge;
}

/// Horizontal scrollable tab bar with 3D elevated active pill indicator.
///
/// Follows the WAI-ARIA tabs pattern for keyboard users:
/// - Tab moves focus into/out of the tab strip (a single tab stop).
/// - Left/Right arrows move between tabs (mirrored in RTL).
/// - Home/End jump to the first/last tab.
/// - Enter/Space activate the focused tab.
class LxTabs extends StatefulWidget {
  const LxTabs({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onChanged,
  });

  final List<LxTabItem> tabs;
  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  State<LxTabs> createState() => _LxTabsState();
}

class _LxTabsState extends State<LxTabs> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'LxTabs');

  /// Index of the tab that receives focus and arrow-key movement. Starts on
  /// the selected tab and follows the selection when the parent changes it.
  late int _focusedIndex;

  @override
  void initState() {
    super.initState();
    _focusedIndex = _clamp(widget.currentIndex);
  }

  @override
  void didUpdateWidget(covariant LxTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _focusedIndex = _clamp(widget.currentIndex);
    } else {
      _focusedIndex = _clamp(_focusedIndex);
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  int _clamp(int index) {
    if (widget.tabs.isEmpty) return 0;
    return index.clamp(0, widget.tabs.length - 1);
  }

  bool get _isRtl => Directionality.maybeOf(context) == TextDirection.rtl;

  void _moveTo(int index) {
    if (widget.tabs.isEmpty) return;
    final next = _clamp(index);
    setState(() => _focusedIndex = next);
    // Automatic activation: moving focus selects the tab, matching the
    // expected desktop tab-strip behaviour.
    if (next != widget.currentIndex) widget.onChanged(next);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || widget.tabs.isEmpty) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final forward = _isRtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final backward = _isRtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final count = widget.tabs.length;

    if (key == forward) {
      _moveTo((_focusedIndex + 1) % count);
      return KeyEventResult.handled;
    }
    if (key == backward) {
      _moveTo((_focusedIndex - 1 + count) % count);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _moveTo(0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _moveTo(count - 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      if (_focusedIndex != widget.currentIndex) {
        widget.onChanged(_focusedIndex);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Focus(
      focusNode: _focusNode,
      onKeyEvent: _handleKey,
      child: Semantics(
        explicitChildNodes: true,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: palette.effectiveSurfaceSubtle,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (var i = 0; i < widget.tabs.length; i++)
                  _LxTabTile(
                    item: widget.tabs[i],
                    active: i == widget.currentIndex,
                    tokens: tokens,
                    onTap: () {
                      setState(() => _focusedIndex = i);
                      widget.onChanged(i);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LxTabTile extends StatelessWidget {
  const _LxTabTile({
    required this.item,
    required this.active,
    required this.tokens,
    required this.onTap,
  });

  final LxTabItem item;
  final bool active;
  final LxTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = tokens.palette;
    return Semantics(
      button: true,
      selected: active,
      enabled: true,
      label: item.badge == null ? item.label : '${item.label}, ${item.badge}',
      excludeSemantics: true,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: context.lxMotionDuration(tokens.motionDuration),
            curve: tokens.motionCurve,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              gradient: active ? palette.cardGradient : null,
              borderRadius: BorderRadius.circular(10),
              border: active ? Border.all(color: palette.border) : null,
              boxShadow: active ? tokens.cardShadows : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (item.icon != null) ...<Widget>[
                  Icon(
                    item.icon,
                    size: 16,
                    color: active ? palette.primary : palette.textSecondary,
                  ),
                  const SizedBox(width: 7),
                ],
                Text(
                  item.label,
                  style: tokens.label.copyWith(
                    fontSize: 13,
                    color: active ? palette.primary : palette.textSecondary,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (item.badge != null) ...<Widget>[
                  const SizedBox(width: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? palette.primary.withValues(alpha: 0.14)
                          : palette.border.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.badge!,
                      style: tokens.caption.copyWith(
                        fontSize: 10.5,
                        color: active ? palette.primary : palette.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
