import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_empty_state.dart';
import 'package:logixa_design_system/src/widgets/lx_error_state.dart';
import 'package:logixa_design_system/src/widgets/lx_loading_states.dart';
import 'package:logixa_design_system/src/widgets/lx_skeleton.dart';

/// Virtualized sliver list with built-in loading, error, empty, and infinite
/// scroll pagination states for high-volume datasets inside `CustomScrollView`.
class LxSliverList<T> extends StatelessWidget {
  /// Creates a virtualized sliver list over [items].
  const LxSliverList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.loading = false,
    this.loadingMore = false,
    this.hasMore = false,
    this.onLoadMore,
    this.error,
    this.onRetry,
    this.emptyTitle = 'لا توجد عناصر',
    this.emptySubtitle,
    this.emptyIcon = Icons.inbox_outlined,
    this.separatorBuilder,
    this.skeletonCount = 5,
  });

  /// Currently loaded items to virtualize.
  final List<T> items;

  /// Builder invoked lazily for visible items.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Whether the initial dataset is loading.
  final bool loading;

  /// Whether a trailing page request is currently in flight.
  final bool loadingMore;

  /// Whether additional pages can be requested via [onLoadMore].
  final bool hasMore;

  /// Triggered once when the user scrolls near the end of [items].
  final VoidCallback? onLoadMore;

  /// Optional error message shown when initial loading fails and [items] is empty.
  final String? error;

  /// Retry callback displayed alongside [error].
  final VoidCallback? onRetry;

  /// Title shown when [items] is empty and neither loading nor failing.
  final String emptyTitle;

  /// Optional subtitle shown in the empty state.
  final String? emptySubtitle;

  /// Icon shown in the empty state.
  final IconData emptyIcon;

  /// Optional separator builder placed between rendered items.
  final IndexedWidgetBuilder? separatorBuilder;

  /// Number of skeleton rows displayed while [loading] is true.
  final int skeletonCount;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);

    if (loading && items.isEmpty) {
      return SliverList.builder(
        itemCount: skeletonCount,
        itemBuilder: (BuildContext context, int index) => Padding(
          padding: EdgeInsets.only(bottom: tokens.spacing.sm),
          child: const LxSkeleton(height: 64),
        ),
      );
    }

    if (error != null && items.isEmpty) {
      return SliverToBoxAdapter(
        child: LxErrorState(title: error!, onRetry: onRetry),
      );
    }

    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: LxEmptyState(
          icon: emptyIcon,
          title: emptyTitle,
          subtitle: emptySubtitle,
        ),
      );
    }

    final showFooter = hasMore || loadingMore;
    final totalCount = items.length + (showFooter ? 1 : 0);

    return SliverList.builder(
      itemCount: totalCount,
      itemBuilder: (BuildContext context, int index) {
        if (index >= items.length) {
          if (hasMore && !loadingMore && onLoadMore != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) => onLoadMore!());
          }
          return Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spacing.md),
            child: const Center(child: LxLoader(size: 24)),
          );
        }

        final child = itemBuilder(context, items[index], index);
        if (separatorBuilder != null && index < items.length - 1) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[child, separatorBuilder!(context, index)],
          );
        }
        return child;
      },
    );
  }
}
