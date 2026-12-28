import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Section title with optional leading icon, subtitle, and trailing action.
class LxSectionHeader extends StatelessWidget {
  const LxSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.action,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return Row(
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: tokens.palette.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: tokens.palette.primary, size: 18),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: tokens.subheading),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(subtitle!, style: tokens.caption),
              ],
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}
