import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Waveform voice-note widget designed to fit inside LxChatBubble.attachment.
class LxVoiceMessageBubble extends StatelessWidget {
  const LxVoiceMessageBubble({
    super.key,
    required this.durationLabel,
    required this.isPlaying,
    required this.onTogglePlay,
    this.progress = 0.0,
    this.isMe = false,
    this.bars = const <double>[
      0.35,
      0.7,
      0.5,
      0.9,
      0.4,
      0.85,
      0.6,
      0.95,
      0.45,
      0.75,
      0.55,
      0.8,
      0.4,
      0.65,
      0.5,
    ],
  });

  final String durationLabel;
  final bool isPlaying;
  final VoidCallback onTogglePlay;
  final double progress;
  final bool isMe;
  final List<double> bars;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final activeColor = isMe ? Colors.white : palette.primary;
    final inactiveColor = isMe
        ? Colors.white.withValues(alpha: 0.35)
        : palette.border;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        InkWell(
          onTap: onTogglePlay,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isMe
                  ? Colors.white.withValues(alpha: 0.22)
                  : palette.primary.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 20,
              color: activeColor,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (var i = 0; i < bars.length; i++)
              Container(
                width: 3,
                height: bars[i].clamp(0.2, 1.0) * 24,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: (i / bars.length) <= progress
                      ? activeColor
                      : inactiveColor,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
          ],
        ),
        const SizedBox(width: 10),
        Text(
          durationLabel,
          style: tokens.caption.copyWith(
            color: isMe ? Colors.white70 : palette.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

/// File or document attachment card inside LxChatBubble.attachment.
class LxChatFileAttachment extends StatelessWidget {
  const LxChatFileAttachment({
    super.key,
    required this.fileName,
    required this.fileSize,
    this.isMe = false,
    this.onTap,
  });

  final String fileName;
  final String fileSize;
  final bool isMe;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isMe
              ? Colors.white.withValues(alpha: 0.16)
              : palette.effectiveSurfaceSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isMe ? Colors.white.withValues(alpha: 0.24) : palette.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isMe
                    ? Colors.white.withValues(alpha: 0.22)
                    : palette.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.insert_drive_file_rounded,
                size: 18,
                color: isMe ? Colors.white : palette.primary,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.label.copyWith(
                      fontSize: 12.5,
                      color: isMe ? Colors.white : palette.textPrimary,
                    ),
                  ),
                  Text(
                    fileSize,
                    style: tokens.caption.copyWith(
                      fontSize: 11,
                      color: isMe ? Colors.white70 : palette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.download_rounded,
              size: 18,
              color: isMe ? Colors.white : palette.primary,
            ),
          ],
        ),
      ),
    );
  }
}
