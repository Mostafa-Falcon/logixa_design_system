import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_capture.dart';
import 'package:logixa_design_system/src/widgets/lx_column_picker.dart';
import 'package:logixa_design_system/src/widgets/lx_info_row.dart';

/// Single line item inside [LxReceiptCard].
@immutable
class LxReceiptLine {
  const LxReceiptLine({
    required this.name,
    required this.quantity,
    required this.total,
  });

  final String name;
  final String quantity;
  final String total;
}

/// Print-ready and screenshot-ready 3D receipt / invoice card with built-in
/// [LxCaptureArea] and one-tap WhatsApp / Save / Print preview button.
class LxReceiptCard extends StatelessWidget {
  const LxReceiptCard({
    super.key,
    required this.businessName,
    required this.receiptNumber,
    required this.dateLabel,
    required this.lines,
    required this.totalLabel,
    this.subtitle,
    this.customerName,
    this.customerTierLabel,
    this.carTypeLabel,
    this.phoneLabel,
    this.pointsLabel,
    this.logoWidget,
    this.logoAsset,
    this.subtotalLabel,
    this.discountLabel,
    this.taxLabel,
    this.footerNote,
    this.captureController,
    this.onShareWhatsApp,
    this.onSaveImage,
    this.onPrint,
  });

  final String businessName;
  final String? subtitle;
  final String receiptNumber;
  final String dateLabel;
  final String? customerName;
  final String? customerTierLabel;
  final String? carTypeLabel;
  final String? phoneLabel;
  final String? pointsLabel;
  final Widget? logoWidget;
  final String? logoAsset;
  final List<LxReceiptLine> lines;
  final String? subtotalLabel;
  final String? discountLabel;
  final String? taxLabel;
  final String totalLabel;
  final String? footerNote;
  final LxCaptureController? captureController;
  final ValueChanged<Uint8List>? onShareWhatsApp;
  final ValueChanged<Uint8List>? onSaveImage;
  final ValueChanged<Uint8List>? onPrint;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final effectiveController = captureController ?? LxCaptureController();
    final hasShareBar =
        onShareWhatsApp != null || onSaveImage != null || onPrint != null;

    final logoWidgetResolved =
        logoWidget ??
        (logoAsset != null
            ? Image.asset(logoAsset!, width: 56, height: 56)
            : null);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(tokens.radius),
            border: Border.all(color: palette.border),
            boxShadow: tokens.cardShadows,
          ),
          clipBehavior: Clip.antiAlias,
          child: LxCaptureArea(
            controller: effectiveController,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Center(
                  child: Column(
                    children: <Widget>[
                      if (logoWidgetResolved != null) ...<Widget>[
                        logoWidgetResolved,
                        const SizedBox(height: 10),
                      ],
                      Text(
                        businessName,
                        style: tokens.heading.copyWith(fontSize: 20),
                      ),
                      if (subtitle != null) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: tokens.caption),
                      ],
                      const SizedBox(height: 10),
                      LxBarcodePill(code: receiptNumber),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LxInfoRow(label: 'التاريخ والوقت', value: dateLabel),
                if (customerName != null)
                  LxInfoRow(label: 'العميل', value: customerName!),
                if (customerTierLabel != null)
                  LxInfoRow(label: 'تصنيف العميل', value: customerTierLabel!),
                if (carTypeLabel != null)
                  LxInfoRow(label: 'نوع السيارة', value: carTypeLabel!),
                if (phoneLabel != null)
                  LxInfoRow(label: 'رقم الهاتف', value: phoneLabel!),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: LxDashedDivider(),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.effectiveSurfaceSubtle,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        flex: 5,
                        child: Text(
                          'الخدمة المنفذة',
                          style: tokens.caption.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'العدد',
                          textAlign: TextAlign.center,
                          style: tokens.caption.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'الإجمالي',
                          textAlign: TextAlign.end,
                          style: tokens.caption.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 5,
                      horizontal: 8,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          flex: 5,
                          child: Text(line.name, style: tokens.label),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            line.quantity,
                            textAlign: TextAlign.center,
                            style: tokens.caption,
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            line.total,
                            textAlign: TextAlign.end,
                            style: tokens.label,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: LxDashedDivider(),
                ),
                if (subtotalLabel != null)
                  LxInfoRow(label: 'المجموع الفرعي', value: subtotalLabel!),
                if (discountLabel != null)
                  LxInfoRow(
                    label: 'الخصم',
                    value: discountLabel!,
                    valueColor: palette.success,
                  ),
                if (taxLabel != null)
                  LxInfoRow(label: 'الضريبة', value: taxLabel!),
                LxInfoRow(
                  label: 'الإجمالي النهائي',
                  value: totalLabel,
                  valueColor: palette.primary,
                  bold: true,
                ),
                if (pointsLabel != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          palette.successSoft ??
                          palette.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: palette.success.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.stars_rounded,
                          color: palette.success,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            pointsLabel!,
                            style: tokens.caption.copyWith(
                              color: palette.success,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (footerNote != null) ...<Widget>[
                  const SizedBox(height: 14),
                  Text(
                    footerNote!,
                    textAlign: TextAlign.center,
                    style: tokens.body.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (hasShareBar) ...<Widget>[
          const SizedBox(height: 12),
          LxButton(
            label: 'لقطة شاشة ومشاركة',
            icon: Icons.screenshot_rounded,
            expanded: true,
            onPressed: () => showLxScreenshotShareSheet(
              context: context,
              controller: effectiveController,
              onShareWhatsApp: onShareWhatsApp,
              onSaveImage: onSaveImage,
              onPrint: onPrint,
            ),
          ),
        ],
      ],
    );
  }
}
