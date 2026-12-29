import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';
import 'package:logixa_design_system/src/widgets/lx_info_row.dart';

/// E-Commerce & POS cart/invoice summary card with line breakdown,
/// dashed separator, bold grand total, and checkout CTA button.
class LxCartSummaryCard extends StatelessWidget {
  const LxCartSummaryCard({
    super.key,
    required this.subtotal,
    required this.total,
    this.discount,
    this.deliveryFee,
    this.tax,
    this.title = 'ملخص الطلب',
    this.checkoutLabel = 'إتمام الطلب',
    this.onCheckout,
    this.loading = false,
  });

  final String title;
  final String subtotal;
  final String? discount;
  final String? deliveryFee;
  final String? tax;
  final String total;
  final String checkoutLabel;
  final VoidCallback? onCheckout;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return LxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(title, style: tokens.subheading),
          const SizedBox(height: 12),
          LxInfoRow(label: 'المجموع الفرعي', value: subtotal),
          if (discount != null)
            LxInfoRow(
              label: 'الخصم',
              value: discount!,
              valueColor: palette.success,
            ),
          if (deliveryFee != null)
            LxInfoRow(label: 'رسوم التوصيل', value: deliveryFee!),
          if (tax != null) LxInfoRow(label: 'الضريبة', value: tax!),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: LxDashedDivider(),
          ),
          LxInfoRow(
            label: 'الإجمالي النهائي',
            value: total,
            valueColor: palette.primary,
            bold: true,
          ),
          if (onCheckout != null) ...<Widget>[
            const SizedBox(height: 16),
            LxButton(
              label: checkoutLabel,
              icon: Icons.shopping_cart_checkout_rounded,
              expanded: true,
              loading: loading,
              onPressed: onCheckout,
            ),
          ],
        ],
      ),
    );
  }
}

/// Horizontal animated multi-step stepper for checkout, onboarding, or
/// multi-stage ERP wizards.
class LxCheckoutStepper extends StatelessWidget {
  const LxCheckoutStepper({
    super.key,
    required this.steps,
    required this.currentStep,
    this.onStepTap,
  });

  final List<String> steps;
  final int currentStep;
  final ValueChanged<int>? onStepTap;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Row(
      children: <Widget>[
        for (var i = 0; i < steps.length; i++) ...<Widget>[
          InkWell(
            onTap: onStepTap != null ? () => onStepTap!(i) : null,
            borderRadius: BorderRadius.circular(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AnimatedContainer(
                  duration: context.lxMotionDuration(tokens.motionDuration),
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: i <= currentStep ? palette.primaryGradient : null,
                    color: i <= currentStep
                        ? null
                        : palette.effectiveSurfaceSubtle,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: i <= currentStep
                          ? Colors.white.withValues(alpha: 0.35)
                          : palette.border,
                    ),
                    boxShadow: i == currentStep ? tokens.navGlowShadows : null,
                  ),
                  child: i < currentStep
                      ? const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: Colors.white,
                        )
                      : Text(
                          '${i + 1}',
                          style: tokens.label.copyWith(
                            fontSize: 12.5,
                            color: i <= currentStep
                                ? Colors.white
                                : palette.textMuted,
                          ),
                        ),
                ),
                const SizedBox(height: 6),
                Text(
                  steps[i],
                  style: tokens.caption.copyWith(
                    color: i <= currentStep
                        ? palette.textPrimary
                        : palette.textMuted,
                    fontWeight: i == currentStep
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (i < steps.length - 1)
            Expanded(
              child: Container(
                height: 2.5,
                margin: const EdgeInsets.only(bottom: 20, left: 6, right: 6),
                decoration: BoxDecoration(
                  color: i < currentStep ? palette.primary : palette.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
