import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/overlays/lx_overlay_entry_controller.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Live autocomplete search field with keyboard shortcut badge (e.g. `F2`),
/// optional scanner/camera action, arrow-key navigation, and floating 3D
/// results panel.
class LxAutocompleteField<T> extends StatefulWidget {
  const LxAutocompleteField({
    super.key,
    required this.items,
    required this.itemTitle,
    required this.onSelected,
    this.hint = 'ابحث بالاسم أو الباركود...',
    this.resultsHeaderLabel = 'نتائج البحث المباشرة',
    this.keyboardHint = 'تنقل بالأسهم (↑ ↓) واضغط Enter',
    this.selectedBadgeLabel = 'محدد ↵',
    this.shortcutBadge = 'F2',
    this.itemSubtitle,
    this.itemTrailing,
    this.itemBadge,
    this.onQueryChanged,
    this.onScanTap,
    this.filter,
    this.controller,
    this.maxDropdownHeight = 320,
    this.pillShape = true,
  });

  final List<T> items;
  final String Function(T item) itemTitle;
  final String Function(T item)? itemSubtitle;
  final String Function(T item)? itemTrailing;
  final String Function(T item)? itemBadge;
  final ValueChanged<T> onSelected;
  final ValueChanged<String>? onQueryChanged;
  final VoidCallback? onScanTap;
  final bool Function(T item, String query)? filter;
  final TextEditingController? controller;
  final String hint;
  final String resultsHeaderLabel;
  final String keyboardHint;
  final String selectedBadgeLabel;
  final String? shortcutBadge;
  final double maxDropdownHeight;
  final bool pillShape;

  @override
  State<LxAutocompleteField<T>> createState() => _LxAutocompleteFieldState<T>();
}

class _LxAutocompleteFieldState<T> extends State<LxAutocompleteField<T>> {
  final LayerLink _layerLink = LayerLink();
  final FocusNode _focusNode = FocusNode();
  TextEditingController? _internalController;
  final LxOverlayEntryController _overlayController =
      LxOverlayEntryController();
  int _highlightedIndex = 0;
  bool _isFocused = false;

  TextEditingController get _controller =>
      widget.controller ?? _internalController!;

