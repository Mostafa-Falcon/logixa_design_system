import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Controls how [LxMarkdown] renders a markdown document.
enum LxMarkdownStyle {
  /// Compact spacing for chat bubbles and comments.
  compact,

  /// Standard document rhythm for articles and help panels.
  document,
}

/// Parses and renders a focused subset of Markdown with Logixa typography:
///
/// - paragraphs and soft line breaks
/// - `#`, `##`, `###` headings
/// - `-` / `*` / `1.` lists (nested by indentation)
/// - `> ` block quotes
/// - fenced code blocks (``` ... ```)
/// - inline `code`, **bold**, *italic* and ~~strikethrough~~
///
/// This is a dependency-free renderer, not a full CommonMark engine: links,
/// tables, images and raw HTML are intentionally left to the host app so the
/// design system stays free of a markdown dependency.
class LxMarkdown extends StatelessWidget {
  const LxMarkdown({
    super.key,
    required this.data,
    this.style = LxMarkdownStyle.document,
    this.selectable = true,
    this.onLinkTap,
  });

  final String data;
  final LxMarkdownStyle style;

  /// Wraps rendered text in `SelectableText` when true.
  final bool selectable;

  /// Called when a `[label](url)` link is tapped.
  final ValueChanged<String>? onLinkTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final blocks = _parseBlocks(data);
    final children = <Widget>[];
    for (var index = 0; index < blocks.length; index++) {
      final block = blocks[index];
      final isLast = index == blocks.length - 1;
      children.add(_buildBlock(context, tokens, block));
      if (!isLast) {
        children.add(SizedBox(height: _gapFor(block, tokens)));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  double _gapFor(_MdBlock block, LxTokens tokens) {
    final base = style == LxMarkdownStyle.compact ? 6.0 : 10.0;
    if (block is _MdHeading) return base + 4;
    if (block is _MdCodeBlock) return base + 6;
    return base;
  }

  Widget _buildBlock(BuildContext context, LxTokens tokens, _MdBlock block) {
    final palette = tokens.palette;
    switch (block) {
      case _MdHeading(:final level, :final text):
        final baseSize = switch (level) {
          1 => 22.0,
          2 => 18.0,
          _ => 15.0,
        };
        final sized = style == LxMarkdownStyle.compact
            ? (baseSize - 3).clamp(13.0, 22.0)
            : baseSize;
        return _inline(
          context,
          text,
          tokens.body.copyWith(
            fontSize: sized,
            fontWeight: FontWeight.w800,
            color: palette.textPrimary,
            height: 1.35,
          ),
        );
      case _MdBulletList(:final items):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final item in items)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: item.indent * 16.0,
                  bottom: 4,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsetsDirectional.only(top: 6),
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: palette.primary,
                          shape: item.ordered
                              ? BoxShape.rectangle
                              : BoxShape.circle,
                          borderRadius: item.ordered
                              ? BorderRadius.circular(1)
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _inline(
                        context,
                        item.text,
                        tokens.body.copyWith(color: palette.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      case _MdQuote(:final text):
        return Container(
          padding: const EdgeInsetsDirectional.only(
            start: 12,
            top: 2,
            bottom: 2,
          ),
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(
                color: palette.primary.withValues(alpha: 0.6),
                width: 3,
              ),
            ),
          ),
          child: _inline(
            context,
            text,
            tokens.body.copyWith(
              color: palette.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        );
      case _MdCodeBlock(:final code):
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: palette.surfaceSubtle ?? palette.surface,
            borderRadius: BorderRadius.circular(tokens.radius - 6),
            border: Border.all(color: palette.border),
          ),
          child: Text(
            code,
            style: tokens.caption.copyWith(
              fontFamily: 'monospace',
              color: palette.textPrimary,
              height: 1.5,
            ),
          ),
        );
      case _MdParagraph(:final text):
        return _inline(
          context,
          text,
          tokens.body.copyWith(color: palette.textPrimary),
        );
    }
  }

  Widget _inline(BuildContext context, String text, TextStyle base) {
    final spans = _parseInline(text, base, onLinkTap);
    if (selectable) {
      return SelectableText.rich(TextSpan(children: spans));
    }
    return Text.rich(TextSpan(children: spans), style: base);
  }
}

// ---------------------------------------------------------------------------
// Block model
// ---------------------------------------------------------------------------

sealed class _MdBlock {
  const _MdBlock();
}

class _MdParagraph extends _MdBlock {
  const _MdParagraph(this.text);
  final String text;
}

class _MdHeading extends _MdBlock {
  const _MdHeading(this.level, this.text);
  final int level;
  final String text;
}

class _MdListItem {
  const _MdListItem({
    required this.text,
    required this.indent,
    required this.ordered,
  });

