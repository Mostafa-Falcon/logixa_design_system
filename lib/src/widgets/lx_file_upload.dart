import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_progress_bar.dart';

/// 3D upload dropzone card for documents, driver licenses, product images,
/// and invoice attachments.
class LxFileUploadZone extends StatefulWidget {
  const LxFileUploadZone({
    super.key,
    required this.onTap,
    this.title = 'اسحب الملفات هنا أو اضغط للاختيار',
    this.subtitle = 'PDF, PNG, JPG حتى 10 ميجابايت',
    this.icon = Icons.cloud_upload_outlined,
    this.loading = false,
  });

  final VoidCallback onTap;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool loading;

  @override
  State<LxFileUploadZone> createState() => _LxFileUploadZoneState();
}

class _LxFileUploadZoneState extends State<LxFileUploadZone> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.loading ? null : widget.onTap,
        child: AnimatedContainer(
          duration: context.lxMotionDuration(tokens.motionDuration),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            gradient: palette.cardGradient,
            borderRadius: BorderRadius.circular(tokens.radius),
            border: Border.all(
              color: _hovered ? palette.primary : palette.border,
              width: _hovered ? 1.6 : 1.2,
            ),
            boxShadow: _hovered ? tokens.cardHoverShadows : tokens.cardShadows,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: palette.primary.withValues(alpha: 0.28),
                  ),
                ),
                child: widget.loading
                    ? Padding(
                        padding: const EdgeInsets.all(14),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: palette.primary,
                        ),
                      )
                    : Icon(widget.icon, size: 26, color: palette.primary),
              ),
              const SizedBox(height: 12),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: tokens.label.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                style: tokens.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Uploaded file or document preview card with extension badge, optional
/// upload progress bar, preview button, and remove button.
class LxAttachmentCard extends StatelessWidget {
  const LxAttachmentCard({
    super.key,
    required this.fileName,
    this.fileSize,
    this.extensionLabel,
    this.progress,
    this.thumbnail,
    this.onPreview,
    this.onRemove,
  });

  final String fileName;
  final String? fileSize;
  final String? extensionLabel;
  final double? progress;
  final Widget? thumbnail;
  final VoidCallback? onPreview;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final ext =
        extensionLabel ??
        (fileName.contains('.')
            ? fileName.split('.').last.toUpperCase()
            : 'FILE');

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: palette.cardGradient,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
        boxShadow: tokens.cardShadows,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                child:
                    thumbnail ??
                    Text(
                      ext,
                      style: tokens.caption.copyWith(
                        color: palette.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.label.copyWith(fontSize: 13.5),
                    ),
                    if (fileSize != null)
                      Text(fileSize!, style: tokens.caption),
                  ],
                ),
              ),
              if (onPreview != null)
                IconButton(
                  onPressed: onPreview,
                  icon: Icon(
                    Icons.visibility_outlined,
                    size: 19,
                    color: palette.primary,
                  ),
                ),
              if (onRemove != null)
                IconButton(
                  onPressed: onRemove,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: palette.danger,
                  ),
                ),
            ],
          ),
          if (progress != null && progress! < 1.0) ...<Widget>[
            const SizedBox(height: 10),
            LxProgressBar(value: progress!, height: 6),
          ],
        ],
      ),
    );
  }
}
