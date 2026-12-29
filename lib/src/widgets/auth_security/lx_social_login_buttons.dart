part of '../lx_auth_security.dart';

/// Built-in identity providers shown by [LxSocialLoginButtons].
enum LxSocialProvider { google, apple, microsoft, github, facebook, x }

/// Row (or grid) of brand-aware social sign-in buttons.
///
/// Each button carries the provider's recognisable mark and colors, keeps the
/// design system's surface treatment, and reports the chosen provider through
/// [onSelected]. When [columns] is greater than one the buttons wrap into a
/// uniform grid, which suits wider auth cards.
class LxSocialLoginButtons extends StatelessWidget {
  const LxSocialLoginButtons({
    super.key,
    required this.onSelected,
    this.providers = const <LxSocialProvider>[
      LxSocialProvider.google,
      LxSocialProvider.apple,
      LxSocialProvider.microsoft,
    ],
    this.columns = 1,
    this.loadingProvider,
    this.enabled = true,
    this.showLabels = true,
  });

  final ValueChanged<LxSocialProvider> onSelected;
  final List<LxSocialProvider> providers;

  /// Number of buttons per row. Values above one render a compact icon grid.
  final int columns;

  /// Provider currently authenticating; its button shows a spinner.
  final LxSocialProvider? loadingProvider;
  final bool enabled;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    const spacing = 10.0;
    if (columns <= 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var index = 0; index < providers.length; index++) ...<Widget>[
            _SocialButton(
              provider: providers[index],
              onTap: enabled ? () => onSelected(providers[index]) : null,
              loading: loadingProvider == providers[index],
              showLabel: showLabels,
            ),
            if (index != providers.length - 1) const SizedBox(height: spacing),
          ],
        ],
      );
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: <Widget>[
            for (final provider in providers)
              SizedBox(
                width: width,
                child: _SocialButton(
                  provider: provider,
                  onTap: enabled ? () => onSelected(provider) : null,
                  loading: loadingProvider == provider,
                  showLabel: showLabels && width >= 120,
                  compact: true,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SocialButton extends StatefulWidget {
  const _SocialButton({
    required this.provider,
    required this.onTap,
    required this.loading,
    required this.showLabel,
    this.compact = false,
  });

  final LxSocialProvider provider;
  final VoidCallback? onTap;
  final bool loading;
  final bool showLabel;
  final bool compact;

  @override
  State<_SocialButton> createState() => _SocialButtonState();
}

class _SocialButtonState extends State<_SocialButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final enabled = widget.onTap != null && !widget.loading;
    final brand = _SocialBrand.of(widget.provider);
    final foreground = palette.textPrimary;

    return Semantics(
      button: true,
      enabled: enabled,
      label: 'Continue with ${brand.label}',
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: context.lxMotionDuration(tokens.motionDuration),
            height: widget.compact ? 50 : 48,
            padding: EdgeInsets.symmetric(
              horizontal: widget.showLabel ? 16 : 0,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _hovered && enabled
                  ? palette.effectiveSurfaceSubtle
                  : palette.surface,
              borderRadius: BorderRadius.circular(tokens.radius + 2),
              border: Border.all(
                color: _hovered && enabled
                    ? palette.primary.withValues(alpha: 0.55)
                    : palette.border,
                width: 1.2,
              ),
              boxShadow: tokens.enable3D && _hovered && enabled
                  ? tokens.cardShadows
                  : const <BoxShadow>[],
            ),
            child: widget.showLabel
                ? Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _SocialGlyph(
                          brand: brand,
                          loading: widget.loading,
                        ),
                      ),
                      Text(
                        'Continue with ${brand.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.label.copyWith(
                          color: enabled
                              ? foreground
                              : foreground.withValues(alpha: 0.45),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : _SocialGlyph(brand: brand, loading: widget.loading),
          ),
        ),
      ),
    );
  }
}

class _SocialGlyph extends StatelessWidget {
  const _SocialGlyph({required this.brand, required this.loading});

  final _SocialBrand brand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    // Letter marks keep the package free of trademarked logo assets while
    // preserving each provider's recognisable brand color.
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: brand.background,
        shape: BoxShape.circle,
        border: brand.border != null ? Border.all(color: brand.border!) : null,
      ),
      child: Text(
        brand.mark,
        style: TextStyle(
          color: brand.foreground,
          fontWeight: FontWeight.w900,
          fontSize: 14,
          height: 1,
        ),
      ),
    );
  }
}

@immutable
class _SocialBrand {
  const _SocialBrand({
    required this.label,
    required this.mark,
    required this.background,
    required this.foreground,
    this.border,
  });

  factory _SocialBrand.of(LxSocialProvider provider) => switch (provider) {
    LxSocialProvider.google => const _SocialBrand(
      label: 'Google',
      mark: 'G',
      background: Colors.white,
      foreground: Color(0xFF4285F4),
      border: Color(0xFFDADCE0),
    ),
    LxSocialProvider.apple => const _SocialBrand(
      label: 'Apple',
      mark: 'A',
      background: Colors.black,
      foreground: Colors.white,
    ),
    LxSocialProvider.microsoft => const _SocialBrand(
      label: 'Microsoft',
      mark: 'M',
      background: Color(0xFFF25022),
      foreground: Colors.white,
    ),
    LxSocialProvider.github => const _SocialBrand(
      label: 'GitHub',
      mark: 'GH',
      background: Color(0xFF24292F),
      foreground: Colors.white,
    ),
    LxSocialProvider.facebook => const _SocialBrand(
      label: 'Facebook',
      mark: 'f',
      background: Color(0xFF1877F2),
      foreground: Colors.white,
    ),
    LxSocialProvider.x => const _SocialBrand(
      label: 'X',
      mark: 'X',
      background: Colors.black,
      foreground: Colors.white,
    ),
  };

  final String label;
  final String mark;
  final Color background;
  final Color foreground;
  final Color? border;
}
