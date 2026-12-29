import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_badge.dart';
import 'package:logixa_design_system/src/widgets/lx_empty_state.dart';
import 'package:logixa_design_system/src/widgets/lx_popover.dart';

/// Notification model for [LxNotificationMenu].
@immutable
class LxNotificationItem {
  const LxNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.unread = true,
    this.icon = Icons.notifications_rounded,
    this.color,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final bool unread;
  final IconData icon;
  final Color? color;
}

/// Interactive 3D notification bell + floating inbox popover anchored cleanly
/// below the bell with unread counter, mark-all-read action, and item taps.
class LxNotificationMenu extends StatelessWidget {
  const LxNotificationMenu({
    super.key,
    required this.items,
    this.onItemTap,
    this.onMarkAllRead,
    this.headerTitle = 'الإشعارات',
    this.markAllLabel = 'تحديد الكل كمقروء',
    this.emptyTitle = 'لا توجد إشعارات جديدة',
  });

  final List<LxNotificationItem> items;
  final ValueChanged<LxNotificationItem>? onItemTap;
  final VoidCallback? onMarkAllRead;
  final String headerTitle;
  final String markAllLabel;
  final String emptyTitle;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final unreadCount = items.where((LxNotificationItem e) => e.unread).length;

    return LxPopover(
      width: 340,
      maxHeight: 380,
      triggerBuilder: (BuildContext _, bool isOpen, VoidCallback toggle) {
        return Tooltip(
          message: headerTitle,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: toggle,
              child: LxBadge(
                count: unreadCount,
                child: AnimatedContainer(
                  duration: context.lxMotionDuration(tokens.motionDuration),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isOpen
                        ? palette.primary.withValues(alpha: 0.1)
                        : palette.effectiveSurfaceSubtle,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: isOpen
                          ? palette.primary.withValues(alpha: 0.4)
                          : palette.border,
                    ),
                  ),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    size: 19,
                    color: isOpen ? palette.primary : palette.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      contentBuilder: (BuildContext _, VoidCallback close) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(headerTitle, style: tokens.subheading)),
                  if (unreadCount > 0 && onMarkAllRead != null)
                    TextButton(
                      onPressed: () {
                        close();
                        onMarkAllRead!();
                      },
                      child: Text(
                        markAllLabel,
                        style: tokens.caption.copyWith(
                          color: palette.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Divider(color: palette.border, height: 1),
            if (items.isEmpty)
              Center(
                child: LxEmptyState(
                  title: emptyTitle,
                  icon: Icons.notifications_off_outlined,
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  padding: const EdgeInsets.all(6),
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => Divider(
                    color: palette.border.withValues(alpha: 0.5),
                    height: 1,
                  ),
                  itemBuilder: (BuildContext _, int index) {
                    final item = items[index];
                    final accent = item.color ?? palette.primary;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        close();
                        onItemTap?.call(item);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: item.unread
                              ? palette.primary.withValues(alpha: 0.04)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(item.icon, size: 17, color: accent),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: tokens.label.copyWith(
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      if (item.unread)
                                        Container(
                                          width: 7,
                                          height: 7,
                                          decoration: BoxDecoration(
                                            color: palette.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.body,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: tokens.caption,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.time,
                                    style: tokens.caption.copyWith(
                                      fontSize: 10.5,
                                    ),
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
          ],
        );
      },
    );
  }
}
