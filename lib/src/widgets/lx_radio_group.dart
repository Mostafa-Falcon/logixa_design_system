import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Option item for [LxRadioGroup].
@immutable
class LxRadioOption<T> {
  const LxRadioOption({
    required this.value,
    required this.title,
    this.subtitle,
    this.icon,
  });

  final T value;
  final String title;
  final String? subtitle;
  final IconData? icon;
}

/// Tactile 3D radio card group for selecting payment methods, delivery speeds,
/// or user roles across desktop and mobile forms.
///
/// Keyboard behaviour follows the WAI-ARIA radio group pattern:
/// - Tab enters the group on the selected option (roving tab stop).
/// - Up/Down arrows (and Left/Right in horizontal mode, mirrored in RTL)
///   move the selection and wrap around.
/// - Home/End jump to the first/last option.
/// - Space selects the focused option.
class LxRadioGroup<T> extends StatefulWidget {
  const LxRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.direction = Axis.vertical,
  });

  final String? label;
  final List<LxRadioOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final Axis direction;

  @override
  State<LxRadioGroup<T>> createState() => _LxRadioGroupState<T>();
}

class _LxRadioGroupState<T> extends State<LxRadioGroup<T>> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'LxRadioGroup');

  /// Index that currently owns the roving tab stop.
  int _focusedIndex = 0;

  @override
  void initState() {
    super.initState();
    _focusedIndex = _selectedIndex;
  }

  @override
  void didUpdateWidget(covariant LxRadioGroup<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _focusedIndex = _selectedIndex;
    } else if (widget.options.isNotEmpty) {
      _focusedIndex = _focusedIndex.clamp(0, widget.options.length - 1);
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  int get _selectedIndex {
    final index = widget.options.indexWhere(
      (LxRadioOption<T> o) => o.value == widget.value,
    );
    return index < 0 ? 0 : index;
  }

  bool get _isRtl => Directionality.maybeOf(context) == TextDirection.rtl;

  void _selectIndex(int index) {
    if (widget.options.isEmpty) return;
    final next = index.clamp(0, widget.options.length - 1);
    setState(() => _focusedIndex = next);
    if (widget.options[next].value != widget.value) {
      widget.onChanged(widget.options[next].value);
    }
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || widget.options.isEmpty) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final count = widget.options.length;
    final isHorizontal = widget.direction == Axis.horizontal;
    final nextKey = isHorizontal
        ? (_isRtl
              ? LogicalKeyboardKey.arrowLeft
              : LogicalKeyboardKey.arrowRight)
        : LogicalKeyboardKey.arrowDown;
    final previousKey = isHorizontal
        ? (_isRtl
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft)
        : LogicalKeyboardKey.arrowUp;

    if (key == nextKey) {
      _selectIndex((_focusedIndex + 1) % count);
      return KeyEventResult.handled;
    }
    if (key == previousKey) {
      _selectIndex((_focusedIndex - 1 + count) % count);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _selectIndex(0);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _selectIndex(count - 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _selectIndex(_focusedIndex);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);

    final cards = <Widget>[
      for (var i = 0; i < widget.options.length; i++)
        _RadioCard<T>(
          option: widget.options[i],
          selected: widget.options[i].value == widget.value,
          tokens: tokens,
          onTap: () => _selectIndex(i),
        ),
    ];

    final content = widget.direction == Axis.horizontal
        ? Wrap(spacing: 10, runSpacing: 10, children: cards)
        : Column(
            children: <Widget>[
              for (var i = 0; i < cards.length; i++) ...<Widget>[
                cards[i],
                if (i < cards.length - 1) const SizedBox(height: 10),
              ],
            ],
          );

    return Focus(
      focusNode: _focusNode,
      onKeyEvent: _handleKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (widget.label != null) ...<Widget>[
            Text(widget.label!, style: tokens.label),
            const SizedBox(height: 8),
          ],
          content,
        ],
      ),
    );
  }
}

class _RadioCard<T> extends StatelessWidget {
  const _RadioCard({
    required this.option,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final LxRadioOption<T> option;
  final bool selected;
  final LxTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = tokens.palette;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      selected: selected,
      enabled: true,
      label: option.subtitle == null
          ? option.title
          : '${option.title}, ${option.subtitle}',
      excludeSemantics: true,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: context.lxMotionDuration(tokens.motionDuration),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: p.cardGradient,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? p.primary : p.border,
                width: selected ? 1.6 : 1,
              ),
              boxShadow: selected ? tokens.cardShadows : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AnimatedContainer(
                  duration: context.lxMotionDuration(tokens.motionDuration),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? p.primary : p.textMuted,
                      width: selected ? 6 : 1.6,
                    ),
                  ),
                ),
                if (option.icon != null) ...<Widget>[
                  const SizedBox(width: 10),
                  Icon(
                    option.icon,
                    size: 18,
                    color: selected ? p.primary : p.textSecondary,
                  ),
                ],
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        option.title,
                        style: tokens.label.copyWith(
                          color: selected ? p.primary : p.textPrimary,
                        ),
                      ),
                      if (option.subtitle != null)
                        Text(option.subtitle!, style: tokens.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
