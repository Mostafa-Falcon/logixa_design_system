# LxCheckout

**Category:** Commerce  
**Description:** Checkout and order completion patterns.  
**Source:** `lib/src/widgets/lx_checkout.dart`  

## Usage

```dart
LxCheckout(...)
```

## Public constructor declarations (source extracts)

### `LxCartSummaryCard`

```dart
const LxCartSummaryCard({
    super.key,
    required this.subtotal,
    required this.total,
    this.discount,
    this.deliveryFee,
    this.tax,
    this.title = 'ملخص الطلب',
    this.checkoutLabel = 'إتمام الطلب',
    this.onCheckout,
    this.loading = false,
  })
```

### `LxCheckoutStepper`

```dart
const LxCheckoutStepper({
    super.key,
    required this.steps,
    required this.currentStep,
    this.onStepTap,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_checkout.dart`](../../lib/src/widgets/lx_checkout.dart)
