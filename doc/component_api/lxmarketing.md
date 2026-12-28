# LxMarketing

**Category:** Commerce  
**Description:** Promotional and campaign-oriented surfaces.  
**Source:** `lib/src/widgets/lx_marketing.dart`  

## Usage

```dart
Marketing widgets
```

## Public constructor declarations (source extracts)

### `LxPromoBanner`

```dart
const LxPromoBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.badge,
    this.ctaLabel,
    this.onCtaTap,
    this.trailing,
  })
```

### `LxCouponCard`

```dart
const LxCouponCard({
    super.key,
    required this.code,
    required this.discountText,
    required this.title,
    this.expiryText,
    this.copyLabel = 'نسخ الكود',
    this.onCopy,
  })
```

### `LxCountdownBadge`

```dart
const LxCountdownBadge({
    super.key,
    required this.duration,
    this.label,
    this.onFinished,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_marketing.dart`](../../lib/src/widgets/lx_marketing.dart)
