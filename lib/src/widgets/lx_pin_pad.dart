import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// 3D numeric PIN keypad for POS cashier switching, employee lock screens,
/// and mobile security verification, with optional biometric button.
class LxPinPad extends StatefulWidget {
  const LxPinPad({
    super.key,
    required this.onCompleted,
    this.pinLength = 4,
    this.title,
    this.subtitle,
    this.hasError = false,
    this.onChanged,
    this.onBiometricTap,
  });

  final int pinLength;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onBiometricTap;
  final String? title;
  final String? subtitle;
  final bool hasError;

  @override
  State<LxPinPad> createState() => _LxPinPadState();
}

class _LxPinPadState extends State<LxPinPad> {
  String _pin = '';

  void _pressDigit(String digit) {
    if (_pin.length >= widget.pinLength) return;
    setState(() => _pin += digit);
    widget.onChanged?.call(_pin);
    if (_pin.length == widget.pinLength) {
      widget.onCompleted(_pin);
    }
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
    widget.onChanged?.call(_pin);
  }

  void _clear() {
    if (_pin.isEmpty) return;
    setState(() => _pin = '');
    widget.onChanged?.call(_pin);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (widget.title != null) ...<Widget>[
              Text(widget.title!, style: tokens.heading),
              const SizedBox(height: 4),
            ],
            if (widget.subtitle != null) ...<Widget>[
              Text(widget.subtitle!, style: tokens.caption),
              const SizedBox(height: 16),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(widget.pinLength, (int i) {
                final filled = i < _pin.length;
                return AnimatedContainer(
                  duration: context.lxMotionDuration(tokens.motionDuration),
                  width: 16,
                  height: 16,
                  margin: const EdgeInsets.symmetric(horizontal: 7),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: filled && !widget.hasError
                        ? palette.primaryGradient
                        : null,
                    color: widget.hasError
                        ? palette.danger
                        : filled
                        ? null
                        : palette.effectiveSurfaceSubtle,
                    border: Border.all(
                      color: widget.hasError
                          ? palette.danger
                          : filled
                          ? Colors.transparent
                          : palette.border,
                    ),
                    boxShadow: filled && !widget.hasError
                        ? tokens.navGlowShadows
                        : null,
                  ),
                );
              }),
            ),
            const SizedBox(height: 22),
            for (final row in const <List<String>>[
              <String>['1', '2', '3'],
              <String>['4', '5', '6'],
              <String>['7', '8', '9'],
            ]) ...<Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  for (final digit in row)
                    _PinKey(label: digit, onTap: () => _pressDigit(digit)),
                ],
              ),
              const SizedBox(height: 12),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                if (widget.onBiometricTap != null)
                  _PinKey(
                    icon: Icons.fingerprint_rounded,
                    tint: palette.primary,
                    onTap: widget.onBiometricTap!,
                  )
                else
                  _PinKey(icon: Icons.clear_all_rounded, onTap: _clear),
                _PinKey(label: '0', onTap: () => _pressDigit('0')),
                _PinKey(icon: Icons.backspace_outlined, onTap: _backspace),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({required this.onTap, this.label, this.icon, this.tint});

  final String? label;
  final IconData? icon;
  final Color? tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 66,
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: palette.cardGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.border),
          boxShadow: tokens.cardShadows,
        ),
        child: icon != null
            ? Icon(icon, size: 22, color: tint ?? palette.textSecondary)
            : Text(label ?? '', style: tokens.heading.copyWith(fontSize: 21)),
      ),
    );
  }
}
