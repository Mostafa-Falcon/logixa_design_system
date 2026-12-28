import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Legend entry for [LxMapLegendPill].
@immutable
class LxMapLegendItem {
  const LxMapLegendItem({required this.label, required this.color});

  final String label;
  final Color color;
}

/// Floating 3D pill displaying map markers legend (e.g. pickup, dropoff,
/// live driver location).
class LxMapLegendPill extends StatelessWidget {
  const LxMapLegendPill({super.key, required this.items});

  final List<LxMapLegendItem> items;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: palette.surface3DGradient,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border),
        boxShadow: tokens.floatingShadows,
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          for (final item in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: item.color,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: item.color.withValues(alpha: 0.45),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  item.label,
                  style: tokens.caption.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Floating 3D vertical control dock for map zoom, layers, GPS recenter,
/// and refresh actions.
class LxMapControlsDock extends StatelessWidget {
  const LxMapControlsDock({
    super.key,
    this.onZoomIn,
    this.onZoomOut,
    this.onLayersTap,
    this.onLocateTap,
    this.onRefreshTap,
  });

  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final VoidCallback? onLayersTap;
  final VoidCallback? onLocateTap;
  final VoidCallback? onRefreshTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    final buttons = <_DockAction>[
      if (onZoomIn != null)
        _DockAction(
          icon: Icons.add_rounded,
          tooltip: 'تكبير',
          onTap: onZoomIn!,
        ),
      if (onZoomOut != null)
        _DockAction(
          icon: Icons.remove_rounded,
          tooltip: 'تصغير',
          onTap: onZoomOut!,
        ),
      if (onLayersTap != null)
        _DockAction(
          icon: Icons.layers_outlined,
          tooltip: 'الطبقات',
          onTap: onLayersTap!,
        ),
      if (onLocateTap != null)
        _DockAction(
          icon: Icons.my_location_rounded,
          tooltip: 'تحديد الموقع',
          color: palette.success,
          onTap: onLocateTap!,
        ),
      if (onRefreshTap != null)
        _DockAction(
          icon: Icons.refresh_rounded,
          tooltip: 'تحديث',
          color: palette.primary,
          onTap: onRefreshTap!,
        ),
    ];

    if (buttons.isEmpty) return const SizedBox.shrink();

    return Container(
      width: 42,
      decoration: BoxDecoration(
        gradient: palette.surface3DGradient,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
        boxShadow: tokens.floatingShadows,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var i = 0; i < buttons.length; i++) ...<Widget>[
            Tooltip(
              message: buttons[i].tooltip,
              child: InkWell(
                onTap: buttons[i].onTap,
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 42,
                  height: 38,
                  child: Icon(
                    buttons[i].icon,
                    size: 19,
                    color: buttons[i].color ?? palette.textPrimary,
                  ),
                ),
              ),
            ),
            if (i < buttons.length - 1)
              Divider(color: palette.border.withValues(alpha: 0.7), height: 1),
          ],
        ],
      ),
    );
  }
}

class _DockAction {
  const _DockAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;
}

/// Floating pill banner over maps for tips, polygon drawing prompts, or retry
/// warnings.
class LxMapStatusBanner extends StatelessWidget {
  const LxMapStatusBanner({
    super.key,
    required this.message,
    this.icon = Icons.info_outline_rounded,
    this.toneColor,
    this.onTap,
  });

  final String message;
  final IconData icon;
  final Color? toneColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final color = toneColor ?? palette.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: palette.surface3DGradient,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.35)),
          boxShadow: tokens.floatingShadows,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                message,
                style: tokens.caption.copyWith(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Positions floating 3D overlays cleanly over any map canvas widget
/// (`flutter_map`, `google_maps_flutter`, or custom canvas).
class LxMapOverlayScaffold extends StatelessWidget {
  const LxMapOverlayScaffold({
    super.key,
    required this.map,
    this.topStart,
    this.topEnd,
    this.bottomStart,
    this.bottomEnd,
    this.borderRadius,
    this.height,
  });

  final Widget map;
  final Widget? topStart;
  final Widget? topEnd;
  final Widget? bottomStart;
  final Widget? bottomEnd;
  final double? borderRadius;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final radius = borderRadius ?? tokens.radius + 2;

    final stack = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: map),
          if (topStart != null)
            PositionedDirectional(top: 14, start: 14, child: topStart!),
          if (topEnd != null)
            PositionedDirectional(top: 14, end: 14, child: topEnd!),
          if (bottomStart != null)
            PositionedDirectional(bottom: 14, start: 14, child: bottomStart!),
          if (bottomEnd != null)
            PositionedDirectional(bottom: 14, end: 14, child: bottomEnd!),
        ],
      ),
    );

    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: tokens.palette.border),
        boxShadow: tokens.cardShadows,
      ),
      child: stack,
    );
  }
}

/// Floating 3D card positioned on a map view displaying contextual details,
/// status highlights, driver/trip details, or actions.
class LxMapOverlayCard extends StatelessWidget {
  const LxMapOverlayCard({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.badge,
    this.actions = const <Widget>[],
    this.child,
    this.padding,
    this.width,
    this.onTap,
  });

  final String? title;
  final String? subtitle;
  final Widget? leading;
  final Widget? badge;
  final List<Widget> actions;
  final Widget? child;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    Widget cardChild = Container(
      width: width,
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: palette.surface3DGradient,
        borderRadius: BorderRadius.circular(tokens.radius + 2),
        border: Border.all(color: palette.border),
        boxShadow: tokens.floatingShadows,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (title != null || leading != null || badge != null) ...<Widget>[
            Row(
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  leading!,
                  const SizedBox(width: 10),
                ],
                if (title != null)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title!,
                          style: tokens.subheading.copyWith(
                            fontSize: 14,
                            color: palette.textPrimary,
                          ),
                        ),
                        if (subtitle != null) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(subtitle!, style: tokens.caption),
                        ],
                      ],
                    ),
                  ),
                if (badge != null) ...<Widget>[
                  const SizedBox(width: 8),
                  badge!,
                ],
              ],
            ),
            if (child != null || actions.isNotEmpty) const SizedBox(height: 12),
          ],
          if (child != null) child!,
          if (actions.isNotEmpty) ...<Widget>[
            if (child != null) const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                for (var i = 0; i < actions.length; i++) ...<Widget>[
                  actions[i],
                  if (i < actions.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
          ],
        ],
      ),
    );

    if (onTap != null) {
      cardChild = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radius + 2),
        child: cardChild,
      );
    }

    return cardChild;
  }
}
