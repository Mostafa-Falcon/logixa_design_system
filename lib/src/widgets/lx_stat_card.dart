import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';

/// KPI tile with sculpted 3D icon well, optional colored 3D side accent edge,
/// trend badge, and tap callback.
class LxStatCard extends StatelessWidget {
  const LxStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.subtitle,
    this.accent,
    this.trend,
    this.trendPositive = true,
    this.accentEdge = false,
    this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final String? subtitle;
  final Color? accent;
  final String? trend;
  final bool trendPositive;

  /// Renders a bold colored accent strip on the start edge of the card.
  final bool accentEdge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final color = accent ?? palette.primary;
    final trendColor = trendPositive ? palette.success : palette.danger;

    final inner = Semantics(
      container: true,
      label: <String>[
        title,
        value,
        if (trend != null) '$trend ${trendPositive ? 'increase' : 'decrease'}',
      ].join(', '),
      excludeSemantics: true,
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  color.withValues(alpha: 0.22),
                  color.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: color.withValues(alpha: 0.28)),
              boxShadow: tokens.enable3D
                  ? <BoxShadow>[
                      BoxShadow(
                        color: color.withValues(alpha: 0.16),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.caption,
                      ),
                    ),
                    if (trend != null) ...<Widget>[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: trendColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              trendPositive
                                  ? Icons.trending_up_rounded
                                  : Icons.trending_down_rounded,
                              size: 11,
                              color: trendColor,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              trend!,
                              style: tokens.caption.copyWith(
                                color: trendColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(value, style: tokens.number),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 1),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.caption,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (!accentEdge) {
      return LxCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        accentColor: color,
        onTap: onTap,
        child: inner,
      );
    }

    return LxCard(
      padding: EdgeInsets.zero,
      accentColor: color,
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              width: 4.5,
              decoration: BoxDecoration(
                color: color,
                boxShadow: tokens.enable3D
                    ? <BoxShadow>[
                        BoxShadow(
                          color: color.withValues(alpha: 0.35),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            ),
            Expanded(
              child: Padding(padding: const EdgeInsets.all(18), child: inner),
            ),
          ],
        ),
      ),
    );
  }
}
