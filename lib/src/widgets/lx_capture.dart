import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_image.dart';
import 'package:logixa_design_system/src/widgets/lx_sheet.dart';

/// Controller attached to an [LxCaptureArea] to capture high-resolution PNG
/// screenshots of invoices, receipts, reports, or order cards for WhatsApp
/// sharing, saving, or printing.
class LxCaptureController {
  final GlobalKey boundaryKey = GlobalKey();

  /// Captures the attached [LxCaptureArea] as crisp PNG bytes.
  ///
  /// Uses [pixelRatio] (default `3.0`) so Arabic text, barcodes, and receipts
  /// remain sharp when shared on WhatsApp or saved to gallery.
  Future<Uint8List?> capturePngBytes({double pixelRatio = 3.0}) async {
    final boundaryContext = boundaryKey.currentContext;
    if (boundaryContext == null) return null;
    final renderObject = boundaryContext.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) return null;

    final image = await renderObject.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }
}

/// Wraps any widget (receipt, invoice, KPI report, order card) in a
/// `RepaintBoundary` bound to [controller] with clean surface padding so it
/// looks great when exported as a shareable image.
class LxCaptureArea extends StatelessWidget {
  const LxCaptureArea({
    super.key,
    required this.controller,
    required this.child,
    this.backgroundColor,
    this.padding = EdgeInsets.zero,
    this.borderRadius,
  });

  final LxCaptureController controller;
  final Widget child;
  final Color? backgroundColor;
  final EdgeInsetsGeometry padding;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final bg = backgroundColor ?? tokens.palette.surface;
    final radius = borderRadius ?? tokens.radius;

    return RepaintBoundary(
      key: controller.boundaryKey,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      ),
    );
  }
}

/// Captures [controller] as PNG bytes and opens a responsive 3D preview sheet
/// with ready-to-wire WhatsApp share, system share, save-to-device, and print
/// callbacks.
Future<void> showLxScreenshotShareSheet({
  required BuildContext context,
  required LxCaptureController controller,
  String title = 'مشاركة لقطة الشاشة',
  String? subtitle,
  double pixelRatio = 3.0,
  ValueChanged<Uint8List>? onShareWhatsApp,
  ValueChanged<Uint8List>? onShareSystem,
  ValueChanged<Uint8List>? onSaveImage,
  ValueChanged<Uint8List>? onPrint,
  String whatsappLabel = 'إرسال عبر واتساب',
  String shareLabel = 'مشاركة',
  String saveLabel = 'حفظ الصورة',
  String printLabel = 'طباعة',
}) async {
  final bytes = await controller.capturePngBytes(pixelRatio: pixelRatio);
  if (!context.mounted) return;

  if (bytes == null) {
    return showLxAdaptiveSheet<void>(
      context: context,
      title: title,
      builder: (_) => const Padding(
        padding: EdgeInsets.all(16),
        child: Text('تعذّر التقاط الصورة، حاول مرة أخرى.'),
      ),
    );
  }

  final sizeKb = (bytes.lengthInBytes / 1024).toStringAsFixed(1);

  return showLxAdaptiveSheet<void>(
    context: context,
    title: title,
    subtitle: subtitle ?? 'صورة PNG عالية الدقة ($sizeKb KB)',
    builder: (BuildContext sheetContext) {
      final tokens = LxTokens.of(sheetContext);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: tokens.palette.effectiveSurfaceSubtle,
              borderRadius: BorderRadius.circular(tokens.radius),
              border: Border.all(color: tokens.palette.border),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: LxImage.memory(
                bytes,
                fit: BoxFit.contain,
                showBorder: false,
              ),
            ),
          ),
        ],
      );
    },
    actions: <Widget>[
      if (onSaveImage != null)
        LxButton(
          label: saveLabel,
          icon: Icons.download_rounded,
          variant: LxButtonVariant.secondary,
          size: LxButtonSize.small,
          onPressed: () {
            Navigator.of(context).pop();
            onSaveImage(bytes);
          },
        ),
      if (onPrint != null)
        LxButton(
          label: printLabel,
          icon: Icons.print_rounded,
          variant: LxButtonVariant.secondary,
          size: LxButtonSize.small,
          onPressed: () {
            Navigator.of(context).pop();
            onPrint(bytes);
          },
        ),
      if (onShareSystem != null)
        LxButton(
          label: shareLabel,
          icon: Icons.share_rounded,
          variant: LxButtonVariant.tonal,
          size: LxButtonSize.small,
          onPressed: () {
            Navigator.of(context).pop();
            onShareSystem(bytes);
          },
        ),
      if (onShareWhatsApp != null)
        LxButton(
          label: whatsappLabel,
          icon: Icons.chat_rounded,
          size: LxButtonSize.small,
          onPressed: () {
            Navigator.of(context).pop();
            onShareWhatsApp(bytes);
          },
        ),
    ],
  );
}
