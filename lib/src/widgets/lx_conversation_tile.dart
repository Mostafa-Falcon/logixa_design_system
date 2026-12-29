import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_avatar.dart';

/// Inbox / chat list item with online avatar, typing state, unread badge,
/// pinned/muted indicators, and 3D active selection.
class LxConversationTile extends StatelessWidget {
  const LxConversationTile({
    super.key,
    required this.name,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.isOnline = false,
    this.isTyping = false,
    this.isPinned = false,
    this.isMuted = false,
    this.selected = false,
    this.typingLabel = 'يكتب الآن...',
    this.onTap,
  });

  final String name;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final bool isOnline;
  final bool isTyping;
  final bool isPinned;
  final bool isMuted;
  final bool selected;
  final String typingLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    // One node per row: name, message preview, time and unread count are
    // read as a single announcement instead of fragmented text runs.
    final preview = isTyping ? typingLabel : lastMessage;
    final label = <String>[
      name,
      if (unreadCount > 0) '$unreadCount unread',
      preview,
      time,
      if (isPinned) 'pinned',
      if (isMuted) 'muted',
    ].join(', ');

    return Semantics(
      button: onTap != null,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: context.lxMotionDuration(tokens.motionDuration),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: selected ? palette.cardGradient : null,
                color: selected
                    ? null
                    : (unreadCount > 0
                          ? palette.primary.withValues(alpha: 0.04)
                          : Colors.transparent),
                borderRadius: BorderRadius.circular(tokens.radius),
                border: selected
                    ? Border.all(color: palette.primary.withValues(alpha: 0.35))
                    : null,
                boxShadow: selected ? tokens.cardShadows : null,
              ),
              child: Row(
                children: <Widget>[
                  LxAvatar(name: name, size: 46, showOnlineDot: isOnline),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens.label.copyWith(fontSize: 14),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              time,
                              style: tokens.caption.copyWith(
                                color: unreadCount > 0
                                    ? palette.primary
                                    : palette.textMuted,
                                fontWeight: unreadCount > 0
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                isTyping ? typingLabel : lastMessage,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens.caption.copyWith(
                                  color: isTyping
                                      ? palette.success
                                      : unreadCount > 0
                                      ? palette.textPrimary
                                      : palette.textSecondary,
                                  fontWeight: isTyping || unreadCount > 0
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (isMuted) ...<Widget>[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.volume_off_rounded,
                                size: 14,
                                color: palette.textMuted,
                              ),
                            ],
                            if (isPinned) ...<Widget>[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.push_pin_rounded,
                                size: 14,
                                color: palette.textMuted,
                              ),
                            ],
                            if (unreadCount > 0) ...<Widget>[
                              const SizedBox(width: 6),
                              Container(
                                constraints: const BoxConstraints(minWidth: 20),
                                height: 20,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  gradient: palette.primaryGradient,
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: tokens.navGlowShadows,
                                ),
                                child: Text(
                                  '$unreadCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
