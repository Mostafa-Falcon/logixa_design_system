import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Search field inside a softly elevated 3D container with clear button.
class LxSearchBar extends StatefulWidget {
  const LxSearchBar({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.width = 320,
    this.expanded = false,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String hint;
  final double width;
  final bool expanded;

  @override
  State<LxSearchBar> createState() => _LxSearchBarState();
}

class _LxSearchBarState extends State<LxSearchBar> {
  TextEditingController? _internalController;
  bool _hasText = false;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
    _hasText = _effectiveController.text.isNotEmpty;
    _effectiveController.addListener(_syncTextState);
  }

  @override
  void didUpdateWidget(covariant LxSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_syncTextState);
      if (widget.controller == null && _internalController == null) {
        _internalController = TextEditingController();
      }
      _effectiveController.addListener(_syncTextState);
      _hasText = _effectiveController.text.isNotEmpty;
    }
  }

  void _syncTextState() {
    final next = _effectiveController.text.isNotEmpty;
    if (next != _hasText && mounted) {
      setState(() => _hasText = next);
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_syncTextState);
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    final box = Container(
      height: 44,
      decoration: BoxDecoration(
        gradient: palette.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
        boxShadow: tokens.enable3D
            ? tokens.pressedShadows
            : const <BoxShadow>[],
      ),
      child: TextField(
        controller: _effectiveController,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        textAlignVertical: TextAlignVertical.center,
        style: tokens.body.copyWith(color: palette.textPrimary),
        // Announce the field by its hint: a bare TextField without a label
        // reads as an anonymous edit box on mobile screen readers. The
        // InputDecoration carries the semantics so no extra wrapper node is
        // created around the EditableText.
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: tokens.caption,
          prefixIcon: ExcludeSemantics(
            child: Icon(
              Icons.search_rounded,
              size: 20,
              color: palette.textMuted,
            ),
          ),
          suffixIcon: _hasText
              ? IconButton(
                  // The close glyph is the only content of the button, so its
                  // semantic label becomes the accessible name of the action.
                  icon: Icon(
                    Icons.close_rounded,
                    size: 17,
                    color: palette.textMuted,
                    semanticLabel: 'Clear search',
                  ),
                  tooltip: 'Clear search',
                  onPressed: () {
                    _effectiveController.clear();
                    widget.onChanged?.call('');
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );

    if (widget.expanded) {
      return SizedBox(width: double.infinity, child: box);
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.width),
      child: box,
    );
  }
}
