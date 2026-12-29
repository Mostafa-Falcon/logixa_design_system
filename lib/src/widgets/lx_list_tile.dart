import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Unified 3D settings/menu/profile row for mobile and desktop lists with
/// tinted icon well, title, subtitle, optional badge, and trailing chevron.
class LxListTile extends StatefulWidget {
  const LxListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.leading,
    this.leadingColor,
    this.badge,
    this.trailing,
    this.showChevron = true,
    this.elevated = true,
    this.danger = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final Widget? leading;
  final Color? leadingColor;
  final String? badge;
  final Widget? trailing;
  final bool showChevron;
  final bool elevated;
  final bool danger;
  final VoidCallback? onTap;

  @override
  State<LxListTile> createState() => _LxListTileState();
}

class _LxListTileState extends State<LxListTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final tint = widget.danger
        ? palette.danger
        : (widget.leadingColor ?? palette.primary);

    // Announce the row as a single actionable node so screen readers read
    // the title and subtitle together instead of as loose text fragments.
    final tile = GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: context.lxMotionDuration(tokens.motionDuration),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: widget.elevated ? palette.cardGradient : null,
          color: widget.elevated
              ? null
              : (_hovered
                    ? palette.primary.withValues(alpha: 0.05)
                    : Colors.transparent),
          borderRadius: BorderRadius.circular(tokens.radius - 2),
          border: widget.elevated
              ? Border.all(
                  color: _hovered
                      ? tint.withValues(alpha: 0.4)
                      : palette.border,
                )
              : null,
          boxShadow: widget.elevated && tokens.enable3D
              ? (_hovered ? tokens.cardHoverShadows : tokens.cardShadows)
              : null,
        ),
        child: Row(
          children: <Widget>[
            if (widget.leading != null) ...<Widget>[
              widget.leading!,
              const SizedBox(width: 12),
            ] else if (widget.leadingIcon != null) ...<Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: tint.withValues(alpha: 0.22)),
                ),
                child: Icon(widget.leadingIcon, size: 20, color: tint),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.label.copyWith(
                      fontSize: 14,
                      color: widget.danger
                          ? palette.danger
                          : palette.textPrimary,
                    ),
                  ),
                  if (widget.subtitle != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.caption,
                    ),
                  ],
                ],
              ),
            ),
            if (widget.badge != null) ...<Widget>[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  widget.badge!,
                  style: tokens.caption.copyWith(
                    color: tint,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
            if (widget.trailing != null) ...<Widget>[
              const SizedBox(width: 8),
              widget.trailing!,
            ] else if (widget.showChevron && widget.onTap != null) ...<Widget>[
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_left_rounded,
                size: 20,
                color: palette.textMuted,
              ),
            ],
          ],
        ),
      ),
    );

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        button: widget.onTap != null,
        label: <String>[
          widget.title,
          if (widget.subtitle != null) widget.subtitle!,
          if (widget.badge != null) widget.badge!,
        ].join(', '),
        child: ExcludeSemantics(child: tile),
      ),
    );
  }
}

/// Horizontal divider with a centered text pill (e.g. `"أو"`, `"تفاصيل إضافية"`).
class LxDividerLabel extends StatelessWidget {
  const LxDividerLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Row(
      children: <Widget>[
        Expanded(child: Divider(color: palette.border, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label, style: tokens.caption),
        ),
        Expanded(child: Divider(color: palette.border, height: 1)),
      ],
    );
  }
}
