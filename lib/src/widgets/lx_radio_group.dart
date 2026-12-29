import 'package:flutter/material.dart';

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
class LxRadioGroup<T> extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);

    final cards = <Widget>[
      for (final option in options)
        _RadioCard<T>(
          option: option,
          selected: option.value == value,
          tokens: tokens,
          onTap: () => onChanged(option.value),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (label != null) ...<Widget>[
          Text(label!, style: tokens.label),
          const SizedBox(height: 8),
        ],
        if (direction == Axis.horizontal)
          Wrap(spacing: 10, runSpacing: 10, children: cards)
        else
          Column(
            children: <Widget>[
              for (var i = 0; i < cards.length; i++) ...<Widget>[
                cards[i],
                if (i < cards.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
      ],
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
