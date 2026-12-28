import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_skeleton.dart';

/// Unified 3D image container supporting network URLs, asset paths, or
/// in-memory bytes with automatic [LxSkeleton] loading shimmer and graceful
/// error fallback.
class LxImage extends StatelessWidget {
  const LxImage.network(
    String this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.image_not_supported_outlined,
    this.showBorder = true,
  }) : assetPath = null,
       bytes = null;

  const LxImage.asset(
    String this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.image_not_supported_outlined,
    this.showBorder = true,
  }) : url = null,
       bytes = null;

  const LxImage.memory(
    Uint8List this.bytes, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.image_not_supported_outlined,
    this.showBorder = true,
  }) : url = null,
       assetPath = null;

  final String? url;
  final String? assetPath;
  final Uint8List? bytes;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double? borderRadius;
  final IconData fallbackIcon;
  final bool showBorder;

  Widget _fallback(LxTokens tokens) {
    return ColoredBox(
      color: tokens.palette.effectiveSurfaceSubtle,
      child: Center(
        child: Icon(fallbackIcon, size: 30, color: tokens.palette.textMuted),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final radius = borderRadius ?? tokens.radius;

    Widget child;
    if (bytes != null) {
      child = Image.memory(
        bytes!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(tokens),
      );
    } else if (assetPath != null) {
      child = Image.asset(
        assetPath!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(tokens),
      );
    } else {
      child = Image.network(
        url ?? '',
        width: width,
        height: height,
        fit: fit,
        loadingBuilder:
            (BuildContext _, Widget img, ImageChunkEvent? progress) {
              if (progress == null) return img;
              return LxSkeleton(width: width, height: height ?? 140, radius: 0);
            },
        errorBuilder: (_, _, _) => _fallback(tokens),
      );
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: palette.effectiveSurfaceSubtle,
        borderRadius: BorderRadius.circular(radius),
        border: showBorder ? Border.all(color: palette.border) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
