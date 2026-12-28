import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_input.dart';

/// Shows a brand-consistent 3D confirmation dialog and returns the user's choice.
Future<bool?> showLxConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool danger = false,
  IconData? icon,
  Widget? body,
}) {
  return showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      final tokens = LxTokens.of(dialogContext);
      final palette = tokens.palette;
      final toneColor = danger ? palette.danger : palette.primary;

      return Directionality(
        textDirection: tokens.textDirection,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: palette.surface3DGradient,
                borderRadius: BorderRadius.circular(tokens.radius + 4),
                border: Border.all(color: palette.border),
                boxShadow: tokens.floatingShadows,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: toneColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: toneColor.withValues(alpha: 0.24),
                          ),
                        ),
                        child: Icon(
                          icon ??
                              (danger
                                  ? Icons.warning_amber_rounded
                                  : Icons.help_outline_rounded),
                          color: toneColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(title, style: tokens.heading)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(message, style: tokens.body),
                  if (body != null) ...<Widget>[
                    const SizedBox(height: 14),
                    body,
                  ],
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      LxButton(
                        label: cancelLabel,
                        variant: LxButtonVariant.secondary,
                        onPressed: () => Navigator.pop(dialogContext, false),
                      ),
                      const SizedBox(width: 10),
                      LxButton(
                        label: confirmLabel,
                        variant: danger
                            ? LxButtonVariant.danger
                            : LxButtonVariant.primary,
                        onPressed: () => Navigator.pop(dialogContext, true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Shows a 3D single-field input dialog (e.g. cancellation reason, quick
/// discount, invoice note) and returns the entered text or `null` if cancelled.
Future<String?> showLxPromptDialog({
  required BuildContext context,
  required String title,
  required String inputLabel,
  String? message,
  String? hint,
  String initialValue = '',
  String confirmLabel = 'تأكيد',
  String cancelLabel = 'إلغاء',
  String? Function(String?)? validator,
  int maxLines = 1,
  TextInputType? keyboardType,
  IconData icon = Icons.edit_note_rounded,
}) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext dialogContext) {
      return _LxPromptDialogBody(
        title: title,
        inputLabel: inputLabel,
        message: message,
        hint: hint,
        initialValue: initialValue,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        validator: validator,
        maxLines: maxLines,
        keyboardType: keyboardType,
        icon: icon,
      );
    },
  );
}

class _LxPromptDialogBody extends StatefulWidget {
  const _LxPromptDialogBody({
    required this.title,
    required this.inputLabel,
    required this.initialValue,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.maxLines,
    required this.icon,
    this.message,
    this.hint,
    this.validator,
    this.keyboardType,
  });

  final String title;
  final String inputLabel;
  final String? message;
  final String? hint;
  final String initialValue;
  final String confirmLabel;
  final String cancelLabel;
  final String? Function(String?)? validator;
  final int maxLines;
  final TextInputType? keyboardType;
  final IconData icon;

  @override
  State<_LxPromptDialogBody> createState() => _LxPromptDialogBodyState();
}

class _LxPromptDialogBodyState extends State<_LxPromptDialogBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? true)) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Directionality(
      textDirection: tokens.textDirection,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: palette.surface3DGradient,
              borderRadius: BorderRadius.circular(tokens.radius + 4),
              border: Border.all(color: palette.border),
              boxShadow: tokens.floatingShadows,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: palette.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          widget.icon,
                          color: palette.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(widget.title, style: tokens.heading),
                      ),
                    ],
                  ),
                  if (widget.message != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(widget.message!, style: tokens.body),
                  ],
                  const SizedBox(height: 16),
                  LxInput(
                    label: widget.inputLabel,
                    controller: _controller,
                    hint: widget.hint,
                    maxLines: widget.maxLines,
                    keyboardType: widget.keyboardType,
                    validator: widget.validator,
                    onFieldSubmitted: widget.maxLines == 1
                        ? (_) => _submit()
                        : null,
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      LxButton(
                        label: widget.cancelLabel,
                        variant: LxButtonVariant.secondary,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 10),
                      LxButton(label: widget.confirmLabel, onPressed: _submit),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