  List<T> get _filtered {
    final q = _controller.text.trim().toLowerCase();
    if (q.isEmpty) return widget.items;
    return widget.items.where((T item) {
      if (widget.filter != null) return widget.filter!(item, q);
      final titleMatch = widget.itemTitle(item).toLowerCase().contains(q);
      final subMatch =
          widget.itemSubtitle?.call(item).toLowerCase().contains(q) ?? false;
      return titleMatch || subMatch;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
    _focusNode.addListener(_handleFocus);
  }

  @override
  void didUpdateWidget(covariant LxAutocompleteField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items && _overlayController.isMounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _overlayController.markNeedsBuild();
      });
    }
  }

  void _handleFocus() {
    if (!mounted) return;
    setState(() => _isFocused = _focusNode.hasFocus);
    if (_focusNode.hasFocus) {
      _showOverlay();
    } else {
      Future<void>.delayed(const Duration(milliseconds: 140), () {
        if (mounted && !_focusNode.hasFocus) _removeOverlay();
      });
    }
  }

  void _showOverlay() {
    _removeOverlay();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    final box = context.findRenderObject() as RenderBox?;
    final width = box?.size.width ?? 420;

    _overlayController.show(
      context,
      builder: (BuildContext overlayContext) {
        final tokens = LxTokens.of(context);
        final palette = tokens.palette;
        final results = _filtered;
        if (_highlightedIndex >= results.length) {
          _highlightedIndex = results.isEmpty ? 0 : results.length - 1;
        }

        return Positioned(
          width: width,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: const Offset(0, 56),
            child: Material(
              color: Colors.transparent,
              child: Directionality(
                textDirection: tokens.textDirection,
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: widget.maxDropdownHeight,
                  ),
                  decoration: BoxDecoration(
                    gradient: palette.surface3DGradient,
                    borderRadius: BorderRadius.circular(tokens.radius + 2),
                    border: Border.all(color: palette.border),
                    boxShadow: tokens.floatingShadows,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                        child: Row(
                          children: <Widget>[
                            Text(
                              '${widget.resultsHeaderLabel} (${results.length})',
                              style: tokens.caption.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              widget.keyboardHint,
                              style: tokens.caption.copyWith(
                                color: palette.primary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(color: palette.border, height: 1),
                      if (results.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'لا توجد نتائج مطابقة',
                            style: tokens.caption,
                          ),
                        )
                      else
                        Flexible(
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            shrinkWrap: true,
                            itemCount: results.length,
                            separatorBuilder: (_, _) => Divider(
                              color: palette.border.withValues(alpha: 0.45),
                              height: 1,
                            ),
                            itemBuilder: (BuildContext _, int index) {
                              final item = results[index];
                              final selected = index == _highlightedIndex;
                              final subtitle = widget.itemSubtitle?.call(item);
                              final trailing = widget.itemTrailing?.call(item);
                              final badge = widget.itemBadge?.call(item);

                              return InkWell(
                                onTap: () => _selectItem(item),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? palette.primary.withValues(alpha: 0.1)
                                        : Colors.transparent,
                                    border: selected
                                        ? Border(
                                            right: BorderSide(
                                              color: palette.primary,
                                              width: 3,
                                            ),
                                          )
                                        : null,
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Row(
                                              children: <Widget>[
                                                Flexible(
                                                  child: Text(
                                                    widget.itemTitle(item),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: tokens.label
                                                        .copyWith(
                                                          fontSize: 13.5,
                                                        ),
                                                  ),
                                                ),
                                                if (selected) ...<Widget>[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: palette.primary,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            999,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      widget.selectedBadgeLabel,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            if (subtitle != null) ...<Widget>[
                                              const SizedBox(height: 2),
                                              Text(
                                                subtitle,
                                                style: tokens.caption,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      if (trailing != null) ...<Widget>[
                                        const SizedBox(width: 12),
                                        Text(
                                          trailing,
                                          style: tokens.label.copyWith(
                                            color: palette.success,
                                          ),
                                        ),
                                      ],
                                      if (badge != null) ...<Widget>[
                                        const SizedBox(width: 10),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                palette.successSoft ??
                                                palette.success.withValues(
                                                  alpha: 0.14,
                                                ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            badge,
                                            style: tokens.caption.copyWith(
                                              color: palette.success,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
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
    );
  }

  void _removeOverlay() {
    _overlayController.remove();
  }

  void _selectItem(T item) {
    widget.onSelected(item);
    _removeOverlay();
    _focusNode.unfocus();
  }

  @override
  void dispose() {
    _removeOverlay();
    _focusNode
      ..removeListener(_handleFocus)
      ..dispose();
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final radius = widget.pillShape ? 999.0 : tokens.radius;

    return CompositedTransformTarget(
      link: _layerLink,
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.arrowDown): () {
            final results = _filtered;
            if (results.isEmpty) return;
            setState(() {
              _highlightedIndex = (_highlightedIndex + 1) % results.length;
            });
            _overlayController.markNeedsBuild();
          },
          const SingleActivator(LogicalKeyboardKey.arrowUp): () {
            final results = _filtered;
            if (results.isEmpty) return;
            setState(() {
              _highlightedIndex =
                  (_highlightedIndex - 1 + results.length) % results.length;
            });
            _overlayController.markNeedsBuild();
          },
          const SingleActivator(LogicalKeyboardKey.enter): () {
            final results = _filtered;
            if (results.isNotEmpty && _highlightedIndex < results.length) {
              _selectItem(results[_highlightedIndex]);
            }
          },
          const SingleActivator(LogicalKeyboardKey.escape): () {
            _removeOverlay();
            _focusNode.unfocus();
          },
        },
        child: AnimatedContainer(
          duration: context.lxMotionDuration(tokens.motionDuration),
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: _isFocused ? palette.primary : palette.border,
              width: _isFocused ? 1.8 : 1,
            ),
            boxShadow: _isFocused && tokens.enable3D
                ? <BoxShadow>[
                    BoxShadow(
                      color: palette.primary.withValues(alpha: 0.16),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : tokens.pressedShadows,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.search_rounded,
                size: 20,
                color: _isFocused ? palette.primary : palette.textMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  onChanged: (String v) {
                    widget.onQueryChanged?.call(v);
                    _highlightedIndex = 0;
                    if (_overlayController.isMounted) {
                      _overlayController.markNeedsBuild();
                    } else if (_focusNode.hasFocus) {
                      _showOverlay();
                    }
                  },
                  style: tokens.body.copyWith(color: palette.textPrimary),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: tokens.caption,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
              if (widget.onScanTap != null) ...<Widget>[
                InkWell(
                  onTap: widget.onScanTap,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: palette.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.camera_alt_outlined,
                      size: 16,
                      color: palette.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              if (widget.shortcutBadge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: palette.effectiveSurfaceSubtle,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: palette.border),
                  ),
                  child: Text(
                    widget.shortcutBadge!,
                    style: tokens.caption.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
