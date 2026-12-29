part of '../lx_app_templates.dart';

/// One page in an [LxOnboardingCarousel].
@immutable
class LxOnboardingPage {
  const LxOnboardingPage({
    required this.title,
    required this.description,
    this.icon = Icons.auto_awesome_rounded,
    this.illustration,
    this.accentColor,
  });

  final String title;
  final String description;
  final IconData icon;

  /// Optional custom artwork rendered instead of the default icon badge.
  final Widget? illustration;
  final Color? accentColor;
}

/// Swipeable onboarding / walkthrough carousel with page indicators and a
/// Skip / Next / Get-started footer.
///
/// [onFinished] fires when the user taps the last page's primary button or
/// presses Skip, so the host can navigate away. [onPageChanged] allows
/// persisting progress or analytics.
class LxOnboardingCarousel extends StatefulWidget {
  const LxOnboardingCarousel({
    super.key,
    required this.pages,
    required this.onFinished,
    this.onPageChanged,
    this.finishLabel = 'Get started',
    this.nextLabel = 'Next',
    this.skipLabel = 'Skip',
    this.allowSkip = true,
    this.initialIndex = 0,
  }) : assert(pages.length > 0, 'At least one onboarding page is required');

  final List<LxOnboardingPage> pages;
  final VoidCallback onFinished;
  final ValueChanged<int>? onPageChanged;
  final String finishLabel;
  final String nextLabel;
  final String skipLabel;
  final bool allowSkip;
  final int initialIndex;

  @override
  State<LxOnboardingCarousel> createState() => _LxOnboardingCarouselState();
}

class _LxOnboardingCarouselState extends State<LxOnboardingCarousel> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.pages.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    setState(() => _index = index);
    _controller.animateToPage(
      index,
      duration: context.lxMotionDuration(const Duration(milliseconds: 320)),
      curve: Curves.easeOutCubic,
    );
    widget.onPageChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isLast = _index == widget.pages.length - 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 24,
          child: widget.allowSkip && !isLast
              ? Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: widget.onFinished,
                    child: Text(
                      widget.skipLabel,
                      style: tokens.label.copyWith(color: palette.textMuted),
                    ),
                  ),
                )
              : null,
        ),
        SizedBox(
          height: 340,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.pages.length,
            onPageChanged: (int index) {
              setState(() => _index = index);
              widget.onPageChanged?.call(index);
            },
            itemBuilder: (BuildContext context, int index) {
              return _OnboardingPageView(page: widget.pages[index]);
            },
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (var i = 0; i < widget.pages.length; i++)
              AnimatedContainer(
                duration: context.lxMotionDuration(tokens.motionDuration),
                curve: Curves.easeOut,
                width: i == _index ? 22 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == _index
                      ? palette.primary
                      : palette.border.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            if (_index > 0)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 10),
                child: LxButton(
                  label: 'Back',
                  variant: LxButtonVariant.ghost,
                  onPressed: () => _goTo(_index - 1),
                ),
              ),
            Expanded(
              child: LxButton(
                label: isLast ? widget.finishLabel : widget.nextLabel,
                expanded: true,
                trailingIcon: isLast
                    ? Icons.check_rounded
                    : Icons.arrow_forward_rounded,
                onPressed: isLast ? widget.onFinished : () => _goTo(_index + 1),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({required this.page});

  final LxOnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final accent = page.accentColor ?? palette.primary;
    return TweenAnimationBuilder<double>(
      key: ValueKey<String>(page.title),
      tween: Tween<double>(begin: 0, end: 1),
      duration: context.lxMotionDuration(tokens.motionDuration),
      curve: Curves.easeOut,
      builder: (BuildContext context, double t, Widget? child) {
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - t)),
            child: child,
          ),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 176,
            height: 176,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  accent.withValues(alpha: 0.22),
                  accent.withValues(alpha: 0.05),
                ],
              ),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
            ),
            child:
                page.illustration ?? Icon(page.icon, size: 80, color: accent),
          ),
          const SizedBox(height: 28),
          Text(page.title, textAlign: TextAlign.center, style: tokens.heading),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              page.description,
              textAlign: TextAlign.center,
              style: tokens.body.copyWith(color: palette.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
