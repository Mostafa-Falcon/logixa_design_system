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
    this.disabledItems,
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

  /// Items that stay visible in the menu but cannot be selected or activated
  /// from the keyboard. Disabled options are skipped by Arrow/Home/End.
  final bool Function(T item)? disabledItems;

  @override
  State<LxDropdown<T>> createState() => _LxDropdownState<T>();
}

class _LxDropdownState<T> extends State<LxDropdown<T>> {
  final LxPopoverController _popover = LxPopoverController();

  /// Owned by the state so keyboard activation and focus restoration after
  /// closing the overlay always target the same trigger node.
  final FocusNode _triggerFocus = FocusNode(debugLabel: 'LxDropdown trigger');

  @override
  void dispose() {
    _triggerFocus.dispose();
    super.dispose();
  }

  String _query = '';
  String? _errorText;

  /// Internal selection owned by the FormField.
  ///
  /// The widget can be used either controlled (the caller owns `widget.value`
  /// and feeds the selection back through `onChanged`) or uncontrolled (the
  /// caller passes a constant value and lets the field keep the selection).
  /// Distinguishing the two with [_lastExternalValue] is what lets a
  /// controlled parent clear the selection to `null` and see the field go
  /// back to its hint instead of resurrecting the previous value.
  T? _internalValue;

  /// The last [LxDropdown.value] seen by this state, used to detect when the
  /// parent changed the value from the outside.
  late T? _lastExternalValue;

  String _labelOf(T item) =>
      widget.itemLabel != null ? widget.itemLabel!(item) : '$item';

  @override
  void initState() {
    super.initState();
    _lastExternalValue = widget.value;
    _internalValue = widget.value;
  }

  @override
  void didUpdateWidget(covariant LxDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new externally supplied value makes any previous validation error
    // stale and becomes the field's new selection. Comparing against the
    // previous widget value (not the internal state) tells a genuine external
    // change apart from the echo of our own onChanged callback.
    if (oldWidget.value != widget.value) {
      _lastExternalValue = widget.value;
      _internalValue = widget.value;
      if (_errorText != null) {
        _errorText = null;
        // The field state keeps its own error text; clearing it here keeps the
        // next form validate() result consistent with the visible message.
        if (mounted) setState(() {});
      }
    }
  }

  /// Resolves the value shown by the field.
  ///
  /// The widget is controlled when the parent passed a non-null value at
  /// construction or changed it afterwards; in that mode `widget.value` is
  /// authoritative even when it is `null`. Otherwise the internal selection
  /// (written by [_select]) is used.
  T? _resolveValue() {
    final externalChanged = widget.value != _lastExternalValue;
    if (widget.value != null || externalChanged) return widget.value;
    return _internalValue;
  }

