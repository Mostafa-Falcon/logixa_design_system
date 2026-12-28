import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Lifecycle of a single step inside an [LxStepper].
enum LxStepState { pending, active, completed, error, skipped }

/// One step descriptor for [LxStepper].
@immutable
class LxStep {
  /// Creates a step.
  const LxStep({
    required this.label,
    this.subtitle,
    this.icon,
    this.state = LxStepState.pending,
    this.enabled = true,
  });

  /// Primary step title.
  final String label;

  /// Optional secondary line under the title.
  final String? subtitle;

  /// Optional icon overriding the status glyph / index.
  final IconData? icon;

  /// Visual lifecycle state.
  final LxStepState state;

  /// Whether the step can be tapped.
  final bool enabled;
}

/// Token-aware multi-step progress indicator with clickable steps, animated
/// connectors and full keyboard/semantics support.
///
/// ```dart
/// LxStepper(
///   currentIndex: step,
///   onStepTapped: (index) => setState(() => step = index),
///   steps: const [
///     LxStep(label: 'Account'),
///     LxStep(label: 'Address'),
///     LxStep(label: 'Payment'),
///   ],
/// );
/// ```
class LxStepper extends StatelessWidget {
  /// Creates a stepper.
  const LxStepper({
    super.key,
    required this.steps,
    this.currentIndex = 0,
    this.onStepTapped,
    this.axis = Axis.horizontal,
    this.connectorColor,
    this.activeColor,
    this.completedColor,
    this.errorColor,
    this.showSubtitle = true,
    this.compact = false,
  });

  /// Steps in display order.
  final List<LxStep> steps;

  /// Index highlighted as the current step (the active step when no explicit
  /// [LxStepState.active] is provided).
  final int currentIndex;

  /// Called when an enabled step is tapped.
  final ValueChanged<int>? onStepTapped;

  /// Horizontal (top-to-bottom labels) or vertical (labels beside markers).
  final Axis axis;

  /// Overrides the connector line colour.
  final Color? connectorColor;

  /// Overrides the active marker colour.
  final Color? activeColor;

  /// Overrides the completed marker colour.
  final Color? completedColor;

  /// Overrides the error marker colour.
  final Color? errorColor;

  /// Whether [LxStep.subtitle] renders under each label.
  final bool showSubtitle;

  /// Tighter spacing for toolbars and dense settings screens.
  final bool compact;

