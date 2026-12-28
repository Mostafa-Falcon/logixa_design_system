import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_card.dart';

/// Tactile 3D `- qty +` quantity stepper for shopping carts and POS screens.
class LxQuantityStepper extends StatelessWidget {
  const LxQuantityStepper({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.min = 0,
    this.max = 999,
  });

  final int quantity;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: palette.effectiveSurfaceSubtle,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepBtn(
            icon: Icons.remove_rounded,
            enabled: quantity > min,
            onTap: () => onChanged(quantity - 1),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '$quantity',
              style: tokens.label.copyWith(fontSize: 13.5),
            ),
          ),
          _StepBtn(
            icon: Icons.add_rounded,
            enabled: quantity < max,
            primary: true,
            onTap: () => onChanged(quantity + 1),
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final palette = LxTokens.of(context).palette;
    // The glyph alone does not tell a screen reader whether this is the
    // increment or decrement control, so derive the name from the icon.
    final label = icon == Icons.add_rounded
        ? 'Increase quantity'
        : 'Decrease quantity';
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              gradient: primary && enabled ? palette.primaryGradient : null,
              color: primary ? null : palette.surface,
              shape: BoxShape.circle,
              border: primary ? null : Border.all(color: palette.border),
            ),
            child: Icon(
              icon,
              size: 16,
              color: !enabled
                  ? palette.textMuted
                  : primary
                  ? Colors.white
                  : palette.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive or display-only 5-star rating bar.
class LxRatingStars extends StatelessWidget {
  const LxRatingStars({
    super.key,
    required this.rating,
    this.reviewCount,
    this.size = 16,
    this.onChanged,
  });

  final double rating;
  final int? reviewCount;
  final double size;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final interactive = onChanged != null;

    Icon starIcon(int i) => Icon(
      rating >= i
          ? Icons.star_rounded
          : rating >= i - 0.5
          ? Icons.star_half_rounded
          : Icons.star_outline_rounded,
      size: size,
      color: palette.warning,
    );

    final stars = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 1; i <= 5; i++)
          if (interactive)
            // Each star is its own button so users can set a rating.
            Semantics(
              button: true,
              selected: rating >= i,
              label: '$i star${i == 1 ? '' : 's'}',
              child: ExcludeSemantics(
                child: GestureDetector(
                  onTap: () => onChanged!(i),
                  child: starIcon(i),
                ),
              ),
            )
          else
            starIcon(i),
        if (reviewCount != null) ...<Widget>[
          const SizedBox(width: 5),
          Text('($reviewCount)', style: tokens.caption),
        ],
      ],
    );

    if (interactive) return stars;

    // Display-only: announce the aggregate rating once instead of five
    // unlabeled star icons.
    return Semantics(
      label:
          'Rating $rating out of 5'
          '${reviewCount != null ? ', $reviewCount reviews' : ''}',
      child: ExcludeSemantics(child: stars),
    );
  }
}

/// 3D E-Commerce & POS product card with discount badge, wishlist button,
/// star rating, pricing, and instant add-to-cart or quantity stepper.
class LxProductCard extends StatelessWidget {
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
  });

  final String title;
  final String price;
  final String? subtitle;
  final String? oldPrice;
  final String? discountBadge;
  final double? rating;
  final Widget? image;
  final bool isFavorite;
  final int quantity;
  final String addLabel;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onAddToCart;
  final ValueChanged<int>? onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return LxCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Stack(
            children: <Widget>[
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: palette.effectiveSurfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: palette.border.withValues(alpha: 0.6),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child:
                    image ??
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 48,
                      color: palette.primary.withValues(alpha: 0.45),
                    ),
              ),
              if (discountBadge != null)
                PositionedDirectional(
                  top: 8,
                  start: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: palette.dangerGradient,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      discountBadge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              if (onFavoriteTap != null)
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  // Heart toggle: announce the product and the current
                  // favourite state instead of an unlabeled icon.
                  child: Semantics(
                    button: true,
                    selected: isFavorite,
                    label: isFavorite
                        ? 'Remove $title from favourites'
                        : 'Add $title to favourites',
                    child: ExcludeSemantics(
                      child: InkWell(
                        onTap: onFavoriteTap,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: palette.surface.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                            boxShadow: tokens.pressedShadows,
                          ),
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 18,
                            color: isFavorite
                                ? palette.danger
                                : palette.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (rating != null) ...<Widget>[
            LxRatingStars(rating: rating!, size: 15),
            const SizedBox(height: 4),
          ],
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tokens.label.copyWith(fontSize: 14.5),
          ),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 3),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.caption,
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      price,
                      style: tokens.subheading.copyWith(
                        color: palette.primary,
                        fontSize: 16,
                      ),
                    ),
                    if (oldPrice != null)
                      Text(
                        oldPrice!,
                        style: tokens.caption.copyWith(
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
              ),
              if (quantity > 0 && onQuantityChanged != null)
                LxQuantityStepper(
                  quantity: quantity,
                  onChanged: onQuantityChanged!,
                )
              else if (onAddToCart != null)
                LxButton(
                  label: addLabel,
                  icon: Icons.add_shopping_cart_rounded,
                  size: LxButtonSize.small,
                  onPressed: onAddToCart,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
