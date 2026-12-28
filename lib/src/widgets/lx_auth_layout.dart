import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_brand_mark.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';

/// Feature bullet displayed in the desktop brand panel of [LxAuthLayout].
@immutable
class LxAuthHighlight {
  const LxAuthHighlight({
    required this.title,
    this.icon = Icons.check_circle_outline_rounded,
  });

  final String title;
  final IconData icon;
}

/// Responsive login / OTP / onboarding layout:
/// renders a split 3D brand hero panel + form card on desktop/tablet, and a
/// compact centered branded card on mobile screens.
class LxAuthLayout extends StatelessWidget {
  const LxAuthLayout({
    super.key,
    required this.brandTitle,
    required this.brandSubtitle,
    required this.form,
    this.logoAsset = '',
    this.brandWidget,
    this.highlights = const <LxAuthHighlight>[],
    this.footer,
    this.topActions = const <Widget>[],
  });

  final String brandTitle;
  final String brandSubtitle;
  final String logoAsset;
  final Widget? brandWidget;
  final List<LxAuthHighlight> highlights;
  final Widget form;
  final Widget? footer;
  final List<Widget> topActions;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isDesktop = LxResponsive.isDesktop(context);

    final brandLogo =
        brandWidget ??
        LxBrandMark(
          assetName: logoAsset,
          size: isDesktop ? 88 : 68,
          animatedSweep: true,
        );

    final formCard = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!isDesktop) ...<Widget>[
            brandLogo,
            const SizedBox(height: 12),
            Text(
              brandTitle,
              textAlign: TextAlign.center,
              style: tokens.heading,
            ),
            const SizedBox(height: 4),
            Text(
              brandSubtitle,
              textAlign: TextAlign.center,
              style: tokens.caption,
            ),
            const SizedBox(height: 22),
          ],
          LxCard(padding: const EdgeInsets.all(26), child: form),
          if (footer != null) ...<Widget>[const SizedBox(height: 18), footer!],
        ],
      ),
    );

    return Directionality(
      textDirection: tokens.textDirection,
      child: Scaffold(
        backgroundColor: palette.background,
        body: Stack(
          children: <Widget>[
            if (!isDesktop)
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 32,
                  ),
                  child: formCard,
                ),
              )
            else
              Row(
                children: <Widget>[
                  Expanded(
                    flex: 5,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: palette.sidebarGradient,
                      ),
                      padding: const EdgeInsets.all(48),
                      child: Stack(
                        children: <Widget>[
                          PositionedDirectional(
                            top: -60,
                            start: -60,
                            child: Container(
                              width: 240,
                              height: 240,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: palette.accent.withValues(alpha: 0.14),
                              ),
                            ),
                          ),
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  brandLogo,
                                  const SizedBox(height: 24),
                                  Text(
                                    brandTitle,
                                    style: tokens.display.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    brandSubtitle,
                                    style: tokens.body.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                      fontSize: 15,
                                    ),
                                  ),
                                  if (highlights.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 28),
                                    for (final item in highlights)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: Row(
                                          children: <Widget>[
                                            Container(
                                              width: 30,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                color: Colors.white.withValues(
                                                  alpha: 0.12,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(9),
                                              ),
                                              child: Icon(
                                                item.icon,
                                                size: 16,
                                                color: palette.accent,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                item.title,
                                                style: tokens.onDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(36),
                        child: formCard,
                      ),
                    ),
                  ),
                ],
              ),
            if (topActions.isNotEmpty)
              PositionedDirectional(
                top: 16,
                end: 20,
                child: SafeArea(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: topActions,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
