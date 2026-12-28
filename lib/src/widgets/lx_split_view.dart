import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';

/// Responsive master-detail layout: renders side-by-side panes on desktop and
/// tablet, and stacks or swaps to the active pane on mobile screens.
class LxSplitView extends StatelessWidget {
  const LxSplitView({
    super.key,
    required this.master,
    required this.detail,
    this.showDetailOnMobile = false,
    this.masterFlex = 4,
    this.detailFlex = 6,
    this.spacing = 20,
  });

  final Widget master;
  final Widget detail;
  final bool showDetailOnMobile;
  final int masterFlex;
  final int detailFlex;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (LxResponsive.isMobile(context)) {
      return showDetailOnMobile ? detail : master;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(flex: masterFlex, child: master),
        SizedBox(width: spacing),
        Expanded(flex: detailFlex, child: detail),
      ],
    );
  }
}
