import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Option descriptor for [LxSegmentedControl].
@immutable
class LxSegmentOption<T> {
  const LxSegmentOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Tactile 3D segmented switch for filtering views, switching periods,
/// or selecting mutually exclusive modes on desktop and mobile.
class LxSegmentedControl<T> extends StatelessWidget {
  const LxSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.expanded = false,
  });

  final List<LxSegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.effectiveSurfaceSubtle,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: <Widget>[
          for (final option in options)
            _buildSegment(
              context: context,
              option: option,
              isSelected: option.value == selected,
              tokens: tokens,
            ),
        ],
      ),
    );
  }

  Widget _buildSegment({
    required BuildContext context,
    required LxSegmentOption<T> option,
    required bool isSelected,
    required LxTokens tokens,
  }) {
    final palette = tokens.palette;
    final tile = Semantics(
      button: true,
      selected: isSelected,
      enabled: true,
      label: option.label,
      excludeSemantics: true,
      onTap: () => onChanged(option.value),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => onChanged(option.value),
          child: AnimatedContainer(
            duration: context.lxMotionDuration(tokens.motionDuration),
            curve: tokens.motionCurve,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: isSelected ? palette.primaryGradient : null,
              borderRadius: BorderRadius.circular(10),
              boxShadow: isSelected ? tokens.navGlowShadows : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (option.icon != null) ...<Widget>[
                  Icon(
                    option.icon,
                    size: 16,
                    color: isSelected ? Colors.white : palette.textSecondary,
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.label.copyWith(
                      fontSize: 13,
                      color: isSelected ? Colors.white : palette.textSecondary,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return expanded ? Expanded(child: tile) : tile;
  }
}
