part of '../lx_app_templates.dart';

/// One step rendered by [LxWizard] and [LxSettingsSection].
@immutable
class LxWizardStep {
  const LxWizardStep({
    required this.title,
    required this.content,
    this.subtitle,
    this.icon,
    this.optional = false,
    this.isComplete = false,
    this.shake = false,
  });

  final String title;
  final String? subtitle;
  final Widget content;
  final IconData? icon;

  /// Optional steps can be skipped without validation.
  final bool optional;

  /// Marks the step as already satisfied in the status indicator.
  final bool isComplete;

  /// When true and the step is active, its card shakes to signal an error.
  final bool shake;
}

/// Checkout / onboarding progress rail showing completed, active, and
/// upcoming steps with a compact status pill.
class LxStepIndicator extends StatelessWidget {
  const LxStepIndicator({
    super.key,
    required this.steps,
    required this.current,
    this.completedSteps = const <int>{},
    this.allowBack = true,
    this.lean = false,
  });

  /// Titles shown for each step.
  final List<String> steps;
  final int current;
  final Set<int> completedSteps;
  final bool allowBack;

  /// When true, navigation is handled by the host (e.g. via [LxWizard]'s
  /// footer); the indicator renders as a non-interactive visual summary.
  final bool lean;

  bool _isDone(int index) => completedSteps.contains(index) || index < current;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final count = steps.length;
    final progress = count <= 1 ? 1.0 : (current + 0.5) / count;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            for (var i = 0; i < count; i++) ...<Widget>[
              _StepDot(
                index: i,
                label: steps[i],
                active: i == current,
                done: _isDone(i),
              ),
              if (i != count - 1)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: AnimatedContainer(
                      duration: context.lxMotionDuration(tokens.motionDuration),
                      height: 2.4,
                      decoration: BoxDecoration(
                        color: _isDone(i)
                            ? palette.primary
                            : palette.border.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        LxProgressBar(
          value: progress.clamp(0.0, 1.0),
          height: 4,
          showPercentage: false,
          color: palette.primary,
        ),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.index,
    required this.label,
    required this.active,
    required this.done,
  });

  final int index;
  final String label;
  final bool active;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final fill = done || active;
    return Semantics(
      label: 'Step ${index + 1}: $label',
      selected: active,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: fill ? palette.primaryGradient : null,
              color: fill ? null : palette.effectiveSurfaceSubtle,
              border: Border.all(
                color: fill
                    ? Colors.transparent
                    : palette.border.withValues(alpha: 0.9),
                width: 1.4,
              ),
              boxShadow: active && tokens.enable3D
                  ? tokens.navGlowShadows
                  : const <BoxShadow>[],
            ),
            child: done
                ? Icon(Icons.check_rounded, size: 16, color: palette.onPrimary)
                : Text(
                    '${index + 1}',
                    style: tokens.label.copyWith(
                      color: active ? palette.onPrimary : palette.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.caption.copyWith(
              color: active
                  ? palette.textPrimary
                  : done
                  ? palette.primary
                  : palette.textMuted,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Multi-step form wizard with step navigation, validation hooks, optional
/// steps, cancel/back/next actions and a footer progress hint.
///
/// The wizard owns the current step index; each step's content is built with
/// the active context. Use [onStepChanged] to persist drafts, and
/// [onBackWithFab] to control what happens at step zero where the back button
/// would otherwise be hidden.
/// Steps flagged [LxWizardStep.shake] animate briefly to draw attention to a
/// validation error; the host toggles the flag when validation fails.
class LxWizard extends StatefulWidget {
  const LxWizard({
    super.key,
    required this.steps,
    required this.onComplete,
    this.onCancel,
    this.onStepChanged,
    this.onBackWithFab,
    this.onValidate,
    this.onSkip,
    this.cancelLabel = 'Cancel',
    this.nextLabel = 'Next',
    this.backLabel = 'Back',
    this.finishLabel = 'Finish',
    this.skipLabel = 'Skip',
    this.initialStep = 0,
    this.showStepNumbers = true,
  }) : assert(steps.length > 0, 'A wizard needs at least one step');

  final List<LxWizardStep> steps;
  final VoidCallback onComplete;
  final VoidCallback? onCancel;

  /// Invoked whenever the active step changes, with the previous index first.
  final ValueChanged<int>? onStepChanged;

  /// Overrides the back behaviour at the very first step. When null, the back
  /// button is hidden on the first step.
  final VoidCallback? onBackWithFab;

  /// Called with the active step before advancing. Return false to block the
  /// transition (and, typically, toggle [LxWizardStep.shake] to show feedback).
  /// Optional steps skip validation unless [onSkip] is supplied.
  final bool Function(int step)? onValidate;

  /// Called when the user skips an optional step. Defaults to advancing.
  final VoidCallback? onSkip;
  final String cancelLabel;
  final String nextLabel;
  final String backLabel;
  final String finishLabel;
  final String skipLabel;
  final int initialStep;
  final bool showStepNumbers;

  @override
  State<LxWizard> createState() => _LxWizardState();
}

class _LxWizardState extends State<LxWizard> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialStep.clamp(0, widget.steps.length - 1);
  }

  bool get _isLast => _index == widget.steps.length - 1;
  LxWizardStep get _step => widget.steps[_index];

  void _next() {
    if (widget.onValidate?.call(_index) == false) return;
    if (_isLast) {
      widget.onComplete();
      return;
    }
    final previous = _index;
    setState(() => _index += 1);
    widget.onStepChanged?.call(previous);
  }

  void _back() {
    if (_index == 0) {
      widget.onBackWithFab?.call();
      return;
    }
    final previous = _index;
    setState(() => _index -= 1);
    widget.onStepChanged?.call(previous);
  }

  void _skip() {
    if (widget.onSkip != null) {
      widget.onSkip!();
      return;
    }
    // Optional steps advance without running validation when no skip handler
    // is provided, keeping the default interaction frictionless.
    if (_isLast) {
      widget.onComplete();
      return;
    }
    final previous = _index;
    setState(() => _index += 1);
    widget.onStepChanged?.call(previous);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final completedSteps = <int>{
      for (var i = 0; i < widget.steps.length; i++)
        if (i != _index && widget.steps[i].isComplete) i,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.showStepNumbers)
          LxStepIndicator(
            steps: <String>[for (final step in widget.steps) step.title],
            current: _index,
            completedSteps: completedSteps,
            lean: true,
          ),
        const SizedBox(height: 18),
        _ShakeOnDemand(
          trigger: ValueKey<int>(_index),
          shaking: _step.shake,
          enabled: context.lxMotionEnabled,
          child: LxCard(
            padding: const EdgeInsets.all(22),
            accentColor: palette.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (_step.icon != null)
                      Container(
                        width: 38,
                        height: 38,
                        margin: const EdgeInsetsDirectional.only(end: 12),
                        decoration: BoxDecoration(
                          color: palette.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          _step.icon,
                          size: 20,
                          color: palette.primary,
                        ),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(_step.title, style: tokens.heading),
                              ),
                              if (_step.optional)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.effectiveSurfaceSubtle,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Optional',
                                    style: tokens.caption.copyWith(
                                      fontSize: 10,
                                      color: palette.textMuted,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (_step.subtitle != null) ...<Widget>[
                            const SizedBox(height: 4),
                            Text(
                              _step.subtitle!,
                              style: tokens.caption.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                AnimatedSwitcher(
                  duration: context.lxMotionDuration(tokens.motionDuration),
                  child: KeyedSubtree(
                    key: ValueKey<int>(_index),
                    child: _step.content,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            if (widget.onCancel != null && _index == 0)
              TextButton(
                onPressed: widget.onCancel,
                child: Text(
                  widget.cancelLabel,
                  style: tokens.label.copyWith(color: palette.textMuted),
                ),
              ),
            if (_index > 0 || widget.onBackWithFab != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: LxButton(
                  label: widget.backLabel,
                  variant: LxButtonVariant.ghost,
                  onPressed: _back,
                ),
              ),
            const Spacer(),
            if (_step.optional)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: TextButton(
                  onPressed: _skip,
                  child: Text(
                    widget.skipLabel,
                    style: tokens.label.copyWith(color: palette.primary),
                  ),
                ),
              ),
            LxButton(
              label: _isLast ? widget.finishLabel : widget.nextLabel,
              trailingIcon: _isLast
                  ? Icons.check_rounded
                  : Icons.arrow_forward_rounded,
              onPressed: _next,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Step ${_index + 1} of ${widget.steps.length}',
          textAlign: TextAlign.center,
          style: tokens.caption.copyWith(color: palette.textMuted),
        ),
      ],
    );
  }
}

/// Wraps a child and plays a horizontal shake when [shaking] becomes true.
class _ShakeOnDemand extends StatefulWidget {
  const _ShakeOnDemand({
    required this.trigger,
    required this.shaking,
    required this.enabled,
    required this.child,
  });

  final Key trigger;
  final bool shaking;
  final bool enabled;
  final Widget child;

  @override
  State<_ShakeOnDemand> createState() => _ShakeOnDemandState();
}

class _ShakeOnDemandState extends State<_ShakeOnDemand>
    with SingleTickerProviderStateMixin {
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
      const Duration(milliseconds: 420),
    );
    if (widget.shaking && widget.enabled && context.lxMotionEnabled) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _ShakeOnDemand oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger &&
        widget.shaking &&
        widget.enabled &&
        context.lxMotionEnabled) {
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        // Decaying sine wave produces a physical-feeling shake.
        final wave =
            math.sin(_controller.value * math.pi * 5) * (1 - _controller.value);
        return Transform.translate(offset: Offset(wave * 9, 0), child: child);
      },
      child: widget.child,
    );
  }
}