  final String text;
  final int indent;
  final bool ordered;
}

class _MdBulletList extends _MdBlock {
  const _MdBulletList(this.items);
  final List<_MdListItem> items;
}

class _MdQuote extends _MdBlock {
  const _MdQuote(this.text);
  final String text;
}

class _MdCodeBlock extends _MdBlock {
  const _MdCodeBlock(this.code);
  final String code;
}

List<_MdBlock> _parseBlocks(String source) {
  final blocks = <_MdBlock>[];
  final lines = source.replaceAll('\r\n', '\n').split('\n');
  final paragraph = <String>[];
  final listItems = <_MdListItem>[];
  final quoteLines = <String>[];

  void flushParagraph() {
    if (paragraph.isEmpty) return;
    blocks.add(_MdParagraph(_joinParagraph(paragraph)));
    paragraph.clear();
  }

  void flushList() {
    if (listItems.isEmpty) return;
    blocks.add(_MdBulletList(List<_MdListItem>.of(listItems)));
    listItems.clear();
  }

  void flushQuote() {
    if (quoteLines.isEmpty) return;
    blocks.add(_MdQuote(_joinParagraph(quoteLines)));
    quoteLines.clear();
  }

  void flushAll() {
    flushParagraph();
    flushList();
    flushQuote();
  }

  var i = 0;
  while (i < lines.length) {
    final line = lines[i];
    final trimmed = line.trim();

    // Fenced code block.
    if (trimmed.startsWith('```')) {
      flushAll();
      i++;
      final code = <String>[];
      while (i < lines.length && !lines[i].trim().startsWith('```')) {
        code.add(lines[i]);
        i++;
      }
      i++; // skip closing fence
      blocks.add(_MdCodeBlock(code.join('\n')));
      continue;
    }

    if (trimmed.isEmpty) {
      flushAll();
      i++;
      continue;
    }

    // Heading.
    final heading = RegExp(r'^(#{1,3})\s+(.*)$').firstMatch(trimmed);
    if (heading != null) {
      flushAll();
      blocks.add(
        _MdHeading(heading.group(1)!.length, heading.group(2)!.trim()),
      );
      i++;
      continue;
    }

    // Block quote.
    if (trimmed.startsWith('>')) {
      flushParagraph();
      flushList();
      quoteLines.add(trimmed.replaceFirst(RegExp(r'^>\s?'), ''));
      i++;
      continue;
    }

    // List item (bullet or ordered).
    final bullet = RegExp(r'^(\s*)[-*]\s+(.*)$').firstMatch(line);
    final ordered = RegExp(r'^(\s*)\d+[.)]\s+(.*)$').firstMatch(line);
    if (bullet != null || ordered != null) {
      flushParagraph();
      flushQuote();
      final match = bullet ?? ordered!;
      final indent = (match.group(1)!.length / 2).floor();
      listItems.add(
        _MdListItem(
          text: match.group(2)!.trim(),
          indent: indent,
          ordered: bullet == null,
        ),
      );
      i++;
      continue;
    }

    // Continuation of a list item (indented line directly after an item).
    if (listItems.isNotEmpty && line.startsWith('  ')) {
      final last = listItems.removeLast();
      listItems.add(
        _MdListItem(
          text: '${last.text} $trimmed',
          indent: last.indent,
          ordered: last.ordered,
        ),
      );
      i++;
      continue;
    }

    // Plain paragraph line.
    flushList();
    flushQuote();
    paragraph.add(trimmed);
    i++;
  }
  flushAll();
  return blocks;
}

/// Joins paragraph lines, preserving explicit two-space line breaks.
String _joinParagraph(List<String> lines) {
  final buffer = StringBuffer();
  for (var i = 0; i < lines.length; i++) {
    if (i > 0) buffer.write('\n');
    buffer.write(lines[i]);
  }
  return buffer.toString();
}

// ---------------------------------------------------------------------------
// Inline spans
// ---------------------------------------------------------------------------

/// Converts markdown inline syntax into styled [TextSpan]s.
///
/// Handles `code` first (so its contents are never re-parsed), then links,
/// bold, italic and strikethrough. Unbalanced markers are rendered literally.
List<InlineSpan> _parseInline(
  String text,
  TextStyle base,
  ValueChanged<String>? onLinkTap,
) {
  final linkColor = base.color;
  final codeStyle = base.copyWith(
    fontFamily: 'monospace',
    backgroundColor: base.backgroundColor,
    fontSize: (base.fontSize ?? 14) * 0.92,
  );
  final spans = <InlineSpan>[];
  final buffer = StringBuffer();

  void flush() {
    if (buffer.isEmpty) return;
    spans.add(TextSpan(text: buffer.toString()));
    buffer.clear();
  }

  var i = 0;
  while (i < text.length) {
    final ch = text[i];

    // Inline code: `code`
    if (ch == '`') {
      final end = text.indexOf('`', i + 1);
      if (end > i + 1) {
        flush();
        spans.add(TextSpan(text: text.substring(i + 1, end), style: codeStyle));
        i = end + 1;
        continue;
      }
    }

    // Link: [label](url)
    if (ch == '[') {
      final closeBracket = text.indexOf(']', i + 1);
      if (closeBracket > i &&
          closeBracket + 1 < text.length &&
          text[closeBracket + 1] == '(') {
        final closeParen = text.indexOf(')', closeBracket + 2);
        if (closeParen > closeBracket + 1) {
          flush();
          final label = text.substring(i + 1, closeBracket);
          final url = text.substring(closeBracket + 2, closeParen);
          final linkStyle = base.copyWith(
            color: linkColor,
            decoration: TextDecoration.underline,
            fontWeight: FontWeight.w600,
          );
          final inner = _parseInline(label, linkStyle, onLinkTap);
          if (onLinkTap != null) {
            spans.add(
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: GestureDetector(
                  onTap: () => onLinkTap(url),
                  child: Text.rich(TextSpan(children: inner)),
                ),
              ),
            );
          } else {
            spans.addAll(inner);
          }
          i = closeParen + 1;
          continue;
        }
      }
    }

    // Bold: **text**
    if (text.startsWith('**', i)) {
      final end = text.indexOf('**', i + 2);
      if (end > i + 2) {
        flush();
        spans.addAll(
          _parseInline(
            text.substring(i + 2, end),
            base.copyWith(fontWeight: FontWeight.w800),
            onLinkTap,
          ),
        );
        i = end + 2;
        continue;
      }
    }

    // Strikethrough: ~~text~~
    if (text.startsWith('~~', i)) {
      final end = text.indexOf('~~', i + 2);
      if (end > i + 2) {
        flush();
        spans.addAll(
          _parseInline(
            text.substring(i + 2, end),
            base.copyWith(decoration: TextDecoration.lineThrough),
            onLinkTap,
          ),
        );
        i = end + 2;
        continue;
      }
    }

    // Italic: *text* or _text_
    if ((ch == '*' || ch == '_') && i + 1 < text.length && text[i + 1] != ch) {
      final end = text.indexOf(ch, i + 1);
      if (end > i + 1) {
        flush();
        spans.addAll(
          _parseInline(
            text.substring(i + 1, end),
            base.copyWith(fontStyle: FontStyle.italic),
            onLinkTap,
          ),
        );
        i = end + 1;
        continue;
      }
    }

    buffer.write(ch);
    i++;
  }
  flush();
  if (spans.isEmpty) spans.add(TextSpan(text: text));
  return spans;
}

