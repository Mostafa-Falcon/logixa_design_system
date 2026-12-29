import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_avatar.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';

/// Step descriptor for [LxDeliveryTimeline].
@immutable
class LxDeliveryStep {
  const LxDeliveryStep({
    required this.title,
    this.subtitle,
    this.time,
    this.completed = false,
    this.active = false,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final String? time;
  final bool completed;
  final bool active;
  final IconData? icon;
}

/// Animated vertical timeline for order tracking, courier dispatch, and
/// logistics workflows.
class LxDeliveryTimeline extends StatelessWidget {
  const LxDeliveryTimeline({super.key, required this.steps});

  final List<LxDeliveryStep> steps;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);

    return Column(
      children: <Widget>[
        for (var i = 0; i < steps.length; i++)
          _TimelineRow(
            step: steps[i],
            isLast: i == steps.length - 1,
            tokens: tokens,
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.step,
    required this.isLast,
    required this.tokens,
  });

  final LxDeliveryStep step;
  final bool isLast;
  final LxTokens tokens;

  @override
  Widget build(BuildContext context) {
    final p = tokens.palette;
    final highlighted = step.completed || step.active;
    final nodeColor = step.completed
        ? p.success
        : step.active
        ? p.primary
        : p.border;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Column(
            children: <Widget>[
              AnimatedContainer(
                duration: context.lxMotionDuration(tokens.motionDuration),
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: highlighted
                      ? LinearGradient(
                          colors: <Color>[
                            nodeColor,
                            Color.lerp(nodeColor, Colors.white, 0.2) ??
                                nodeColor,
                          ],
                        )
                      : null,
                  color: highlighted ? null : p.effectiveSurfaceSubtle,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: highlighted ? Colors.white : p.border,
                    width: 2,
                  ),
                  boxShadow: step.active && tokens.enable3D
                      ? <BoxShadow>[
                          BoxShadow(
                            color: nodeColor.withValues(alpha: 0.38),
                            blurRadius: 10,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  step.icon ??
                      (step.completed
                          ? Icons.check_rounded
                          : step.active
                          ? Icons.local_shipping_rounded
                          : Icons.circle_outlined),
                  size: 15,
                  color: highlighted ? Colors.white : p.textMuted,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2.5,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: step.completed ? p.success : p.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18, top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          step.title,
                          style: tokens.label.copyWith(
                            color: highlighted ? p.textPrimary : p.textMuted,
                          ),
                        ),
                        if (step.subtitle != null) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(step.subtitle!, style: tokens.caption),
                        ],
                      ],
                    ),
                  ),
                  if (step.time != null) ...<Widget>[
                    const SizedBox(width: 10),
                    Text(step.time!, style: tokens.caption),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 3D driver / courier card showing profile, rating, vehicle info, ETA pill,
/// and quick call/chat action buttons.
class LxDriverCard extends StatelessWidget {
  const LxDriverCard({
    super.key,
    required this.name,
    required this.vehicleLabel,
    this.rating,
    this.etaLabel,
    this.isOnline = true,
    this.onCallTap,
    this.onChatTap,
  });

  final String name;
  final String vehicleLabel;
  final String? rating;
  final String? etaLabel;
  final bool isOnline;
  final VoidCallback? onCallTap;
  final VoidCallback? onChatTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return LxCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          LxAvatar(name: name, size: 50, showOnlineDot: isOnline),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.subheading.copyWith(fontSize: 15),
                      ),
                    ),
                    if (rating != null) ...<Widget>[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: palette.warning,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        rating!,
                        style: tokens.caption.copyWith(
                          color: palette.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(vehicleLabel, style: tokens.caption),
                    if (etaLabel != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color:
                              palette.infoSoft ??
                              palette.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          etaLabel!,
                          style: tokens.caption.copyWith(
                            color: palette.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (onChatTap != null) ...<Widget>[
            const SizedBox(width: 8),
            LxIconButton(
              icon: Icons.chat_bubble_outline_rounded,
              tooltip: 'مراسلة',
              filled: true,
              color: palette.primary,
              onPressed: onChatTap,
            ),
          ],
          if (onCallTap != null) ...<Widget>[
            const SizedBox(width: 8),
            LxIconButton(
              icon: Icons.call_rounded,
              tooltip: 'اتصال',
              filled: true,
              color: palette.success,
              onPressed: onCallTap,
            ),
          ],
        ],
      ),
    );
  }
}

/// Alias for trip timeline node steps.
typedef LxTripTimelineNode = LxDeliveryStep;

/// Ride and delivery trip timeline widget.
class LxTripTimeline extends StatelessWidget {
  const LxTripTimeline({super.key, required this.nodes});

  final List<LxTripTimelineNode> nodes;

  @override
  Widget build(BuildContext context) {
    return LxDeliveryTimeline(steps: nodes);
  }
}
