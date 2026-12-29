part of '../lx_app_templates.dart';

/// Subscription tier presented by [LxSubscriptionCards].
@immutable
class LxSubscriptionPlan {
  const LxSubscriptionPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    this.description,
    this.features = const <String>[],
    this.recommended = false,
    this.badge,
  });

  final String id;
  final String name;
  final String price;

  /// Billing interval label, e.g. "/month" or "/year".
  final String period;
  final String? description;
  final List<String> features;

  /// Highlights the plan as the recommended choice.
  final bool recommended;
  final String? badge;
}

/// Pricing / subscription tier cards with a recommended highlight and
/// selected state.
///
/// The parent owns the selection ([selectedId]); tapping a card calls
/// [onSelect]. Pass [billingToggle] to render a monthly/yearly segmented
/// header above the cards.
class LxSubscriptionCards extends StatelessWidget {
  const LxSubscriptionCards({
    super.key,
    required this.plans,
    required this.selectedId,
    required this.onSelect,
    this.columns = 3,
    this.billingToggle,
    this.accentColor,
  });

  final List<LxSubscriptionPlan> plans;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final int columns;
  final Widget? billingToggle;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final accent = accentColor ?? palette.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (billingToggle != null) ...<Widget>[
          Align(child: billingToggle),
          const SizedBox(height: 18),
        ],
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final width = constraints.maxWidth;
            final effectiveColumns = width < 700
                ? 1
                : math.min(columns, plans.length);
            final cardWidth =
                (width - (effectiveColumns - 1) * 14) / effectiveColumns;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: <Widget>[
                for (final plan in plans)
                  SizedBox(
                    width: cardWidth,
                    child: _PlanCard(
                      plan: plan,
                      selected: plan.id == selectedId,
                      accent: accent,
                      onTap: () => onSelect(plan.id),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final LxSubscriptionPlan plan;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final highlight = plan.recommended || selected;

    return Semantics(
      button: true,
      selected: selected,
      label: '${plan.name} plan, ${plan.price}${plan.period}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: context.lxMotionDuration(tokens.motionDuration),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: highlight
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      accent.withValues(alpha: 0.14),
                      palette.surface,
                    ],
                  )
                : null,
            color: highlight ? null : palette.surface,
            borderRadius: BorderRadius.circular(tokens.radius + 4),
            border: Border.all(
              color: selected
                  ? accent
                  : highlight
                  ? accent.withValues(alpha: 0.55)
                  : palette.border,
              width: selected ? 2 : 1.2,
            ),
            boxShadow: tokens.enable3D && highlight
                ? tokens.cardShadows
                : const <BoxShadow>[],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      plan.name,
                      style: tokens.subheading.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  if (plan.badge != null || plan.recommended)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        plan.badge ?? 'Recommended',
                        style: tokens.caption.copyWith(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              if (plan.description != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  plan.description!,
                  style: tokens.caption.copyWith(color: palette.textSecondary),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  Text(
                    plan.price,
                    style: tokens.display.copyWith(
                      color: palette.textPrimary,
                      fontSize: 32,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    plan.period,
                    style: tokens.caption.copyWith(color: palette.textMuted),
                  ),
                ],
              ),
              if (plan.features.isNotEmpty) ...<Widget>[
                const SizedBox(height: 16),
                for (final feature in plan.features)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            feature,
                            style: tokens.body.copyWith(
                              color: palette.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              LxButton(
                label: selected ? 'Selected' : 'Choose ${plan.name}',
                variant: selected
                    ? LxButtonVariant.tonal
                    : plan.recommended
                    ? LxButtonVariant.primary
                    : LxButtonVariant.outline,
                expanded: true,
                icon: selected ? Icons.check_rounded : null,
                onPressed: onTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
