import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/overlays/lx_overlay_entry_controller.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_action_menu.dart';

/// Wraps any desktop row, card, or mobile item with a 3D context menu opened
/// via right-click (`onSecondaryTapDown`) on desktop or long-press on mobile.
class LxContextMenuRegion<T> extends StatefulWidget {
  const LxContextMenuRegion({
    super.key,
    required this.items,
    required this.onSelected,
    required this.child,
    this.menuWidth = 210,
    this.enableLongPress = true,
  });

  final List<LxActionMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final Widget child;
  final double menuWidth;
  final bool enableLongPress;

  @override
  State<LxContextMenuRegion<T>> createState() => _LxContextMenuRegionState<T>();
}

class _LxContextMenuRegionState<T> extends State<LxContextMenuRegion<T>> {
  final LxOverlayEntryController _overlayController =
      LxOverlayEntryController();

  void _showAt(Offset globalPos) {
    _remove();
    if (widget.items.isEmpty) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final screen = MediaQuery.sizeOf(context);
    final width = widget.menuWidth.clamp(150.0, screen.width - 24);
    final estimatedHeight = (widget.items.length * 42.0 + 16.0).clamp(
      60.0,
      340.0,
    );

    final left = globalPos.dx.clamp(
      12.0,
      (screen.width - width - 12.0).clamp(12.0, screen.width),
    );
    final top = globalPos.dy.clamp(
      12.0,
      (screen.height - estimatedHeight - 12.0).clamp(12.0, screen.height),
    );

    _overlayController.show(
      context,
      builder: (BuildContext _) {
        return Stack(
          children: <Widget>[
            Positioned(
              left: left,
              top: top,
              width: width,
              child: TapRegion(
                onTapOutside: (_) => _remove(),
                child: CallbackShortcuts(
                  bindings: <ShortcutActivator, VoidCallback>{
                    const SingleActivator(LogicalKeyboardKey.escape): _remove,
                  },
                  child: Material(
                    color: Colors.transparent,
                    child: Directionality(
                      textDirection: tokens.textDirection,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 340),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: palette.surface3DGradient,
                            borderRadius: BorderRadius.circular(tokens.radius),
                            border: Border.all(color: palette.border),
                            boxShadow: tokens.floatingShadows,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(6),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                for (final item in widget.items) ...<Widget>[
                                  if (item.dividerBefore)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: Divider(
                                        color: palette.border,
                                        height: 1,
                                      ),
                                    ),
                                  _ContextItemTile<T>(
                                    item: item,
                                    onTap: () {
                                      _remove();
                                      widget.onSelected(item.value);
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _remove() {
    _overlayController.remove();
  }

  @override
  void dispose() {
    _overlayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onSecondaryTapDown: (TapDownDetails d) => _showAt(d.globalPosition),
      onLongPressStart: widget.enableLongPress
          ? (LongPressStartDetails d) => _showAt(d.globalPosition)
          : null,
      child: widget.child,
    );
  }
}

class _ContextItemTile<T> extends StatelessWidget {
  const _ContextItemTile({required this.item, required this.onTap});

  final LxActionMenuItem<T> item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final color = item.isDanger
        ? palette.danger
        : (item.color ?? palette.textPrimary);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Row(
          children: <Widget>[
            if (item.icon != null) ...<Widget>[
              Icon(item.icon, size: 17, color: color),
              const SizedBox(width: 9),
            ],
            Expanded(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tokens.label.copyWith(fontSize: 13, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
