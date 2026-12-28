import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Visual variant for [LxInput].
enum LxInputVariant { outlined, filled, pill, underlined }

/// Size preset for [LxInput].
enum LxInputSize { small, medium, large }

/// Semantic feedback state for [LxInput].
enum LxInputStatus { normal, success, warning, error, loading }

/// Comprehensive labeled text field covering all ERP & mobile input states:
/// variants (`outlined`, `filled`, `pill`, `underlined`), sizes, validation
/// states (`success`, `warning`, `error`, `loading`), password toggle,
/// clear button, keyboard shortcut badge, character counter, and RTL/LTR.
class LxInput extends StatefulWidget {
  const LxInput({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.hint,
    this.helperText,
    this.statusMessage,
    this.icon,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
    this.showCounter = false,
    this.clearable = false,
    this.prefixText,
    this.suffixText,
    this.keyboardShortcut,
    this.suffix,
    this.onChanged,
    this.onFieldSubmitted,
    this.onClear,
    this.onTap,
    this.readOnly = false,
    this.enabled = true,
    this.ltrText = false,
    this.focusNode,
    this.variant = LxInputVariant.outlined,
    this.size = LxInputSize.medium,
    this.status = LxInputStatus.normal,
    this.requiredField = false,
    this.textAlign,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;
  final String? helperText;
  final String? statusMessage;
  final IconData? icon;
  final String? Function(String?)? validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? maxLength;
  final bool showCounter;
  final bool clearable;
  final String? prefixText;
  final String? suffixText;
  final String? keyboardShortcut;
  final Widget? suffix;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final VoidCallback? onClear;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool enabled;
  final bool ltrText;
  final FocusNode? focusNode;
  final LxInputVariant variant;
  final LxInputSize size;
  final LxInputStatus status;
  final bool requiredField;
  final TextAlign? textAlign;

  @override
  State<LxInput> createState() => _LxInputState();
}

class _LxInputState extends State<LxInput> {
  late bool _obscured;
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
    if (widget.controller == null) {
      _internalController = TextEditingController(text: widget.initialValue);
    }
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
  }

  @override
  void didUpdateWidget(covariant LxInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _internalController?.dispose();
      _internalController = widget.controller == null
          ? TextEditingController(text: widget.initialValue)
          : null;
    }
    if (oldWidget.focusNode != widget.focusNode) {
      _internalFocusNode?.dispose();
      _internalFocusNode = widget.focusNode == null ? FocusNode() : null;
    }
  }

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    final radiusValue = switch (widget.variant) {
      LxInputVariant.pill => 999.0,
      LxInputVariant.underlined => 0.0,
      _ => (tokens.radius - 4).clamp(8, 16).toDouble(),
    };
    final borderRadius = BorderRadius.circular(radiusValue);

    final statusColor = switch (widget.status) {
      LxInputStatus.success => tokens.semanticColors.success,
      LxInputStatus.warning => tokens.semanticColors.warning,
      LxInputStatus.error => tokens.semanticColors.danger,
      _ => palette.primary,
    };

    final borderColor = switch (widget.status) {
      LxInputStatus.success => tokens.semanticColors.success,
      LxInputStatus.warning => tokens.semanticColors.warning,
      LxInputStatus.error => tokens.semanticColors.danger,
      _ => palette.border,
    };

    final verticalPad = switch (widget.size) {
      LxInputSize.small => 10.0,
      LxInputSize.medium => 14.0,
      LxInputSize.large => 18.0,
    };

