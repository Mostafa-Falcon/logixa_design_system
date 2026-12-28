part of '../lx_app_templates.dart';

/// Compact account header used by [LxProfileLayout] and settings screens.
class LxProfileHeader extends StatelessWidget {
  const LxProfileHeader({
    super.key,
    required this.name,
    this.email,
    this.avatarUrl,
    this.badge,
    this.verified = false,
    this.trailing,
    this.onAvatarTap,
  });

  final String name;
  final String? email;
  final String? avatarUrl;
  final String? badge;

  /// Shows a verified check mark next to the name.
  final bool verified;
  final Widget? trailing;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final initials = _initialsFor(name);

    return Row(
      children: <Widget>[
        GestureDetector(
          onTap: onAvatarTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: palette.primaryGradient,
                  boxShadow: tokens.enable3D ? tokens.cardShadows : null,
                ),
                child: avatarUrl != null && avatarUrl!.isNotEmpty
                    ? ClipOval(
                        child: Image.network(
                          avatarUrl!,
                          width: 68,
                          height: 68,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (BuildContext _, Object _, StackTrace? _) => Text(
                                initials,
                                style: tokens.heading.copyWith(
                                  color: palette.onPrimary,
                                ),
                              ),
                        ),
                      )
                    : Text(
                        initials,
                        style: tokens.heading.copyWith(
                          color: palette.onPrimary,
                        ),
                      ),
              ),
              if (onAvatarTap != null)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: palette.effectiveSurfaceElevated,
                      shape: BoxShape.circle,
                      border: Border.all(color: palette.primary, width: 1.4),
                    ),
                    child: Icon(
                      Icons.photo_camera_outlined,
                      size: 13,
                      color: palette.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.heading,
                    ),
                  ),
                  if (verified) ...<Widget>[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.verified_rounded,
                      size: 18,
                      color: palette.primary,
                    ),
                  ],
                ],
              ),
              if (email != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  email!,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.caption.copyWith(color: palette.textSecondary),
                ),
              ],
              if (badge != null) ...<Widget>[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: palette.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge!,
                    style: tokens.caption.copyWith(
                      color: palette.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...<Widget>[const SizedBox(width: 12), trailing!],
      ],
    );
  }

  static String _initialsFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }
}

/// Read-only summary pair for the profile facts panel.
@immutable
class LxProfileField {
  const LxProfileField({required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;
}

/// Responsive profile layout: header card, optional facts grid, and a
/// primary [sections] column for editable cards or activity.
class LxProfileLayout extends StatelessWidget {
  const LxProfileLayout({
    super.key,
    required this.header,
    this.fields = const <LxProfileField>[],
    this.sections = const <Widget>[],
    this.hero,
    this.maxContentWidth = 880,
  });

  /// Typically an [LxProfileHeader].
  final Widget header;
  final List<LxProfileField> fields;

  /// Additional cards rendered below the header card.
  final List<Widget> sections;

  /// Optional decorative banner shown at the top of the profile card.
  final Widget? hero;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              LxCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (hero != null) hero!,
                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          header,
                          if (fields.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 20),
                            Wrap(
                              spacing: 28,
                              runSpacing: 14,
                              children: <Widget>[
                                for (final field in fields)
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minWidth: 140,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        if (field.icon != null) ...<Widget>[
                                          Icon(
                                            field.icon,
                                            size: 16,
                                            color: palette.textMuted,
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Text(
                                              field.label,
                                              style: tokens.caption.copyWith(
                                                color: palette.textMuted,
                                                fontSize: 11,
                                              ),
                                            ),
                                            Text(
                                              field.value,
                                              style: tokens.label.copyWith(
                                                color: palette.textPrimary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              for (final section in sections) ...<Widget>[
                const SizedBox(height: 16),
                section,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