  /// Applies a user-driven selection and keeps the internal value in sync.
  ///
  /// Calling [FormFieldState.didChange] alone keeps a previous error text
  /// until the next `Form.validate()`; re-validating here makes the message
  /// disappear the moment a valid selection is made.
  void _select(FormFieldState<T> field, T? next) {
    _internalValue = next;
    _errorText = null;
    field.didChange(next);
    if (field.errorText != null) field.validate();
  }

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
      // The field identity must not depend on the selected value: keying it by
      // `widget.value` recreated the whole FormField state on every change,
      // discarding validation state and resetting the internal value. Validation
      // now lives on the state so the field keeps one stable identity.
      initialValue: widget.value,
      validator: (T? value) {
        final error = widget.validator?.call(value ?? widget.value);
        _errorText = error;
        return error;
      },
      builder: (FormFieldState<T> field) {
        final currentValue = _resolveValue();
        final hasValue =
            currentValue != null && widget.items.contains(currentValue);
        final displayText = hasValue
            ? _labelOf(currentValue as T)
            : (widget.hint ?? '');
        final errorText = _errorText ?? field.errorText;
        final hasError = errorText != null;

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
                      focusNode: _triggerFocus,
                      canRequestFocus: isInteractive,
                      onKeyEvent: (_, event) {
                        if (!isInteractive || event is! KeyDownEvent) {
                          return KeyEventResult.ignored;
                        }
                        final key = event.logicalKey;
                        // Space must not activate while the menu is open and
                        // a search field owns the focus; the menu handles its
                        // own keys through the overlay focus scope.
                        if (!isOpen &&
                            (key == LogicalKeyboardKey.enter ||
                                key == LogicalKeyboardKey.space ||
                                key == LogicalKeyboardKey.arrowDown)) {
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
                                context.lxMotionDuration(tokens.motionDuration),
                                enabled: context.lxMotionEnabled,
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
                                        _select(field, null);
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
                                    duration: context.lxMotionDuration(
                                      tokens.motionDuration,
                                    ),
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
                    final isEnabled = widget.disabledItems ?? (_) => false;
                    final enabledIndexes = <int>[
                      for (var i = 0; i < filtered.length; i++)
                        if (!isEnabled(filtered[i])) i,
                    ];
                    final selectedIndex = filtered.indexWhere(
                      (T item) => hasValue && item == currentValue,
                    );
                    final initialActive = selectedIndex >= 0
                        ? selectedIndex
                        : (enabledIndexes.isEmpty ? -1 : enabledIndexes.first);

                    return _DropdownMenuKeyboardHandler(
                      itemCount: filtered.length,
                      enabledIndexes: enabledIndexes,
                      initialActiveIndex: initialActive,
                      // A searchable menu keeps focus in its text field so the
                      // user can type; the menu only owns the keyboard when
                      // there is no search box to type into.
                      autofocus: !widget.searchable,
                      onActivate: (int index) {
                        if (index < 0 || index >= filtered.length) return;
                        final item = filtered[index];
                        if (isEnabled(item)) return;
                        _select(field, item);
                        widget.onChanged?.call(item);
                        close();
                      },
                      onDismiss: close,
                      builder: (BuildContext _, int activeIndex) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (widget.searchable) ...<Widget>[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  10,
                                  10,
                                  10,
                                  6,
                                ),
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
                                      contentPadding:
                                          const EdgeInsets.symmetric(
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
                                    final itemIcon = widget.itemIcon?.call(
                                      item,
                                    );

                                    final disabled = isEnabled(item);
                                    return Semantics(
                                      button: true,
                                      selected: selected,
                                      enabled: !disabled,
                                      label: _labelOf(item),
                                      child: _DropdownOptionTile(
                                        label: _labelOf(item),
                                        subtitle: subtitle,
                                        icon: itemIcon,
                                        selected: selected,
                                        active:
                                            activeIndex >= 0 &&
                                            index == activeIndex,
                                        disabled: disabled,
                                        onTap: disabled
                                            ? null
                                            : () {
                                                _select(field, item);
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
                );
              },
            ),
            if (hasError) ...<Widget>[
              const SizedBox(height: 5),
              Text(
                errorText,
                style: tokens.caption.copyWith(color: palette.danger),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Shared keyboard navigation for dropdown menus.
///
/// Handles the full WAI-ARIA listbox key set for every dropdown variant:
/// ArrowDown/ArrowUp move the active option, Home/End jump to the edges,
/// Enter/Space activate the active option and Escape dismisses the menu.
///
/// The handler owns a [FocusNode] that takes focus when the menu opens, so key
/// events are delivered to it instead of the page behind the overlay. When the
/// menu contains a search field, that field requests focus itself and keeps it;
/// the handler then only handles keys the field does not consume.
class _DropdownMenuKeyboardHandler extends StatefulWidget {
  const _DropdownMenuKeyboardHandler({
    required this.itemCount,
    required this.onActivate,
    required this.onDismiss,
    required this.builder,
    this.initialActiveIndex = 0,
    this.autofocus = true,
    this.enabledIndexes,
  });

  final int itemCount;
  final int initialActiveIndex;

  /// Indexes that can be activated. When null every index is enabled.
  /// Disabled indexes are skipped by Arrow/Home/End navigation and can never
  /// be activated, and an empty list disables keyboard selection entirely.
  final List<int>? enabledIndexes;
  final ValueChanged<int> onActivate;
  final VoidCallback onDismiss;
  final Widget Function(BuildContext context, int activeIndex) builder;

  /// Whether this handler should claim focus when the menu first opens.
  ///
  /// Searchable menus set this to `false` because their text field autofocuses
  /// and must keep the keyboard for typing.
  final bool autofocus;

  @override
  State<_DropdownMenuKeyboardHandler> createState() =>
      _DropdownMenuKeyboardHandlerState();
}

class _DropdownMenuKeyboardHandlerState
    extends State<_DropdownMenuKeyboardHandler> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'LxDropdown menu');
  late int _activeIndex;

  bool _isEnabled(int index) {
    final enabled = widget.enabledIndexes;
    return enabled == null || enabled.contains(index);
  }

  int get _firstEnabled {
    final enabled = widget.enabledIndexes;
    if (enabled == null) return widget.itemCount == 0 ? -1 : 0;
    return enabled.isEmpty ? -1 : enabled.first;
  }

  int get _lastEnabled {
    final enabled = widget.enabledIndexes;
    if (enabled == null) {
      return widget.itemCount == 0 ? -1 : widget.itemCount - 1;
    }
    return enabled.isEmpty ? -1 : enabled.last;
  }

  @override
  void initState() {
    super.initState();
    if (widget.itemCount == 0) {
      _activeIndex = -1;
    } else {
      final initial = widget.initialActiveIndex.clamp(0, widget.itemCount - 1);
      _activeIndex = _isEnabled(initial) ? initial : _firstEnabled;
    }
    if (widget.autofocus) {
      // The overlay entry is mounted during this frame; request focus right
      // after it so the menu, not the page, receives the next key event.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(covariant _DropdownMenuKeyboardHandler oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_activeIndex >= widget.itemCount || !_isEnabled(_activeIndex)) {
      _activeIndex = _firstEnabled;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      widget.onDismiss();
      return KeyEventResult.handled;
    }
    if (widget.itemCount == 0) {
      return KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      setState(() => _activeIndex = _nextEnabled(1));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      setState(() => _activeIndex = _nextEnabled(-1));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      final first = _firstEnabled;
      if (first >= 0) setState(() => _activeIndex = first);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      final last = _lastEnabled;
      if (last >= 0) setState(() => _activeIndex = last);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      // Never activate a disabled option or an empty filtered list.
      if (_activeIndex >= 0 &&
          _activeIndex < widget.itemCount &&
          _isEnabled(_activeIndex)) {
        widget.onActivate(_activeIndex);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Moves [step] positions through the option list, wrapping around and
  /// skipping disabled entries. Stays put when nothing else is enabled.
  int _nextEnabled(int step) {
    if (_activeIndex < 0) return _firstEnabled;
    var candidate = _activeIndex;
    for (var i = 0; i < widget.itemCount; i++) {
      candidate = (candidate + step + widget.itemCount) % widget.itemCount;
      if (_isEnabled(candidate)) return candidate;
    }
    return _activeIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      // The menu is a single focus stop; options are activated through the
      // active-index highlight rather than individual focus nodes.
      skipTraversal: true,
      onKeyEvent: _handleKey,
      child: Builder(
        builder: (BuildContext context) =>
            widget.builder(context, _activeIndex),
      ),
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
    this.active = false,
    this.disabled = false,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool selected;

  /// Whether the keyboard highlight currently sits on this option.
  final bool active;

  /// Disabled options are dimmed and ignore pointer input.
  final bool disabled;
  final VoidCallback? onTap;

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
      cursor: widget.disabled
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Opacity(
        opacity: widget.disabled ? 0.45 : 1,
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
                  : _hovered || widget.active
                  ? tokens.semanticColors.hover
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: widget.selected || widget.active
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
  final FocusNode _triggerFocus = FocusNode(
    debugLabel: 'LxMultiSelectDropdown trigger',
  );
  String _query = '';

  @override
  void dispose() {
    _triggerFocus.dispose();
    super.dispose();
  }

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
              focusNode: _triggerFocus,
              onKeyEvent: (_, event) {
                if (event is KeyDownEvent &&
                    !isOpen &&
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
                      duration: context.lxMotionDuration(tokens.motionDuration),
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
                            duration: context.lxMotionDuration(
                              tokens.motionDuration,
                            ),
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

                return _DropdownMenuKeyboardHandler(
                  itemCount: filtered.length,
                  // The multi-select menu is searchable by default, so its
                  // search field owns the keyboard and the handler stays out
                  // of the focus chain unless search is disabled.
                  autofocus: !widget.searchable,
                  onDismiss: close,
                  onActivate: (int index) {
                    if (index < 0 || index >= filtered.length) return;
                    final item = filtered[index];
                    final next = List<T>.of(widget.selectedValues);
                    if (next.contains(item)) {
                      next.remove(item);
                    } else {
                      next.add(item);
                    }
                    widget.onChanged(next.toSet().toList());
                    setMenuState(() {});
                  },
                  builder: (BuildContext _, int activeIndex) {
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
                                  widget.onChanged(
                                    widget.items.toSet().toList(),
                                  );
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
                                final isSelected = widget.selectedValues
                                    .contains(item);
                                final isActive =
                                    activeIndex >= 0 && index == activeIndex;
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
                                            : isActive
                                            ? palette.primary.withValues(
                                                alpha: 0.05,
                                              )
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(10),
                                        border: isActive
                                            ? Border.all(
                                                color: palette.primary,
                                                width: 1,
                                              )
                                            : null,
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
            );
          },
        ),
      ],
    );
  }
}
