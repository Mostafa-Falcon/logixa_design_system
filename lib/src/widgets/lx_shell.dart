import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_action_menu.dart';
import 'package:logixa_design_system/src/widgets/lx_bottom_nav_bar.dart';
import 'package:logixa_design_system/src/widgets/lx_navbar.dart';
import 'package:logixa_design_system/src/widgets/lx_navigation_types.dart';
import 'package:logixa_design_system/src/widgets/lx_sidebar.dart';

export 'package:logixa_design_system/src/widgets/lx_navigation_types.dart';

/// Adaptive cross-platform application shell for desktop, tablet, and mobile:
/// optional desktop window bar, dynamic collapsible/pinned/hover-peek
/// [LxSidebar], top [LxNavbar], responsive mobile [Drawer] / [LxBottomNavBar],
/// and padded content area.
class LxShell extends StatefulWidget {
  const LxShell({
    super.key,
    required this.child,
    required this.location,
    required this.entries,
    required this.groups,
    required this.brandTitle,
    required this.brandSubtitle,
    required this.onNavigate,
    this.logoAsset = '',
    this.brandWidget,
    this.windowBar,
    this.showWindowBarOnMobile = false,
    this.onLogout,
    this.logoutLabel = 'تسجيل الخروج',
    this.userLabel = '',
    this.userRole,
    this.userImageProvider,
    this.onUserTap,
    this.showNavbarAvatar = true,
    this.showSidebarUserCard = true,
    this.userMenuItems = const <LxActionMenuItem<String>>[],
    this.onUserMenuSelected,
    this.userMenuHeader,
    this.contentPadding,
    this.scrollable = true,
    this.collapsibleSidebar = true,
    this.initialSidebarCollapsed = false,
    this.initialSidebarPinned = true,
    this.expandSidebarOnHover = true,
    this.searchableSidebar = false,
    this.sidebarStyle = LxSidebarStyle.brandDark,
    this.groupIcons = const <String, IconData>{},
    this.sidebarHeaderSlot,
    this.sidebarFooterSlot,
    this.navbarActions = const <Widget>[],
    this.searchHint,
    this.onSearchChanged,
    this.notificationCount = 0,
    this.onNotificationsTap,
    this.isDark,
    this.onThemeToggle,
    this.useBottomNavOnMobile = false,
    this.bottomNavStyle = LxBottomNavStyle.floating3D,
    this.floatingActionButton,
  });

  final Widget child;
  final String location;
  final List<LxNavEntry> entries;
  final List<String> groups;
  final String brandTitle;
  final String brandSubtitle;
  final String logoAsset;
  final Widget? brandWidget;
  final Widget? windowBar;
  final bool showWindowBarOnMobile;
  final ValueChanged<String> onNavigate;
  final VoidCallback? onLogout;
  final String logoutLabel;
  final String userLabel;
  final String? userRole;
  final ImageProvider<Object>? userImageProvider;
  final VoidCallback? onUserTap;
  final bool showNavbarAvatar;
  final bool showSidebarUserCard;
  final List<LxActionMenuItem<String>> userMenuItems;
  final ValueChanged<String>? onUserMenuSelected;
  final Widget? userMenuHeader;
  final EdgeInsetsGeometry? contentPadding;
  final bool scrollable;
  final bool collapsibleSidebar;
  final bool initialSidebarCollapsed;
  final bool initialSidebarPinned;
  final bool expandSidebarOnHover;
  final bool searchableSidebar;
  final LxSidebarStyle sidebarStyle;
  final Map<String, IconData> groupIcons;
  final Widget? sidebarHeaderSlot;
  final Widget? sidebarFooterSlot;
  final List<Widget> navbarActions;
  final String? searchHint;
  final ValueChanged<String>? onSearchChanged;
  final int notificationCount;
  final VoidCallback? onNotificationsTap;
  final bool? isDark;
  final VoidCallback? onThemeToggle;
  final bool useBottomNavOnMobile;
  final LxBottomNavStyle bottomNavStyle;
  final Widget? floatingActionButton;

