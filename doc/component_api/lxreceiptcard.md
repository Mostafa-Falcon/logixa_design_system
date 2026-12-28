# LxReceiptCard

**Category:** Files & Capture  
**Description:** Receipt layout for transaction summaries.  
**Source:** `lib/src/widgets/lx_receipt_card.dart`  

## Usage

```dart
LxReceiptCard(...)
```

## Public constructor declarations (source extracts)

### `LxReceiptCard`

```dart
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
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_receipt_card.dart`](../../lib/src/widgets/lx_receipt_card.dart)
