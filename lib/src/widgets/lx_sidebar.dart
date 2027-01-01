import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_avatar.dart';
import 'package:logixa_design_system/src/widgets/lx_brand_mark.dart';
import 'package:logixa_design_system/src/widgets/lx_navigation_types.dart';

/// Visual surface style for [LxSidebar].
enum LxSidebarStyle {
  /// Rich brand gradient sidebar with luminous active pill.
  brandDark,

  /// Elevated 3D card-like sidebar matching the active light/dark surface.
  surface3D,

  /// Card-grouped accordion navigation with tinted group icon wells, vertical
  /// guide lines, expand-all/collapse-all controls, and soft active pills.
  accordionCards,
}

/// Professional dynamic sidebar with collapsible rail mode, fixed/pinned mode,
/// hover-peek expansion, accordion card groups, nested sub-menus, search
/// filter, badges, user profile card, and 3D active pills.
class LxSidebar extends StatefulWidget {
  const LxSidebar({
    super.key,
    required this.activeRoute,
    required this.entries,
    required this.groups,
    required this.onNavigate,
    this.brandTitle = '',
    this.brandSubtitle = '',
    this.logoAsset = '',
    this.brandWidget,
    this.headerSlot,
    this.footerSlot,
    this.collapsed = false,
    this.collapsible = true,
    this.pinned = true,
    this.expandOnHover = false,
    this.onToggleCollapse,
    this.onTogglePin,
    this.searchable = false,
    this.searchHint = 'بحث سريع في القوائم...',
    this.style = LxSidebarStyle.brandDark,
    this.groupIcons = const <String, IconData>{},
    this.expandedWidth = 264,
    this.collapsedWidth = 82,
    this.userName = '',
    this.userRole,
    this.onUserTap,
    this.onLogout,
    this.logoutLabel = 'تسجيل الخروج',
  });

  final String activeRoute;
  final List<LxNavEntry> entries;
  final List<String> groups;
  final ValueChanged<String> onNavigate;
  final String brandTitle;
  final String brandSubtitle;
  final String logoAsset;
  final Widget? brandWidget;
  final Widget? headerSlot;
  final Widget? footerSlot;
  final bool collapsed;
  final bool collapsible;
  final bool pinned;
  final bool expandOnHover;
  final VoidCallback? onToggleCollapse;
  final VoidCallback? onTogglePin;
  final bool searchable;
  final String searchHint;
  final LxSidebarStyle style;
  final Map<String, IconData> groupIcons;
  final double expandedWidth;
  final double collapsedWidth;
  final String userName;
  final String? userRole;
  final VoidCallback? onUserTap;
  final VoidCallback? onLogout;
  final String logoutLabel;

  @override
  State<LxSidebar> createState() => _LxSidebarState();
}

class _LxSidebarState extends State<LxSidebar> {
  String _query = '';
  bool _hoverPeeking = false;
  final Set<String> _expandedSubmenus = <String>{};
  late Set<String> _openAccordionGroups;

  @override
  void initState() {
    super.initState();
    _openAccordionGroups = widget.groups.toSet();
  }

