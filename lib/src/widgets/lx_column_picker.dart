import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_popover.dart';

/// Column visibility toggle descriptor for [LxColumnPicker].
@immutable
class LxColumnOption {
  const LxColumnOption({
    required this.key,
    required this.label,
    required this.visible,
  });

  final String key;
  final String label;
  final bool visible;
}

/// Enterprise data-table column visibility popover button ("تخصيص الأعمدة").
///
/// Opens cleanly below the button and stays open while the user toggles
/// multiple columns at once, dismissing on outside tap or Escape.
class LxColumnPicker extends StatefulWidget {
  const LxColumnPicker({
    super.key,
    required this.columns,
    required this.onToggle,
    this.buttonLabel = 'تخصيص الأعمدة',
    this.headerLabel = 'إظهار وإخفاء الأعمدة',
  });

  final List<LxColumnOption> columns;
  final ValueChanged<String> onToggle;
  final String buttonLabel;
  final String headerLabel;

  @override
  State<LxColumnPicker> createState() => _LxColumnPickerState();
}

class _LxColumnPickerState extends State<LxColumnPicker> {
  final LxPopoverController _popover = LxPopoverController();

  @override
  void didUpdateWidget(covariant LxColumnPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.columns != widget.columns) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _popover.refresh();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return LxPopover(
      controller: _popover,
      width: 240,
      maxHeight: 340,
      triggerBuilder: (BuildContext _, bool isOpen, VoidCallback toggle) {
        return Tooltip(
          message: widget.buttonLabel,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: toggle,
              child: AnimatedContainer(
                duration: context.lxMotionDuration(tokens.motionDuration),
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  gradient: palette.cardGradient,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isOpen ? palette.primary : palette.border,
                    width: isOpen ? 1.4 : 1,
                  ),
                  boxShadow: tokens.enable3D ? tokens.pressedShadows : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.tune_rounded,
                      size: 16,
                      color: isOpen ? palette.primary : palette.textSecondary,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      widget.buttonLabel,
                      style: tokens.label.copyWith(
                        fontSize: 13,
                        color: isOpen ? palette.primary : palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      contentBuilder: (BuildContext _, VoidCallback _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.view_column_rounded,
                    size: 16,
                    color: palette.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(widget.headerLabel, style: tokens.label),
                  ),
                ],
              ),
            ),
            Divider(color: palette.border, height: 1),
            Flexible(
              child: ListView.builder(
                padding: const EdgeInsets.all(6),
                shrinkWrap: true,
                itemCount: widget.columns.length,
                itemBuilder: (BuildContext _, int index) {
                  final col = widget.columns[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => widget.onToggle(col.key),
                    child: AnimatedContainer(
                      duration: context.lxMotionDuration(
                        const Duration(milliseconds: 120),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 1.5),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: col.visible
                            ? palette.primary.withValues(alpha: 0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            col.visible
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 18,
                            color: col.visible
                                ? palette.primary
                                : palette.textMuted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              col.label,
                              style: tokens.body.copyWith(
                                color: col.visible
                                    ? palette.textPrimary
                                    : palette.textMuted,
                                fontWeight: col.visible
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Compact SKU / barcode capsule for inventory tables and product cards.
class LxBarcodePill extends StatelessWidget {
  const LxBarcodePill({super.key, required this.code, this.onTap});

  final String code;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: palette.effectiveSurfaceSubtle,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.qr_code_2_rounded, size: 14, color: palette.textMuted),
            const SizedBox(width: 6),
            Text(
              code,
              textDirection: TextDirection.ltr,
              style: tokens.caption.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
