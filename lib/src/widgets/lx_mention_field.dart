import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// A mentionable account rendered in the [LxMentionField] suggestion list.
@immutable
class LxMention {
  /// Creates a mention candidate.
  const LxMention({
    required this.id,
    required this.label,
    this.subtitle,
    this.avatarUrl,
    this.initials,
  });

  /// Stable identifier inserted after `@`.
  final String id;

  /// Display name shown in the popup and inserted into the text.
  final String label;

  /// Optional secondary line (e.g. role or email).
  final String? subtitle;

  /// Optional avatar image URL.
  final String? avatarUrl;

  /// Optional initials fallback when [avatarUrl] is null.
  final String? initials;
}

/// Text field with `@mention` autocomplete.
///
/// Typing `@` opens a token-styled suggestion overlay filtered by the text
/// following the caret. Selecting a suggestion replaces `@query` with
/// `@label ` and reports the picked [LxMention] through [onMentionSelected].
///
/// ```dart
/// LxMentionField(
///   controller: controller,
///   mentions: users.map((u) => LxMention(id: u.id, label: u.name)).toList(),
///   onMentionSelected: (mention) => print(mention.id),
///   hintText: 'Write a comment…',
/// );
/// ```
class LxMentionField extends StatefulWidget {
  /// Creates a mention-enabled text field.
  const LxMentionField({
    super.key,
    required this.controller,
    required this.mentions,
    this.onMentionSelected,
    this.hintText,
    this.labelText,
    this.maxLines = 4,
    this.minLines = 1,
    this.maxSuggestions = 6,
    this.triggerCharacters = const <String>['@'],
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.newline,
    this.focusNode,
  });

  /// Controller owning the field text.
  final TextEditingController controller;

  /// Mentionable accounts.
  final List<LxMention> mentions;

  /// Called when a suggestion is chosen.
  final ValueChanged<LxMention>? onMentionSelected;

  /// Placeholder shown when the field is empty.
  final String? hintText;

  /// Optional floating label.
  final String? labelText;

  /// Maximum visible lines before scrolling.
  final int maxLines;

  /// Minimum number of lines.
  final int minLines;

  /// Maximum suggestions rendered in the popup.
  final int maxSuggestions;

  /// Characters that open the suggestion popup (defaults to `@`).
  final List<String> triggerCharacters;

  /// Whether the field accepts input.
  final bool enabled;

  /// Forwarded to [TextField.onChanged].
  final ValueChanged<String>? onChanged;

  /// Forwarded to [TextField.onSubmitted].
  final ValueChanged<String>? onSubmitted;

  /// Forwarded to [TextField.textInputAction].
  final TextInputAction textInputAction;

  /// Optional external focus node.
  final FocusNode? focusNode;

  @override
  State<LxMentionField> createState() => _LxMentionFieldState();
}

class _LxMentionFieldState extends State<LxMentionField> {
  final LayerLink _link = LayerLink();
  final OverlayPortalController _portal = OverlayPortalController();

  List<LxMention> _suggestions = const <LxMention>[];
  int _highlighted = 0;

  /// Start index of the active trigger token inside the controller text.
  int _tokenStart = -1;

  /// Cursor position of the active token end.
  int _tokenEnd = -1;
  bool _isOpen = false;
  FocusNode? _ownedFocus;

