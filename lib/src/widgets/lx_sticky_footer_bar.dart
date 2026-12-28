import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Docked or floating 3D bottom action bar ideal for POS checkouts, mobile
/// carts, multi-step forms, and detail views.
class LxStickyFooterBar extends StatelessWidget {
  const LxStickyFooterBar({
    super.key,
    required this.actions,
    this.summaryTitle,
    this.summaryValue,
    this.leading,
    this.floating = false,
  });

  final String? summaryTitle;
  final String? summaryValue;
  final Widget? leading;
  final List<Widget> actions;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isMobile = LxResponsive.isMobile(context);

    final summary = (summaryTitle != null || summaryValue != null)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (summaryTitle != null)
                Text(summaryTitle!, style: tokens.caption),
              if (summaryValue != null)
                Text(
                  summaryValue!,
                  style: tokens.heading.copyWith(
                    color: palette.primary,
                    fontSize: isMobile ? 17 : 20,
                  ),
                ),
            ],
          )
        : leading;

    final actionWrap = Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: actions,
    );

    final container = Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 14 : 22,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        gradient: palette.surface3DGradient,
        borderRadius: floating
            ? BorderRadius.circular(tokens.radius + 4)
            : const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: palette.border),
        boxShadow: tokens.floatingShadows,
      ),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (BuildContext _, BoxConstraints constraints) {
            final narrow = constraints.maxWidth < 420;
            if (narrow) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (summary != null) ...<Widget>[
                    summary,
                    const SizedBox(height: 10),
                  ],
                  actionWrap,
                ],
              );
            }

            return Row(
              children: <Widget>[
                if (summary != null) ...<Widget>[
                  Expanded(child: summary),
                  const SizedBox(width: 12),
                ] else
                  const Spacer(),
                Flexible(child: actionWrap),
              ],
            );
          },
        ),
      ),
    );

    if (floating) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: container,
      );
    }

    return container;
  }
}
