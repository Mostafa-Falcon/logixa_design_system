import 'package:flutter/material.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Example-only panel that demonstrates [LxAdaptiveScope].
///
/// The panel lets the gallery visitor force a device tier, choose a hard
/// performance override, prefer reduced motion or compact density, and toggle
/// high contrast. The choices are folded into an [LxAdaptivePolicy] consumed
/// by the enclosing scope in `GalleryApp`; the resolved settings shown here
/// are exactly what every Logixa widget below the scope receives.
class AdaptivePanel extends StatefulWidget {
  const AdaptivePanel({
    required this.policy,
    required this.preferReducedMotion,
    required this.onPolicyChanged,
    required this.highContrast,
    required this.onHighContrastChanged,
    super.key,
  });

  /// Whether the visitor prefers motion to be suppressed.
  final bool preferReducedMotion;

  /// Active policy resolved by the scope.
  final LxAdaptivePolicy policy;

  /// Callback used to push a changed policy to the gallery host.
  final ValueChanged<LxAdaptivePolicy> onPolicyChanged;

  /// Callback for the high-contrast switch.
  final ValueChanged<bool> onHighContrastChanged;

  /// Current high contrast flag owned by [LxThemeController].
  final bool highContrast;

  @override
  State<AdaptivePanel> createState() => _AdaptivePanelState();
}

class _AdaptivePanelState extends State<AdaptivePanel> {
  @override
  Widget build(BuildContext context) {
    final adaptive = context.lxAdaptive;
    final policy = widget.policy;
    return LxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const LxSectionHeader(
            title: 'LX Adaptive Engine',
            subtitle:
                'تبديل مستوى الأداء والمكوّنات والحساسية للحركة حسب الجهاز',
            icon: Icons.auto_fix_high_rounded,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              LxPillSelect<LxDeviceTier>(
                value: policy.deviceTier,
                icon: Icons.devices_rounded,
                items: LxDeviceTier.values,
                itemLabel: (LxDeviceTier tier) => switch (tier) {
                  LxDeviceTier.auto => 'تلقائي',
                  LxDeviceTier.lowEnd => 'جهاز ضعيف',
                  LxDeviceTier.standard => 'جهاز متوسط',
                  LxDeviceTier.highEnd => 'جهاز قوي',
                },
                onSelected: (LxDeviceTier tier) =>
                    widget.onPolicyChanged(policy.copyWith(deviceTier: tier)),
              ),
              LxPillSelect<LxPerformanceMode>(
                value:
                    policy.forcePerformanceMode ?? LxPerformanceMode.balanced,
                icon: Icons.speed_rounded,
                items: LxPerformanceMode.values,
                itemLabel: (LxPerformanceMode mode) => switch (mode) {
                  LxPerformanceMode.full => 'أداء كامل',
                  LxPerformanceMode.balanced => 'متوازن',
                  LxPerformanceMode.reduced => 'مخفض',
                  LxPerformanceMode.minimal => 'أدنى حد',
                },
                onSelected: (LxPerformanceMode mode) => widget.onPolicyChanged(
                  policy.copyWith(forcePerformanceMode: mode),
                ),
              ),
              _LabeledSwitch(
                label: 'تخفيف الحركة',
                value: widget.preferReducedMotion,
                onChanged: (bool value) => widget.onPolicyChanged(
                  policy.copyWith(preferReducedMotion: value),
                ),
              ),
              _LabeledSwitch(
                label: 'كثافة مضغوطة',
                value: policy.preferCompactDensity,
                onChanged: (bool value) => widget.onPolicyChanged(
                  policy.copyWith(preferCompactDensity: value),
                ),
              ),
              _LabeledSwitch(
                label: 'تباين عالٍ',
                value: widget.highContrast,
                onChanged: widget.onHighContrastChanged,
              ),
              LxButton(
                label: 'إلغاء القيود',
                variant: LxButtonVariant.secondary,
                size: LxButtonSize.small,
                icon: Icons.restart_alt_rounded,
                onPressed: () =>
                    widget.onPolicyChanged(LxAdaptivePolicy.standard),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              LxStatusChip(
                label: 'performance: ${adaptive.performanceMode.name}',
                icon: Icons.speed_rounded,
              ),
              LxStatusChip(
                label: 'density: ${adaptive.density.name}',
                icon: Icons.density_medium_rounded,
              ),
              LxStatusChip(
                label: 'device: ${adaptive.deviceType.name}',
                tone: LxStatusTone.neutral,
                icon: Icons.devices_rounded,
              ),
              LxStatusChip(
                label: 'motion: ${adaptive.effectiveMotion ? 'on' : 'off'}',
                tone: adaptive.effectiveMotion
                    ? LxStatusTone.success
                    : LxStatusTone.warning,
                icon: Icons.animation_rounded,
              ),
              LxStatusChip(
                label: '3D: ${adaptive.effective3D ? 'on' : 'off'}',
                tone: adaptive.effective3D
                    ? LxStatusTone.success
                    : LxStatusTone.neutral,
                icon: Icons.view_in_ar_rounded,
              ),
              LxStatusChip(
                label: 'blur: ${adaptive.effectiveBlur ? 'on' : 'off'}',
                tone: adaptive.effectiveBlur
                    ? LxStatusTone.success
                    : LxStatusTone.neutral,
                icon: Icons.blur_on_rounded,
              ),
              LxStatusChip(
                label: 'lighting: ${adaptive.effectiveLighting ? 'on' : 'off'}',
                tone: adaptive.effectiveLighting
                    ? LxStatusTone.success
                    : LxStatusTone.neutral,
                icon: Icons.light_mode_rounded,
              ),
              LxStatusChip(
                label: 'shadow ×${adaptive.shadowScale.toStringAsFixed(2)}',
                tone: LxStatusTone.neutral,
                icon: Icons.layers_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact inline switch with a readable label.
class _LabeledSwitch extends StatelessWidget {
  const _LabeledSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        LxText.label(label),
        const SizedBox(width: 8),
        LxSwitch(value: value, onChanged: onChanged),
      ],
    );
  }
}
