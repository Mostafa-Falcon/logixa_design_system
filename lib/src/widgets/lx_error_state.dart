import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';

/// Unified error / 403 / 404 / connection failure state with 3D icon well
/// and retry / secondary actions.
class LxErrorState extends StatelessWidget {
  const LxErrorState({
    required this.title,
    super.key,
    this.subtitle,
    this.icon = Icons.error_outline_rounded,
    this.retryLabel = 'إعادة المحاولة',
    this.onRetry,
    this.secondaryAction,
    this.wrappedInCard = true,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final String retryLabel;
  final VoidCallback? onRetry;
  final Widget? secondaryAction;
  final bool wrappedInCard;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final semantic = tokens.semanticColors;

    final content = Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: semantic.dangerContainer,
              shape: BoxShape.circle,
              border: Border.all(
                color: semantic.danger,
                width: tokens.highContrast ? 1.5 : 1,
              ),
              boxShadow: tokens.cardShadows,
            ),
            child: Icon(icon, size: 34, color: semantic.onDangerContainer),
          ),
          const SizedBox(height: 16),
          // The title is the section heading; screen readers can jump to it.
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: tokens.heading,
            ),
          ),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: tokens.body,
              ),
            ),
          ],
          if (onRetry != null || secondaryAction != null) ...<Widget>[
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: <Widget>[
                if (onRetry != null)
                  LxButton(
                    label: retryLabel,
                    icon: Icons.refresh_rounded,
                    onPressed: onRetry,
                  ),
                ?secondaryAction,
              ],
            ),
          ],
        ],
      ),
    );

    if (!wrappedInCard) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(24), child: content),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: LxCard(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
          accentColor: palette.danger,
          hoverElevation: false,
          child: content,
        ),
      ),
    );
  }
}

/// Slim animated top/inline offline connectivity banner that smoothly collapses
/// when [isOffline] becomes `false`.
class LxOfflineBanner extends StatelessWidget {
  const LxOfflineBanner({
    required this.isOffline,
    super.key,
    this.message = 'لا يوجد اتصال بالإنترنت — يتم حفظ التغييرات محلياً.',
    this.retryLabel = 'إعادة الفحص',
    this.onRetry,
  });

  final bool isOffline;
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final semantic = tokens.semanticColors;

    return AnimatedCrossFade(
      duration: tokens.foundation.motion.resolve(
        context.lxMotionDuration(tokens.motionDuration),
        enabled: tokens.effectiveMotionEnabled,
      ),
      crossFadeState: isOffline
          ? CrossFadeState.showSecond
          : CrossFadeState.showFirst,
      firstChild: const SizedBox.shrink(),
      secondChild: Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: semantic.warningContainer,
            border: Border(
              bottom: BorderSide(
                color: semantic.warning,
                width: tokens.highContrast ? 1.5 : 1,
              ),
            ),
          ),
          child: Row(
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  Icons.wifi_off_rounded,
                  size: 18,
                  color: semantic.onWarningContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: tokens.label.copyWith(
                    fontSize: 12.5,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              if (onRetry != null) ...<Widget>[
                const SizedBox(width: 10),
                LxButton(
                  label: retryLabel,
                  size: LxButtonSize.small,
                  variant: LxButtonVariant.secondary,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