  /// Resolves the effective state of [step] at [index].
  LxStepState _stateAt(int index, LxStep step) {
    if (step.state != LxStepState.pending) return step.state;
    if (index == currentIndex) return LxStepState.active;
    if (index < currentIndex) return LxStepState.completed;
    return LxStepState.pending;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final resolvedActive = activeColor ?? palette.primary;
    final resolvedCompleted = completedColor ?? palette.success;
    final resolvedError = errorColor ?? palette.danger;
    final lineColor =
        connectorColor ??
        palette.border.withValues(alpha: palette.isDark ? 0.9 : 0.85);
    final gap = compact ? tokens.spacing.sm : tokens.spacing.md;

    if (steps.isEmpty) return const SizedBox.shrink();

    if (axis == Axis.horizontal) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (var i = 0; i < steps.length; i++) ...<Widget>[
            Expanded(
              child: _LxStepItem(
                index: i,
                step: steps[i],
                state: _stateAt(i, steps[i]),
                activeColor: resolvedActive,
                completedColor: resolvedCompleted,
                errorColor: resolvedError,
                showSubtitle: showSubtitle,
                compact: compact,
                onTap: steps[i].enabled && onStepTapped != null
                    ? () => onStepTapped!(i)
                    : null,
              ),
            ),
            if (i != steps.length - 1)
              Padding(
                padding: EdgeInsets.only(top: compact ? 11 : 15),
                child: SizedBox(
                  width: gap * 2,
                  child: _LxStepConnector(
                    animated: _stateAt(i, steps[i]) == LxStepState.completed,
                    color: lineColor,
                    activeColor: resolvedActive,
                  ),
                ),
              ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: compact ? 28 : 34,
                  child: Column(
                    children: <Widget>[
                      _LxStepMarker(
                        index: i,
                        step: steps[i],
                        state: _stateAt(i, steps[i]),
                        activeColor: resolvedActive,
                        completedColor: resolvedCompleted,
                        errorColor: resolvedError,
                        compact: compact,
                      ),
                      if (i != steps.length - 1)
                        Expanded(
                          child: Center(
                            child: SizedBox(
                              width: 2,
                              child: _LxStepConnector(
                                vertical: true,
                                animated:
                                    _stateAt(i, steps[i]) ==
                                    LxStepState.completed,
                                color: lineColor,
                                activeColor: resolvedActive,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: gap),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == steps.length - 1
                          ? 0
                          : (compact ? tokens.spacing.xs : tokens.spacing.sm),
                    ),
                    child: _LxStepLabel(
                      step: steps[i],
                      state: _stateAt(i, steps[i]),
                      activeColor: resolvedActive,
                      showSubtitle: showSubtitle,
                      compact: compact,
                      onTap: steps[i].enabled && onStepTapped != null
                          ? () => onStepTapped!(i)
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Circular (horizontal) marker with animated colour and scale.
class _LxStepMarker extends StatelessWidget {
  const _LxStepMarker({
    required this.index,
    required this.step,
    required this.state,
    required this.activeColor,
    required this.completedColor,
    required this.errorColor,
    required this.compact,
  });

  final int index;
  final LxStep step;
  final LxStepState state;
  final Color activeColor;
  final Color completedColor;
  final Color errorColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final size = compact ? 24.0 : 32.0;

    final Color background;
    final Color foreground;
    final Color borderColor;
    Widget glyph;

    switch (state) {
      case LxStepState.active:
        background = activeColor;
        foreground = palette.onPrimary;
        borderColor = activeColor;
        glyph = step.icon != null
            ? Icon(step.icon, size: size * 0.5, color: foreground)
            : Text(
                '${index + 1}',
                style: tokens.label.copyWith(
                  color: foreground,
                  fontSize: compact ? 11 : 13,
                ),
              );
      case LxStepState.completed:
        background = completedColor.withValues(
          alpha: palette.isDark ? 0.22 : 0.14,
        );
        foreground = completedColor;
        borderColor = completedColor;
        glyph = Icon(
          step.icon ?? Icons.check_rounded,
          size: size * 0.55,
          color: foreground,
        );
      case LxStepState.error:
        background = errorColor.withValues(alpha: palette.isDark ? 0.24 : 0.12);
        foreground = errorColor;
        borderColor = errorColor;
        glyph = Icon(
          step.icon ?? Icons.priority_high_rounded,
          size: size * 0.55,
          color: foreground,
        );
      case LxStepState.skipped:
        background = palette.surfaceSubtle ?? palette.surface;
        foreground = palette.textMuted;
        borderColor = palette.border;
        glyph = Icon(
          step.icon ?? Icons.remove_rounded,
          size: size * 0.5,
          color: foreground,
        );
      case LxStepState.pending:
        background = palette.effectiveSurfaceElevated;
        foreground = palette.textMuted;
        borderColor = palette.border;
        glyph = step.icon != null
            ? Icon(step.icon, size: size * 0.5, color: foreground)
            : Text(
                '${index + 1}',
                style: tokens.label.copyWith(
                  color: foreground,
                  fontSize: compact ? 11 : 13,
                ),
              );
    }

    return AnimatedContainer(
      duration: tokens.motionDuration,
      curve: tokens.motionCurve,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: state == LxStepState.active
            ? tokens.elevatedShadows
            : const <BoxShadow>[],
      ),
      child: Center(child: glyph),
    );
  }
}

/// Animated horizontal/vertical connector line.
class _LxStepConnector extends StatelessWidget {
  const _LxStepConnector({
    required this.animated,
    required this.color,
    required this.activeColor,
    this.vertical = false,
  });

  final bool animated;
  final Color color;
  final Color activeColor;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return AnimatedContainer(
      duration: tokens.motionDuration,
      curve: tokens.motionCurve,
      height: vertical ? null : 2,
      width: vertical ? null : double.infinity,
      decoration: BoxDecoration(
        color: animated ? activeColor : color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

/// Marker + label column used by horizontal steppers.
class _LxStepItem extends StatelessWidget {
  const _LxStepItem({
    required this.index,
    required this.step,
    required this.state,
    required this.activeColor,
    required this.completedColor,
    required this.errorColor,
    required this.showSubtitle,
    required this.compact,
    required this.onTap,
  });

  final int index;
  final LxStep step;
  final LxStepState state;
  final Color activeColor;
  final Color completedColor;
  final Color errorColor;
  final bool showSubtitle;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return Semantics(
      button: onTap != null,
      enabled: step.enabled,
      selected: state == LxStepState.active,
      label: step.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radius),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: compact ? tokens.spacing.xs : tokens.spacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _LxStepMarker(
                index: index,
                step: step,
                state: state,
                activeColor: activeColor,
                completedColor: completedColor,
                errorColor: errorColor,
                compact: compact,
              ),
              SizedBox(height: compact ? tokens.spacing.xs : tokens.spacing.sm),
              _LxStepLabel(
                step: step,
                state: state,
                activeColor: activeColor,
                showSubtitle: showSubtitle,
                compact: compact,
                onTap: onTap,
                bare: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Step title + subtitle text with state-driven colour.
class _LxStepLabel extends StatelessWidget {
  const _LxStepLabel({
    required this.step,
    required this.state,
    required this.activeColor,
    required this.showSubtitle,
    required this.compact,
    required this.onTap,
    this.bare = false,
  });

  final LxStep step;
  final LxStepState state;
  final Color activeColor;
  final bool showSubtitle;
  final bool compact;
  final VoidCallback? onTap;
  final bool bare;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final titleColor = switch (state) {
      LxStepState.active => activeColor,
      LxStepState.completed => palette.textPrimary,
      LxStepState.error => palette.danger,
      LxStepState.skipped => palette.textMuted,
      LxStepState.pending => palette.textSecondary,
    };
    final titleStyle = tokens.label.copyWith(
      color: titleColor,
      fontSize: compact ? 12 : 13,
      fontWeight: state == LxStepState.active
          ? FontWeight.w800
          : FontWeight.w600,
      decoration: state == LxStepState.skipped
          ? TextDecoration.lineThrough
          : null,
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: bare
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          step.label,
          style: titleStyle,
          textAlign: bare ? TextAlign.center : TextAlign.start,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (showSubtitle && step.subtitle != null) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            step.subtitle!,
            style: tokens.caption.copyWith(
              color: palette.textMuted,
              fontSize: compact ? 10 : 11,
            ),
            textAlign: bare ? TextAlign.center : TextAlign.start,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );

    if (bare || onTap == null) return content;
    // Vertical layout: the whole label cell is tappable without a ripple
    // overlay since the marker above already provides the affordance.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: content,
    );
  }
}
