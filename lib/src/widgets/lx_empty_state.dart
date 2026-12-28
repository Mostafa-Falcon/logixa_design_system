import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Calm empty-state placeholder for lists, tables, and search results.
class LxEmptyState extends StatelessWidget {
  const LxEmptyState({
    super.key,
    required this.title,
    this.icon = Icons.inbox_rounded,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              gradient: palette.cardGradient,
              shape: BoxShape.circle,
              border: Border.all(color: palette.border),
              boxShadow: tokens.cardShadows,
            ),
            child: Icon(icon, color: palette.accent, size: 30),
          ),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: tokens.subheading),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 5),
            Text(subtitle!, textAlign: TextAlign.center, style: tokens.caption),
          ],
          if (action != null) ...<Widget>[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}