  @override
  void didUpdateWidget(covariant LxSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.groups != widget.groups) {
      _openAccordionGroups.addAll(widget.groups);
    }
  }

  bool _isRouteActive(LxNavEntry entry) {
    // Shared route matcher: ignores query strings/trailing slashes, matches
    // nested segments (/orders/123 under /orders) but not sibling prefixes
    // (/products-old is not under /products), and treats a root entry as a
    // parent of every route.
    return lxRouteMatches(entry.route, widget.activeRoute) ||
        entry.children.any(_isRouteActive);
  }

  void _toggleAllAccordions() {
    setState(() {
      if (_openAccordionGroups.length >= widget.groups.length) {
        _openAccordionGroups.clear();
      } else {
        _openAccordionGroups = widget.groups.toSet();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isBrandDark = widget.style == LxSidebarStyle.brandDark;
    final isAccordion = widget.style == LxSidebarStyle.accordionCards;
    final effectivelyCollapsed =
        widget.collapsed && !(widget.expandOnHover && _hoverPeeking);
    final width = effectivelyCollapsed
        ? widget.collapsedWidth
        : widget.expandedWidth;

    final primaryTextColor = isBrandDark ? Colors.white : palette.textPrimary;
    final mutedTextColor = isBrandDark ? Colors.white60 : palette.textMuted;
    final dividerColor = isBrandDark
        ? Colors.white.withValues(alpha: 0.12)
        : palette.border;

    final normalizedQuery = _query.trim().toLowerCase();
    final filteredEntries = normalizedQuery.isEmpty
        ? widget.entries
        : widget.entries.where((LxNavEntry entry) {
            final matchesSelf = entry.label.toLowerCase().contains(
              normalizedQuery,
            );
            final matchesChild = entry.children.any(
              (LxNavEntry c) => c.label.toLowerCase().contains(normalizedQuery),
            );
            return matchesSelf || matchesChild;
          }).toList();

    final effectiveGroups = widget.groups.isEmpty
        ? const <String>['']
        : widget.groups;

    final sidebarContainer = MouseRegion(
      onEnter: widget.expandOnHover && widget.collapsed
          ? (_) => setState(() => _hoverPeeking = true)
          : null,
      onExit: widget.expandOnHover
          ? (_) => setState(() => _hoverPeeking = false)
          : null,
      child: AnimatedContainer(
        duration: context.lxMotionDuration(tokens.motionDuration),
        curve: tokens.motionCurve,
        width: width,
        decoration: BoxDecoration(
          gradient: isBrandDark
              ? palette.sidebarGradient
              : isAccordion
              ? null
              : palette.cardGradient,
          color: isAccordion ? palette.effectiveSurfaceSubtle : null,
          border: Border(
            left: tokens.textDirection == TextDirection.rtl
                ? BorderSide(color: dividerColor)
                : BorderSide.none,
            right: tokens.textDirection == TextDirection.ltr
                ? BorderSide(color: dividerColor)
                : BorderSide.none,
          ),
          boxShadow: tokens.enable3D
              ? tokens.windowShadows
              : const <BoxShadow>[],
        ),
        child: ClipRect(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              // Wait until the animated sidebar width has enough room for the
              // expanded row layout before switching away from the icon rail,
              // preventing transient RenderFlex overflows during expand/collapse.
              final renderCollapsed =
                  effectivelyCollapsed || constraints.maxWidth < 190;
              return Column(
                children: <Widget>[
                  _SidebarHeader(
                    widget: widget,
                    tokens: tokens,
                    isCollapsed: renderCollapsed,
                    isBrandDark: isBrandDark,
                    isAccordion: isAccordion,
                    allAccordionsOpen:
                        _openAccordionGroups.length >= effectiveGroups.length,
                    onToggleAllAccordions: _toggleAllAccordions,
                    primaryTextColor: primaryTextColor,
                  ),
                  if (widget.headerSlot != null && !renderCollapsed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                      child: widget.headerSlot,
                    ),
                  if (widget.searchable && !renderCollapsed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: isBrandDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : palette.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isBrandDark
                                ? Colors.white.withValues(alpha: 0.14)
                                : palette.border,
                          ),
                          boxShadow: !isBrandDark && tokens.enable3D
                              ? tokens.pressedShadows
                              : null,
                        ),
                        child: TextField(
                          onChanged: (String v) => setState(() => _query = v),
                          style: tokens.body.copyWith(
                            color: primaryTextColor,
                            fontSize: 12.5,
                          ),
                          decoration: InputDecoration(
                            hintText: widget.searchHint,
                            hintStyle: tokens.caption.copyWith(
                              color: mutedTextColor,
                              fontSize: 11.5,
                            ),
                            prefixIcon: ExcludeSemantics(
                              child: Icon(
                                Icons.search_rounded,
                                size: 16,
                                color: mutedTextColor,
                              ),
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (!isAccordion)
                    Divider(
                      color: dividerColor,
                      height: 1,
                      indent: 14,
                      endIndent: 14,
                    ),
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        10,
                        isAccordion ? 4 : 8,
                        10,
                        10,
                      ),
                      itemCount: effectiveGroups.length,
                      itemBuilder: (BuildContext context, int index) {
                        final group = effectiveGroups[index];
                        final items = filteredEntries
                            .where((LxNavEntry item) => item.group == group)
                            .toList();
                        if (items.isEmpty) return const SizedBox.shrink();

                        if (isAccordion &&
                            !renderCollapsed &&
                            group.isNotEmpty) {
                          final groupHasActive = items.any(_isRouteActive);
                          final isGroupOpen =
                              _openAccordionGroups.contains(group) ||
                              normalizedQuery.isNotEmpty;
                          final groupIcon =
                              widget.groupIcons[group] ??
                              items.first.groupIcon ??
                              items.first.icon;

                          return _AccordionGroupCard(
                            title: group,
                            icon: groupIcon,
                            isOpen: isGroupOpen,
                            hasActiveChild: groupHasActive,
                            tokens: tokens,
                            onToggle: () => setState(() {
                              if (_openAccordionGroups.contains(group)) {
                                _openAccordionGroups.remove(group);
                              } else {
                                _openAccordionGroups.add(group);
                              }
                            }),
                            children: <Widget>[
                              for (final item in items)
                                _SidebarNavTile(
                                  entry: item,
                                  active: _isRouteActive(item),
                                  collapsed: false,
                                  isBrandDark: false,
                                  accordionStyle: true,
                                  tokens: tokens,
                                  onTap: () => widget.onNavigate(item.route),
                                ),
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: renderCollapsed
                              ? CrossAxisAlignment.center
                              : CrossAxisAlignment.start,
                          children: <Widget>[
                            if (group.isNotEmpty && !renderCollapsed)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  10,
                                  7,
                                  10,
                                  3,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Text(
                                      group,
                                      style: tokens.caption.copyWith(
                                        color: isBrandDark
                                            ? palette.accent.withValues(
                                                alpha: 0.78,
                                              )
                                            : mutedTextColor,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Divider(
                                        color: dividerColor.withValues(
                                          alpha: 0.6,
                                        ),
                                        height: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else if (index > 0 && renderCollapsed)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Divider(
                                  color: dividerColor,
                                  indent: 14,
                                  endIndent: 14,
                                ),
                              ),
                            for (final item in items) ...<Widget>[
                              _SidebarNavTile(
                                entry: item,
                                active: _isRouteActive(item),
                                collapsed: renderCollapsed,
                                isBrandDark: isBrandDark,
                                expandedSubmenu:
                                    _expandedSubmenus.contains(item.route) ||
                                    item.children.any(_isRouteActive),
                                tokens: tokens,
                                onTap: () {
                                  if (item.children.isNotEmpty &&
                                      !renderCollapsed) {
                                    setState(() {
                                      if (_expandedSubmenus.contains(
                                        item.route,
                                      )) {
                                        _expandedSubmenus.remove(item.route);
                                      } else {
                                        _expandedSubmenus.add(item.route);
                                      }
                                    });
                                  } else {
                                    widget.onNavigate(item.route);
                                  }
                                },
                              ),
                              if (item.children.isNotEmpty &&
                                  !renderCollapsed &&
                                  (_expandedSubmenus.contains(item.route) ||
                                      item.children.any(_isRouteActive) ||
                                      normalizedQuery.isNotEmpty))
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 18,
                                    top: 2,
                                    bottom: 4,
                                  ),
                                  child: Column(
                                    children: <Widget>[
                                      for (final child in item.children)
                                        _SidebarNavTile(
                                          entry: child,
                                          active: _isRouteActive(child),
                                          collapsed: false,
                                          isBrandDark: isBrandDark,
                                          compactChild: true,
                                          tokens: tokens,
                                          onTap: () =>
                                              widget.onNavigate(child.route),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  if (widget.footerSlot != null && !renderCollapsed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                      child: widget.footerSlot,
                    ),
                  if (widget.userName.isNotEmpty && !renderCollapsed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                      // Profile card: one button whose name combines user and role.
                      child: Semantics(
                        button: widget.onUserTap != null,
                        label: widget.userRole != null
                            ? '${widget.userName}, ${widget.userRole}'
                            : widget.userName,
                        child: ExcludeSemantics(
                          child: InkWell(
                            onTap: widget.onUserTap,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isBrandDark
                                    ? Colors.white.withValues(alpha: 0.08)
                                    : palette.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: dividerColor),
                                boxShadow: !isBrandDark && tokens.enable3D
                                    ? tokens.cardShadows
                                    : null,
                              ),
                              child: Row(
                                children: <Widget>[
                                  LxAvatar(
                                    name: widget.userName,
                                    size: 38,
                                    showOnlineDot: true,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          widget.userName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: tokens.label.copyWith(
                                            color: primaryTextColor,
                                            fontSize: 13,
                                          ),
                                        ),
                                        if (widget.userRole != null)
                                          Text(
                                            widget.userRole!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: tokens.caption.copyWith(
                                              color: mutedTextColor,
                                              fontSize: 11,
                                            ),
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
                    ),
                  if (widget.onLogout != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
                      child: Tooltip(
                        message: renderCollapsed ? widget.logoutLabel : '',
                        child: SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: OutlinedButton(
                            onPressed: widget.onLogout,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: isAccordion
                                  ? palette.danger.withValues(alpha: 0.06)
                                  : null,
                              foregroundColor: isAccordion
                                  ? palette.danger
                                  : primaryTextColor,
                              padding: EdgeInsets.symmetric(
                                horizontal: renderCollapsed ? 0 : 12,
                              ),
                              side: BorderSide(
                                color: isAccordion
                                    ? palette.danger.withValues(alpha: 0.28)
                                    : dividerColor,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: renderCollapsed
                                ? Icon(
                                    Icons.logout_rounded,
                                    size: 18,
                                    color: isAccordion
                                        ? palette.danger
                                        : primaryTextColor,
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Icon(
                                        Icons.logout_rounded,
                                        size: 17,
                                        color: isAccordion
                                            ? palette.danger
                                            : primaryTextColor,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        widget.logoutLabel,
                                        style: tokens.label.copyWith(
                                          color: isAccordion
                                              ? palette.danger
                                              : primaryTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );

    return sidebarContainer;
  }
}

class _SidebarHeader extends StatelessWidget {
  const _SidebarHeader({
    required this.widget,
    required this.tokens,
    required this.isCollapsed,
    required this.isBrandDark,
    required this.isAccordion,
    required this.allAccordionsOpen,
    required this.onToggleAllAccordions,
    required this.primaryTextColor,
  });

  final LxSidebar widget;
  final LxTokens tokens;
  final bool isCollapsed;
  final bool isBrandDark;
  final bool isAccordion;
  final bool allAccordionsOpen;
  final VoidCallback onToggleAllAccordions;
  final Color primaryTextColor;

  @override
  Widget build(BuildContext context) {
    final palette = tokens.palette;
    final logo =
        widget.brandWidget ??
        LxBrandMark(
          assetName: widget.logoAsset,
          size: isCollapsed
              ? 42
              : isAccordion
              ? 44
              : 74,
          animatedSweep: !isCollapsed && !isAccordion,
        );

    if (isAccordion && !isCollapsed) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            gradient: palette.cardGradient,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.border),
            boxShadow: tokens.cardShadows,
          ),
          child: Row(
            children: <Widget>[
              logo,
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (widget.brandTitle.isNotEmpty)
                      Text(
                        widget.brandTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.label.copyWith(fontSize: 14),
                      ),
                    if (widget.brandSubtitle.isNotEmpty)
                      Text(
                        widget.brandSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.caption.copyWith(
                          color: palette.primary,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              _HeaderIconPill(
                icon: allAccordionsOpen
                    ? Icons.keyboard_double_arrow_up_rounded
                    : Icons.keyboard_double_arrow_down_rounded,
                tooltip: allAccordionsOpen
                    ? 'طي كل المجموعات'
                    : 'فتح كل المجموعات',
                onTap: onToggleAllAccordions,
              ),
              if (widget.collapsible &&
                  widget.onToggleCollapse != null) ...<Widget>[
                const SizedBox(width: 4),
                _HeaderIconPill(
                  icon: Icons.keyboard_double_arrow_right_rounded,
                  tooltip: 'طي القائمة',
                  onTap: widget.onToggleCollapse!,
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        12,
        isCollapsed ? 12 : 12,
        12,
        isCollapsed ? 10 : 10,
      ),
      child: isCollapsed
          ? Column(
              children: <Widget>[
                if (widget.collapsible && widget.onToggleCollapse != null)
                  _HeaderIconPill(
                    icon: Icons.menu_open_rounded,
                    tooltip: 'توسيع القائمة',
                    dark: isBrandDark,
                    onTap: widget.onToggleCollapse!,
                  ),
                const SizedBox(height: 10),
                logo,
              ],
            )
          : Row(
              children: <Widget>[
                logo,
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (widget.brandTitle.isNotEmpty)
                        Text(
                          widget.brandTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tokens.heading.copyWith(
                            color: primaryTextColor,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      if (widget.brandSubtitle.isNotEmpty)
                        Text(
                          widget.brandSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tokens.caption.copyWith(
                            fontSize: 10.5,
                            color: isBrandDark
                                ? palette.accent.withValues(alpha: 0.9)
                                : palette.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                if (widget.onTogglePin != null) ...<Widget>[
                  const SizedBox(width: 4),
                  _HeaderIconPill(
                    icon: widget.pinned
                        ? Icons.push_pin_rounded
                        : Icons.push_pin_outlined,
                    tooltip: widget.pinned ? 'إلغاء التثبيت' : 'تثبيت القائمة',
                    dark: isBrandDark,
                    onTap: widget.onTogglePin!,
                  ),
                ],
                if (widget.collapsible &&
                    widget.onToggleCollapse != null) ...<Widget>[
                  const SizedBox(width: 4),
                  _HeaderIconPill(
                    icon: Icons.keyboard_double_arrow_right_rounded,
                    tooltip: 'طي القائمة',
                    dark: isBrandDark,
                    onTap: widget.onToggleCollapse!,
                  ),
                ],
              ],
            ),
    );
  }
}

class _HeaderIconPill extends StatelessWidget {
  const _HeaderIconPill({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.dark = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final palette = LxTokens.of(context).palette;
    // The icon pill only shows a glyph; its tooltip is the accessible name.
    return Semantics(
      button: true,
      label: tooltip,
      child: ExcludeSemantics(
        child: Tooltip(
          message: tooltip,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: dark
                    ? Colors.white.withValues(alpha: 0.09)
                    : palette.effectiveSurfaceSubtle,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: dark
                      ? Colors.white.withValues(alpha: 0.14)
                      : palette.border,
                ),
              ),
              child: Icon(
                icon,
                size: 16,
                color: dark
                    ? Colors.white.withValues(alpha: 0.88)
                    : palette.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccordionGroupCard extends StatelessWidget {
  const _AccordionGroupCard({
    required this.title,
    required this.icon,
    required this.isOpen,
    required this.hasActiveChild,
    required this.tokens,
    required this.onToggle,
    required this.children,
  });

  final String title;
  final IconData icon;
  final bool isOpen;
  final bool hasActiveChild;
  final LxTokens tokens;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = tokens.palette;
    return AnimatedContainer(
      duration: context.lxMotionDuration(tokens.motionDuration),
      curve: tokens.motionCurve,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        gradient: palette.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasActiveChild
              ? palette.primary.withValues(alpha: 0.35)
              : palette.border,
        ),
        boxShadow: tokens.cardShadows,
      ),
      child: Column(
        children: <Widget>[
          Semantics(
            button: true,
            expanded: isOpen,
            label: title,
            child: ExcludeSemantics(
              child: InkWell(
                onTap: onToggle,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: hasActiveChild
                              ? palette.primary.withValues(alpha: 0.14)
                              : palette.effectiveSurfaceSubtle,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: hasActiveChild
                                ? palette.primary.withValues(alpha: 0.25)
                                : palette.border,
                          ),
                        ),
                        child: Icon(
                          icon,
                          size: 16,
                          color: hasActiveChild
                              ? palette.primary
                              : palette.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tokens.label.copyWith(
                            fontSize: 13,
                            color: hasActiveChild
                                ? palette.primary
                                : palette.textPrimary,
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: isOpen ? 0.5 : 0,
                        duration: context.lxMotionDuration(
                          tokens.motionDuration,
                        ),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: palette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      width: 2,
                      margin: const EdgeInsetsDirectional.only(
                        start: 14,
                        end: 8,
                        top: 4,
                        bottom: 4,
                      ),
                      decoration: BoxDecoration(
                        color: hasActiveChild
                            ? palette.primary.withValues(alpha: 0.45)
                            : palette.border,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    Expanded(child: Column(children: children)),
                  ],
                ),
              ),
            ),
            crossFadeState: isOpen
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: context.lxMotionDuration(tokens.motionDuration),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  const _SidebarNavTile({
    required this.entry,
    required this.active,
    required this.collapsed,
    required this.isBrandDark,
    required this.tokens,
    required this.onTap,
    this.expandedSubmenu = false,
    this.compactChild = false,
    this.accordionStyle = false,
  });

  final LxNavEntry entry;
  final bool active;
  final bool collapsed;
  final bool isBrandDark;
  final LxTokens tokens;
  final VoidCallback onTap;
  final bool expandedSubmenu;
  final bool compactChild;
  final bool accordionStyle;

  @override
  State<_SidebarNavTile> createState() => _SidebarNavTileState();
}

class _SidebarNavTileState extends State<_SidebarNavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = widget.tokens.palette;
    final selected = widget.active;
    final hasChildren = widget.entry.children.isNotEmpty;

    final hoverColor = widget.isBrandDark
        ? Colors.white.withValues(alpha: 0.09)
        : palette.primary.withValues(alpha: 0.07);

    final iconColor = widget.accordionStyle
        ? (selected ? palette.primary : palette.textSecondary)
        : selected
        ? Colors.white
        : widget.isBrandDark
        ? palette.accent.withValues(alpha: _hovered ? 1 : 0.88)
        : (_hovered ? palette.primary : palette.textSecondary);

    final textColor = widget.accordionStyle
        ? (selected ? palette.primary : palette.textPrimary)
        : selected
        ? Colors.white
        : widget.isBrandDark
        ? Colors.white.withValues(alpha: _hovered ? 1.0 : 0.90)
        : (_hovered ? palette.textPrimary : palette.textSecondary);

    final Decoration decoration = widget.accordionStyle
        ? BoxDecoration(
            color: selected
                ? palette.primary.withValues(alpha: 0.1)
                : (_hovered ? hoverColor : Colors.transparent),
            borderRadius: BorderRadius.circular(11),
            border: selected
                ? Border.all(color: palette.primary.withValues(alpha: 0.28))
                : null,
          )
        : BoxDecoration(
            gradient: selected ? palette.primaryGradient : null,
            color: !selected && _hovered ? hoverColor : null,
            borderRadius: BorderRadius.circular(11),
            border: selected && widget.tokens.enable3D
                ? Border.all(color: Colors.white.withValues(alpha: 0.28))
                : null,
            boxShadow: selected ? widget.tokens.navGlowShadows : null,
          );

    final tile = MouseRegion(
      key: ValueKey<String>('lx_nav_${widget.entry.route}'),
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: context.lxMotionDuration(widget.tokens.motionDuration),
          curve: widget.tokens.motionCurve,
          height: widget.compactChild ? 34 : 37,
          padding: EdgeInsets.symmetric(horizontal: widget.collapsed ? 0 : 10),
          decoration: decoration,
          child: widget.collapsed
              ? Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Icon(
                        selected
                            ? (widget.entry.activeIcon ?? widget.entry.icon)
                            : widget.entry.icon,
                        size: 20,
                        color: iconColor,
                      ),
                      if (widget.entry.badge != null)
                        Positioned(
                          top: -4,
                          right: -6,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: palette.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                )
              : Row(
                  children: <Widget>[
                    if (widget.accordionStyle && selected) ...<Widget>[
                      Container(
                        width: 3,
                        height: 18,
                        decoration: BoxDecoration(
                          color: palette.primary,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Icon(
                      selected
                          ? (widget.entry.activeIcon ?? widget.entry.icon)
                          : widget.entry.icon,
                      size: widget.compactChild ? 16 : 18,
                      color: iconColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.entry.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: widget.tokens.onDark.copyWith(
                          fontSize: widget.compactChild ? 12.5 : 13.5,
                          color: textColor,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (widget.entry.badge != null) ...<Widget>[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: widget.accordionStyle
                              ? palette.primary.withValues(alpha: 0.14)
                              : selected
                              ? Colors.white.withValues(alpha: 0.22)
                              : palette.accent.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          widget.entry.badge!,
                          style: widget.tokens.caption.copyWith(
                            color: widget.accordionStyle
                                ? palette.primary
                                : selected
                                ? Colors.white
                                : palette.accent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    if (hasChildren) ...<Widget>[
                      const SizedBox(width: 4),
                      AnimatedRotation(
                        turns: widget.expandedSubmenu ? 0.5 : 0,
                        duration: context.lxMotionDuration(
                          widget.tokens.motionDuration,
                        ),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: textColor.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );

    // Navigation item: a selectable button whose accessible name is the
    // entry label; fold in the badge count and submenu state so assistive
    // tech does not read the badge digits or chevron in isolation.
    final semanticLabel = widget.entry.badge != null
        ? '${widget.entry.label}, ${widget.entry.badge}'
        : widget.entry.label;

    return Semantics(
      button: true,
      selected: selected,
      expanded: hasChildren ? widget.expandedSubmenu : null,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 1.5),
          child: widget.collapsed
              ? Tooltip(
                  message: widget.entry.tooltip ?? widget.entry.label,
                  child: tile,
                )
              : tile,
        ),
      ),
    );
  }
}
