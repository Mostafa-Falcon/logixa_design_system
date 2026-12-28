import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_navigation_types.dart';

/// Standalone clickable breadcrumb trail for sub-pages, detail views, and
/// nested ERP forms.
class LxBreadcrumbs extends StatelessWidget {
  const LxBreadcrumbs({super.key, required this.items});

  final List<LxBreadcrumbItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: <Widget>[
        for (var i = 0; i < items.length; i++) ...<Widget>[
          // Each crumb is announced once as a selectable button; the final
          // crumb represents the current page and is marked as selected.
          Semantics(
            button: items[i].onTap != null,
            selected: i == items.length - 1,
            enabled: items[i].onTap != null,
            label: items[i].label,
            child: ExcludeSemantics(
              child: InkWell(
                onTap: items[i].onTap,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (items[i].icon != null) ...<Widget>[
                        Icon(
                          items[i].icon,
                          size: 15,
                          color: i == items.length - 1
                              ? palette.primary
                              : palette.textMuted,
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        items[i].label,
                        style: i == items.length - 1
                            ? tokens.label.copyWith(color: palette.primary)
                            : tokens.caption.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (i < items.length - 1)
            // Decorative separator: assistive tech already hears the crumb
            // labels in order, so the chevron icon is excluded.
            ExcludeSemantics(
              child: Icon(
                Icons.chevron_left_rounded,
                size: 16,
                color: palette.textMuted,
              ),
            ),
        ],
      ],
    );
  }
}
