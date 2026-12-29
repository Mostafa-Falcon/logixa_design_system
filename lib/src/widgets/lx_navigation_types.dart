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

/// Normalizes a navigation location for matching.
///
/// Strips the query string and fragment, trims trailing slashes and returns
/// the root `/` for empty locations. `/products?tab=1#top` becomes `/products`.
String normalizeLxRoute(String location) {
  var route = location.trim();
  final query = route.indexOf('?');
  if (query >= 0) route = route.substring(0, query);
  final hash = route.indexOf('#');
  if (hash >= 0) route = route.substring(0, hash);
  while (route.length > 1 && route.endsWith('/')) {
    route = route.substring(0, route.length - 1);
  }
  return route.isEmpty ? '/' : route;
}

/// Whether [entryRoute] should be highlighted for the active [location].
///
/// - Exact matches and nested segments (`/orders/123` under `/orders`) match.
/// - Sibling prefixes do not: `/products-old` is not under `/products`.
/// - Query strings and trailing slashes are ignored.
/// - A root entry `/` matches every location because it is the root segment.
bool lxRouteMatches(String entryRoute, String location) {
  final entry = normalizeLxRoute(entryRoute);
  final active = normalizeLxRoute(location);
  if (entry == '/') return true;
  return active == entry || active.startsWith('$entry/');
}

/// Returns the most specific [LxNavEntry] matching [location], searching
/// nested [LxNavEntry.children] recursively.
///
/// Ties are broken by the longest normalized route, so `/orders/new` wins
/// over `/orders` when both exist.
LxNavEntry? matchLxRouteEntry(List<LxNavEntry> entries, String location) {
  final active = normalizeLxRoute(location);
  LxNavEntry? best;
  var bestLength = -1;

  void visit(List<LxNavEntry> source) {
    for (final entry in source) {
      if (lxRouteMatches(entry.route, active)) {
        final length = normalizeLxRoute(entry.route).length;
        if (length > bestLength) {
          best = entry;
          bestLength = length;
        }
      }
      if (entry.children.isNotEmpty) visit(entry.children);
    }
  }

  visit(entries);
  return best;
}
