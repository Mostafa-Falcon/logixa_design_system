import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// User or employee avatar with 3D rim border, automatic initials fallback,
/// optional online dot, and tap callback.
class LxAvatar extends StatelessWidget {
  const LxAvatar({
    super.key,
    required this.name,
    this.imageProvider,
    this.size = 40,
    this.showOnlineDot = false,
    this.onlineColor,
    this.onTap,
  });

  final String name;
  final ImageProvider<Object>? imageProvider;
  final double size;
  final bool showOnlineDot;
  final Color? onlineColor;
  final VoidCallback? onTap;

  String _initials() {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: imageProvider == null ? palette.primaryGradient : null,
        image: imageProvider != null
            ? DecorationImage(image: imageProvider!, fit: BoxFit.cover)
            : null,
        border: Border.all(color: palette.rimLightColor, width: 1.5),
        boxShadow: tokens.enable3D ? tokens.cardShadows : const <BoxShadow>[],
      ),
      alignment: Alignment.center,
      child: imageProvider == null
          ? Text(
              _initials(),
              style: tokens.label.copyWith(
                color: Colors.white,
                fontSize: size * 0.36,
              ),
            )
          : null,
    );

    final withDot = showOnlineDot
        ? Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              avatar,
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: size * 0.28,
                  height: size * 0.28,
                  decoration: BoxDecoration(
                    color: onlineColor ?? palette.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.surface, width: 2),
                  ),
                ),
              ),
            ],
          )
        : avatar;

    if (onTap == null) return withDot;
    // A tappable avatar is an icon button: announce the person's name plus
    // their presence so the control is not an anonymous circle.
    return Semantics(
      button: true,
      label: showOnlineDot ? '$name, online' : name,
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(onTap: onTap, child: withDot),
        ),
      ),
    );
  }
}

/// Overlapping stack of [LxAvatar]s with an automatic `+N` overflow badge
/// (ideal for assigned drivers, branch managers, or project teams).
class LxAvatarGroup extends StatelessWidget {
  const LxAvatarGroup({
    super.key,
    required this.names,
    this.imageProviders = const <ImageProvider<Object>?>[],
    this.maxVisible = 4,
    this.size = 34,
    this.overlap = 10,
    this.onTap,
  });

  final List<String> names;
  final List<ImageProvider<Object>?> imageProviders;
  final int maxVisible;
  final double size;
  final double overlap;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (names.isEmpty) return const SizedBox.shrink();

    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final visibleCount = names.length.clamp(0, maxVisible);
    final remaining = names.length - visibleCount;
    final step = (size - overlap).clamp(8.0, size);
    final totalItems = visibleCount + (remaining > 0 ? 1 : 0);
    final totalWidth = size + (totalItems - 1) * step;

    final stack = SizedBox(
      width: totalWidth,
      height: size,
      child: Stack(
        children: <Widget>[
          for (var i = 0; i < visibleCount; i++)
            PositionedDirectional(
              start: i * step,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.surface, width: 2),
                ),
                child: LxAvatar(
                  name: names[i],
                  imageProvider: i < imageProviders.length
                      ? imageProviders[i]
                      : null,
                  size: size - 4,
                ),
              ),
            ),
          if (remaining > 0)
            PositionedDirectional(
              start: visibleCount * step,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.effectiveSurfaceSubtle,
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.surface, width: 2),
                  boxShadow: tokens.pressedShadows,
                ),
                child: Text(
                  '+$remaining',
                  textDirection: TextDirection.ltr,
                  style: tokens.caption.copyWith(
                    color: palette.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: size * 0.32,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (onTap == null) return stack;
    // The whole group is one button: name the members that are visible and
    // fold the overflow count into the same label.
    final summary = <String>[
      ...names.take(visibleCount),
      if (remaining > 0) 'and $remaining more',
    ].join(', ');
    return Semantics(
      button: true,
      label: summary,
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(onTap: onTap, child: stack),
        ),
      ),
    );
  }
}
