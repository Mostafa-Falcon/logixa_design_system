import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_action_menu.dart';
import 'package:logixa_design_system/src/widgets/lx_avatar.dart';
import 'package:logixa_design_system/src/widgets/lx_badge.dart';
import 'package:logixa_design_system/src/widgets/lx_navigation_types.dart';
import 'package:logixa_design_system/src/widgets/lx_search_bar.dart';

/// Responsive top navigation bar for desktop, tablet, and mobile apps.
///
/// Supports clickable breadcrumbs, global quick search, theme switching,
/// notification bell with badge, custom trailing actions, user chip, and an
/// optional 3D avatar dropdown menu ([userMenuItems]).
class LxNavbar extends StatelessWidget implements PreferredSizeWidget {
  const LxNavbar({
    super.key,
    required this.title,
    this.breadcrumbs = const <LxBreadcrumbItem>[],
    this.leading,
    this.searchHint,
    this.searchController,
    this.onSearchChanged,
    this.actions = const <Widget>[],
    this.notificationCount = 0,
    this.onNotificationsTap,
    this.isDark,
    this.onThemeToggle,
    this.userLabel = '',
    this.userRole,
    this.userImageProvider,
    this.onUserTap,
    this.showAvatar = true,
    this.userMenuItems = const <LxActionMenuItem<String>>[],
    this.onUserMenuSelected,
    this.userMenuHeader,
    this.height = 68,
  });

  final String title;
  final List<LxBreadcrumbItem> breadcrumbs;
  final Widget? leading;
  final String? searchHint;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final List<Widget> actions;
  final int notificationCount;
  final VoidCallback? onNotificationsTap;
  final bool? isDark;
  final VoidCallback? onThemeToggle;
  final String userLabel;
  final String? userRole;
  final ImageProvider<Object>? userImageProvider;
  final VoidCallback? onUserTap;

  /// Hides the default trailing avatar when the host app provides its own
  /// account controls in a surrounding shell or sidebar.
  final bool showAvatar;

  /// Optional dropdown menu items anchored below the user avatar/chip.
  /// When empty, tapping the avatar/chip triggers [onUserTap] directly.
  final List<LxActionMenuItem<String>> userMenuItems;
  final ValueChanged<String>? onUserMenuSelected;
  final Widget? userMenuHeader;
  final double height;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isMobile = LxResponsive.isMobile(context);
    final isDesktop = LxResponsive.isDesktop(context);
    final hasUserDropdown =
        userMenuItems.isNotEmpty && onUserMenuSelected != null;

    final userSection = (userLabel.isNotEmpty || showAvatar)
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: palette.effectiveSurfaceSubtle,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (showAvatar)
                  LxAvatar(
                    name: userLabel.isEmpty ? 'User' : userLabel,
                    imageProvider: userImageProvider,
                    size: 32,
                    showOnlineDot: true,
                  ),
                if (userLabel.isNotEmpty && !isMobile) ...<Widget>[
                  if (showAvatar) const SizedBox(width: 8),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        userLabel,
                        style: tokens.caption.copyWith(
                          color: palette.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      if (userRole != null)
                        Text(
                          userRole!,
                          style: tokens.caption.copyWith(fontSize: 10),
                        ),
                    ],
                  ),
                ],
                if (hasUserDropdown) ...<Widget>[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: palette.textMuted,
                  ),
                ],
              ],
            ),
          )
        : null;

    final defaultMenuHeader = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: <Widget>[
          LxAvatar(
            name: userLabel.isEmpty ? 'User' : userLabel,
            imageProvider: userImageProvider,
            size: 36,
            showOnlineDot: true,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  userLabel.isEmpty ? 'الحساب الشخصي' : userLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.label.copyWith(fontSize: 13),
                ),
                if (userRole != null)
                  Text(
                    userRole!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.caption.copyWith(fontSize: 11),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24),
      decoration: BoxDecoration(
        color: palette.glassColor,
        border: Border(bottom: BorderSide(color: palette.border)),
        boxShadow: tokens.enable3D
            ? <BoxShadow>[
                BoxShadow(
                  color: palette.effectiveShadow.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : const <BoxShadow>[],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: 10),
            ],
            Expanded(
              child: breadcrumbs.isNotEmpty && !isMobile
                  ? _BreadcrumbTrail(items: breadcrumbs, tokens: tokens)
                  : Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.subheading,
                    ),
            ),
            if (onSearchChanged != null && isDesktop) ...<Widget>[
              LxSearchBar(
                hint: searchHint ?? 'بحث سريع...',
                controller: searchController,
                onChanged: onSearchChanged,
                width: 260,
              ),
              const SizedBox(width: 12),
            ],
            if (actions.isNotEmpty) ...<Widget>[
              Row(mainAxisSize: MainAxisSize.min, children: actions),
              const SizedBox(width: 8),
            ],
            if (onThemeToggle != null) ...<Widget>[
              _NavbarIconButton(
                icon: (isDark ?? palette.isDark)
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                tooltip: (isDark ?? palette.isDark)
                    ? 'الوضع الفاتح'
                    : 'الوضع الداكن',
                onTap: onThemeToggle!,
              ),
              const SizedBox(width: 8),
            ],
            if (onNotificationsTap != null) ...<Widget>[
              LxBadge(
                count: notificationCount,
                child: _NavbarIconButton(
                  icon: Icons.notifications_none_rounded,
                  tooltip: 'الإشعارات',
                  onTap: onNotificationsTap!,
                ),
              ),
              const SizedBox(width: 10),
            ],
            if (userSection != null)
              if (hasUserDropdown)
                LxActionMenu<String>(
                  menuWidth: 230,
                  tooltip: 'قائمة الحساب',
                  header: userMenuHeader ?? defaultMenuHeader,
                  items: userMenuItems,
                  onSelected: onUserMenuSelected!,
                  child: userSection,
                )
              else
                userSection,
          ],
        ),
      ),
    );
  }
}

class _BreadcrumbTrail extends StatelessWidget {
  const _BreadcrumbTrail({required this.items, required this.tokens});

  final List<LxBreadcrumbItem> items;
  final LxTokens tokens;

  @override
  Widget build(BuildContext context) {
    final palette = tokens.palette;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: <Widget>[
        for (var i = 0; i < items.length; i++) ...<Widget>[
          InkWell(
            onTap: items[i].onTap,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (items[i].icon != null) ...<Widget>[
                    Icon(
                      items[i].icon,
                      size: 15,
                      color: i == items.length - 1
                          ? palette.primary
                          : palette.textMuted,
                    ),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    items[i].label,
                    style: i == items.length - 1
                        ? tokens.subheading
                        : tokens.caption.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          if (i < items.length - 1)
            Icon(
              Icons.chevron_left_rounded,
              size: 16,
              color: palette.textMuted,
            ),
        ],
      ],
    );
  }
}

class _NavbarIconButton extends StatefulWidget {
  const _NavbarIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  State<_NavbarIconButton> createState() => _NavbarIconButtonState();
}

class _NavbarIconButtonState extends State<_NavbarIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: context.lxMotionDuration(tokens.motionDuration),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _hovered
                  ? palette.primary.withValues(alpha: 0.1)
                  : palette.effectiveSurfaceSubtle,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: _hovered
                    ? palette.primary.withValues(alpha: 0.35)
                    : palette.border,
              ),
            ),
            child: Icon(
              widget.icon,
              size: 19,
              color: _hovered ? palette.primary : palette.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
