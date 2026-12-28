import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_spacing.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_popover.dart';

/// Professional 3D labeled generic dropdown that opens cleanly BELOW the field
/// with smooth animation, soft active pill highlight, optional search filter,
/// optional item icons/subtitles, clear button, and full `Form` validation.
class LxDropdown<T> extends StatefulWidget {
  const LxDropdown({
    super.key,
    required this.value,
    required this.items,
    this.label,
    this.hint,
    this.onChanged,
    this.icon,
    this.itemLabel,
    this.itemSubtitle,
    this.itemIcon,
    this.validator,
    this.searchable = false,
    this.searchHint = 'بحث في القائمة...',
    this.emptyLabel = 'لا توجد عناصر مطابقة',
    this.clearable = false,
    this.enabled = true,
    this.requiredField = false,
    this.menuMaxHeight = 300,
  });

  final String? label;
  final String? hint;
  final T? value;
  final List<T> items;
  final ValueChanged<T?>? onChanged;
  final IconData? icon;
  final String Function(T item)? itemLabel;
  final String Function(T item)? itemSubtitle;
  final IconData Function(T item)? itemIcon;
  final String? Function(T?)? validator;
  final bool searchable;
  final String searchHint;
  final String emptyLabel;
  final bool clearable;
  final bool enabled;
  final bool requiredField;
  final double menuMaxHeight;

  @override
  State<LxDropdown<T>> createState() => _LxDropdownState<T>();
}

class _LxDropdownState<T> extends State<LxDropdown<T>> {
  final LxPopoverController _popover = LxPopoverController();
  String _query = '';

  String _labelOf(T item) =>
      widget.itemLabel != null ? widget.itemLabel!(item) : '$item';

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final radius = (tokens.radius - 4).clamp(8, 16).toDouble();
    final semantic = tokens.semanticColors;
    final controlHeight = switch (tokens.density) {
      LxDensity.compact => tokens.foundation.controls.medium,
      LxDensity.comfortable => tokens.foundation.controls.large,
      LxDensity.spacious => tokens.foundation.controls.touch,
    };
    final isInteractive = widget.enabled && widget.onChanged != null;

