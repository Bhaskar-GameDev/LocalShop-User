import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/responsive.dart';

class TopDealsBanner extends StatelessWidget {
  const TopDealsBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.backgroundColor = AppColors.navy,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        constraints: BoxConstraints(
          minHeight: Responsive.scale(context, 120),
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: Text(
                      'Explore Deals',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: backgroundColor,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: -10,
              bottom: -10,
              child: Opacity(
                opacity: 0.2,
                child: Icon(
                  Icons.local_offer_rounded,
                  size: Responsive.scale(context, 120),
                  color: Colors.white,
                ),
              ),
            ),
            // In a real app, we would have an image here on the right
          ],
        ),
      ),
    );
  }
}