/// A lightweight markdown editor scaffold pairing a [TextField] with a live
/// [LxMarkdown] preview and optional bold / italic / code / list toolbars.
///
/// State is owned by the caller through [controller].
class LxMarkdownEditor extends StatefulWidget {
  const LxMarkdownEditor({
    super.key,
    required this.controller,
    this.hintText = 'Write markdown...',
    this.minLines = 6,
    this.maxLines = 16,
    this.onChanged,
    this.showPreview = true,
    this.previewStyle = LxMarkdownStyle.document,
    this.onLinkTap,
  });

  final TextEditingController controller;
  final String hintText;
  final int minLines;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final bool showPreview;
  final LxMarkdownStyle previewStyle;
  final ValueChanged<String>? onLinkTap;

  @override
  State<LxMarkdownEditor> createState() => _LxMarkdownEditorState();
}

class _LxMarkdownEditorState extends State<LxMarkdownEditor> {
  void _wrapSelection(String prefix, String suffix) {
    final value = widget.controller.value;
    final selection = value.selection;
    final text = value.text;
    if (!selection.isValid) return;
    final start = selection.start;
    final end = selection.end;
    final selected = text.substring(start, end);
    final replacement = '$prefix$selected$suffix';
    final updated = text.replaceRange(start, end, replacement);
    widget.controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: start + replacement.length),
    );
    widget.onChanged?.call(updated);
  }

  void _insertLinePrefix(String prefix) {
    final value = widget.controller.value;
    final text = value.text;
    final selection = value.selection;
    if (!selection.isValid) return;
    final lineStart = text.lastIndexOf('\n', selection.start - 1) + 1;
    final updated = text.replaceRange(lineStart, lineStart, prefix);
    widget.controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(
        offset: selection.start + prefix.length,
      ),
    );
    widget.onChanged?.call(updated);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          spacing: 4,
          children: <Widget>[
            IconButton(
              tooltip: 'Bold',
              onPressed: () => _wrapSelection('**', '**'),
              icon: const Icon(Icons.format_bold_rounded),
            ),
            IconButton(
              tooltip: 'Italic',
              onPressed: () => _wrapSelection('*', '*'),
              icon: const Icon(Icons.format_italic_rounded),
            ),
            IconButton(
              tooltip: 'Inline code',
              onPressed: () => _wrapSelection('`', '`'),
              icon: const Icon(Icons.code_rounded),
            ),
            IconButton(
              tooltip: 'Bullet list',
              onPressed: () => _insertLinePrefix('- '),
              icon: const Icon(Icons.format_list_bulleted_rounded),
            ),
            IconButton(
              tooltip: 'Heading',
              onPressed: () => _insertLinePrefix('## '),
              icon: const Icon(Icons.title_rounded),
            ),
          ],
        ),
        TextField(
          controller: widget.controller,
          minLines: widget.minLines,
          maxLines: widget.maxLines,
          onChanged: (value) {
            widget.onChanged?.call(value);
            if (widget.showPreview) setState(() {});
          },
          decoration: InputDecoration(
            hintText: widget.hintText,
            border: const OutlineInputBorder(),
          ),
        ),
        if (widget.showPreview) ...<Widget>[
          const SizedBox(height: 12),
          Text('Preview', style: tokens.caption),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.surfaceSubtle ?? palette.surface,
              borderRadius: BorderRadius.circular(tokens.radius - 6),
              border: Border.all(color: palette.border),
            ),
            child: LxMarkdown(
              data: widget.controller.text,
              style: widget.previewStyle,
              onLinkTap: widget.onLinkTap,
            ),
          ),
        ],
      ],
    );
  }
}
