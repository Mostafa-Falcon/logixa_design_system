import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Multi-tag / multi-chip input field for skills, product tags, categories,
/// or recipients.
class LxTagInput extends StatefulWidget {
  const LxTagInput({
    super.key,
    required this.tags,
    required this.onChanged,
    this.label,
    this.hint = 'أضف وسماً واضغط Enter...',
    this.suggestions = const <String>[],
  });

  final String? label;
  final List<String> tags;
  final ValueChanged<List<String>> onChanged;
  final String hint;
  final List<String> suggestions;

  @override
  State<LxTagInput> createState() => _LxTagInputState();
}

class _LxTagInputState extends State<LxTagInput> {
  final TextEditingController _controller = TextEditingController();

  void _addTag(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || widget.tags.contains(trimmed)) {
      _controller.clear();
      return;
    }
    widget.onChanged(<String>[...widget.tags, trimmed]);
    _controller.clear();
  }

  void _removeTag(String tag) {
    widget.onChanged(widget.tags.where((String item) => item != tag).toList());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final availableSuggestions = widget.suggestions
        .where((String s) => !widget.tags.contains(s))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.label != null) ...<Widget>[
          Text(widget.label!, style: tokens.label),
          const SizedBox(height: 7),
        ],
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(
              (tokens.radius - 4).clamp(8, 16).toDouble(),
            ),
            border: Border.all(color: palette.border),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              for (final tag in widget.tags)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color:
                        palette.infoSoft ??
                        palette.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: palette.primary.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        tag,
                        style: tokens.caption.copyWith(
                          color: palette.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 5),
                      InkWell(
                        onTap: () => _removeTag(tag),
                        child: Icon(
                          Icons.close_rounded,
                          size: 14,
                          color: palette.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 140, maxWidth: 240),
                child: TextField(
                  controller: _controller,
                  onSubmitted: _addTag,
                  style: tokens.body.copyWith(color: palette.textPrimary),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: tokens.caption,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (availableSuggestions.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final s in availableSuggestions)
                ActionChip(
                  label: Text('+ $s', style: tokens.caption),
                  backgroundColor: palette.effectiveSurfaceSubtle,
                  side: BorderSide(color: palette.border),
                  onPressed: () => _addTag(s),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
