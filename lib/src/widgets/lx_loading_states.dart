import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_empty_state.dart';
import 'package:logixa_design_system/src/widgets/lx_error_state.dart';
import 'package:logixa_design_system/src/widgets/lx_skeleton.dart';

/// Visual indicator style for [LxLoader].
enum LxLoaderVariant { spinner, pulseDots, ring3D, linear }

/// Branded loading indicator covering circular spinner, bouncing 3D dots,
/// glowing ring, and linear progress bar states.
class LxLoader extends StatefulWidget {
  const LxLoader({
    super.key,
    this.variant = LxLoaderVariant.spinner,
    this.size = 32,
    this.color,
    this.label,
  });

  final LxLoaderVariant variant;
  final double size;
  final Color? color;
  final String? label;

  @override
  State<LxLoader> createState() => _LxLoaderState();
}

class _LxLoaderState extends State<LxLoader> with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = context.lxMotionDuration(
      const Duration(milliseconds: 1100),
    );
    final shouldAnimate =
        context.lxMotionEnabled &&
        (widget.variant == LxLoaderVariant.pulseDots ||
            widget.variant == LxLoaderVariant.ring3D);
    if (shouldAnimate) {
      if (!_controller.isAnimating) unawaited(_controller.repeat());
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final tint = widget.color ?? palette.primary;
    final motionEnabled = context.lxMotionEnabled;

    final indicator = switch (widget.variant) {
      LxLoaderVariant.spinner => SizedBox(
        width: widget.size,
        height: widget.size,
        child: CircularProgressIndicator(strokeWidth: 2.8, color: tint),
      ),
      LxLoaderVariant.linear => ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: (widget.size * 4).clamp(120, 260),
          height: 6,
          child: LinearProgressIndicator(
            color: tint,
            backgroundColor: palette.effectiveSurfaceSubtle,
          ),
        ),
      ),
      LxLoaderVariant.pulseDots => AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext _, Widget? _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List<Widget>.generate(3, (int i) {
              final phase = (_controller.value * 2 * math.pi) - (i * 0.85);
              final scale = motionEnabled
                  ? 0.72 + (math.sin(phase) + 1) * 0.22
                  : 1.0;
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: widget.size * 0.3,
                  height: widget.size * 0.3,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    gradient: palette.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: tokens.navGlowShadows,
                  ),
                ),
              );
            }),
          );
        },
      ),
      LxLoaderVariant.ring3D => AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext _, Widget? _) {
          return Transform.rotate(
            angle: motionEnabled ? _controller.value * 2 * math.pi : 0,
            child: Container(
              width: widget.size,
              height: widget.size,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: <Color>[
                    tint.withValues(alpha: 0.05),
                    palette.accent,
                    tint,
                  ],
                ),
                boxShadow: tokens.navGlowShadows,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: palette.surface,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );
        },
      ),
    };

    if (widget.label == null) return indicator;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        indicator,
        const SizedBox(height: 12),
        Text(widget.label!, style: tokens.label),
      ],
    );
  }
}

/// Centered 3D loading card for initial page loads, report generation,
/// or blocking async workflows.
class LxPageLoader extends StatelessWidget {
  const LxPageLoader({
    super.key,
    this.title = 'جاري التحميل...',
    this.subtitle,
    this.variant = LxLoaderVariant.ring3D,
    this.cancelLabel,
    this.onCancel,
  });

  final String title;
  final String? subtitle;
  final LxLoaderVariant variant;
  final String? cancelLabel;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 26),
          decoration: BoxDecoration(
            gradient: palette.surface3DGradient,
            borderRadius: BorderRadius.circular(tokens.radius + 4),
            border: Border.all(color: palette.border),
            boxShadow: tokens.floatingShadows,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              LxLoader(variant: variant, size: 42),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: tokens.subheading,
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: tokens.caption,
                ),
              ],
              if (cancelLabel != null && onCancel != null) ...<Widget>[
                const SizedBox(height: 16),
                LxButton(
                  label: cancelLabel!,
                  size: LxButtonSize.small,
                  variant: LxButtonVariant.secondary,
                  onPressed: onCancel,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Pre-composed skeleton list for inbox chats, orders, or mobile feeds.
class LxSkeletonList extends StatelessWidget {
  const LxSkeletonList({super.key, this.itemCount = 5, this.showAvatar = true});

  final int itemCount;
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Column(
      children: <Widget>[
        for (var i = 0; i < itemCount; i++) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(tokens.radius),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              children: <Widget>[
                if (showAvatar) ...<Widget>[
                  const LxSkeleton(height: 42, circle: true),
                  const SizedBox(width: 12),
                ],
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      LxSkeleton(width: 170, height: 14),
                      SizedBox(height: 8),
                      LxSkeleton(width: 240, height: 11),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const LxSkeleton(width: 56, height: 22, radius: 999),
              ],
            ),
          ),
          if (i < itemCount - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// Pre-composed skeleton table matching LxEnterpriseTable while loading.
class LxSkeletonTable extends StatelessWidget {
  const LxSkeletonTable({super.key, this.rows = 5, this.columns = 4});

  final int rows;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: <Widget>[
          const LxSkeleton(height: 42),
          const SizedBox(height: 14),
          for (var r = 0; r < rows; r++) ...<Widget>[
            Row(
              children: <Widget>[
                for (var c = 0; c < columns; c++) ...<Widget>[
                  const Expanded(child: LxSkeleton(height: 16)),
                  if (c < columns - 1) const SizedBox(width: 14),
                ],
              ],
            ),
            if (r < rows - 1) ...<Widget>[
              const SizedBox(height: 12),
              Divider(color: palette.border.withValues(alpha: 0.5), height: 1),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }
}

/// Responsive skeleton grid for KPIs, product catalogs, or card dashboards.
class LxSkeletonGrid extends StatelessWidget {
  const LxSkeletonGrid({
    super.key,
    this.itemCount = 6,
    this.minItemWidth = 260,
    this.linesPerCard = 2,
  });

  final int itemCount;
  final double minItemWidth;
  final int linesPerCard;

  @override
  Widget build(BuildContext context) {
    return LxAdaptiveGrid(
      minItemWidth: minItemWidth,
      children: List<Widget>.generate(
        itemCount,
        (_) => LxSkeletonCard(lines: linesPerCard),
      ),
    );
  }
}

/// Unified async state switch handling loading, error, empty, and loaded data
/// cleanly in any screen or card.
class LxAsyncStateBuilder<T> extends StatelessWidget {
  const LxAsyncStateBuilder({
    super.key,
    required this.loading,
    required this.builder,
    this.data,
    this.error,
    this.isEmpty = false,
    this.loadingBuilder,
    this.emptyTitle = 'لا توجد بيانات',
    this.emptySubtitle,
    this.errorTitle = 'تعذّر تحميل البيانات',
    this.onRetry,
  });

  final bool loading;
  final T? data;
  final String? error;
  final bool isEmpty;
  final Widget Function(BuildContext context, T data) builder;
  final WidgetBuilder? loadingBuilder;
  final String emptyTitle;
  final String? emptySubtitle;
  final String errorTitle;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return loadingBuilder != null
          ? loadingBuilder!(context)
          : const LxPageLoader();
    }
    if (error != null && error!.isNotEmpty) {
      return LxErrorState(title: errorTitle, subtitle: error, onRetry: onRetry);
    }
    if (isEmpty || data == null) {
      return Center(
        child: LxEmptyState(title: emptyTitle, subtitle: emptySubtitle),
      );
    }
    return builder(context, data as T);
  }
}
