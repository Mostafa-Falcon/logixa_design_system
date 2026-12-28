# LxProductCard

**Category:** Commerce  
**Description:** Product tile for catalog and shopping experiences.  
**Source:** `lib/src/widgets/lx_product_card.dart`  

## Usage

```dart
LxProductCard(...)
```

## Public constructor declarations (source extracts)

### `LxProductCard`

```dart
const LxProductCard({
    super.key,
    required this.title,
    required this.price,
    this.subtitle,
    this.oldPrice,
    this.discountBadge,
    this.rating,
    this.image,
    this.isFavorite = false,
    this.quantity = 0,
    this.addLabel = 'أضف للسلة',
    this.onTap,
    this.onFavoriteTap,
    this.onAddToCart,
    this.onQuantityChanged,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_product_card.dart`](../../lib/src/widgets/lx_product_card.dart)
