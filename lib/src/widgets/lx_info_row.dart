import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Clean key-value detail row for invoices, receipts, order summaries, and
/// employee profile cards.
class LxInfoRow extends StatelessWidget {
  const LxInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 16, color: palette.textMuted),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              label,
              style: bold
                  ? tokens.subheading.copyWith(fontSize: 14)
                  : tokens.body,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: (bold ? tokens.subheading : tokens.label).copyWith(
              color: valueColor ?? palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle dashed separator ideal for receipts, tickets, and summary cards.
class LxDashedDivider extends StatelessWidget {
  const LxDashedDivider({
    super.key,
    this.height = 1,
    this.dashWidth = 5,
    this.dashGap = 4,
    this.color,
  });

  final double height;
  final double dashWidth;
  final double dashGap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final dividerColor = color ?? LxTokens.of(context).palette.border;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        final count = (boxWidth / (dashWidth + dashGap)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List<Widget>.generate(
            count.clamp(1, 200),
            (_) => SizedBox(
              width: dashWidth,
              height: height,
              child: DecoratedBox(
                decoration: BoxDecoration(color: dividerColor),
              ),
            ),
          ),
        );
      },
    );
  }
}