  FocusNode get _focusNode => widget.focusNode ?? (_ownedFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleTextChanged);
  }

  @override
  void didUpdateWidget(covariant LxMentionField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleTextChanged);
      widget.controller.addListener(_handleTextChanged);
    }
    if (oldWidget.mentions != widget.mentions && _isOpen) {
      _recomputeSuggestions();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleTextChanged);
    _ownedFocus?.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    _recomputeSuggestions();
  }

  /// Finds the trigger token under the caret and filters the mentions list.
  void _recomputeSuggestions() {
    final text = widget.controller.text;
    final selection = widget.controller.selection;
    if (!widget.enabled || !selection.isValid || !selection.isCollapsed) {
      _close();
      return;
    }
    final caret = selection.baseOffset.clamp(0, text.length);
    // Walk backwards from the caret to the nearest trigger character, stopping
    // at whitespace or a token boundary.
    var tokenStart = -1;
    for (var i = caret - 1; i >= 0; i--) {
      final ch = text[i];
      if (widget.triggerCharacters.contains(ch)) {
        tokenStart = i;
        break;
      }
      if (ch.trim().isEmpty) break;
    }
    if (tokenStart == -1) {
      _close();
      return;
    }
    final query = text.substring(tokenStart + 1, caret).toLowerCase();
    final next = widget.mentions
        .where(
          (m) =>
              m.label.toLowerCase().contains(query) ||
              m.id.toLowerCase().contains(query),
        )
        .take(widget.maxSuggestions)
        .toList(growable: false);
    if (next.isEmpty) {
      _close();
      return;
    }
    _tokenStart = tokenStart;
    _tokenEnd = caret;
    _suggestions = next;
    _highlighted = _highlighted.clamp(0, next.length - 1);
    if (!_isOpen) {
      _portal.show();
      _isOpen = true;
    }
    setState(() {});
  }

  void _close() {
    _tokenStart = -1;
    _tokenEnd = -1;
    _suggestions = const <LxMention>[];
    _highlighted = 0;
    if (_isOpen) {
      _portal.hide();
      _isOpen = false;
    }
  }

  /// Replaces the active token with `@label ` and moves the caret after it.
  ///
  void _select(LxMention mention) {
    if (!_isOpen || _tokenStart < 0) return;
    final text = widget.controller.text;
    final inserted = '@${mention.label} ';
    final next = text.replaceRange(_tokenStart, _tokenEnd, inserted);
    final caret = _tokenStart + inserted.length;
    widget.controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: caret),
    );
    _close();
    widget.onMentionSelected?.call(mention);
    setState(() {});
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (!_isOpen) return KeyEventResult.ignored;
    if (event is KeyUpEvent) return KeyEventResult.handled;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        setState(() => _highlighted = (_highlighted + 1) % _suggestions.length);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        setState(
          () => _highlighted =
              (_highlighted - 1 + _suggestions.length) % _suggestions.length,
        );
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.tab:
        _select(_suggestions[_highlighted]);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        _close();
        setState(() {});
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) => Positioned(
        width: 280,
        child: CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          targetAnchor: Alignment.bottomLeft,
          offset: Offset(0, tokens.spacing.xs),
          child: _MentionPopup(
            suggestions: _suggestions,
            highlighted: _highlighted,
            onHover: (index) => setState(() => _highlighted = index),
            onSelect: _select,
          ),
        ),
      ),
      child: Focus(
        onKeyEvent: _handleKey,
        child: CompositedTransformTarget(
          link: _link,
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            minLines: widget.minLines,
            maxLines: widget.maxLines,
            textInputAction: widget.textInputAction,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            style: tokens.body.copyWith(color: palette.textPrimary),
            decoration: InputDecoration(
              labelText: widget.labelText,
              hintText: widget.hintText,
              hintStyle: tokens.body.copyWith(color: palette.textMuted),
              labelStyle: tokens.label.copyWith(color: palette.textSecondary),
              filled: true,
              fillColor: palette.effectiveSurfaceElevated,
              contentPadding: EdgeInsets.symmetric(
                horizontal: tokens.spacing.md,
                vertical: tokens.spacing.sm,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.radius),
                borderSide: BorderSide(color: palette.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.radius),
                borderSide: BorderSide(color: palette.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.radius),
                borderSide: BorderSide(color: palette.primary, width: 1.6),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Token-styled suggestion list with highlight and hover support.
class _MentionPopup extends StatelessWidget {
  const _MentionPopup({
    required this.suggestions,
    required this.highlighted,
    required this.onHover,
    required this.onSelect,
  });

  final List<LxMention> suggestions;
  final int highlighted;
  final ValueChanged<int> onHover;
  final ValueChanged<LxMention> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 260),
        decoration: BoxDecoration(
          color: palette.effectiveSurfaceElevated,
          borderRadius: BorderRadius.circular(tokens.radius),
          border: Border.all(color: palette.border),
          boxShadow: tokens.floatingShadows,
        ),
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.symmetric(vertical: tokens.spacing.xs),
          itemCount: suggestions.length,
          separatorBuilder: (_, _) => const SizedBox(height: 2),
          itemBuilder: (context, index) {
            final mention = suggestions[index];
            final selected = index == highlighted;
            return InkWell(
              onTap: () => onSelect(mention),
              onHover: (hovering) {
                if (hovering) onHover(index);
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spacing.md,
                  vertical: tokens.spacing.xs + 2,
                ),
                color: selected
                    ? palette.primary.withValues(
                        alpha: palette.isDark ? 0.22 : 0.1,
                      )
                    : Colors.transparent,
                child: Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: palette.primary.withValues(alpha: 0.16),
                      backgroundImage: mention.avatarUrl != null
                          ? NetworkImage(mention.avatarUrl!)
                          : null,
                      child: mention.avatarUrl == null
                          ? Text(
                              (mention.initials ??
                                      mention.label.characters.first)
                                  .toUpperCase(),
                              style: tokens.caption.copyWith(
                                color: palette.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            mention.label,
                            style: tokens.label.copyWith(
                              color: palette.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (mention.subtitle != null)
                            Text(
                              mention.subtitle!,
                              style: tokens.caption.copyWith(
                                color: palette.textMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
