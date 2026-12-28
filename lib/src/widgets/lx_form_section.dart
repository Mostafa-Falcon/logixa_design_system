import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';
import 'package:logixa_design_system/src/widgets/lx_section_header.dart';

/// 3D form card container with titled header, responsive multi-column field
/// grid, and optional footer actions.
class LxFormSection extends StatelessWidget {
  const LxFormSection({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.icon,
    this.headerAction,
    this.footerActions = const <Widget>[],
    this.columns = 2,
    this.minFieldWidth = 240,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? headerAction;
  final List<Widget> children;
  final List<Widget> footerActions;
  final int columns;
  final double minFieldWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return LxCard(
      hoverElevation: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          LxSectionHeader(
            title: title,
            subtitle: subtitle,
            icon: icon,
            action: headerAction,
          ),
          const SizedBox(height: 16),
          Divider(color: palette.border.withValues(alpha: 0.7), height: 1),
          const SizedBox(height: 16),
          LxAdaptiveGrid(
            minItemWidth: minFieldWidth,
            maxColumns: columns,
            spacing: tokens.spacing.md,
            runSpacing: tokens.spacing.md,
            children: children,
          ),
          if (footerActions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 18),
            Divider(color: palette.border.withValues(alpha: 0.7), height: 1),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 10,
              runSpacing: 8,
              children: footerActions,
            ),
          ],
        ],
      ),
    );
  }
}
