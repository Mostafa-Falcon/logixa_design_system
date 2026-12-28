import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';

/// Responsive toolbar wrapping search, filters, and primary actions cleanly
/// across mobile, tablet, and desktop widths.
class LxFilterBar extends StatelessWidget {
  const LxFilterBar({
    super.key,
    this.search,
    this.filters = const <Widget>[],
    this.actions = const <Widget>[],
    this.elevated = true,
  });

  final Widget? search;
  final List<Widget> filters;
  final List<Widget> actions;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final isMobile = LxResponsive.isMobile(context);

    final content = isMobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (search != null) search!,
              if (filters.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: filters),
              ],
              if (actions.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: actions),
              ],
            ],
          )
        : Row(
            children: <Widget>[
              if (search != null) ...<Widget>[
                search!,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: filters,
                ),
              ),
              if (actions.isNotEmpty) ...<Widget>[
                const SizedBox(width: 12),
                Wrap(spacing: 8, runSpacing: 8, children: actions),
              ],
            ],
          );

    if (!elevated) return content;

    return LxCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hoverElevation: false,
      child: content,
    );
  }
}
