import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_empty_state.dart';
import 'package:logixa_design_system/src/widgets/lx_search_bar.dart';
import 'package:logixa_design_system/src/widgets/lx_sheet.dart';

/// Opens a responsive, searchable 3D picker modal (`BottomSheet` on mobile,
/// centered `Dialog` on desktop/tablet) and returns the selected item.
Future<T?> showLxPickerSheet<T>({
  required BuildContext context,
  required String title,
  required List<T> items,
  required String Function(T item) itemTitle,
  String? subtitle,
  T? selectedValue,
  String Function(T item)? itemSubtitle,
  Widget Function(BuildContext context, T item)? leadingBuilder,
  String searchHint = 'ابحث للاختيار...',
  String emptyTitle = 'لا توجد عناصر مطابقة',
  bool searchable = true,
}) {
  return showLxAdaptiveSheet<T>(
    context: context,
    title: title,
    subtitle: subtitle,
    builder: (BuildContext sheetContext) {
      return _PickerSheetContent<T>(
        items: items,
        itemTitle: itemTitle,
        selectedValue: selectedValue,
        itemSubtitle: itemSubtitle,
        leadingBuilder: leadingBuilder,
        searchHint: searchHint,
        emptyTitle: emptyTitle,
        searchable: searchable,
      );
    },
  );
}

class _PickerSheetContent<T> extends StatefulWidget {
  const _PickerSheetContent({
    required this.items,
    required this.itemTitle,
    required this.searchHint,
    required this.emptyTitle,
    required this.searchable,
    this.selectedValue,
    this.itemSubtitle,
    this.leadingBuilder,
  });

  final List<T> items;
  final String Function(T item) itemTitle;
  final T? selectedValue;
  final String Function(T item)? itemSubtitle;
  final Widget Function(BuildContext context, T item)? leadingBuilder;
  final String searchHint;
  final String emptyTitle;
  final bool searchable;

  @override
  State<_PickerSheetContent<T>> createState() => _PickerSheetContentState<T>();
}

class _PickerSheetContentState<T> extends State<_PickerSheetContent<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final q = _query.trim().toLowerCase();

    final filtered = q.isEmpty
        ? widget.items
        : widget.items.where((T item) {
            final t = widget.itemTitle(item).toLowerCase().contains(q);
            final s =
                widget.itemSubtitle?.call(item).toLowerCase().contains(q) ??
                false;
            return t || s;
          }).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.searchable) ...<Widget>[
          LxSearchBar(
            hint: widget.searchHint,
            expanded: true,
            onChanged: (String v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
        ],
        if (filtered.isEmpty)
          Center(child: LxEmptyState(title: widget.emptyTitle))
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 340),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (BuildContext itemContext, int index) {
                final item = filtered[index];
                final isSelected = item == widget.selectedValue;
                final sub = widget.itemSubtitle?.call(item);

                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.of(context).pop(item),
                  child: AnimatedContainer(
                    duration: context.lxMotionDuration(tokens.motionDuration),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? palette.primary.withValues(alpha: 0.1)
                          : palette.effectiveSurfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? palette.primary.withValues(alpha: 0.35)
                            : palette.border,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        if (widget.leadingBuilder != null) ...<Widget>[
                          widget.leadingBuilder!(itemContext, item),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                widget.itemTitle(item),
                                style: tokens.label.copyWith(
                                  color: isSelected
                                      ? palette.primary
                                      : palette.textPrimary,
                                ),
                              ),
                              if (sub != null) Text(sub, style: tokens.caption),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 19,
                            color: palette.primary,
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
  }
}
