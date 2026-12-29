import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_popover.dart';

/// Action descriptor for [LxActionMenu] and LxNavbar user menus.
@immutable
class LxActionMenuItem<T> {
  const LxActionMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.color,
    this.isDanger = false,
    this.checked = false,
    this.dividerBefore = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final Color? color;
  final bool isDanger;
  final bool checked;
  final bool dividerBefore;
}

/// Elevated 3D contextual action menu anchored cleanly below its trigger
/// (table rows, cards, toolbars, or profile menus).
class LxActionMenu<T> extends StatelessWidget {
  const LxActionMenu({
    super.key,
    required this.items,
    required this.onSelected,
    this.child,
    this.header,
    this.menuWidth = 204,
    this.matchTriggerWidth = false,
    this.alignment = LxPopoverAlignment.start,
    this.tooltip = 'خيارات',
  });

  final List<LxActionMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final Widget? child;
  final Widget? header;
  final double menuWidth;
  final bool matchTriggerWidth;
  final LxPopoverAlignment alignment;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return LxPopover(
      width: matchTriggerWidth ? null : menuWidth,
      matchTriggerWidth: matchTriggerWidth,
      alignment: alignment,
      maxHeight: 360,
      triggerBuilder: (BuildContext _, bool isOpen, VoidCallback toggle) {
        final trigger =
            child ??
            AnimatedContainer(
              duration: context.lxMotionDuration(tokens.motionDuration),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isOpen
                    ? palette.primary.withValues(alpha: 0.1)
                    : palette.effectiveSurfaceSubtle,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isOpen
                      ? palette.primary.withValues(alpha: 0.45)
                      : palette.border,
                ),
              ),
              child: Icon(
                Icons.more_vert_rounded,
                size: 18,
                color: isOpen ? palette.primary : palette.textSecondary,
              ),
            );

        final clickable = MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: toggle,
            child: trigger,
          ),
        );

        return tooltip.isNotEmpty
            ? Tooltip(message: tooltip, child: clickable)
            : clickable;
      },
      contentBuilder: (BuildContext _, VoidCallback close) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (header != null) ...<Widget>[
                header!,
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Divider(color: palette.border, height: 1),
                ),
              ],
              for (final item in items) ...<Widget>[
                if (item.dividerBefore)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Divider(color: palette.border, height: 1),
                  ),
                _MenuRow<T>(
                  item: item,
                  onTap: () {
                    close();
                    onSelected(item.value);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MenuRow<T> extends StatefulWidget {
  const _MenuRow({required this.item, required this.onTap});

  final LxActionMenuItem<T> item;
  final VoidCallback onTap;

  @override
  State<_MenuRow<T>> createState() => _MenuRowState<T>();
}

class _MenuRowState<T> extends State<_MenuRow<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final item = widget.item;
    final toneColor = item.isDanger
        ? palette.danger
        : (item.color ??
              (item.checked ? palette.primary : palette.textPrimary));

    final bgColor = item.checked
        ? palette.primary.withValues(alpha: 0.1)
        : _hovered
        ? (item.isDanger
              ? palette.danger.withValues(alpha: 0.08)
              : palette.primary.withValues(alpha: 0.06))
        : Colors.transparent;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: context.lxMotionDuration(const Duration(milliseconds: 120)),
          margin: const EdgeInsets.symmetric(vertical: 1),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: item.checked
                ? Border.all(color: palette.primary.withValues(alpha: 0.22))
                : null,
          ),
          child: Row(
            children: <Widget>[
              if (item.icon != null) ...<Widget>[
                Icon(item.icon, size: 17, color: toneColor),
                const SizedBox(width: 9),
              ],
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.label.copyWith(
                    fontSize: 13,
                    color: toneColor,
                    fontWeight: item.checked || item.isDanger
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
              if (item.checked) ...<Widget>[
                const SizedBox(width: 8),
                Icon(Icons.check_rounded, size: 16, color: palette.primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact pill-shaped dropdown selector matching modern ERP toolbars.
class LxPillSelect<T> extends StatelessWidget {
  const LxPillSelect({
    super.key,
    required this.value,
    required this.items,
    required this.onSelected,
    this.itemLabel,
    this.icon,
    this.menuWidth = 112,
    this.matchTriggerWidth = false,
    this.alignment = LxPopoverAlignment.center,
  });

  final T value;
  final List<T> items;
  final ValueChanged<T> onSelected;
  final String Function(T item)? itemLabel;
  final IconData? icon;
  final double menuWidth;
  final bool matchTriggerWidth;
  final LxPopoverAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final labelText = itemLabel != null ? itemLabel!(value) : '$value';

    return LxActionMenu<T>(
      menuWidth: menuWidth,
      matchTriggerWidth: matchTriggerWidth,
      alignment: alignment,
      tooltip: '',
      onSelected: onSelected,
      items: <LxActionMenuItem<T>>[
        for (final item in items)
          LxActionMenuItem<T>(
            value: item,
            label: itemLabel != null ? itemLabel!(item) : '$item',
            checked: item == value,
          ),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          gradient: palette.cardGradient,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.border),
          boxShadow: tokens.enable3D ? tokens.pressedShadows : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 16, color: palette.primary),
              const SizedBox(width: 7),
            ],
            Text(labelText, style: tokens.label.copyWith(fontSize: 13)),
            const SizedBox(width: 6),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: palette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
