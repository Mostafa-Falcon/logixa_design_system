import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_navigation_types.dart';

/// Visual variant for [LxBottomNavBar].
enum LxBottomNavStyle {
  /// Floating 3D pill bar with outer margin and elevated shadows.
  floating3D,

  /// Edge-to-edge docked bottom navigation bar.
  docked,
}

/// Mobile-ready bottom navigation bar with animated 3D active pill,
/// icon transitions, and optional numeric badges.
class LxBottomNavBar extends StatelessWidget {
  const LxBottomNavBar({
    super.key,
    required this.entries,
    required this.activeRoute,
    required this.onNavigate,
    this.style = LxBottomNavStyle.floating3D,
    this.showInactiveLabels = true,
  });

  final List<LxNavEntry> entries;
  final String activeRoute;
  final ValueChanged<String> onNavigate;
  final LxBottomNavStyle style;

  /// When false, labels are shown only for the active destination.
  final bool showInactiveLabels;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();

    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isFloating = style == LxBottomNavStyle.floating3D;

    final content = Container(
      height: 66,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        gradient: palette.cardGradient,
        borderRadius: isFloating
            ? BorderRadius.circular(tokens.radius + 6)
            : const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: palette.border),
        boxShadow: isFloating ? tokens.floatingShadows : tokens.windowShadows,
      ),
      child: Row(
        children: <Widget>[
          for (final entry in entries)
            Expanded(
              child: _BottomNavItem(
                entry: entry,
                active:
                    activeRoute == entry.route ||
                    activeRoute.startsWith('${entry.route}/'),
                tokens: tokens,
                showLabel:
                    activeRoute == entry.route ||
                    activeRoute.startsWith('${entry.route}/') ||
                    showInactiveLabels,
                onTap: () => onNavigate(entry.route),
              ),
            ),
        ],
      ),
    );

    return SafeArea(
      top: false,
      child: isFloating
          ? Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: content,
            )
          : content,
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.entry,
    required this.active,
    required this.tokens,
    required this.showLabel,
    required this.onTap,
  });

  final LxNavEntry entry;
  final bool active;
  final LxTokens tokens;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = tokens.palette;
    // Each destination is a selectable button; announce the label and any
    // badge count so assistive tech does not read the digits as loose text.
    final item = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: context.lxMotionDuration(tokens.motionDuration),
        curve: tokens.motionCurve,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          gradient: active ? palette.primaryGradient : null,
          borderRadius: BorderRadius.circular(tokens.radius),
          boxShadow: active ? tokens.navGlowShadows : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Icon(
                  active ? (entry.activeIcon ?? entry.icon) : entry.icon,
                  size: 21,
                  color: active ? Colors.white : palette.textSecondary,
                ),
                if (entry.badge != null)
                  Positioned(
                    top: -4,
                    right: -8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: palette.danger,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        entry.badge!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (showLabel) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                entry.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tokens.caption.copyWith(
                  fontSize: 10.5,
                  color: active ? Colors.white : palette.textSecondary,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: active,
      label: entry.badge != null
          ? '${entry.label}, ${entry.badge} new'
          : entry.label,
      child: ExcludeSemantics(child: item),
    );
  }
}
