import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Responsive destination header with an accent bar, subtitle, badge, and actions.
class LxPageHeader extends StatelessWidget {
  const LxPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.badge,
    this.actions = const <Widget>[],
  });

  final String title;
  final String? subtitle;
  final String? badge;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final isMobile = LxResponsive.isMobile(context);

    // Announce the header as a single heading node for screen readers.
    final titleColumn = Semantics(
      container: true,
      header: true,
      label: <String>[
        title,
        if (badge != null) '( $badge )',
        if (subtitle != null) subtitle!,
      ].join(' '),
      child: ExcludeSemantics(child: _titleBlock(tokens, isMobile)),
    );

    if (actions.isEmpty) return titleColumn;

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          titleColumn,
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      );
    }

    return Row(
      children: <Widget>[
        Expanded(child: titleColumn),
        const SizedBox(width: 16),
        Wrap(spacing: 8, runSpacing: 8, children: actions),
      ],
    );
  }

  Widget _titleBlock(LxTokens tokens, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 4.5,
              height: isMobile ? 24 : 30,
              decoration: BoxDecoration(
                gradient: tokens.palette.primaryGradient,
                borderRadius: BorderRadius.circular(4),
                boxShadow: tokens.navGlowShadows,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                title,
                style: isMobile ? tokens.heading : tokens.display,
              ),
            ),
            if (badge != null) ...<Widget>[
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color:
                      tokens.palette.infoSoft ??
                      tokens.palette.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: tokens.palette.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  badge!,
                  style: tokens.caption.copyWith(
                    color: tokens.palette.isDark
                        ? tokens.palette.accent
                        : tokens.palette.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16),
            child: Text(subtitle!, style: tokens.body),
          ),
        ],
      ],
    );
  }
}
