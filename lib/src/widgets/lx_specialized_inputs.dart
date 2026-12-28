import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_date_picker.dart';

/// Specialized monetary input with currency pill badge and decimal filtering.
class LxCurrencyInput extends StatelessWidget {
  const LxCurrencyInput({
    super.key,
    required this.label,
    this.controller,
    this.currency = 'ج.م',
    this.hint = '0.00',
    this.onChanged,
    this.validator,
    this.enabled = true,
  });

  final String label;
  final TextEditingController? controller;
  final String currency;
  final String hint;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final radius = BorderRadius.circular(
      (tokens.radius - 4).clamp(8, 16).toDouble(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label, style: tokens.label),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          enabled: enabled,
          onChanged: onChanged,
          validator: validator,
          textDirection: TextDirection.ltr,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          style: tokens.subheading.copyWith(color: palette.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              Icons.payments_outlined,
              size: 19,
              color: palette.textMuted,
            ),
            suffixIcon: Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              width: 56,
              decoration: BoxDecoration(
                color: palette.effectiveSurfaceSubtle,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: palette.border),
              ),
              child: Text(
                currency,
                style: tokens.label.copyWith(
                  color: palette.primary,
                  fontSize: 12.5,
                ),
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: palette.border),
            ),
          ),
        ),
      ],
    );
  }
}

/// Phone number input with country dial-code badge and LTR digit enforcement.
class LxPhoneInput extends StatelessWidget {
  const LxPhoneInput({
    super.key,
    this.label = 'رقم الهاتف',
    this.controller,
    this.countryCode = '+20',
    this.hint = '10XXXXXXXX',
    this.onChanged,
    this.validator,
  });

  final String label;
  final TextEditingController? controller;
  final String countryCode;
  final String hint;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final radius = BorderRadius.circular(
      (tokens.radius - 4).clamp(8, 16).toDouble(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label, style: tokens.label),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          onChanged: onChanged,
          validator: validator,
          textDirection: TextDirection.ltr,
          keyboardType: TextInputType.phone,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          style: tokens.body.copyWith(color: palette.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              width: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.effectiveSurfaceSubtle,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: palette.border),
              ),
              child: Text(
                countryCode,
                textDirection: TextDirection.ltr,
                style: tokens.label.copyWith(
                  color: palette.primary,
                  fontSize: 12.5,
                ),
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: palette.border),
            ),
          ),
        ),
      ],
    );
  }
}

/// Labeled time-of-day picker field for shifts, delivery slots, and reminders.
class LxTimePickerField extends StatelessWidget {
  const LxTimePickerField({
    super.key,
    required this.label,
    required this.onChanged,
    this.value,
    this.hint = 'اختر الوقت',
  });

  final String label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?> onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final radius = (tokens.radius - 4).clamp(8, 16).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label, style: tokens.label),
        const SizedBox(height: 7),
        InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: () async {
            final picked = await showLxTimePicker(
              context: context,
              initialTime: value,
              title: label,
            );
            if (picked != null) onChanged(picked);
          },
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.access_time_rounded,
                  size: 19,
                  color: palette.textMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    value != null ? value!.format(context) : hint,
                    style: value != null
                        ? tokens.body.copyWith(color: palette.textPrimary)
                        : tokens.caption,
                  ),
                ),
                if (value != null)
                  InkWell(
                    onTap: () => onChanged(null),
                    child: Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: palette.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Branded range slider with live min/max value badges for store price filters
/// or delivery radius controls.
class LxRangeSliderField extends StatelessWidget {
  const LxRangeSliderField({
    super.key,
    required this.label,
    required this.values,
    required this.min,
    required this.max,
    required this.onChanged,
    this.unit = '',
    this.divisions,
  });

  final String label;
  final RangeValues values;
  final double min;
  final double max;
  final ValueChanged<RangeValues> onChanged;
  final String unit;
  final int? divisions;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final suffix = unit.isEmpty ? '' : ' $unit';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(label, style: tokens.label)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${values.start.round()}$suffix  -  ${values.end.round()}$suffix',
                style: tokens.caption.copyWith(
                  color: palette.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        RangeSlider(
          values: values,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: palette.primary,
          inactiveColor: palette.border,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// Single-value 3D slider with live value pill for delivery radius, discount
/// percentage, or font/depth settings.
class LxSliderField extends StatelessWidget {
  const LxSliderField({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.unit = '',
    this.divisions,
    this.fractionDigits = 0,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final String unit;
  final int? divisions;
  final int fractionDigits;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final suffix = unit.isEmpty ? '' : ' $unit';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(label, style: tokens.label)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${value.toStringAsFixed(fractionDigits)}$suffix',
                style: tokens.caption.copyWith(
                  color: palette.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          activeColor: palette.primary,
          inactiveColor: palette.border,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// Labeled numeric input with `-` / `+` 3D stepper buttons for ERP quantities,
/// stock counts, and tax/discount percentages.
class LxNumberStepperField extends StatelessWidget {
  const LxNumberStepperField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 999999,
    this.step = 1,
    this.unit,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final int step;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final radius = (tokens.radius - 4).clamp(8, 16).toDouble();
    final canDec = value - step >= min;
    final canInc = value + step <= max;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label, style: tokens.label),
        const SizedBox(height: 7),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            gradient: palette.cardGradient,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: <Widget>[
              _StepperSquare(
                icon: Icons.remove_rounded,
                enabled: canDec,
                onTap: () => onChanged((value - step).clamp(min, max)),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    unit != null ? '$value $unit' : '$value',
                    style: tokens.subheading.copyWith(fontSize: 15),
                  ),
                ),
              ),
              _StepperSquare(
                icon: Icons.add_rounded,
                enabled: canInc,
                primary: true,
                onTap: () => onChanged((value + step).clamp(min, max)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepperSquare extends StatelessWidget {
  const _StepperSquare({
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final palette = LxTokens.of(context).palette;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          gradient: primary && enabled ? palette.primaryGradient : null,
          color: primary ? null : palette.effectiveSurfaceSubtle,
          borderRadius: BorderRadius.circular(10),
          border: primary ? null : Border.all(color: palette.border),
        ),
        child: Icon(
          icon,
          size: 18,
          color: !enabled
              ? palette.textMuted
              : primary
              ? Colors.white
              : palette.textPrimary,
        ),
      ),
    );
  }
}