  @override
  State<LxShell> createState() => _LxShellState();
}

class _LxShellState extends State<LxShell> {
  late bool _sidebarCollapsed;
  late bool _sidebarPinned;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _sidebarCollapsed = widget.initialSidebarCollapsed;
    _sidebarPinned = widget.initialSidebarPinned;
  }

  @override
  void didUpdateWidget(covariant LxShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The shell keeps its own sidebar state after creation, but an explicit
    // change to the initial* props from the parent (e.g. restoring a saved
    // workspace layout) is applied so the prop is not silently ignored.
    if (oldWidget.initialSidebarCollapsed != widget.initialSidebarCollapsed) {
      _sidebarCollapsed = widget.initialSidebarCollapsed;
    }
    if (oldWidget.initialSidebarPinned != widget.initialSidebarPinned) {
      _sidebarPinned = widget.initialSidebarPinned;
    }
  }

  List<LxNavEntry> _flattenEntries(List<LxNavEntry> source) {
    final result = <LxNavEntry>[];
    for (final entry in source) {
      result.add(entry);
      if (entry.children.isNotEmpty) {
        result.addAll(_flattenEntries(entry.children));
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final device = LxResponsive.of(context);
    final isMobile = device == LxDeviceType.mobile;
    final isCompact =
        device == LxDeviceType.mobile || device == LxDeviceType.tablet;
    final activeRoute = normalizeLxRoute(widget.location);

    final flatEntries = _flattenEntries(widget.entries);
    // Prefer the deepest matching route so nested entries (/orders/123)
    // win over their parent (/orders), and use the entry label.
    final matchedEntry = matchLxRouteEntry(flatEntries, activeRoute);
    final activeTitle = matchedEntry?.label ?? widget.brandTitle;

    final breadcrumbs = <LxBreadcrumbItem>[
      LxBreadcrumbItem(
        label: widget.brandTitle,
        icon: Icons.home_rounded,
        onTap: widget.entries.isNotEmpty
            ? () => widget.onNavigate(widget.entries.first.route)
            : null,
      ),
      if (activeTitle != widget.brandTitle)
        LxBreadcrumbItem(label: activeTitle),
    ];

    final mobileBottomEntries = <LxNavEntry>[
      for (final entry in flatEntries)
        if (entry.showInBottomNav) entry,
    ];
    final effectiveBottomEntries = mobileBottomEntries.isNotEmpty
        ? mobileBottomEntries.take(5).toList()
        : widget.entries.take(4).toList();
    final showBottomNav =
        isMobile &&
        widget.useBottomNavOnMobile &&
        effectiveBottomEntries.isNotEmpty;

    final effectivePadding =
        widget.contentPadding ??
        EdgeInsets.fromLTRB(
          isMobile ? 16 : 28,
          isMobile ? 16 : 22,
          isMobile ? 16 : 28,
          isMobile ? 20 : 28,
        );

    final bodyContent = Padding(
      padding: effectivePadding,
      child: widget.scrollable
          ? SingleChildScrollView(child: widget.child)
          : widget.child,
    );

    final showTabletRail = device == LxDeviceType.tablet;

    final shellBody = Scaffold(
      key: _scaffoldKey,
      backgroundColor: palette.background,
      drawer: isCompact
          ? Drawer(
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: LxSidebar(
                activeRoute: activeRoute,
                entries: widget.entries,
                groups: widget.groups,
                groupIcons: widget.groupIcons,
                brandTitle: widget.brandTitle,
                brandSubtitle: widget.brandSubtitle,
                logoAsset: widget.logoAsset,
                brandWidget: widget.brandWidget,
                headerSlot: widget.sidebarHeaderSlot,
                footerSlot: widget.sidebarFooterSlot,
                collapsible: false,
                searchable: widget.searchableSidebar,
                style: widget.sidebarStyle,
                userName: widget.userLabel,
                userRole: widget.userRole,
                onUserTap: widget.onUserTap,
                onLogout: widget.onLogout,
                logoutLabel: widget.logoutLabel,
                onNavigate: (String route) {
                  Navigator.of(context).pop();
                  widget.onNavigate(route);
                },
              ),
            )
          : null,
      floatingActionButton: widget.floatingActionButton,
      bottomNavigationBar: showBottomNav
          ? LxBottomNavBar(
              entries: effectiveBottomEntries,
              activeRoute: activeRoute,
              style: widget.bottomNavStyle,
              onNavigate: widget.onNavigate,
            )
          : null,
      body: Row(
        children: <Widget>[
          if (!isCompact || showTabletRail)
            LxSidebar(
              activeRoute: activeRoute,
              entries: widget.entries,
              groups: widget.groups,
              groupIcons: widget.groupIcons,
              brandTitle: widget.brandTitle,
              brandSubtitle: widget.brandSubtitle,
              logoAsset: widget.logoAsset,
              brandWidget: widget.brandWidget,
              headerSlot: widget.sidebarHeaderSlot,
              footerSlot: widget.sidebarFooterSlot,
              collapsed: showTabletRail || _sidebarCollapsed,
              collapsible: !showTabletRail && widget.collapsibleSidebar,
              pinned: _sidebarPinned,
              expandOnHover: widget.expandSidebarOnHover && !_sidebarPinned,
              onTogglePin: showTabletRail
                  ? null
                  : () => setState(() {
                      _sidebarPinned = !_sidebarPinned;
                      if (!_sidebarPinned) _sidebarCollapsed = true;
                    }),
              onToggleCollapse: showTabletRail
                  ? null
                  : () => setState(() {
                      _sidebarCollapsed = !_sidebarCollapsed;
                    }),
              searchable: widget.searchableSidebar,
              style: widget.sidebarStyle,
              userName: widget.showSidebarUserCard ? widget.userLabel : '',
              userRole: widget.showSidebarUserCard ? widget.userRole : null,
              onUserTap: widget.onUserTap,
              onLogout: widget.onLogout,
              logoutLabel: widget.logoutLabel,
              onNavigate: widget.onNavigate,
            ),
          Expanded(
            child: Column(
              children: <Widget>[
                LxNavbar(
                  title: activeTitle,
                  breadcrumbs: breadcrumbs,
                  leading: isCompact
                      ? IconButton(
                          icon: const Icon(Icons.menu_rounded),
                          onPressed: () =>
                              _scaffoldKey.currentState?.openDrawer(),
                        )
                      : null,
                  searchHint: widget.searchHint,
                  onSearchChanged: widget.onSearchChanged,
                  actions: widget.navbarActions,
                  notificationCount: widget.notificationCount,
                  onNotificationsTap: widget.onNotificationsTap,
                  isDark: widget.isDark,
                  onThemeToggle: widget.onThemeToggle,
                  userLabel: widget.userLabel,
                  userRole: widget.userRole,
                  userImageProvider: widget.userImageProvider,
                  onUserTap: widget.onUserTap,
                  showAvatar: widget.showNavbarAvatar,
                  userMenuItems: widget.userMenuItems,
                  onUserMenuSelected: widget.onUserMenuSelected,
                  userMenuHeader: widget.userMenuHeader,
                ),
                Expanded(child: bodyContent),
              ],
            ),
          ),
        ],
      ),
    );

    final showWindowBar =
        widget.windowBar != null && (!isMobile || widget.showWindowBarOnMobile);

    return Directionality(
      textDirection: tokens.textDirection,
      child: showWindowBar
          ? Column(
              children: <Widget>[
                widget.windowBar!,
                Expanded(child: shellBody),
              ],
            )
          : shellBody,
    );
  }
}
