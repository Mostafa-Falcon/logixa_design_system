import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// 3D OTP / PIN verification input boxes with automatic focus progression,
/// paste support, and error highlighting.
class LxOtpInput extends StatefulWidget {
  const LxOtpInput({
    super.key,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.obscureText = false,
    this.hasError = false,
    this.label,
  });

  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool obscureText;
  final bool hasError;
  final String? label;

  @override
  State<LxOtpInput> createState() => _LxOtpInputState();
}

class _LxOtpInputState extends State<LxOtpInput> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List<TextEditingController>.generate(
      widget.length,
      (_) => TextEditingController(),
    );
    _focusNodes = List<FocusNode>.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _code =>
      _controllers.map((TextEditingController c) => c.text).join();

  void _handleChanged(int index, String value) {
    if (value.length > 1) {
      final chars = value.replaceAll(RegExp(r'\s+'), '').split('');
      for (var i = 0; i < widget.length && i < chars.length; i++) {
        _controllers[i].text = chars[i];
      }
      final target = chars.length.clamp(0, widget.length - 1);
      _focusNodes[target].requestFocus();
    } else if (value.isNotEmpty && index + 1 < widget.length) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    final current = _code;
    widget.onChanged?.call(current);
    if (current.length == widget.length) {
      widget.onCompleted?.call(current);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (widget.label != null) ...<Widget>[
            Text(widget.label!, style: tokens.label),
            const SizedBox(height: 10),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: <Widget>[
              for (var i = 0; i < widget.length; i++)
                SizedBox(
                  width: 46,
                  height: 54,
                  child: AnimatedContainer(
                    duration: context.lxMotionDuration(tokens.motionDuration),
                    decoration: BoxDecoration(
                      gradient: palette.cardGradient,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: widget.hasError
                            ? palette.danger
                            : _focusNodes[i].hasFocus
                            ? palette.primary
                            : _controllers[i].text.isNotEmpty
                            ? palette.primary.withValues(alpha: 0.45)
                            : palette.border,
                        width: _focusNodes[i].hasFocus ? 1.8 : 1.2,
                      ),
                      boxShadow: _focusNodes[i].hasFocus
                          ? tokens.navGlowShadows
                          : tokens.cardShadows,
                    ),
                    child: TextField(
                      controller: _controllers[i],
                      focusNode: _focusNodes[i],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      obscureText: widget.obscureText,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      style: tokens.heading.copyWith(fontSize: 20),
                      onChanged: (String v) => _handleChanged(i, v),
                      decoration: const InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