    final enabledBorder = widget.variant == LxInputVariant.underlined
        ? UnderlineInputBorder(borderSide: BorderSide(color: borderColor))
        : OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(
              color:
                  widget.variant == LxInputVariant.filled &&
                      widget.status == LxInputStatus.normal
                  ? Colors.transparent
                  : borderColor,
            ),
          );

    final focusedBorder = widget.variant == LxInputVariant.underlined
        ? UnderlineInputBorder(
            borderSide: BorderSide(color: statusColor, width: 1.8),
          )
        : OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: statusColor, width: 1.6),
          );

    final trailingItems = <Widget>[];

    if (widget.status == LxInputStatus.loading) {
      trailingItems.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: palette.primary,
            ),
          ),
        ),
      );
    } else if (widget.status == LxInputStatus.success &&
        widget.suffix == null) {
      trailingItems.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: tokens.semanticColors.success,
          ),
        ),
      );
    } else if (widget.status == LxInputStatus.warning &&
        widget.suffix == null) {
      trailingItems.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: tokens.semanticColors.warning,
          ),
        ),
      );
    }

    if (widget.clearable && widget.enabled && !widget.readOnly) {
      trailingItems.add(
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _effectiveController,
          builder:
              (BuildContext context, TextEditingValue value, Widget? child) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  onPressed: () {
                    _effectiveController.clear();
                    widget.onChanged?.call('');
                    widget.onClear?.call();
                  },
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 17,
                    color: palette.textMuted,
                  ),
                  visualDensity: VisualDensity.compact,
                );
              },
        ),
      );
    }

    if (widget.obscureText && widget.suffix == null) {
      trailingItems.add(
        IconButton(
          onPressed: () => setState(() => _obscured = !_obscured),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          padding: EdgeInsets.zero,
          icon: Icon(
            _obscured
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            size: 19,
            color: palette.textMuted,
          ),
          visualDensity: VisualDensity.compact,
        ),
      );
    }

    if (widget.keyboardShortcut != null) {
      trailingItems.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: palette.effectiveSurfaceSubtle,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: palette.border),
            ),
            child: Text(
              widget.keyboardShortcut!,
              style: tokens.caption.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }

    if (widget.suffix != null) {
      trailingItems.add(widget.suffix!);
    }

    final Widget? suffixWidget = trailingItems.isEmpty
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: trailingItems,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.label.isNotEmpty) ...<Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(widget.label, style: tokens.label),
              if (widget.requiredField)
                Text(
                  ' *',
                  style: tokens.label.copyWith(
                    color: tokens.semanticColors.danger,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 7),
        ],
        TextFormField(
          controller: _effectiveController,
          focusNode: _effectiveFocusNode,
          validator: widget.validator,
          obscureText: widget.obscureText && _obscured,
          keyboardType: widget.keyboardType,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          maxLength: widget.maxLength,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          onTap: widget.onTap,
          readOnly: widget.readOnly,
          enabled: widget.enabled,
          textDirection: widget.ltrText ? TextDirection.ltr : null,
          textAlign: widget.textAlign ?? TextAlign.start,
          style: tokens.body.copyWith(color: palette.textPrimary),
          decoration: InputDecoration(
            hintText: widget.hint,
            helperText: widget.statusMessage ?? widget.helperText,
            helperStyle: tokens.caption.copyWith(
              color: widget.status == LxInputStatus.normal
                  ? palette.textMuted
                  : statusColor,
            ),
            counterText: widget.showCounter ? null : '',
            prefixText: widget.prefixText,
            suffixText: widget.suffixText,
            filled: widget.variant != LxInputVariant.underlined,
            fillColor: !widget.enabled
                ? palette.effectiveSurfaceSubtle
                : widget.variant == LxInputVariant.filled
                ? palette.effectiveSurfaceSubtle
                : palette.surface,
            contentPadding: EdgeInsets.symmetric(
              horizontal: widget.variant == LxInputVariant.pill ? 18 : 14,
              vertical: verticalPad,
            ),
            prefixIcon: widget.icon != null
                ? Icon(widget.icon, size: 20, color: palette.textMuted)
                : null,
            suffixIcon: suffixWidget,
            border: enabledBorder,
            enabledBorder: enabledBorder,
            focusedBorder: focusedBorder,
          ),
        ),
      ],
    );
  }
}
