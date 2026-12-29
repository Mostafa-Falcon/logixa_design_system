import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Action or destination entry displayed inside [showLxCommandPalette].
@immutable
class LxCommandItem {
  const LxCommandItem({
    required this.id,
    required this.title,
    required this.onExecute,
    this.subtitle,
    this.group,
    this.icon = Icons.arrow_forward_rounded,
    this.shortcut,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String? group;
  final IconData icon;
  final String? shortcut;
  final VoidCallback onExecute;
}

/// Compact pill button for LxWindowBar or LxNavbar that triggers a global
/// command palette (`Ctrl+K`).
class LxCommandTrigger extends StatelessWidget {
  const LxCommandTrigger({
    super.key,
    required this.onTap,
    this.hint = 'بحث سريع أو أمر...',
    this.shortcut = 'Ctrl+K',
    this.width = 280,
  });

  final VoidCallback onTap;
  final String hint;
  final String shortcut;
  final double width;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: palette.effectiveSurfaceSubtle,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.search_rounded, size: 15, color: palette.textMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.caption,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: palette.border),
                  ),
                  child: Text(
                    shortcut,
                    textDirection: TextDirection.ltr,
                    style: tokens.caption.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a floating 3D command palette (`Ctrl+K`) with fuzzy filtering and
/// keyboard navigation (`↑`, `↓`, `Enter`, `Esc`).
Future<void> showLxCommandPalette({
  required BuildContext context,
  required List<LxCommandItem> items,
  String searchHint = 'ابحث عن شاشة أو إجراء...',
  String emptyLabel = 'لا توجد أوامر مطابقة',
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (BuildContext dialogContext) {
      return _CommandPaletteDialog(
        items: items,
        searchHint: searchHint,
        emptyLabel: emptyLabel,
      );
    },
  );
}

class _CommandPaletteDialog extends StatefulWidget {
  const _CommandPaletteDialog({
    required this.items,
    required this.searchHint,
    required this.emptyLabel,
  });

  final List<LxCommandItem> items;
  final String searchHint;
  final String emptyLabel;

  @override
  State<_CommandPaletteDialog> createState() => _CommandPaletteDialogState();
}

class _CommandPaletteDialogState extends State<_CommandPaletteDialog> {
  String _query = '';
  int _selected = 0;

  List<LxCommandItem> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.items;
    return widget.items.where((LxCommandItem item) {
      final t = item.title.toLowerCase().contains(q);
      final s = item.subtitle?.toLowerCase().contains(q) ?? false;
      final g = item.group?.toLowerCase().contains(q) ?? false;
      return t || s || g;
    }).toList();
  }

  void _runSelected(List<LxCommandItem> list) {
    if (list.isEmpty) return;
    final idx = _selected.clamp(0, list.length - 1);
    final chosen = list[idx];
    Navigator.of(context).pop();
    chosen.onExecute();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final results = _filtered;
    if (_selected >= results.length) {
      _selected = results.isEmpty ? 0 : results.length - 1;
    }

    return Directionality(
      textDirection: tokens.textDirection,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        alignment: Alignment.topCenter,
        insetPadding: const EdgeInsets.fromLTRB(20, 72, 20, 20),
        child: CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.arrowDown): () {
              if (results.isEmpty) return;
              setState(() => _selected = (_selected + 1) % results.length);
            },
            const SingleActivator(LogicalKeyboardKey.arrowUp): () {
              if (results.isEmpty) return;
              setState(
                () => _selected =
                    (_selected - 1 + results.length) % results.length,
              );
            },
            const SingleActivator(LogicalKeyboardKey.enter): () =>
                _runSelected(results),
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                Navigator.of(context).pop(),
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560, maxHeight: 460),
            child: Container(
              decoration: BoxDecoration(
                gradient: palette.surface3DGradient,
                borderRadius: BorderRadius.circular(tokens.radius + 4),
                border: Border.all(color: palette.border),
                boxShadow: tokens.floatingShadows,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.search_rounded,
                          color: palette.primary,
                          size: 21,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            autofocus: true,
                            onChanged: (String v) => setState(() {
                              _query = v;
                              _selected = 0;
                            }),
                            onSubmitted: (_) => _runSelected(results),
                            style: tokens.body.copyWith(
                              color: palette.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: widget.searchHint,
                              hintStyle: tokens.caption,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              isDense: true,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: palette.effectiveSurfaceSubtle,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(color: palette.border),
                          ),
                          child: Text(
                            'Esc',
                            style: tokens.caption.copyWith(fontSize: 10.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: palette.border, height: 1),
                  if (results.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(28),
                      child: Text(widget.emptyLabel, style: tokens.caption),
                    )
                  else
                    Flexible(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        shrinkWrap: true,
                        itemCount: results.length,
                        itemBuilder: (BuildContext _, int index) {
                          final item = results[index];
                          final active = index == _selected;
                          return InkWell(
                            onTap: () {
                              Navigator.of(context).pop();
                              item.onExecute();
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: AnimatedContainer(
                              duration: context.lxMotionDuration(
                                const Duration(milliseconds: 120),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? palette.primary.withValues(alpha: 0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: active
                                    ? Border.all(
                                        color: palette.primary.withValues(
                                          alpha: 0.3,
                                        ),
                                      )
                                    : null,
                              ),
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: active
                                          ? palette.primary
                                          : palette.effectiveSurfaceSubtle,
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Icon(
                                      item.icon,
                                      size: 17,
                                      color: active
                                          ? Colors.white
                                          : palette.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          item.title,
                                          style: tokens.label.copyWith(
                                            fontSize: 13.5,
                                          ),
                                        ),
                                        if (item.subtitle != null)
                                          Text(
                                            item.subtitle!,
                                            style: tokens.caption,
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (item.group != null) ...<Widget>[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.effectiveSurfaceSubtle,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        item.group!,
                                        style: tokens.caption.copyWith(
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  if (item.shortcut != null)
                                    Text(
                                      item.shortcut!,
                                      textDirection: TextDirection.ltr,
                                      style: tokens.caption.copyWith(
                                        color: palette.primary,
                                        fontWeight: FontWeight.w700,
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
