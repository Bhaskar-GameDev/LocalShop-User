import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../shared/models/product.dart';
import '../../shared/models/vendor.dart';
import '../components/section_panel.dart';
import 'commerce_visual.dart';

class WishlistCard extends StatelessWidget {
  const WishlistCard({
    super.key,
    required this.product,
    required this.vendor,
    required this.onRemove,
    required this.onAddToCart,
  });

  final Product product;
  final Vendor vendor;
  final VoidCallback onRemove;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return SectionPanel(
      child: Row(
        children: [
          CommerceVisual(
            visualKey: product.imageKey,
            width: 96,
            height: 96,
            borderRadius: AppSpacing.radiusMd,
            iconSize: 28,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(vendor.name, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (product.discountPercent > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.peach,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                        ),
                        child: Text(
                          '${product.discountPercent}% price drop',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    Text(
                      AppFormatters.currency(product.effectivePrice),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
              FilledButton.tonal(
                onPressed: onAddToCart,
                child: const Text('Quick add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
