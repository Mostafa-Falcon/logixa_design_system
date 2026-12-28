import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_capture.dart';

/// Controller for [LxSignaturePad] supporting clear, undo, emptiness check,
/// and PNG export via [LxCaptureController].
class LxSignatureController extends ChangeNotifier {
  final List<List<Offset>> _strokes = <List<Offset>>[];
  final LxCaptureController captureController = LxCaptureController();

  List<List<Offset>> get strokes => List<List<Offset>>.unmodifiable(_strokes);
  bool get isEmpty => _strokes.isEmpty;

  void startStroke(Offset point) {
    _strokes.add(<Offset>[point]);
    notifyListeners();
  }

  void appendPoint(Offset point) {
    if (_strokes.isEmpty) return;
    _strokes.last.add(point);
    notifyListeners();
  }

  void undo() {
    if (_strokes.isEmpty) return;
    _strokes.removeLast();
    notifyListeners();
  }

  void clear() {
    if (_strokes.isEmpty) return;
    _strokes.clear();
    notifyListeners();
  }

  Future<Uint8List?> toPngBytes({double pixelRatio = 3.0}) =>
      captureController.capturePngBytes(pixelRatio: pixelRatio);
}

/// Interactive handwritten signature pad for delivery confirmations,
/// warehouse handovers, and customer receipts.
class LxSignaturePad extends StatelessWidget {
  const LxSignaturePad({
    super.key,
    required this.controller,
    this.label = 'التوقيع الإلكتروني',
    this.hint = 'وقّع هنا بالإصبع أو الماوس',
    this.height = 170,
    this.strokeWidth = 2.8,
  });

  final LxSignatureController controller;
  final String label;
  final String hint;
  final double height;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext _, Widget? _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                // The pad below already announces [label]; keep the visual
                // header out of semantics so it is not read twice.
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(label, style: tokens.label),
                  ),
                ),
                LxIconButton(
                  icon: Icons.undo_rounded,
                  tooltip: 'تراجع',
                  size: 32,
                  onPressed: controller.isEmpty ? null : controller.undo,
                ),
                const SizedBox(width: 4),
                LxIconButton(
                  icon: Icons.delete_outline_rounded,
                  tooltip: 'مسح التوقيع',
                  color: palette.danger,
                  size: 32,
                  onPressed: controller.isEmpty ? null : controller.clear,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              height: height,
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(tokens.radius),
                border: Border.all(color: palette.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: <Widget>[
                  if (controller.isEmpty)
                    // Hint text is decorative; the pad's own semantics carries
                    // it as the hint, so exclude the visual duplicate.
                    ExcludeSemantics(
                      child: Center(child: Text(hint, style: tokens.caption)),
                    ),
                  Positioned.fill(
                    child: Semantics(
                      label: label,
                      hint: hint,
                      // The pad is drawn by finger/mouse only; announce it as
                      // a named area so the hint is not read as loose text.
                      child: ExcludeSemantics(
                        child: LxCaptureArea(
                          controller: controller.captureController,
                          backgroundColor: Colors.transparent,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanStart: (DragStartDetails d) =>
                                controller.startStroke(d.localPosition),
                            onPanUpdate: (DragUpdateDetails d) =>
                                controller.appendPoint(d.localPosition),
                            child: CustomPaint(
                              painter: _SignaturePainter(
                                strokes: controller.strokes,
                                color: palette.textPrimary,
                                strokeWidth: strokeWidth,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SignaturePainter extends CustomPainter {
  const _SignaturePainter({
    required this.strokes,
    required this.color,
    required this.strokeWidth,
  });

  final List<List<Offset>> strokes;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, strokeWidth / 2, paint);
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
