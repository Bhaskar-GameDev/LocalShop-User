import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../features/vendors/providers/vendor_provider.dart';
import '../../../shared/widgets/vendor_card.dart';

class ShopsScreen extends ConsumerWidget {
  const ShopsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorsAsync = ref.watch(nearbyVendorsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Shops (Nearby)'),
      ),
      body: vendorsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (vendors) => ListView.separated(
          padding: AppSpacing.pagePadding,
          itemCount: vendors.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final vendor = vendors[index];
            return VendorCard(
              vendor: vendor,
              onTap: () => context.push('${AppRoutes.vendor}/${vendor.id}'),
            );
          },
        ),
      ),
    );
  }
}
