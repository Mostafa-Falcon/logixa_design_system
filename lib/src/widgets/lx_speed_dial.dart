import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Quick action item for [LxSpeedDial].
@immutable
class LxSpeedDialAction {
  const LxSpeedDialAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
}

/// 3D expandable Floating Action Button speed-dial for mobile apps and quick
/// desktop POS shortcuts.
class LxSpeedDial extends StatefulWidget {
  const LxSpeedDial({
    super.key,
    required this.actions,
    this.icon = Icons.add_rounded,
    this.activeIcon = Icons.close_rounded,
    this.tooltip = 'إجراء سريع',
  });

  final List<LxSpeedDialAction> actions;
  final IconData icon;
  final IconData activeIcon;
  final String tooltip;

  @override
  State<LxSpeedDial> createState() => _LxSpeedDialState();
}

class _LxSpeedDialState extends State<LxSpeedDial> {
  bool _open = false;

  void _toggle() => setState(() => _open = !_open);

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        if (_open)
          for (final action in widget.actions)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // The visible label sits beside the circle; keep it out of
                  // the semantics tree so the button's own label is the only
                  // announcement (no duplicate "New invoice" reading).
                  ExcludeSemantics(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: palette.surface3DGradient,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: palette.border),
                        boxShadow: tokens.cardShadows,
                      ),
                      child: Text(action.label, style: tokens.label),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // The visible label sits beside the circle, so let the
                  // button's accessible name carry it for screen readers.
                  Semantics(
                    button: true,
                    label: action.label,
                    child: ExcludeSemantics(
                      child: InkWell(
                        onTap: () {
                          setState(() => _open = false);
                          action.onTap();
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: action.color ?? palette.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: palette.border),
                            boxShadow: tokens.cardShadows,
                          ),
                          child: Icon(
                            action.icon,
                            size: 20,
                            color: action.color != null
                                ? Colors.white
                                : palette.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        // The FAB toggles the list, so expose its open state to assistive
        // tech and label it with the provided tooltip text.
        Semantics(
          button: true,
          expanded: _open,
          label: widget.tooltip,
          child: ExcludeSemantics(
            child: Tooltip(
              message: widget.tooltip,
              child: GestureDetector(
                onTap: _toggle,
                child: AnimatedContainer(
                  duration: context.lxMotionDuration(tokens.motionDuration),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: palette.primaryGradient,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                    boxShadow: tokens.elevatedShadows,
                  ),
                  child: AnimatedRotation(
                    turns: _open ? 0.125 : 0,
                    duration: context.lxMotionDuration(tokens.motionDuration),
                    child: Icon(
                      _open ? widget.activeIcon : widget.icon,
                      size: 26,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
