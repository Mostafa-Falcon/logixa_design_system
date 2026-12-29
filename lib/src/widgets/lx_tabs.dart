import 'package:flutter/material.dart';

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
class LxTabs extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return SingleChildScrollView(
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
            for (var i = 0; i < tabs.length; i++)
              _LxTabTile(
                item: tabs[i],
                active: i == currentIndex,
                tokens: tokens,
                onTap: () => onChanged(i),
              ),
          ],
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
