import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_avatar.dart';

/// Delivery state for an outgoing [LxChatBubble].
enum LxMessageStatus { sending, sent, delivered, read, failed }

/// Quoted message preview shown inside [LxChatBubble] or LxChatComposer.
@immutable
class LxChatReplyPreview {
  const LxChatReplyPreview({required this.senderName, required this.snippet});

  final String senderName;
  final String snippet;
}

/// Emoji reaction counter chip attached to [LxChatBubble].
@immutable
class LxChatReaction {
  const LxChatReaction({
    required this.emoji,
    this.count = 1,
    this.reacted = false,
  });

  final String emoji;
  final int count;
  final bool reacted;
}

/// Elevated 3D chat bubble supporting incoming/outgoing styles, reply quotes,
/// custom media/voice attachments, reactions, timestamps, and read receipts.
class LxChatBubble extends StatelessWidget {
  const LxChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.timestamp,
    this.senderName,
    this.avatarName,
    this.showAvatar = false,
    this.status = LxMessageStatus.read,
    this.replyTo,
    this.attachment,
    this.reactions = const <LxChatReaction>[],
    this.onLongPress,
    this.onReactionTap,
  });

  final String message;
  final bool isMe;
  final String timestamp;
  final String? senderName;
  final String? avatarName;
  final bool showAvatar;
  final LxMessageStatus status;
  final LxChatReplyPreview? replyTo;
  final Widget? attachment;
  final List<LxChatReaction> reactions;
  final VoidCallback? onLongPress;
  final ValueChanged<LxChatReaction>? onReactionTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.72;

    final bubbleRadius = BorderRadiusDirectional.only(
      topStart: const Radius.circular(18),
      topEnd: const Radius.circular(18),
      bottomStart: Radius.circular(isMe ? 18 : 5),
      bottomEnd: Radius.circular(isMe ? 5 : 18),
    );

    final textColor = isMe ? Colors.white : palette.textPrimary;
    final mutedColor = isMe
        ? Colors.white.withValues(alpha: 0.78)
        : palette.textMuted;

    final bubble = GestureDetector(
      onLongPress: onLongPress,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth.clamp(220, 480)),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 9),
          decoration: BoxDecoration(
            gradient: isMe
                ? palette.primaryGradient
                : palette.surface3DGradient,
            borderRadius: bubbleRadius,
            border: isMe
                ? (tokens.enable3D
                      ? Border.all(color: Colors.white.withValues(alpha: 0.25))
                      : null)
                : Border.all(color: palette.border),
            boxShadow: tokens.enable3D
                ? (isMe ? tokens.elevatedShadows : tokens.cardShadows)
                : const <BoxShadow>[],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (!isMe && senderName != null) ...<Widget>[
                Text(
                  senderName!,
                  style: tokens.caption.copyWith(
                    color: palette.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              if (replyTo != null) ...<Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  margin: const EdgeInsets.only(bottom: 7),
                  decoration: BoxDecoration(
                    color: isMe
                        ? Colors.white.withValues(alpha: 0.16)
                        : palette.effectiveSurfaceSubtle,
                    borderRadius: BorderRadius.circular(10),
                    border: BorderDirectional(
                      start: BorderSide(
                        color: isMe ? Colors.white : palette.primary,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        replyTo!.senderName,
                        style: tokens.caption.copyWith(
                          color: isMe ? Colors.white : palette.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        replyTo!.snippet,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.caption.copyWith(
                          color: mutedColor,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (attachment != null) ...<Widget>[
                attachment!,
                if (message.isNotEmpty) const SizedBox(height: 8),
              ],
              if (message.isNotEmpty)
                Text(
                  message,
                  style: tokens.body.copyWith(color: textColor, height: 1.45),
                ),
              const SizedBox(height: 5),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    timestamp,
                    style: tokens.caption.copyWith(
                      color: mutedColor,
                      fontSize: 10.5,
                    ),
                  ),
                  if (isMe) ...<Widget>[
                    const SizedBox(width: 5),
                    _StatusIcon(status: status),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );

    final column = Column(
      crossAxisAlignment: isMe
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: <Widget>[
        bubble,
        if (reactions.isNotEmpty) ...<Widget>[
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            children: <Widget>[
              for (final r in reactions)
                InkWell(
                  onTap: onReactionTap != null ? () => onReactionTap!(r) : null,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: r.reacted
                          ? palette.primary.withValues(alpha: 0.14)
                          : palette.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: r.reacted
                            ? palette.primary.withValues(alpha: 0.45)
                            : palette.border,
                      ),
                      boxShadow: tokens.pressedShadows,
                    ),
                    child: Text(
                      '${r.emoji} ${r.count}',
                      style: tokens.caption.copyWith(
                        color: palette.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          if (!isMe && showAvatar) ...<Widget>[
            LxAvatar(name: avatarName ?? senderName ?? 'U', size: 30),
            const SizedBox(width: 8),
          ],
          Flexible(child: column),
        ],
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});

  final LxMessageStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      LxMessageStatus.sending => const Icon(
        Icons.schedule_rounded,
        size: 13,
        color: Colors.white70,
      ),
      LxMessageStatus.sent => const Icon(
        Icons.check_rounded,
        size: 14,
        color: Colors.white70,
      ),
      LxMessageStatus.delivered => const Icon(
        Icons.done_all_rounded,
        size: 14,
        color: Colors.white70,
      ),
      LxMessageStatus.read => const Icon(
        Icons.done_all_rounded,
        size: 14,
        color: Color(0xFFA7F3D0),
      ),
      LxMessageStatus.failed => const Icon(
        Icons.error_outline_rounded,
        size: 14,
        color: Color(0xFFFECACA),
      ),
    };
  }
}

/// Centered date/group separator pill for chat timelines (`اليوم`, `أمس`).
class LxChatDateDivider extends StatelessWidget {
  const LxChatDateDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: palette.effectiveSurfaceElevated,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.border),
            boxShadow: tokens.pressedShadows,
          ),
          child: Text(
            label,
            style: tokens.caption.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

/// Animated 3-dot bouncing typing indicator inside an incoming chat bubble.
class LxTypingIndicator extends StatefulWidget {
  const LxTypingIndicator({super.key, this.label});

  final String? label;

  @override
  State<LxTypingIndicator> createState() => _LxTypingIndicatorState();
}

class _LxTypingIndicatorState extends State<LxTypingIndicator>
    with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = context.lxMotionDuration(
      const Duration(milliseconds: 1100),
    );
    if (context.lxMotionEnabled) {
      if (!_controller.isAnimating) unawaited(_controller.repeat());
    } else {
      _controller.stop();
    }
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

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: palette.surface3DGradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.border),
          boxShadow: tokens.cardShadows,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (widget.label != null) ...<Widget>[
              Text(widget.label!, style: tokens.caption),
              const SizedBox(width: 8),
            ],
            AnimatedBuilder(
              animation: _controller,
              builder: (BuildContext _, Widget? _) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List<Widget>.generate(3, (int i) {
                    final phase = (_controller.value * 2 * math.pi) - (i * 0.8);
                    final offsetY = context.lxMotionEnabled
                        ? math.sin(phase) * 3.0
                        : 0.0;
                    return Transform.translate(
                      offset: Offset(0, offsetY),
                      child: Container(
                        width: 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: palette.primary.withValues(alpha: 0.75),
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