    return FormField<T>(
      key: ValueKey<T?>(widget.value),
      initialValue: widget.value,
      validator: widget.validator,
      builder: (FormFieldState<T> field) {
        final currentValue = widget.value ?? field.value;
        final hasValue =
            currentValue != null && widget.items.contains(currentValue);
        final displayText = hasValue
            ? _labelOf(currentValue as T)
            : (widget.hint ?? '');
        final hasError = field.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (widget.label != null) ...<Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(widget.label!, style: tokens.label),
                  if (widget.requiredField)
                    Text(
                      ' *',
                      style: tokens.label.copyWith(color: palette.danger),
                    ),
                ],
              ),
              const SizedBox(height: 7),
            ],
            LxPopover(
              controller: _popover,
              matchTriggerWidth: true,
              maxHeight: widget.menuMaxHeight,
              enabled: isInteractive,
              onOpenChanged: (bool open) {
                if (!open) _query = '';
              },
              triggerBuilder:
                  (BuildContext _, bool isOpen, VoidCallback toggle) {
                    return Focus(
                      canRequestFocus: isInteractive,
                      onKeyEvent: (_, event) {
                        if (!isInteractive || event is! KeyDownEvent) {
                          return KeyEventResult.ignored;
                        }
                        final key = event.logicalKey;
                        if (key == LogicalKeyboardKey.enter ||
                            key == LogicalKeyboardKey.space ||
                            key == LogicalKeyboardKey.arrowDown) {
                          toggle();
                          return KeyEventResult.handled;
                        }
                        return KeyEventResult.ignored;
                      },
                      child: Semantics(
                        button: true,
                        enabled: isInteractive,
                        expanded: isOpen,
                        label: widget.label ?? displayText,
                        child: MouseRegion(
                          cursor: isInteractive
                              ? SystemMouseCursors.click
                              : SystemMouseCursors.basic,
                          child: GestureDetector(
                            onTap: isInteractive ? toggle : null,
                            child: AnimatedContainer(
                              duration: tokens.foundation.motion.resolve(
                                tokens.effectiveMotionDuration,
                                enabled: tokens.enableMotion,
                              ),
                              height: controlHeight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                gradient: widget.enabled
                                    ? palette.cardGradient
                                    : null,
                                color: widget.enabled
                                    ? null
                                    : palette.effectiveSurfaceSubtle,
                                borderRadius: BorderRadius.circular(radius),
                                border: Border.all(
                                  color: hasError
                                      ? semantic.danger
                                      : isOpen
                                      ? palette.primary
                                      : palette.border,
                                  width: isOpen || hasError
                                      ? (tokens.highContrast
                                            ? tokens.foundation.border.strong
                                            : tokens.foundation.border.medium)
                                      : tokens.foundation.border.thin,
                                ),
                                boxShadow: isOpen && tokens.enable3D
                                    ? <BoxShadow>[
                                        BoxShadow(
                                          color: palette.primary.withValues(
                                            alpha: tokens.highContrast
                                                ? 0.24
                                                : 0.14,
                                          ),
                                          blurRadius: 10,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                children: <Widget>[
                                  if (widget.icon != null) ...<Widget>[
                                    Icon(
                                      widget.icon,
                                      size: 19,
                                      color: isOpen
                                          ? semantic.focus
                                          : palette.textMuted,
                                    ),
                                    const SizedBox(width: 10),
                                  ],
                                  Expanded(
                                    child: Text(
                                      displayText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: hasValue
                                          ? tokens.body.copyWith(
                                              color: palette.textPrimary,
                                            )
                                          : tokens.caption,
                                    ),
                                  ),
                                  if (widget.clearable &&
                                      hasValue &&
                                      isInteractive) ...<Widget>[
                                    InkWell(
                                      onTap: () {
                                        field.didChange(null);
                                        widget.onChanged?.call(null);
                                      },
                                      borderRadius: BorderRadius.circular(999),
                                      child: Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 16,
                                          color: palette.textMuted,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                  ],
                                  AnimatedRotation(
                                    turns: isOpen ? 0.5 : 0,
                                    duration: tokens.effectiveMotionDuration,
                                    child: Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 20,
                                      color: isOpen
                                          ? semantic.focus
                                          : palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
              contentBuilder: (BuildContext _, VoidCallback close) {
                return StatefulBuilder(
                  builder: (BuildContext _, StateSetter setMenuState) {
                    final q = _query.trim().toLowerCase();
                    final filtered = q.isEmpty
                        ? widget.items
                        : widget.items
                              .where(
                                (T item) =>
                                    _labelOf(item).toLowerCase().contains(q),
                              )
                              .toList();

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (widget.searchable) ...<Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                            child: Container(
                              height: 36,
                              decoration: BoxDecoration(
                                color: palette.effectiveSurfaceSubtle,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: palette.border),
                              ),
                              child: TextField(
                                autofocus: true,
                                onChanged: (String v) =>
                                    setMenuState(() => _query = v),
                                style: tokens.body.copyWith(
                                  color: palette.textPrimary,
                                  fontSize: 13,
                                ),
                                decoration: InputDecoration(
                                  hintText: widget.searchHint,
                                  hintStyle: tokens.caption,
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    size: 17,
                                    color: palette.textMuted,
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Divider(color: palette.border, height: 1),
                        ],
                        if (filtered.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: Text(
                              widget.emptyLabel,
                              style: tokens.caption,
                            ),
                          )
                        else
                          Flexible(
                            child: ListView.builder(
                              padding: const EdgeInsets.all(6),
                              shrinkWrap: true,
                              itemCount: filtered.length,
                              itemBuilder: (BuildContext _, int index) {
                                final item = filtered[index];
                                final selected =
                                    hasValue && item == currentValue;
                                final subtitle = widget.itemSubtitle?.call(
                                  item,
                                );
                                final itemIcon = widget.itemIcon?.call(item);

                                return Semantics(
                                  button: true,
                                  selected: selected,
                                  label: _labelOf(item),
                                  child: _DropdownOptionTile(
                                    label: _labelOf(item),
                                    subtitle: subtitle,
                                    icon: itemIcon,
                                    selected: selected,
                                    onTap: () {
                                      field.didChange(item);
                                      widget.onChanged?.call(item);
                                      close();
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
            if (hasError && field.errorText != null) ...<Widget>[
              const SizedBox(height: 5),
              Text(
                field.errorText!,
                style: tokens.caption.copyWith(color: palette.danger),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _DropdownOptionTile extends StatefulWidget {
  const _DropdownOptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.icon,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_DropdownOptionTile> createState() => _DropdownOptionTileState();
}

class _DropdownOptionTileState extends State<_DropdownOptionTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: tokens.foundation.motion.resolve(
            tokens.foundation.motion.fast,
            enabled: tokens.effectiveMotionEnabled,
          ),
          margin: const EdgeInsets.symmetric(vertical: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: widget.selected
                ? tokens.semanticColors.selection
                : _hovered
                ? tokens.semanticColors.hover
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: widget.selected
                ? Border.all(
                    color: tokens.semanticColors.focus,
                    width: tokens.highContrast ? 1.5 : 1,
                  )
                : null,
          ),
          child: Row(
            children: <Widget>[
              if (widget.icon != null) ...<Widget>[
                Icon(
                  widget.icon,
                  size: 17,
                  color: widget.selected
                      ? palette.primary
                      : palette.textSecondary,
                ),
                const SizedBox(width: 9),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.label.copyWith(
                        fontSize: 13.5,
                        color: widget.selected
                            ? palette.primary
                            : palette.textPrimary,
                        fontWeight: widget.selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    if (widget.subtitle != null)
                      Text(
                        widget.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.caption,
                      ),
                  ],
                ),
              ),
              if (widget.selected) ...<Widget>[
                const SizedBox(width: 8),
                Icon(Icons.check_rounded, size: 17, color: palette.primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Multi-selection 3D dropdown with search, checkboxes, and select-all/clear
/// controls — ideal for selecting branches, roles, or filter categories.
class LxMultiSelectDropdown<T> extends StatefulWidget {
  const LxMultiSelectDropdown({
    super.key,
    required this.selectedValues,
    required this.items,
    required this.onChanged,
    this.label,
    this.hint = 'اختر عنصراً أو أكثر...',
    this.icon,
    this.itemLabel,
    this.searchable = true,
    this.searchHint = 'بحث...',
    this.emptyLabel = 'لا توجد عناصر مطابقة',
    this.selectAllLabel = 'تحديد الكل',
    this.clearAllLabel = 'مسح الكل',
  });

  final String? label;
  final String hint;
  final List<T> selectedValues;
  final List<T> items;
  final ValueChanged<List<T>> onChanged;
  final IconData? icon;
  final String Function(T item)? itemLabel;
  final bool searchable;
  final String searchHint;
  final String emptyLabel;
  final String selectAllLabel;
  final String clearAllLabel;

  @override
  State<LxMultiSelectDropdown<T>> createState() =>
      _LxMultiSelectDropdownState<T>();
}

class _LxMultiSelectDropdownState<T> extends State<LxMultiSelectDropdown<T>> {
  final LxPopoverController _popover = LxPopoverController();
  String _query = '';

  String _labelOf(T item) =>
      widget.itemLabel != null ? widget.itemLabel!(item) : '$item';

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final radius = (tokens.radius - 4).clamp(8, 16).toDouble();
    final controlHeight = switch (tokens.density) {
      LxDensity.compact => tokens.foundation.controls.medium,
      LxDensity.comfortable => tokens.foundation.controls.large,
      LxDensity.spacious => tokens.foundation.controls.touch,
    };
    final selectedItems = widget.selectedValues.toSet().toList();
    final selectedCount = selectedItems.length;

    final summaryText = selectedCount == 0
        ? widget.hint
        : selectedCount <= 2
        ? selectedItems.map(_labelOf).join('، ')
        : '${_labelOf(selectedItems.first)} +${selectedCount - 1}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.label != null) ...<Widget>[
          Text(widget.label!, style: tokens.label),
          const SizedBox(height: 7),
        ],
        LxPopover(
          controller: _popover,
          matchTriggerWidth: true,
          maxHeight: 330,
          onOpenChanged: (bool open) {
            if (!open) _query = '';
          },
          triggerBuilder: (BuildContext _, bool isOpen, VoidCallback toggle) {
            return Focus(
              onKeyEvent: (_, event) {
                if (event is KeyDownEvent &&
                    (event.logicalKey == LogicalKeyboardKey.enter ||
                        event.logicalKey == LogicalKeyboardKey.space ||
                        event.logicalKey == LogicalKeyboardKey.arrowDown)) {
                  toggle();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: Semantics(
                button: true,
                expanded: isOpen,
                label: widget.label ?? summaryText,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: toggle,
                    child: AnimatedContainer(
                      duration: tokens.effectiveMotionDuration,
                      height: controlHeight,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        gradient: palette.cardGradient,
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(
                          color: isOpen ? palette.primary : palette.border,
                          width: isOpen ? 1.6 : 1,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          if (widget.icon != null) ...<Widget>[
                            Icon(
                              widget.icon,
                              size: 19,
                              color: isOpen
                                  ? palette.primary
                                  : palette.textMuted,
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Text(
                              summaryText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: selectedCount > 0
                                  ? tokens.body.copyWith(
                                      color: palette.textPrimary,
                                    )
                                  : tokens.caption,
                            ),
                          ),
                          if (selectedCount > 0) ...<Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: palette.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$selectedCount',
                                style: tokens.caption.copyWith(
                                  color: palette.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          AnimatedRotation(
                            turns: isOpen ? 0.5 : 0,
                            duration: tokens.effectiveMotionDuration,
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 20,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
          contentBuilder: (BuildContext _, VoidCallback _) {
            return StatefulBuilder(
              builder: (BuildContext _, StateSetter setMenuState) {
                final q = _query.trim().toLowerCase();
                final filtered = q.isEmpty
                    ? widget.items
                    : widget.items
                          .where(
                            (T item) =>
                                _labelOf(item).toLowerCase().contains(q),
                          )
                          .toList();

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (widget.searchable)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                        child: Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: palette.effectiveSurfaceSubtle,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: palette.border),
                          ),
                          child: TextField(
                            onChanged: (String v) =>
                                setMenuState(() => _query = v),
                            style: tokens.body.copyWith(
                              color: palette.textPrimary,
                              fontSize: 13,
                            ),
                            decoration: InputDecoration(
                              hintText: widget.searchHint,
                              hintStyle: tokens.caption,
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                size: 17,
                                color: palette.textMuted,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Row(
                        children: <Widget>[
                          TextButton(
                            onPressed: () {
                              widget.onChanged(widget.items.toSet().toList());
                              setMenuState(() {});
                            },
                            child: Text(widget.selectAllLabel),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              widget.onChanged(<T>[]);
                              setMenuState(() {});
                            },
                            child: Text(
                              widget.clearAllLabel,
                              style: TextStyle(color: palette.danger),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(color: palette.border, height: 1),
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Text(widget.emptyLabel, style: tokens.caption),
                      )
                    else
                      Flexible(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(6),
                          shrinkWrap: true,
                          itemCount: filtered.length,
                          itemBuilder: (BuildContext _, int index) {
                            final item = filtered[index];
                            final isSelected = widget.selectedValues.contains(
                              item,
                            );
                            return Semantics(
                              checked: isSelected,
                              label: _labelOf(item),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () {
                                  final next = List<T>.of(
                                    widget.selectedValues,
                                  );
                                  if (isSelected) {
                                    next.remove(item);
                                  } else {
                                    next.add(item);
                                  }
                                  widget.onChanged(next.toSet().toList());
                                  setMenuState(() {});
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? palette.primary.withValues(
                                            alpha: 0.08,
                                          )
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      Icon(
                                        isSelected
                                            ? Icons.check_box_rounded
                                            : Icons
                                                  .check_box_outline_blank_rounded,
                                        size: 19,
                                        color: isSelected
                                            ? palette.primary
                                            : palette.textMuted,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          _labelOf(item),
                                          style: tokens.label.copyWith(
                                            fontSize: 13.5,
                                            color: isSelected
                                                ? palette.primary
                                                : palette.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}
