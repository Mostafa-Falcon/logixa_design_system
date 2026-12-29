import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Category option item for [LxCategoryChipBar].
@immutable
class LxCategoryItem<T> {
  const LxCategoryItem({
    required this.value,
    required this.label,
    this.icon,
    this.count,
  });

  final T value;
  final String label;
  final IconData? icon;
  final String? count;
}

/// Horizontal scrollable 3D pill bar for filtering Store categories, POS
/// product groups, or ERP order statuses.
class LxCategoryChipBar<T> extends StatelessWidget {
  const LxCategoryChipBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<LxCategoryItem<T>> items;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (var i = 0; i < items.length; i++) ...<Widget>[
            _CategoryPill<T>(
              item: items[i],
              active: items[i].value == selected,
              tokens: tokens,
              onTap: () => onSelected(items[i].value),
            ),
            if (i < items.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _CategoryPill<T> extends StatelessWidget {
  const _CategoryPill({
    required this.item,
    required this.active,
    required this.tokens,
    required this.onTap,
  });

  final LxCategoryItem<T> item;
  final bool active;
  final LxTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = tokens.palette;
    // Each pill is a selectable filter button; fold the count into the label
    // so it is not announced as an isolated number.
    return Semantics(
      button: true,
      selected: active,
      label: item.count != null ? '${item.label}, ${item.count}' : item.label,
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: context.lxMotionDuration(tokens.motionDuration),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: active ? p.primaryGradient : p.cardGradient,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: active
                      ? Colors.white.withValues(alpha: 0.25)
                      : p.border,
                ),
                boxShadow: active
                    ? tokens.navGlowShadows
                    : tokens.pressedShadows,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (item.icon != null) ...<Widget>[
                    Icon(
                      item.icon,
                      size: 16,
                      color: active ? Colors.white : p.textSecondary,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    item.label,
                    style: tokens.label.copyWith(
                      fontSize: 13,
                      color: active ? Colors.white : p.textPrimary,
                    ),
                  ),
                  if (item.count != null) ...<Widget>[
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? Colors.white.withValues(alpha: 0.22)
                            : p.effectiveSurfaceSubtle,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        item.count!,
                        style: tokens.caption.copyWith(
                          fontSize: 10.5,
                          color: active ? Colors.white : p.textSecondary,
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
      ),
    );
  }
}

/// Horizontal scrollable quick-reply chips for chat support and delivery apps.
class LxQuickReplies extends StatelessWidget {
  const LxQuickReplies({
    super.key,
    required this.replies,
    required this.onSelected,
  });

  final List<String> replies;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (var i = 0; i < replies.length; i++) ...<Widget>[
            ActionChip(
              label: Text(
                replies[i],
                style: tokens.caption.copyWith(
                  color: palette.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              backgroundColor:
                  palette.infoSoft ?? palette.primary.withValues(alpha: 0.08),
              side: BorderSide(color: palette.primary.withValues(alpha: 0.25)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              onPressed: () => onSelected(replies[i]),
            ),
            if (i < replies.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
