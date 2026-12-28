import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Item descriptor rendered by [LxImageGallery] and [showLxLightbox].
@immutable
class LxGalleryItem {
  /// Creates a gallery item from an image [imageProvider] and optional [caption].
  const LxGalleryItem({
    required this.imageProvider,
    this.caption,
    this.semanticLabel,
  });

  /// Image source displayed in both the thumbnail grid and lightbox viewer.
  final ImageProvider imageProvider;

  /// Optional caption rendered beneath the enlarged lightbox image.
  final String? caption;

  /// Optional accessibility label describing this image.
  final String? semanticLabel;
}

/// Opens a zoomable, pan-enabled fullscreen lightbox over [items] starting at
/// [initialIndex], with keyboard Escape and arrow navigation.
Future<void> showLxLightbox(
  BuildContext context, {
  required List<LxGalleryItem> items,
  int initialIndex = 0,
}) {
  assert(items.isNotEmpty, 'At least one LxGalleryItem is required');
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.88),
    builder: (_) => _LxLightboxDialog(
      items: items,
      initialIndex: initialIndex.clamp(0, items.length - 1),
    ),
  );
}

/// Responsive thumbnail gallery that opens an interactive zoomable lightbox
/// on tap (or invokes [onItemTap] when custom handling is preferred).
class LxImageGallery extends StatelessWidget {
  /// Creates a responsive gallery grid of [items].
  const LxImageGallery({
    super.key,
    required this.items,
    this.columns = 3,
    this.spacing = 10,
    this.aspectRatio = 1,
    this.onItemTap,
  });

  /// Images displayed in the gallery.
  final List<LxGalleryItem> items;

  /// Number of grid columns.
  final int columns;

  /// Gap between thumbnails in logical pixels.
  final double spacing;

  /// Aspect ratio of each thumbnail tile.
  final double aspectRatio;

  /// Optional override invoked instead of [showLxLightbox] when a tile is tapped.
  final ValueChanged<int>? onItemTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final radius = tokens.foundation.radius.md;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns.clamp(1, 8),
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: aspectRatio,
      ),
      itemBuilder: (BuildContext context, int index) {
        final item = items[index];
        return Semantics(
          button: true,
          image: true,
          label: item.semanticLabel ?? item.caption ?? 'Image ${index + 1}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Material(
              color: tokens.palette.effectiveSurfaceSubtle,
              child: InkWell(
                onTap: () {
                  if (onItemTap != null) {
                    onItemTap!(index);
                  } else {
                    showLxLightbox(context, items: items, initialIndex: index);
                  }
                },
                child: Image(
                  image: item.imageProvider,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: tokens.palette.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LxLightboxDialog extends StatefulWidget {
  const _LxLightboxDialog({required this.items, required this.initialIndex});

  final List<LxGalleryItem> items;
  final int initialIndex;

  @override
  State<_LxLightboxDialog> createState() => _LxLightboxDialogState();
}

class _LxLightboxDialogState extends State<_LxLightboxDialog> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  void _step(int delta) {
    setState(() {
      _index = (_index + delta + widget.items.length) % widget.items.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.items[_index];
    final hasMultiple = widget.items.length > 1;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
        if (hasMultiple) ...<ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _step(1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _step(-1),
        },
      },
      child: Focus(
        autofocus: true,
        child: Dialog.fullscreen(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: <Widget>[
              Center(
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Image(image: item.imageProvider, fit: BoxFit.contain),
                ),
              ),
              Positioned(
                top: 16,
                right: 16,
                child: IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ),
              if (hasMultiple) ...<Widget>[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    tooltip: 'Previous',
                    onPressed: () => _step(-1),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: IconButton(
                    tooltip: 'Next',
                    onPressed: () => _step(1),
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                ),
              ],
              if (item.caption != null && item.caption!.isNotEmpty)
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 24,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.caption!,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
