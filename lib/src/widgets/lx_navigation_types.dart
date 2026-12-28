import 'package:flutter/material.dart';

/// One navigation destination inside LxSidebar, LxBottomNavBar, or LxShell.
@immutable
class LxNavEntry {
  const LxNavEntry({
    required this.route,
    required this.label,
    required this.icon,
    this.group = '',
    this.groupIcon,
    this.activeIcon,
    this.badge,
    this.children = const <LxNavEntry>[],
    this.showInBottomNav = false,
    this.tooltip,
  });

  final String route;
  final String label;
  final IconData icon;
  final String group;
  final IconData? groupIcon;
  final IconData? activeIcon;
  final String? badge;
  final List<LxNavEntry> children;
  final bool showInBottomNav;
  final String? tooltip;
}

/// One segment in an LxNavbar breadcrumb trail.
@immutable
class LxBreadcrumbItem {
  const LxBreadcrumbItem({
    required this.label,
    this.route,
    this.icon,
    this.onTap,
  });

  final String label;
  final String? route;
  final IconData? icon;
  final VoidCallback? onTap;
}
