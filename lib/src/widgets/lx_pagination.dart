import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Responsive table and list pagination bar.
class LxPagination extends StatelessWidget {
  const LxPagination({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    this.summary,
  });

  /// 1-indexed active page.
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;
  final String? summary;

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1 && summary == null) return const SizedBox.shrink();

    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isMobile = LxResponsive.isMobile(context);
    final safeTotalPages = totalPages < 0 ? 0 : totalPages;
    final safeCurrentPage = safeTotalPages == 0
        ? 0
        : currentPage.clamp(1, safeTotalPages);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final pages = _visiblePages(safeCurrentPage, safeTotalPages);

    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _PageButton(
          icon: isRtl
              ? Icons.chevron_right_rounded
              : Icons.chevron_left_rounded,
          enabled: safeCurrentPage > 1,
          semanticLabel: 'Previous page',
          onTap: () => onPageChanged(safeCurrentPage - 1),
        ),
        const SizedBox(width: 6),
        if (isMobile)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '$safeCurrentPage / $safeTotalPages',
              style: tokens.label,
            ),
          )
        else
          for (final page in pages) ...<Widget>[
            _PageNumber(
              page: page,
              active: page == safeCurrentPage,
              onTap: () => onPageChanged(page),
            ),
            const SizedBox(width: 4),
          ],
        const SizedBox(width: 2),
        _PageButton(
          icon: isRtl
              ? Icons.chevron_left_rounded
              : Icons.chevron_right_rounded,
          enabled: safeCurrentPage < safeTotalPages,
          semanticLabel: 'Next page',
          onTap: () => onPageChanged(safeCurrentPage + 1),
        ),
      ],
    );

    if (summary == null) {
      return Align(alignment: AlignmentDirectional.centerEnd, child: controls);
    }

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: <Widget>[
        Text(
          summary!,
          style: tokens.caption.copyWith(color: palette.textSecondary),
        ),
        controls,
      ],
    );
  }

  List<int> _visiblePages(int current, int total) {
    if (total <= 5) {
      return List<int>.generate(total, (int i) => i + 1);
    }
    final start = (current - 2).clamp(1, total - 4);
    return List<int>.generate(5, (int i) => start + i);
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    required this.semanticLabel,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  /// Screen-reader label describing the arrow action.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = LxTokens.of(context).palette;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: palette.border),
            ),
            child: Icon(
              icon,
              size: 18,
              color: enabled ? palette.textPrimary : palette.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _PageNumber extends StatelessWidget {
  const _PageNumber({
    required this.page,
    required this.active,
    required this.onTap,
  });

  final int page;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return Semantics(
      button: true,
      selected: active,
      label: 'Page $page',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: AnimatedContainer(
            duration: context.lxMotionDuration(tokens.motionDuration),
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: active ? palette.primaryGradient : null,
              color: active ? null : palette.surface,
              borderRadius: BorderRadius.circular(9),
              border: active ? null : Border.all(color: palette.border),
              boxShadow: active ? tokens.navGlowShadows : null,
            ),
            child: Text(
              '$page',
              style: tokens.label.copyWith(
                fontSize: 12.5,
                color: active ? Colors.white : palette.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
