import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_chat_bubble.dart';

/// Floating 3D message composer with reply preview banner, attachment/emoji
/// triggers, auto-expanding text input, and animated Send / Mic button.
class LxChatComposer extends StatefulWidget {
  const LxChatComposer({
    super.key,
    required this.onSend,
    this.controller,
    this.hint = 'اكتب رسالتك هنا...',
    this.replyPreview,
    this.onCancelReply,
    this.onAttachTap,
    this.onEmojiTap,
    this.onMicTap,
  });

  final ValueChanged<String> onSend;
  final TextEditingController? controller;
  final String hint;
  final LxChatReplyPreview? replyPreview;
  final VoidCallback? onCancelReply;
  final VoidCallback? onAttachTap;
  final VoidCallback? onEmojiTap;
  final VoidCallback? onMicTap;

  @override
  State<LxChatComposer> createState() => _LxChatComposerState();
}

class _LxChatComposerState extends State<LxChatComposer> {
  TextEditingController? _internalController;
  bool _hasText = false;

  TextEditingController get _controller =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
    _hasText = _controller.text.trim().isNotEmpty;
    _controller.addListener(_syncHasText);
  }

  void _syncHasText() {
    final next = _controller.text.trim().isNotEmpty;
    if (next != _hasText && mounted) setState(() => _hasText = next);
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.removeListener(_syncHasText);
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: palette.surface3DGradient,
        borderRadius: BorderRadius.circular(tokens.radius + 4),
        border: Border.all(color: palette.border),
        boxShadow: tokens.cardShadows,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (widget.replyPreview != null) ...<Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: palette.effectiveSurfaceSubtle,
                borderRadius: BorderRadius.circular(12),
                border: BorderDirectional(
                  start: BorderSide(color: palette.primary, width: 3),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          widget.replyPreview!.senderName,
                          style: tokens.caption.copyWith(
                            color: palette.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          widget.replyPreview!.snippet,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tokens.caption,
                        ),
                      ],
                    ),
                  ),
                  if (widget.onCancelReply != null)
                    IconButton(
                      onPressed: widget.onCancelReply,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 17,
                        color: palette.textMuted,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              if (widget.onAttachTap != null)
                IconButton(
                  onPressed: widget.onAttachTap,
                  icon: Icon(
                    Icons.attach_file_rounded,
                    color: palette.textSecondary,
                  ),
                ),
              if (widget.onEmojiTap != null)
                IconButton(
                  onPressed: widget.onEmojiTap,
                  icon: Icon(
                    Icons.sentiment_satisfied_alt_rounded,
                    color: palette.textSecondary,
                  ),
                ),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 120),
                  child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 5,
                    onSubmitted: (_) => _submit(),
                    style: tokens.body.copyWith(color: palette.textPrimary),
                    decoration: InputDecoration(
                      hintText: widget.hint,
                      hintStyle: tokens.caption,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              AnimatedSwitcher(
                duration: context.lxMotionDuration(tokens.motionDuration),
                transitionBuilder: (Widget child, Animation<double> anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: _hasText || widget.onMicTap == null
                    ? GestureDetector(
                        key: const ValueKey<String>('send'),
                        onTap: _submit,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: palette.primaryGradient,
                            shape: BoxShape.circle,
                            boxShadow: tokens.elevatedShadows,
                          ),
                          child: const Icon(
                            Icons.send_rounded,
                            size: 19,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : GestureDetector(
                        key: const ValueKey<String>('mic'),
                        onTap: widget.onMicTap,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: palette.primary.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: palette.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Icon(
                            Icons.mic_rounded,
                            size: 20,
                            color: palette.primary,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
