import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';

/// Animated 3D collapsible accordion card for ERP settings, order details,
/// invoice breakdowns, and mobile FAQs.
class LxExpansionCard extends StatefulWidget {
  const LxExpansionCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.icon,
    this.trailing,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<LxExpansionCard> createState() => _LxExpansionCardState();
}

class _LxExpansionCardState extends State<LxExpansionCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    widget.onExpansionChanged?.call(_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return LxCard(
      padding: EdgeInsets.zero,
      hoverElevation: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Header toggles the panel; announce it as a button with its
          // expanded state and keep the decorative chevron out of reading.
          Semantics(
            button: true,
            expanded: _expanded,
            label: [
              widget.title,
              if (widget.subtitle != null) widget.subtitle!,
            ].join(', '),
            child: ExcludeSemantics(
              child: InkWell(
                onTap: _toggle,
                borderRadius: BorderRadius.circular(tokens.radius),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: Row(
                    children: <Widget>[
                      if (widget.icon != null) ...<Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: palette.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            widget.icon,
                            size: 19,
                            color: palette.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(widget.title, style: tokens.subheading),
                            if (widget.subtitle != null) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(widget.subtitle!, style: tokens.caption),
                            ],
                          ],
                        ),
                      ),
                      if (widget.trailing != null) ...<Widget>[
                        widget.trailing!,
                        const SizedBox(width: 8),
                      ],
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: context.lxMotionDuration(
                          tokens.motionDuration,
                        ),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: palette.textSecondary,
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
            secondChild: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Divider(color: palette.border, height: 1),
                Padding(
                  padding: EdgeInsets.all(tokens.cardPadding),
                  child: widget.child,
                ),
              ],
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: context.lxMotionDuration(tokens.motionDuration),
          ),
        ],
      ),
    );
  }
}
